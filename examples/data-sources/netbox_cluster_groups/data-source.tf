data "netbox_cluster_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
