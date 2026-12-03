data "netbox_clusters" "example" {
  filters = {
    name__ic = ["example"]
  }
}
