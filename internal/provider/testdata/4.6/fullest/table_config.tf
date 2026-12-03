resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance10812"
  username    = "zzconformance10811"
}

resource "netbox_table_config" "subject" {
  columns     = ["name"]
  description = "zzconformance10809"
  enabled     = false
  name        = "zzconformance10808"
  object_type = "dcim.device"
  shared      = false
  table       = "DeviceTable"
  user_id     = netbox_user.dep_1.id
  weight      = 10813
}
