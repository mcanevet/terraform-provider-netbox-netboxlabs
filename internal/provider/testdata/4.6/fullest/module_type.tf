resource "netbox_module_type_profile" "dep_1" {
  name = "zzconformance7998"
}

resource "netbox_manufacturer" "dep_2" {
  name = "zzconformance8000"
  slug = "zzconformance8001"
}

resource "netbox_owner_group" "dep_3" {
  name = "zzconformance8012"
}

resource "netbox_owner" "dep_4" {
  group_id = netbox_owner_group.dep_3.id
  name     = "zzconformance8010"
}

resource "netbox_tag" "dep_5" {
  name = "zzconformance8015"
  slug = "zzconformance8016"
}

resource "netbox_module_type" "subject" {
  airflow = "front-to-rear"
  attributes = jsonencode({
    conformance = "zzconformance8008"
  })
  comments        = "zzconformance8013"
  description     = "zzconformance8007"
  manufacturer_id = netbox_manufacturer.dep_2.id
  model           = "zzconformance8002"
  owner_id        = netbox_owner.dep_4.id
  part_number     = "zzconformance8003"
  profile_id      = netbox_module_type_profile.dep_1.id
  tags            = [netbox_tag.dep_5.name]
  weight          = 1.0
  weight_unit     = "kg"
}
