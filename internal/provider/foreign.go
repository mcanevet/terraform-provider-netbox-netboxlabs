package provider

import (
	"context"
	"encoding/json"
	"fmt"
	"slices"
	"strconv"
	"strings"

	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	"github.com/hashicorp/terraform-plugin-framework/types"
)

// schemaVersion is every resource's state schema version. Versions below it
// belong to the community provider, e-breuninger/netbox, whose resources share
// many of these type names and use versions 0 to 3. A state upgrade from one
// of those versions is how `terraform state replace-provider` hands their
// state over, so they must stay distinguishable from ours: never lower this,
// and upgrade our own state from 10 when a change needs a new version.
const schemaVersion = 10

var (
	_ resource.ResourceWithUpgradeState = (*genericResource)(nil)
	_ resource.ResourceWithUpgradeState = (*attachmentResource)(nil)
	_ resource.ResourceWithMoveState    = (*genericResource)(nil)
	_ resource.ResourceWithMoveState    = (*attachmentResource)(nil)
)

func (r *genericResource) UpgradeState(context.Context) map[int64]resource.StateUpgrader {
	return foreignUpgraders(r.otype, r.keptSecrets)
}

func (r *attachmentResource) UpgradeState(context.Context) map[int64]resource.StateUpgrader {
	return foreignUpgraders(r.objectType(), nil)
}

func (r *genericResource) MoveState(context.Context) []resource.StateMover {
	return []resource.StateMover{{StateMover: foreignMover(r.model.TypeName, r.otype,
		func(source string, raw map[string]any, values map[string]attr.Value) {
			r.allocatedFrom(source, raw, values)
			r.keptSecrets(raw, values)
		})}}
}

func (r *attachmentResource) MoveState(context.Context) []resource.StateMover {
	return []resource.StateMover{{StateMover: foreignMover(r.att.TypeName, r.objectType(), nil)}}
}

// keptSecrets carries over a secret NetBox returns only in the response that
// creates the object, such as a token's plaintext, which a refresh cannot
// read back. The community provider's 6.0 keeps it under the same name.
func (r *genericResource) keptSecrets(raw map[string]any, values map[string]attr.Value) {
	for _, f := range r.model.Ordered {
		if !f.ResponseOnly || !f.Secret || f.Kind != "string" {
			continue
		}
		if s, ok := raw[f.Attr].(string); ok && s != "" {
			values[f.Attr] = types.StringValue(s)
		}
	}
}

// allocatedFrom carries over where a community provider allocation came from,
// which NetBox does not record, so the configuration's allocate_from matches.
func (r *genericResource) allocatedFrom(source string, raw map[string]any, values map[string]attr.Value) {
	a, from := r.model.AllocateFrom, foreignAllocations[source]
	if a == nil || from == nil {
		return
	}
	at := allocateFromType(a).AttrTypes
	obj := make(map[string]attr.Value, len(at))
	for name := range at {
		obj[name] = types.Int64Null()
	}
	for theirs, ours := range from {
		if n, ok := raw[theirs].(float64); ok && n != 0 {
			obj[ours] = types.Int64Value(int64(n))
		}
	}
	if v, diags := types.ObjectValue(at, obj); !diags.HasError() {
		values["allocate_from"] = v
	}
}

// ForeignAllocations lists the community provider's allocating types, and
// which attributes of their state become allocate_from.
func ForeignAllocations() map[string]map[string]string { return foreignAllocations }

var foreignAllocations = map[string]map[string]string{
	"netbox_available_asn":        {"asn_range_id": "asn_range"},
	"netbox_available_ip_address": {"prefix_id": "prefix", "ip_range_id": "ip_range"},
	"netbox_available_prefix":     {"parent_prefix_id": "prefix", "prefix_length": "prefix_length"},
	"netbox_available_vlan":       {"group_id": "vlan_group"},
}

func (r *attachmentResource) objectType() types.ObjectType {
	return types.ObjectType{AttrTypes: map[string]attr.Type{
		"id": types.Int64Type, r.att.ParentAttr: types.Int64Type, r.field.Attr: types.Int64Type,
	}}
}

