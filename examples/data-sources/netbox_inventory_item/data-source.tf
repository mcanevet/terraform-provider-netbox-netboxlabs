data "netbox_inventory_item" "example" {
  device_id = 1
  name      = "example"
  parent_id = 1
}
