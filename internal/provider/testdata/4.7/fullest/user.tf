resource "netbox_group" "dep_1" {
  name = "zzconformance13224"
}

resource "netbox_permission" "dep_2" {
  actions      = ["zzconformance13228"]
  name         = "zzconformance13226"
  object_types = []
}

resource "netbox_user" "subject" {
  date_joined    = "2020-01-01T00:00:00Z"
  email          = "zzconformance13219@example.com"
  first_name     = "zzconformance13217"
  group_ids      = [netbox_group.dep_1.id]
  is_active      = false
  last_login     = "2020-01-01T00:00:00Z"
  last_name      = "zzconformance13218"
  password_wo    = "Zzconformance13216"
  permission_ids = [netbox_permission.dep_2.id]
  username       = "zzconformance13215"
}