// ForeignMoveSources lists, for each of this provider's type names, the
// community provider's types a moved block can bring state from: the ones it
// names differently. netbox-migrate writes those moved blocks, and its tests
// check its mapping agrees with this.
func ForeignMoveSources() map[string][]string { return foreignMoves }

var foreignMoves = map[string][]string{
	"asn":                         {"netbox_available_asn"},
	"console_port":                {"netbox_device_console_port"},
	"console_server_port":         {"netbox_device_console_server_port"},
	"device_primary_ip4":          {"netbox_device_primary_ip", "netbox_primary_ip"},
	"device_primary_ip6":          {"netbox_device_primary_ip", "netbox_primary_ip"},
	"front_port":                  {"netbox_device_front_port"},
	"ip_address":                  {"netbox_available_ip_address"},
	"module_bay":                  {"netbox_device_module_bay"},
	"power_outlet":                {"netbox_device_power_outlet"},
	"power_port":                  {"netbox_device_power_port"},
	"prefix":                      {"netbox_available_prefix"},
	"provider":                    {"netbox_circuit_provider"},
	"provider_account":            {"netbox_circuit_provider_account"},
	"provider_network":            {"netbox_circuit_provider_network"},
	"rear_port":                   {"netbox_device_rear_port"},
	"role":                        {"netbox_ipam_role"},
	"tunnel":                      {"netbox_vpn_tunnel"},
	"tunnel_group":                {"netbox_vpn_tunnel_group"},
	"tunnel_termination":          {"netbox_vpn_tunnel_termination"},
	"virtual_machine_interface":   {"netbox_interface"},
	"virtual_machine_primary_ip4": {"netbox_primary_ip"},
	"virtual_machine_primary_ip6": {"netbox_primary_ip"},
	"vlan":                        {"netbox_available_vlan"},
}

// foreignMover adopts state a moved block brings from one of the community
// provider's types, keeping only the ID as foreignUpgraders do. It declines
// anything else, including this provider's own state, whose schema version
// is never below schemaVersion.
func foreignMover(typeName string, otype types.ObjectType, extra func(string, map[string]any, map[string]attr.Value)) func(context.Context, resource.MoveStateRequest, *resource.MoveStateResponse) {
	return func(ctx context.Context, req resource.MoveStateRequest, resp *resource.MoveStateResponse) {
		if !slices.Contains(foreignMoves[typeName], req.SourceTypeName) || req.SourceRawState == nil {
			return
		}
		if req.SourceSchemaVersion >= schemaVersion && !strings.HasSuffix(req.SourceProviderAddress, "e-breuninger/netbox") {
			return
		}
		id, err := foreignID(req.SourceRawState.JSON)
		if err != nil {
			resp.Diagnostics.AddError("Cannot move this state", err.Error())
			return
		}
		if err := foreignPrimaryIPFits(typeName, req.SourceRawState.JSON); err != nil {
			resp.Diagnostics.AddError("State for a different primary IP", err.Error())
			return
		}
		values := idOnly(otype, id)
		if extra != nil {
			var raw map[string]any
			if json.Unmarshal(req.SourceRawState.JSON, &raw) == nil {
				extra(req.SourceTypeName, raw, values)
			}
		}
		obj, diags := types.ObjectValue(otype.AttrTypes, values)
		resp.Diagnostics.Append(diags...)
		if !resp.Diagnostics.HasError() {
			resp.Diagnostics.Append(resp.TargetState.Set(ctx, obj)...)
		}
	}
}

// idOnly is the values of an object of the type with only its ID set, as an
// import starts.
func idOnly(otype types.ObjectType, id int64) map[string]attr.Value {
	values := make(map[string]attr.Value, len(otype.AttrTypes))
	for name, t := range otype.AttrTypes {
		values[name] = nullOf(t)
	}
	values["id"] = types.Int64Value(id)
	return values
}

