resource "netbox_table_config" "example" {
  columns     = ["name"]
  name        = "example-12800"
  object_type = "dcim.device"
  table       = "DeviceTable"
}
