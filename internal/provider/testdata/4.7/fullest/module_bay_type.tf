resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9923"
  slug = "zzconformance9924"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance9930"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance9928"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance9933"
  slug = "zzconformance9934"
}

resource "netbox_module_bay_type" "subject" {
  color           = "0026c5"
  comments        = "zzconformance9931"
  description     = "zzconformance9926"
  manufacturer_id = netbox_manufacturer.dep_1.id
  name            = "zzconformance9920"
  owner_id        = netbox_owner.dep_3.id
  slug            = "zzconformance9921"
  tags            = [netbox_tag.dep_4.name]
}
