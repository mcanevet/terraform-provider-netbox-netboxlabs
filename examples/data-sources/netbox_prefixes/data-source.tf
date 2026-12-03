data "netbox_prefixes" "example" {
  filters = {
    q = ["example"]
  }
}
