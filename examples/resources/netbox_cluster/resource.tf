resource "netbox_cluster_type" "dep_1" {
  name = "example-0908"
  slug = "example-0909"
}

resource "netbox_cluster" "example" {
  name    = "example-0906"
  type_id = netbox_cluster_type.dep_1.id
}
