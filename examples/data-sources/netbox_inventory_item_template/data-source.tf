data "netbox_inventory_item_template" "example" {
  device_type_id = 1
  name           = "example"
  parent_id      = 1
}
