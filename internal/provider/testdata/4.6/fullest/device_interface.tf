resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance5939"
  slug = "zzconformance5940"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance5941"
  slug            = "zzconformance5942"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance5944"
  slug = "zzconformance5945"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance5947"
  slug = "zzconformance5948"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance5954"
  slug = "zzconformance5955"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance5956"
  slug            = "zzconformance5957"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance5959"
  slug = "zzconformance5960"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance5962"
  slug = "zzconformance5963"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_virtual_device_context" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance5950"
  status    = "active"
}

resource "netbox_manufacturer" "dep_12" {
  name = "zzconformance5969"
  slug = "zzconformance5970"
}

resource "netbox_device_type" "dep_13" {
  manufacturer_id = netbox_manufacturer.dep_12.id
  model           = "zzconformance5971"
  slug            = "zzconformance5972"
}

resource "netbox_device_role" "dep_14" {
  name = "zzconformance5974"
  slug = "zzconformance5975"
}

resource "netbox_site" "dep_15" {
  name = "zzconformance5977"
  slug = "zzconformance5978"
}

resource "netbox_device" "dep_16" {
  device_type_id = netbox_device_type.dep_13.id
  role_id        = netbox_device_role.dep_14.id
  site_id        = netbox_site.dep_15.id
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance5983"
  slug = "zzconformance5984"
}

resource "netbox_device_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance5985"
  slug            = "zzconformance5986"
}

resource "netbox_device_role" "dep_19" {
  name = "zzconformance5988"
  slug = "zzconformance5989"
}

resource "netbox_site" "dep_20" {
  name = "zzconformance5991"
  slug = "zzconformance5992"
}

resource "netbox_device" "dep_21" {
  device_type_id = netbox_device_type.dep_18.id
  role_id        = netbox_device_role.dep_19.id
  site_id        = netbox_site.dep_20.id
}

resource "netbox_module_bay" "dep_22" {
  device_id = netbox_device.dep_21.id
  name      = "zzconformance5993"
}

resource "netbox_manufacturer" "dep_23" {
  name = "zzconformance5996"
  slug = "zzconformance5997"
}

resource "netbox_module_type" "dep_24" {
  manufacturer_id = netbox_manufacturer.dep_23.id
  model           = "zzconformance5998"
}

resource "netbox_module" "dep_25" {
  device_id      = netbox_device.dep_21.id
  module_bay_id  = netbox_module_bay.dep_22.id
  module_type_id = netbox_module_type.dep_24.id
}

resource "netbox_mac_address" "dep_26" {
  mac_address = "aa:bb:00:17:75:01"
}

resource "netbox_vlan" "dep_27" {
  name = "zzconformance6015"
  vid  = 1
}

resource "netbox_vlan_translation_policy" "dep_28" {
  name = "zzconformance6017"
}

resource "netbox_wireless_lan" "dep_29" {
  ssid = "zzconformance6020"
}

resource "netbox_vrf" "dep_30" {
  name = "zzconformance6022"
}

resource "netbox_owner_group" "dep_31" {
  name = "zzconformance6026"
}

resource "netbox_owner" "dep_32" {
  group_id = netbox_owner_group.dep_31.id
  name     = "zzconformance6024"
}

resource "netbox_tag" "dep_33" {
  name = "zzconformance6028"
  slug = "zzconformance6029"
}

resource "netbox_device_interface" "subject" {
  description                = "zzconformance6010"
  device_id                  = netbox_device.dep_5.id
  duplex                     = "half"
  enabled                    = false
  label                      = "zzconformance6000"
  mark_connected             = false
  mgmt_only                  = false
  mode                       = "access"
  module_id                  = netbox_module.dep_25.id
  mtu                        = 6003
  name                       = "zzconformance5999"
  owner_id                   = netbox_owner.dep_32.id
  primary_mac_address_id     = netbox_mac_address.dep_26.id
  speed                      = 6006
  tags                       = [netbox_tag.dep_33.name]
  tx_power                   = -40
  type                       = "virtual"
  untagged_vlan_id           = netbox_vlan.dep_27.id
  vdc_ids                    = [netbox_virtual_device_context.dep_11.id]
  vlan_translation_policy_id = netbox_vlan_translation_policy.dep_28.id
  vrf_id                     = netbox_vrf.dep_30.id
  wireless_lan_ids           = [netbox_wireless_lan.dep_29.id]
  wwn                        = "aa:bb:cc:00:17:78:00:00"
}
