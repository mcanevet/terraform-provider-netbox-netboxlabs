data "netbox_tagged_objects" "example" {
  filters = {
    q = ["example"]
  }
}
