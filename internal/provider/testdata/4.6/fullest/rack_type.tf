resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9938"
  slug = "zzconformance9939"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance9959"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance9957"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance9962"
  slug = "zzconformance9963"
}

resource "netbox_rack_type" "subject" {
  comments        = "zzconformance9960"
  desc_units      = false
  description     = "zzconformance9942"
  form_factor     = "2-post-frame"
  manufacturer_id = netbox_manufacturer.dep_1.id
  max_weight      = 9953
  model           = "zzconformance9940"
  mounting_depth  = 9955
  outer_depth     = 9950
  outer_height    = 9949
  outer_unit      = "mm"
  outer_width     = 9948
  owner_id        = netbox_owner.dep_3.id
  slug            = "zzconformance9941"
  starting_unit   = 9946
  tags            = [netbox_tag.dep_4.name]
  u_height        = 1
  weight          = 1.0
  weight_unit     = "kg"
  width           = 10
}
