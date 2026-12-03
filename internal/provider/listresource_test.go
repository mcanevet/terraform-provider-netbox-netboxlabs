package provider

import (
	"fmt"
	"regexp"
	"testing"

	"github.com/hashicorp/terraform-plugin-testing/helper/resource"
	"github.com/hashicorp/terraform-plugin-testing/knownvalue"
	"github.com/hashicorp/terraform-plugin-testing/querycheck"
	"github.com/hashicorp/terraform-plugin-testing/querycheck/queryfilter"
	"github.com/hashicorp/terraform-plugin-testing/tfjsonpath"
	"github.com/hashicorp/terraform-plugin-testing/tfversion"
)

// TestAccSearch finds objects with Terraform Search: by a filter and its
// lookups, with each result's identity, and with include_resource the
// object's full state.
func TestAccSearch(t *testing.T) {
	pfx := uniquePrefix()
	config := fmt.Sprintf(`
resource "netbox_site" "s" {
  count = 3
  name  = "%[1]s-${count.index}"
  slug  = "%[1]s-${count.index}"
}
`, pfx)

	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		TerraformVersionChecks:   []tfversion.TerraformVersionCheck{tfversion.SkipBelow(tfversion.Version1_14_0)},
		Steps: []resource.TestStep{
			{Config: config},
			{
				Query: true,
				Config: fmt.Sprintf(`
provider "netbox" {}

list "netbox_site" "prefixed" {
  provider = netbox
  config {
    filters = { slug__isw = ["%[1]s-"] }
  }
}

list "netbox_site" "one" {
  provider         = netbox
  include_resource = true
  config {
    filters = { slug = ["%[1]s-1"] }
  }
}
`, pfx),
				QueryResultChecks: []querycheck.QueryResultCheck{
					querycheck.ExpectLength("netbox_site.prefixed", 3),
					querycheck.ExpectLength("netbox_site.one", 1),
					querycheck.ExpectResourceDisplayName("netbox_site.one",
						queryfilter.ByDisplayName(knownvalue.StringExact(pfx+"-1")), knownvalue.StringExact(pfx+"-1")),
					querycheck.ExpectResourceKnownValues("netbox_site.one",
						queryfilter.ByDisplayName(knownvalue.StringExact(pfx+"-1")),
						[]querycheck.KnownValueCheck{
							{Path: tfjsonpath.New("slug"), KnownValue: knownvalue.StringExact(pfx + "-1")},
							{Path: tfjsonpath.New("status"), KnownValue: knownvalue.StringExact("active")},
						}),
				},
			},
		},
	})
}

// TestAccSearchUnknownFilter checks Search refuses a filter NetBox would
// ignore, as the list data sources do, rather than return every object.
func TestAccSearchUnknownFilter(t *testing.T) {
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		TerraformVersionChecks:   []tfversion.TerraformVersionCheck{tfversion.SkipBelow(tfversion.Version1_14_0)},
		Steps: []resource.TestStep{
			{Config: `locals {}`},
			{
				Query: true,
				Config: `
provider "netbox" {}

list "netbox_site" "typo" {
  provider = netbox
  config {
    filters = { regin_id = ["1"] }
  }
}
`,
				ExpectError: regexp.MustCompile(`Did you mean "region_id"`),
			},
		},
	})
}
