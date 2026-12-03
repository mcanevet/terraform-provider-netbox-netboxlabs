resource "netbox_owner_group" "dep_1" {
  name = "example-10145"
}

resource "netbox_owner" "example" {
  group_id = netbox_owner_group.dep_1.id
  name     = "example-10143"
}
