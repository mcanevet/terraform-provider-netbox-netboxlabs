resource "netbox_owner_group" "dep_1" {
  name = "zzconformance8048"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance8046"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance8051"
  slug = "zzconformance8052"
}

resource "netbox_module_type_profile" "subject" {
  comments    = "zzconformance8049"
  description = "zzconformance8043"
  name        = "zzconformance8042"
  owner_id    = netbox_owner.dep_2.id
  schema = jsonencode({
    conformance = "zzconformance8044"
  })
  tags = [netbox_tag.dep_3.name]
}
