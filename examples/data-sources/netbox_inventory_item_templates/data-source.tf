data "netbox_inventory_item_templates" "example" {
  filters = {
    name__ic = ["example"]
  }
}
