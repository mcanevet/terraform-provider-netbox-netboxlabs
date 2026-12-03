resource "netbox_platform" "dep_1" {
  name = "zzconformance8205"
  slug = "zzconformance8206"
}

resource "netbox_manufacturer" "dep_2" {
  name = "zzconformance8210"
  slug = "zzconformance8211"
}

resource "netbox_config_template" "dep_3" {
  name          = "zzconformance8213"
  template_code = "zzconformance8214"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance8219"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance8217"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance8222"
  slug = "zzconformance8223"
}

resource "netbox_platform" "subject" {
  comments           = "zzconformance8220"
  config_template_id = netbox_config_template.dep_3.id
  description        = "zzconformance8215"
  manufacturer_id    = netbox_manufacturer.dep_2.id
  name               = "zzconformance8207"
  owner_id           = netbox_owner.dep_5.id
  parent_id          = netbox_platform.dep_1.id
  slug               = "zzconformance8208"
  tags               = [netbox_tag.dep_6.name]
}
