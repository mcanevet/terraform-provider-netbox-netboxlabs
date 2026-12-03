resource "netbox_site" "dep_1" {
  name = "zzconformance13659"
  slug = "zzconformance13660"
}

resource "netbox_virtual_machine" "dep_2" {
  name    = "zzconformance13657"
  site_id = netbox_site.dep_1.id
}

resource "netbox_site" "dep_3" {
  name = "zzconformance13667"
  slug = "zzconformance13668"
}

resource "netbox_virtual_machine" "dep_4" {
  name    = "zzconformance13665"
  site_id = netbox_site.dep_3.id
}

resource "netbox_virtual_machine_interface" "dep_5" {
  name               = "zzconformance13669"
  virtual_machine_id = netbox_virtual_machine.dep_4.id
}

resource "netbox_mac_address" "dep_6" {
  mac_address = "aa:bb:00:35:68:01"
}

resource "netbox_vlan" "dep_7" {
  name = "zzconformance13677"
  vid  = 1
}

resource "netbox_vlan" "dep_8" {
  name = "zzconformance13680"
  vid  = 1
}

resource "netbox_vlan_translation_policy" "dep_9" {
  name = "zzconformance13682"
}

resource "netbox_vrf" "dep_10" {
  name = "zzconformance13684"
}

resource "netbox_owner_group" "dep_11" {
  name = "zzconformance13688"
}

resource "netbox_owner" "dep_12" {
  group_id = netbox_owner_group.dep_11.id
  name     = "zzconformance13686"
}

resource "netbox_tag" "dep_13" {
  name = "zzconformance13690"
  slug = "zzconformance13691"
}

resource "netbox_virtual_machine_interface" "subject" {
  bridge_id                  = netbox_virtual_machine_interface.dep_5.id
  description                = "zzconformance13673"
  enabled                    = false
  mode                       = "access"
  mtu                        = 13670
  name                       = "zzconformance13661"
  owner_id                   = netbox_owner.dep_12.id
  primary_mac_address_id     = netbox_mac_address.dep_6.id
  tagged_vlan_ids            = [netbox_vlan.dep_8.id]
  tags                       = [netbox_tag.dep_13.name]
  untagged_vlan_id           = netbox_vlan.dep_7.id
  virtual_machine_id         = netbox_virtual_machine.dep_4.id
  vlan_translation_policy_id = netbox_vlan_translation_policy.dep_9.id
  vrf_id                     = netbox_vrf.dep_10.id
}
