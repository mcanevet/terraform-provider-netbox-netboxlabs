data "netbox_inventory_items" "example" {
  filters = {
    name__ic = ["example"]
  }
}
