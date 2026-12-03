resource "netbox_module_type_profile" "dep_1" {
  name = "zzconformance9995"
}

resource "netbox_manufacturer" "dep_2" {
  name = "zzconformance9997"
  slug = "zzconformance9998"
}

resource "netbox_module_bay_type" "dep_3" {
  name = "zzconformance10009"
  slug = "zzconformance10010"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance10014"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance10012"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance10017"
  slug = "zzconformance10018"
}

resource "netbox_module_type" "subject" {
  airflow = "front-to-rear"
  attributes = jsonencode({
    conformance = "zzconformance10007"
  })
  comments            = "zzconformance10015"
  cooling_method      = "air"
  description         = "zzconformance10006"
  end_of_life         = "2020-01-01"
  manufacturer_id     = netbox_manufacturer.dep_2.id
  model               = "zzconformance9999"
  module_bay_type_ids = [netbox_module_bay_type.dep_3.id]
  owner_id            = netbox_owner.dep_5.id
  part_number         = "zzconformance10000"
  profile_id          = netbox_module_type_profile.dep_1.id
  tags                = [netbox_tag.dep_6.name]
  weight              = 1.0
  weight_unit         = "kg"
}
