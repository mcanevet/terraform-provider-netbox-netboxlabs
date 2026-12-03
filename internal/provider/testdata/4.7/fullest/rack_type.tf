resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance11952"
  slug = "zzconformance11953"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance11975"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance11973"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance11978"
  slug = "zzconformance11979"
}

resource "netbox_rack_type" "subject" {
  comments           = "zzconformance11976"
  cooling_capability = "air-only"
  cooling_capacity   = 1.0
  desc_units         = false
  description        = "zzconformance11956"
  form_factor        = "2-post-frame"
  manufacturer_id    = netbox_manufacturer.dep_1.id
  max_weight         = 11967
  model              = "zzconformance11954"
  mounting_depth     = 11969
  outer_depth        = 11964
  outer_height       = 11963
  outer_unit         = "mm"
  outer_width        = 11962
  owner_id           = netbox_owner.dep_3.id
  slug               = "zzconformance11955"
  starting_unit      = 11960
  tags               = [netbox_tag.dep_4.name]
  u_height           = 1
  weight             = 1.0
  weight_unit        = "kg"
  width              = 10
}
