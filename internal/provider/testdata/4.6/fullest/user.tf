resource "netbox_group" "dep_1" {
  name = "zzconformance11228"
}

resource "netbox_permission" "dep_2" {
  actions      = ["zzconformance11232"]
  name         = "zzconformance11230"
  object_types = []
}

resource "netbox_user" "subject" {
  date_joined    = "2020-01-01T00:00:00Z"
  email          = "zzconformance11223@example.com"
  first_name     = "zzconformance11221"
  group_ids      = [netbox_group.dep_1.id]
  is_active      = false
  last_login     = "2020-01-01T00:00:00Z"
  last_name      = "zzconformance11222"
  password_wo    = "Zzconformance11220"
  permission_ids = [netbox_permission.dep_2.id]
  username       = "zzconformance11219"
}
