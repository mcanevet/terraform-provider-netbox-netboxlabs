resource "netbox_provider" "dep_1" {
  name = "example-11390"
  slug = "example-11391"
}

resource "netbox_provider_account" "example" {
  account     = "example-11392"
  provider_id = netbox_provider.dep_1.id
}
