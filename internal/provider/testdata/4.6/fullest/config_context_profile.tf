resource "netbox_tag" "dep_1" {
  name = "zzconformance1265"
  slug = "zzconformance1266"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance1270"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance1268"
}

resource "netbox_config_context_profile" "subject" {
  comments    = "zzconformance1271"
  description = "zzconformance1262"
  name        = "zzconformance1261"
  owner_id    = netbox_owner.dep_3.id
  schema = jsonencode({
    conformance = "zzconformance1263"
  })
  tags = [netbox_tag.dep_1.name]
}
