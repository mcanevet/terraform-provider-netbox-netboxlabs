resource "netbox_config_template" "dep_1" {
  name          = "zzconformance4312"
  template_code = "zzconformance4313"
}

resource "netbox_device_role" "dep_2" {
  name = "zzconformance4315"
  slug = "zzconformance4316"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance4319"
  slug = "zzconformance4320"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance4324"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance4322"
}

resource "netbox_device_role" "subject" {
  color              = "0010d5"
  comments           = "zzconformance4325"
  config_template_id = netbox_config_template.dep_1.id
  description        = "zzconformance4317"
  name               = "zzconformance4307"
  owner_id           = netbox_owner.dep_5.id
  parent_id          = netbox_device_role.dep_2.id
  slug               = "zzconformance4308"
  tags               = [netbox_tag.dep_3.name]
  vm_role            = false
}
