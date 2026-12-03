resource "netbox_owner_group" "dep_1" {
  name = "zzconformance2385"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance2383"
}

resource "netbox_custom_field" "subject" {
  comments         = "zzconformance2386"
  description      = "zzconformance2372"
  filter_logic     = "disabled"
  group_name       = "zzconformance2371"
  is_cloneable     = false
  label            = "zzconformance2370"
  name             = "zzconformance2369"
  object_types     = []
  owner_id         = netbox_owner.dep_2.id
  required         = false
  search_weight    = 2375
  type             = "text"
  ui_editable      = "yes"
  ui_visible       = "always"
  unique           = false
  validation_regex = "zzconformance2381"
  weight           = 2380
}
