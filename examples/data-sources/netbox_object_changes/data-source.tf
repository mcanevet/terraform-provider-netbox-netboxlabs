data "netbox_object_changes" "example" {
  filters = {
    q = ["example"]
  }
}