// foreignUpgraders adopt the community provider's state the way an import
// adopts an object: only its ID is kept, with whatever extra keeps that a
// refresh cannot read, and the refresh that follows reads everything else
// from NetBox. Its attribute names and shapes need no mapping.
func foreignUpgraders(otype types.ObjectType, extra func(map[string]any, map[string]attr.Value)) map[int64]resource.StateUpgrader {
	adopt := func(ctx context.Context, req resource.UpgradeStateRequest, resp *resource.UpgradeStateResponse) {
		if req.RawState == nil {
			resp.Diagnostics.AddError("Cannot adopt this state", "Terraform sent no prior state to upgrade.")
			return
		}
		id, err := foreignID(req.RawState.JSON)
		if err != nil {
			resp.Diagnostics.AddError("Cannot adopt this state", err.Error())
			return
		}
		values := idOnly(otype, id)
		if extra != nil {
			var raw map[string]any
			if json.Unmarshal(req.RawState.JSON, &raw) == nil {
				extra(raw, values)
			}
		}
		obj, diags := types.ObjectValue(otype.AttrTypes, values)
		resp.Diagnostics.Append(diags...)
		if !resp.Diagnostics.HasError() {
			resp.Diagnostics.Append(resp.State.Set(ctx, obj)...)
		}
	}
	upgraders := make(map[int64]resource.StateUpgrader, schemaVersion)
	for v := int64(0); v < schemaVersion; v++ {
		upgraders[v] = resource.StateUpgrader{StateUpgrader: adopt}
	}
	return upgraders
}

// foreignPrimaryIPs is the parent and address family each primary IP
// attachment holds. The community provider's netbox_primary_ip covers
// devices and virtual machines, and both families.
var foreignPrimaryIPs = map[string]struct {
	parent string
	family float64
}{
	"device_primary_ip4":          {"device", 4},
	"device_primary_ip6":          {"device", 6},
	"virtual_machine_primary_ip4": {"virtual_machine", 4},
	"virtual_machine_primary_ip6": {"virtual_machine", 6},
}

// foreignPrimaryIPFits refuses a community primary IP's state that sets a
// different parent or address family from the attachment it is moved to:
// adopting it would point the attachment at the wrong field.
func foreignPrimaryIPFits(typeName string, raw []byte) error {
	want, ok := foreignPrimaryIPs[typeName]
	if !ok {
		return nil
	}
	var state map[string]any
	if err := json.Unmarshal(raw, &state); err != nil {
		return fmt.Errorf("reading the prior state: %w", err)
	}
	parent := ""
	switch id, _ := state["id"].(string); {
	case state["device_id"] != nil || strings.HasPrefix(id, "device/"):
		parent = "device"
	case state["virtual_machine_id"] != nil || strings.HasPrefix(id, "vm/"):
		parent = "virtual_machine"
	}
	if parent != "" && parent != want.parent {
		return fmt.Errorf("this state sets a %s's primary IP; move it to netbox_%s_primary_ip%d", humanParent(parent), parent, int(want.family))
	}
	if family, ok := state["ip_address_version"].(float64); ok && family != want.family {
		return fmt.Errorf("this state sets an IPv%d primary address; move it to netbox_%s_primary_ip%d", int(family), want.parent, int(family))
	}
	return nil
}

func humanParent(p string) string { return strings.ReplaceAll(p, "_", " ") }

// foreignID is the NetBox ID in another provider's raw JSON state, which
// stores it as a string, a number, or for a primary IP as device/<id> or
// vm/<id>.
func foreignID(raw []byte) (int64, error) {
	var state map[string]any
	if err := json.Unmarshal(raw, &state); err != nil {
		return 0, fmt.Errorf("reading the prior state: %w", err)
	}
	switch id := state["id"].(type) {
	case string:
		if parent, n, ok := strings.Cut(id, "/"); ok && (parent == "device" || parent == "vm") {
			id = n
		}
		n, err := strconv.ParseInt(id, 10, 64)
		if err != nil {
			return 0, fmt.Errorf("the prior state's id %q is not a NetBox ID", id)
		}
		return n, nil
	case float64:
		return int64(id), nil
	}
	return 0, fmt.Errorf("the prior state has no id")
}
