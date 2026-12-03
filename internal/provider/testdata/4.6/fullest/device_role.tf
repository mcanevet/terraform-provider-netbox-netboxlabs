resource "netbox_config_template" "dep_1" {
  name          = "zzconformance3289"
  template_code = "zzconformance3290"
}

resource "netbox_device_role" "dep_2" {
  name = "zzconformance3292"
  slug = "zzconformance3293"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance3296"
  slug = "zzconformance3297"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance3301"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance3299"
}

resource "netbox_device_role" "subject" {
  color              = "000cd6"
  comments           = "zzconformance3302"
  config_template_id = netbox_config_template.dep_1.id
  description        = "zzconformance3294"
  name               = "zzconformance3284"
  owner_id           = netbox_owner.dep_5.id
  parent_id          = netbox_device_role.dep_2.id
  slug               = "zzconformance3285"
  tags               = [netbox_tag.dep_3.name]
  vm_role            = false
}
