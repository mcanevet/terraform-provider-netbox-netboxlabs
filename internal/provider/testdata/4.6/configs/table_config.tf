resource "netbox_table_config" "subject" {
  columns     = ["name"]
  name        = "zzconformance10804"
  object_type = "dcim.device"
  table       = "DeviceTable"
}
