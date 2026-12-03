package provider

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"os"
	"path/filepath"
	"strconv"

	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/diag"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/netboxlabs/terraform-provider-netbox/internal/client"
	"github.com/netboxlabs/terraform-provider-netbox/internal/ir"
)

// NetBox takes a file only as a multipart upload and reads it back as a URL,
// renaming it if the name is taken. So a resource's file attribute holds the
// path of the local file to upload, and two computed attributes beside it
// hold the URL NetBox serves its copy from and the SHA-256 of the local file,
// read at plan time so that changing the file's contents plans an upload.

// isUpload reports whether a field is a file the resource uploads and reads
// back. A write-only file, such as a script module's, is sent once and never
// read, so it has no URL or hash.
func isUpload(f *ir.Field) bool { return f.Kind == "file" && !f.WriteOnly }

func urlAttr(f *ir.Field) string { return f.Attr + "_url" }
func shaAttr(f *ir.Field) string { return f.Attr + "_sha256" }

func fileSHA256(name string) (string, error) {
	data, err := os.ReadFile(name)
	if err != nil {
		return "", err
	}
	sum := sha256.Sum256(data)
	return hex.EncodeToString(sum[:]), nil
}

// planFiles plans each upload's hash and URL. A configured file is hashed
// now; if it differs from the one last uploaded, by path or by contents, the
// URL is unknown until NetBox has stored it. Removing a file Terraform
// uploaded clears it; a file NetBox holds that Terraform never uploaded is
// left alone.
func (r *genericResource) planFiles(planned, configured, prior map[string]attr.Value, fresh bool) (bool, diag.Diagnostics) {
	var diags diag.Diagnostics
	changed := false
	set := func(name string, v attr.Value) {
		if !v.Equal(planned[name]) {
			planned[name] = v
			changed = true
		}
	}
	for _, f := range r.model.Ordered {
		if !isUpload(f) {
			continue
		}
		local := configured[f.Attr]
		switch {
		case local == nil || local.IsUnknown():
			set(shaAttr(f), types.StringUnknown())
			set(urlAttr(f), types.StringUnknown())
		case local.IsNull():
			set(shaAttr(f), types.StringNull())
			if fresh || !isNull(prior[f.Attr]) {
				set(urlAttr(f), types.StringNull())
			} else if v := prior[urlAttr(f)]; v != nil {
				set(urlAttr(f), v)
			}
		default:
			name := local.(types.String).ValueString() //nolint:forcetypeassert // a file attribute is a string
			sum, err := fileSHA256(name)
			if err != nil {
				diags.AddAttributeError(path.Root(f.Attr), "Cannot read the file to upload", err.Error())
				continue
			}
			set(shaAttr(f), types.StringValue(sum))
			if fresh || !local.Equal(prior[f.Attr]) || !types.StringValue(sum).Equal(prior[shaAttr(f)]) {
				set(urlAttr(f), types.StringUnknown())
			} else if v := prior[urlAttr(f)]; v != nil {
				set(urlAttr(f), v)
			}
		}
	}
	return changed, diags
}

// uploads is the files a write sends: every configured file on create, and on
// update those whose path or contents changed. A write-only file is sent on
// create only, from configuration, since plans never hold it.
func (r *genericResource) uploads(plan, prior, cfg map[string]attr.Value) ([]client.File, diag.Diagnostics) {
	var diags diag.Diagnostics
	var files []client.File
	for _, f := range r.model.Ordered {
		if f.Kind != "file" || !f.PresentIn(r.data.target) {
			continue
		}
		source := plan
		if f.WriteOnly {
			if prior != nil {
				continue
			}
			source = cfg
		}
		local, ok := source[f.Attr].(types.String)
		if !ok || !known(local) {
			continue
		}
		if prior != nil && local.Equal(prior[f.Attr]) && plan[shaAttr(f)].Equal(prior[shaAttr(f)]) {
			continue
		}
		data, err := os.ReadFile(local.ValueString())
		if err != nil {
			diags.AddAttributeError(path.Root(f.Attr), "Cannot read the file to upload", err.Error())
			continue
		}
		files = append(files, client.File{Field: f.API, Name: filepath.Base(local.ValueString()), Data: data})
	}
	return files, diags
}

// createsWithFiles reports whether the object must be created in the same
// multipart request as its files: when one is required, or when the files are
// all the model takes. Otherwise the object is created from JSON and the
// files follow in a PATCH, which also avoids NetBox's server error on a
// device type created with an image.
func (r *genericResource) createsWithFiles() bool {
	others := false
	for _, f := range r.model.Ordered {
		if !f.Writable() {
			continue
		}
		if f.Kind == "file" {
			if f.RequiredOn(r.data.target) || (f.WriteOnly && f.Instruction()) {
				return true
			}
			continue
		}
		others = true
	}
	return !others
}

// multipartFields encodes a JSON payload as form fields. A reference goes as
// `<name>.id`, which is how DRF reads a nested serializer from a form; values
// a form cannot carry, such as lists, are returned to be sent afterwards as
// JSON.
func multipartFields(m *ir.Model, payload map[string]any) (map[string]string, map[string]any) {
	fields := map[string]string{}
	deferred := map[string]any{}
	kinds := map[string]string{}
	for _, f := range m.Ordered {
		kinds[f.API] = f.Kind
	}
	for name, v := range payload {
		switch x := v.(type) {
		case nil:
			continue
		case string:
			fields[name] = x
		case bool:
			fields[name] = strconv.FormatBool(x)
		case int64:
			key := name
			if kinds[name] == "ref" {
				key = name + ".id"
			}
			fields[key] = strconv.FormatInt(x, 10)
		case float64:
			fields[name] = strconv.FormatFloat(x, 'f', -1, 64)
		default:
			deferred[name] = v
		}
	}
	return fields, deferred
}

// uploadState is what a resource records for its uploads after a write or a
// read: the path and hash from the plan or prior state, and NetBox's URL.
func uploadState(f *ir.Field, obj map[string]any, prior map[string]attr.Value, values map[string]attr.Value) error {
	values[f.Attr] = keep(prior[f.Attr])
	values[shaAttr(f)] = keep(prior[shaAttr(f)])
	values[urlAttr(f)] = types.StringNull()
	if raw, ok := obj[f.API]; ok && !isEmpty(raw) {
		s, err := asString(raw)
		if err != nil {
			return fmt.Errorf("%s: %w", f.API, err)
		}
		values[urlAttr(f)] = types.StringValue(s)
	}
	return nil
}

// keep is a prior string value, or null where there is none to keep.
func keep(v attr.Value) attr.Value {
	if s, ok := v.(types.String); ok && !s.IsUnknown() {
		return s
	}
	return types.StringNull()
}
