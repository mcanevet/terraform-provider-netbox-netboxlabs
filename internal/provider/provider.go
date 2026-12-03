// Package provider is a NetBox provider with no per-resource code: one generic
// resource and one generic data source, each configured from a compiled model.
package provider

import (
	"context"
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/hashicorp/terraform-plugin-framework/datasource"
	"github.com/hashicorp/terraform-plugin-framework/list"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/provider"
	"github.com/hashicorp/terraform-plugin-framework/provider/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/client"
	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

var (
	_ provider.Provider                  = (*netboxProvider)(nil)
	_ provider.ProviderWithListResources = (*netboxProvider)(nil)
)

type netboxProvider struct {
	version string
	ir      *ir.IR
}

// providerData is handed to every resource and data source at Configure time.
type providerData struct {
	client *client.Client
	ir     *ir.IR
	// target is the NetBox version gating and clear semantics follow: the
	// version NetBox reports, or the newest the IR knows if NetBox is newer.
	target ir.Version
	// defaultTags are added to every object this provider writes tags for.
	defaultTags []string
}

// The option names and environment variables match the community provider's,
// so a configuration moving across needs no provider block changes.
type providerModel struct {
	ServerURL          types.String `tfsdk:"server_url"`
	APIToken           types.String `tfsdk:"api_token"`
	AllowInsecureHTTPS types.Bool   `tfsdk:"allow_insecure_https"`
	CACertFile         types.String `tfsdk:"ca_cert_file"`
	Headers            types.Map    `tfsdk:"headers"`
	RequestTimeout     types.Int64  `tfsdk:"request_timeout"`
	DefaultTags        types.Set    `tfsdk:"default_tags"`
	SkipVersionCheck   types.Bool   `tfsdk:"skip_version_check"`
}

func New(version string) func() provider.Provider {
	return func() provider.Provider {
		doc, err := ir.Load()
		if err != nil {
			// The model is compiled into the binary, so this is a build defect.
			panic(err)
		}
		return &netboxProvider{version: version, ir: doc}
	}
}

func (p *netboxProvider) Metadata(_ context.Context, _ provider.MetadataRequest, resp *provider.MetadataResponse) {
	resp.TypeName = "netbox"
	resp.Version = p.version
}

func (p *netboxProvider) Schema(_ context.Context, _ provider.SchemaRequest, resp *provider.SchemaResponse) {
	versions := p.ir.NetBoxVersions
	resp.Schema = schema.Schema{
		MarkdownDescription: fmt.Sprintf(
			"Manage [NetBox](https://netboxlabs.com/docs/netbox/) with Terraform. "+
				"This provider supports NetBox %s to %s; every resource and data source is "+
				"derived from NetBox's own data model. Some NetBox releases have bugs that "+
				"affect it; see [Known NetBox issues](guides/known-netbox-issues).",
			versions[0], versions[len(versions)-1]),
		Attributes: map[string]schema.Attribute{
			"server_url": schema.StringAttribute{
				Optional:            true,
				MarkdownDescription: "Base URL of the NetBox instance, such as `https://netbox.example.com`. Falls back to `NETBOX_SERVER_URL`.",
			},
			"api_token": schema.StringAttribute{
				Optional:            true,
				Sensitive:           true,
				MarkdownDescription: "NetBox API token. Both v1 tokens and v2 (`nbt_`) tokens are accepted. Falls back to `NETBOX_API_TOKEN`.",
			},
			"allow_insecure_https": schema.BoolAttribute{
				Optional:            true,
				MarkdownDescription: "Skip TLS certificate verification. Only for test instances; use `ca_cert_file` for a private CA. Falls back to `NETBOX_ALLOW_INSECURE_HTTPS`.",
			},
			"ca_cert_file": schema.StringAttribute{
				Optional:            true,
				MarkdownDescription: "Path to a PEM file of CA certificates to trust in addition to the system's, for a NetBox behind a private CA. Falls back to `NETBOX_CA_CERT_FILE`.",
			},
			"headers": schema.MapAttribute{
				ElementType:         types.StringType,
				Optional:            true,
				MarkdownDescription: "Extra HTTP headers to send on every request, for example to satisfy a proxy in front of NetBox.",
			},
			"request_timeout": schema.Int64Attribute{
				Optional:            true,
				MarkdownDescription: "Timeout for each request to NetBox, in seconds. Defaults to 60. Falls back to `NETBOX_REQUEST_TIMEOUT`.",
			},
			"default_tags": schema.SetAttribute{
				ElementType: types.StringType,
				Optional:    true,
				MarkdownDescription: "Names of tags to add to every object this provider creates or retags. The tags must already " +
					"exist. They are not shown in a resource's `tags` unless its configuration lists them too.",
			},
			"skip_version_check": schema.BoolAttribute{
				Optional: true,
				MarkdownDescription: "Do not ask NetBox for its version, and check plans against the newest version this provider " +
					"supports. For plans run without access to NetBox. Falls back to `NETBOX_SKIP_VERSION_CHECK`.",
			},
		},
	}
}

func (p *netboxProvider) Configure(ctx context.Context, req provider.ConfigureRequest, resp *provider.ConfigureResponse) {
	var cfg providerModel
	resp.Diagnostics.Append(req.Config.Get(ctx, &cfg)...)
	if resp.Diagnostics.HasError() {
		return
	}
	if cfg.ServerURL.IsUnknown() || cfg.APIToken.IsUnknown() {
		resp.Diagnostics.AddError("NetBox connection not known yet",
			"server_url and api_token must be known at plan time; they cannot come from resources created in the same run.")
		return
	}

	serverURL := firstNonEmpty(cfg.ServerURL.ValueString(), os.Getenv("NETBOX_SERVER_URL"))
	token := firstNonEmpty(cfg.APIToken.ValueString(), os.Getenv("NETBOX_API_TOKEN"))
	if serverURL == "" {
		resp.Diagnostics.AddAttributeError(path.Root("server_url"), "Missing NetBox URL",
			"Set server_url in the provider block or NETBOX_SERVER_URL in the environment.")
	}
	if token == "" {
		resp.Diagnostics.AddAttributeError(path.Root("api_token"), "Missing NetBox API token",
			"Set api_token in the provider block or NETBOX_API_TOKEN in the environment.")
	}
	if resp.Diagnostics.HasError() {
		return
	}

	opts := client.Options{
		ServerURL:          serverURL,
		Token:              token,
		InsecureSkipVerify: boolOption(cfg.AllowInsecureHTTPS, "NETBOX_ALLOW_INSECURE_HTTPS"),
		UserAgent:          "terraform-provider-netbox/" + p.version,
		Timeout:            60 * time.Second,
	}
	if caFile := firstNonEmpty(cfg.CACertFile.ValueString(), os.Getenv("NETBOX_CA_CERT_FILE")); caFile != "" {
		pem, err := os.ReadFile(caFile)
		if err != nil {
			resp.Diagnostics.AddAttributeError(path.Root("ca_cert_file"), "Cannot read the CA certificate file", err.Error())
			return
		}
		opts.CACertPEM = pem
	}
	if !cfg.Headers.IsNull() && !cfg.Headers.IsUnknown() {
		opts.Headers = map[string]string{}
		resp.Diagnostics.Append(cfg.Headers.ElementsAs(ctx, &opts.Headers, false)...)
	}
	timeout := cfg.RequestTimeout.ValueInt64()
	if cfg.RequestTimeout.IsNull() {
		if env, err := strconv.ParseInt(os.Getenv("NETBOX_REQUEST_TIMEOUT"), 10, 64); err == nil {
			timeout = env
		}
	}
	if timeout > 0 {
		opts.Timeout = time.Duration(timeout) * time.Second
	}
	var defaultTags []string
	if !cfg.DefaultTags.IsNull() && !cfg.DefaultTags.IsUnknown() {
		resp.Diagnostics.Append(cfg.DefaultTags.ElementsAs(ctx, &defaultTags, false)...)
	}
	if resp.Diagnostics.HasError() {
		return
	}

	c, err := client.New(opts)
	if err != nil {
		resp.Diagnostics.AddError("Invalid NetBox connection settings", err.Error())
		return
	}

	var target ir.Version
	if boolOption(cfg.SkipVersionCheck, "NETBOX_SKIP_VERSION_CHECK") {
		newest := p.ir.NetBoxVersions[len(p.ir.NetBoxVersions)-1]
		target, _ = ir.ParseVersion(newest)
		resp.Diagnostics.AddWarning("NetBox version not checked",
			fmt.Sprintf("skip_version_check is set, so plans are checked against NetBox %s, the newest this provider supports.", newest))
	} else {
		status, err := c.Do(ctx, "GET", "status/", nil, nil)
		if err != nil {
			resp.Diagnostics.AddError("Cannot reach NetBox", err.Error())
			return
		}
		statusObj, _ := status.(map[string]any)
		reported, _ := statusObj["netbox-version"].(string)
		var warning string
		target, warning, err = resolveVersion(p.ir, reported)
		if err != nil {
			resp.Diagnostics.AddError("Unsupported NetBox version", err.Error())
			return
		}
		if warning != "" {
			resp.Diagnostics.AddWarning("NetBox is newer than this provider", warning)
		}
	}

	data := &providerData{client: c, ir: p.ir, target: target, defaultTags: defaultTags}
	resp.ResourceData = data
	resp.DataSourceData = data
	resp.ListResourceData = data
}

// boolOption reads a boolean provider option, falling back to an environment
// variable when the configuration leaves it unset.
func boolOption(v types.Bool, env string) bool {
	if !v.IsNull() && !v.IsUnknown() {
		return v.ValueBool()
	}
	b, _ := strconv.ParseBool(os.Getenv(env))
	return b
}

// resolveVersion implements ADR-3: exact matches are used as reported; a
// newer patch within the supported series is treated as the newest version the
// IR knows, with a warning; anything outside the series is refused.
func resolveVersion(doc *ir.IR, reported string) (ir.Version, string, error) {
	known := make([]ir.Version, 0, len(doc.NetBoxVersions))
	for _, s := range doc.NetBoxVersions {
		v, err := ir.ParseVersion(s)
		if err != nil {
			return ir.Version{}, "", err
		}
		known = append(known, v)
	}
	oldest, newest := known[0], known[len(known)-1]
	supported := fmt.Sprintf("%s up to (not including) %d.%d.0", oldest, newest[0], newest[1]+1)

	v, err := ir.ParseVersion(reported)
	if err != nil {
		return ir.Version{}, "", fmt.Errorf("NetBox reported version %q, which this provider cannot parse", reported)
	}
	if v.Less(oldest) || v[0] != newest[0] || v[1] > newest[1] {
		return ir.Version{}, "", fmt.Errorf("NetBox %s is outside the range this provider supports: %s", v, supported)
	}

	best := oldest
	for _, k := range known {
		if k == v {
			return v, "", nil
		}
		if !v.Less(k) {
			best = k
		}
	}
	return best, fmt.Sprintf(
		"NetBox reports %s, which this provider predates. It will behave as it does for %s: "+
			"attributes added in %s are unavailable, and any change NetBox made in %s surfaces at apply "+
			"rather than at plan. Upgrade the provider to remove this warning.", v, best, v, v), nil
}

func (p *netboxProvider) Resources(_ context.Context) []func() resource.Resource {
	var out []func() resource.Resource
	for _, m := range p.ir.Sorted() {
		if !m.Resource {
			continue
		}
		model := m
		out = append(out, func() resource.Resource { return newGenericResource(p.ir, model) })
	}
	for _, a := range p.ir.Attachments {
		att := a
		out = append(out, func() resource.Resource { return newAttachmentResource(p.ir, att) })
	}
	return out
}

// ListResources gives every resource a list resource for Terraform Search.
func (p *netboxProvider) ListResources(_ context.Context) []func() list.ListResource {
	var out []func() list.ListResource
	for _, m := range p.ir.Sorted() {
		if !m.Resource || m.ListName == "" {
			continue
		}
		model := m
		out = append(out, func() list.ListResource { return newListResource(p.ir, model) })
	}
	return out
}

func (p *netboxProvider) DataSources(_ context.Context) []func() datasource.DataSource {
	var out []func() datasource.DataSource
	for _, m := range p.ir.Sorted() {
		if !m.DataSource {
			continue
		}
		model := m
		out = append(out, func() datasource.DataSource { return newGenericDataSource(model) })
		if m.ListName != "" {
			out = append(out, func() datasource.DataSource { return newListDataSource(model) })
		}
	}
	return out
}

func firstNonEmpty(values ...string) string {
	for _, v := range values {
		if strings.TrimSpace(v) != "" {
			return v
		}
	}
	return ""
}
