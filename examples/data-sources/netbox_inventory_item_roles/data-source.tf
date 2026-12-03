data "netbox_inventory_item_roles" "example" {
  filters = {
    name__ic = ["example"]
  }
}
