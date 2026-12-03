package ir

import (
	"os"
	"strings"
	"testing"
)

// TestGeneratedModelHasNoDocument checks the committed model is Go values.
// A checkout has no compiled document and no path to the data models, so this
// is what CI can still check.
func TestGeneratedModelHasNoDocument(t *testing.T) {
	src, err := os.ReadFile("models_gen.go")
	if err != nil {
		t.Fatal(err)
	}
	text := string(src)
	for _, forbidden := range []string{
		"data_model_anomalies",
		`"ir_version"`,
		"server_only",
		"//go:embed",
	} {
		if strings.Contains(text, forbidden) {
			t.Errorf("models_gen.go contains %q", forbidden)
		}
	}
	doc, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if doc.IRVersion != 0 || len(doc.DataModelAnomalies) != 0 || len(doc.NotSecrets) != 0 {
		t.Fatal("Load populated fields the provider does not read")
	}
	if len(doc.Models) == 0 || len(doc.NetBoxVersions) == 0 || len(doc.Attachments) == 0 {
		t.Fatal("Load returned an empty model")
	}
	for _, m := range doc.Models {
		if m.Name == "" || m.App != "" || m.Private || len(m.Ordered) != len(m.Fields) {
			t.Fatalf("%s: model was not prepared, or an unread field was set", m.TypeName)
		}
		for _, f := range m.Fields {
			if f.Name == "" || f.Type != "" || len(f.Validators.ServerOnly) != 0 {
				t.Fatalf("%s.%s: unread field was set", m.Name, f.Name)
			}
			if f.APIOnly != nil && (f.APIOnly.Kind != "" || f.APIOnly.Writes != "") {
				t.Fatalf("%s.%s: api_only carries unread fields", m.Name, f.Name)
			}
			for name, it := range f.Items {
				if len(it.Target) != 0 {
					t.Fatalf("%s.%s.%s: item target was set", m.Name, f.Name, name)
				}
			}
		}
	}
}
