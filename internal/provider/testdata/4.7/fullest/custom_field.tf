resource "netbox_owner_group" "dep_1" {
  name = "zzconformance3390"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance3388"
}

resource "netbox_custom_field" "subject" {
  comments         = "zzconformance3391"
  description      = "zzconformance3376"
  filter_logic     = "disabled"
  group_name       = "zzconformance3375"
  is_cloneable     = false
  label            = "zzconformance3374"
  name             = "zzconformance3373"
  nulls_first      = false
  object_types     = []
  owner_id         = netbox_owner.dep_2.id
  required         = false
  search_weight    = 3379
  type             = "text"
  ui_editable      = "yes"
  ui_visible       = "always"
  unique           = false
  validation_regex = "zzconformance3386"
  weight           = 3385
}
