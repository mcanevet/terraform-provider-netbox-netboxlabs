resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance12808"
  username    = "zzconformance12807"
}

resource "netbox_table_config" "subject" {
  columns     = ["name"]
  description = "zzconformance12805"
  enabled     = false
  name        = "zzconformance12804"
  object_type = "dcim.device"
  shared      = false
  table       = "DeviceTable"
  user_id     = netbox_user.dep_1.id
  weight      = 12809
}
