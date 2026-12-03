resource "netbox_owner_group" "dep_1" {
  name = "zzconformance10050"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance10048"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance10053"
  slug = "zzconformance10054"
}

resource "netbox_module_type_profile" "subject" {
  comments    = "zzconformance10051"
  description = "zzconformance10045"
  name        = "zzconformance10044"
  owner_id    = netbox_owner.dep_2.id
  schema = jsonencode({
    conformance = "zzconformance10046"
  })
  tags = [netbox_tag.dep_3.name]
}
