resource "netbox_tag" "dep_1" {
  name = "zzconformance1282"
  slug = "zzconformance1283"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance1287"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance1285"
}

resource "netbox_config_context_profile" "subject" {
  comments    = "zzconformance1288"
  description = "zzconformance1279"
  name        = "zzconformance1278"
  owner_id    = netbox_owner.dep_3.id
  schema = jsonencode({
    conformance = "zzconformance1280"
  })
  tags = [netbox_tag.dep_1.name]
}
