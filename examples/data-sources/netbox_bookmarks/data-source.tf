data "netbox_bookmarks" "example" {
  filters = {
    object_type__ic = ["example"]
  }
}
