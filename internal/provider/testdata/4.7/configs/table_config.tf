resource "netbox_table_config" "subject" {
  columns     = ["name"]
  name        = "zzconformance12800"
  object_type = "dcim.device"
  table       = "DeviceTable"
}
