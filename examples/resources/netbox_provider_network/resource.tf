resource "netbox_provider" "dep_1" {
  name = "example-11441"
  slug = "example-11442"
}

resource "netbox_provider_network" "example" {
  name        = "example-11443"
  provider_id = netbox_provider.dep_1.id
}
