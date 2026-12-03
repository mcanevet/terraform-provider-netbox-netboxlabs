resource "netbox_rir" "dep_1" {
  name = "example-0180"
  slug = "example-0181"
}

resource "netbox_aggregate" "example" {
  prefix = "10.0.178.0/24"
  rir_id = netbox_rir.dep_1.id
}
