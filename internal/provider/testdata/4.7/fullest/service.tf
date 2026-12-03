resource "netbox_ip_address" "dep_1" {
  address = "10.48.253.1/24"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance12546"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance12544"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance12549"
  slug = "zzconformance12550"
}

resource "netbox_manufacturer" "dep_5" {
  name = "zzconformance12553"
  slug = "zzconformance12554"
}

resource "netbox_device_type" "dep_6" {
  manufacturer_id = netbox_manufacturer.dep_5.id
  model           = "zzconformance12555"
  slug            = "zzconformance12556"
}

resource "netbox_device_role" "dep_7" {
  name = "zzconformance12558"
  slug = "zzconformance12559"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance12561"
  slug = "zzconformance12562"
}

resource "netbox_device" "dep_9" {
  device_type_id = netbox_device_type.dep_6.id
  role_id        = netbox_device_role.dep_7.id
  site_id        = netbox_site.dep_8.id
}

resource "netbox_service" "subject" {
  comments           = "zzconformance12547"
  description        = "zzconformance12542"
  ipaddress_ids      = [netbox_ip_address.dep_1.id]
  name               = "zzconformance12539"
  owner_id           = netbox_owner.dep_3.id
  parent_object_id   = netbox_device.dep_9.id
  parent_object_type = "dcim.device"
  port_mappings      = ["tcp/80"]
  tags               = [netbox_tag.dep_4.name]
}
