resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance12445"
  username    = "zzconformance12444"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance12453"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance12451"
}

resource "netbox_saved_filter" "subject" {
  description  = "zzconformance12442"
  enabled      = false
  name         = "zzconformance12440"
  object_types = []
  owner_id     = netbox_owner.dep_3.id
  parameters = jsonencode({
    conformance = "zzconformance12449"
  })
  shared  = false
  slug    = "zzconformance12441"
  user_id = netbox_user.dep_1.id
  weight  = 12446
}
