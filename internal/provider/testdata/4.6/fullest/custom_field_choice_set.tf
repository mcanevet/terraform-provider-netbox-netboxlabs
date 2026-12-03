resource "netbox_owner_group" "dep_1" {
  name = "zzconformance2420"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance2418"
}

resource "netbox_custom_field_choice_set" "subject" {
  base_choices         = "IATA"
  description          = "zzconformance2413"
  extra_choices        = []
  name                 = "zzconformance2412"
  order_alphabetically = false
  owner_id             = netbox_owner.dep_2.id
}
