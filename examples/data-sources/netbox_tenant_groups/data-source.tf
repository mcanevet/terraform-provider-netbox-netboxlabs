data "netbox_tenant_groups" "example" {
  filters = {
    name__ic = ["example"]
  }
}
