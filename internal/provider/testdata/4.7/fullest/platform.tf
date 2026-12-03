resource "netbox_platform" "dep_1" {
  name = "zzconformance10207"
  slug = "zzconformance10208"
}

resource "netbox_manufacturer" "dep_2" {
  name = "zzconformance10212"
  slug = "zzconformance10213"
}

resource "netbox_config_template" "dep_3" {
  name          = "zzconformance10215"
  template_code = "zzconformance10216"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance10221"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance10219"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance10224"
  slug = "zzconformance10225"
}

resource "netbox_platform" "subject" {
  comments           = "zzconformance10222"
  config_template_id = netbox_config_template.dep_3.id
  description        = "zzconformance10217"
  manufacturer_id    = netbox_manufacturer.dep_2.id
  name               = "zzconformance10209"
  owner_id           = netbox_owner.dep_5.id
  parent_id          = netbox_platform.dep_1.id
  slug               = "zzconformance10210"
  tags               = [netbox_tag.dep_6.name]
}
