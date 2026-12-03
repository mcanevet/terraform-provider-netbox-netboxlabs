data "netbox_cluster_types" "example" {
  filters = {
    name__ic = ["example"]
  }
}
