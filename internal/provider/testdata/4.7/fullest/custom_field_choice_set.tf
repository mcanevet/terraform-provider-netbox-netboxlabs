resource "netbox_owner_group" "dep_1" {
  name = "zzconformance3425"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance3423"
}

resource "netbox_custom_field_choice_set" "subject" {
  base_choices         = "IATA"
  description          = "zzconformance3418"
  extra_choices        = []
  name                 = "zzconformance3417"
  order_alphabetically = false
  owner_id             = netbox_owner.dep_2.id
}
