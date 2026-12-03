resource "netbox_site" "dep_1" {
  name = "zzconformance11631"
  slug = "zzconformance11632"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance11629"
  site_id = netbox_site.dep_1.id
}

resource "netbox_site" "dep_3" {
  name = "zzconformance11639"
  slug = "zzconformance11640"
}

resource "netbox_virtual_machine" "dep_4" {
  name    = "zzconformance11637"
  site_id = netbox_site.dep_3.id
}

resource "netbox_virtual_machine_interface" "dep_5" {
  name               = "zzconformance11641"
  virtual_machine_id = netbox_virtual_machine.dep_4.id
}

resource "netbox_mac_address" "dep_6" {
  mac_address = "aa:bb:00:2d:7c:01"
}

resource "netbox_vlan" "dep_7" {
  name = "zzconformance11649"
  vid  = 1
}

resource "netbox_vlan" "dep_8" {
  name = "zzconformance11652"
  vid  = 1
}

resource "netbox_vlan_translation_policy" "dep_9" {
  name = "zzconformance11654"
}

resource "netbox_vrf" "dep_10" {
  name = "zzconformance11656"
}

resource "netbox_owner_group" "dep_11" {
  name = "zzconformance11660"
}

resource "netbox_owner" "dep_12" {
  group_id = netbox_owner_group.dep_11.id
  name     = "zzconformance11658"
}

resource "netbox_tag" "dep_13" {
  name = "zzconformance11662"
  slug = "zzconformance11663"
}

resource "netbox_virtual_machine_interface" "subject" {
  bridge_id                  = netbox_virtual_machine_interface.dep_5.id
  description                = "zzconformance11645"
  enabled                    = false
  mode                       = "access"
  mtu                        = 11642
  name                       = "zzconformance11633"
  owner_id                   = netbox_owner.dep_12.id
  primary_mac_address_id     = netbox_mac_address.dep_6.id
  tagged_vlan_ids            = [netbox_vlan.dep_8.id]
  tags                       = [netbox_tag.dep_13.name]
  untagged_vlan_id           = netbox_vlan.dep_7.id
  virtual_machine_id         = netbox_virtual_machine.dep_4.id
  vlan_translation_policy_id = netbox_vlan_translation_policy.dep_9.id
  vrf_id                     = netbox_vrf.dep_10.id
}
