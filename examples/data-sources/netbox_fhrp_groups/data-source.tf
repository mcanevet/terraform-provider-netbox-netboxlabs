data "netbox_fhrp_groups" "example" {
  filters = {
    q = ["example"]
  }
}
