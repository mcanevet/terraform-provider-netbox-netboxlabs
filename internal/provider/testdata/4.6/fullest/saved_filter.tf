resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance10429"
  username    = "zzconformance10428"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance10437"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance10435"
}

resource "netbox_saved_filter" "subject" {
  description  = "zzconformance10426"
  enabled      = false
  name         = "zzconformance10424"
  object_types = []
  owner_id     = netbox_owner.dep_3.id
  parameters = jsonencode({
    conformance = "zzconformance10433"
  })
  shared  = false
  slug    = "zzconformance10425"
  user_id = netbox_user.dep_1.id
  weight  = 10430
}
