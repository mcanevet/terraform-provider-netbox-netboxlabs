resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance7677"
  slug = "zzconformance7678"
}

resource "netbox_device_type" "dep_2" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance7679"
  slug            = "zzconformance7680"
}

resource "netbox_device_role" "dep_3" {
  name = "zzconformance7682"
  slug = "zzconformance7683"
}

resource "netbox_site" "dep_4" {
  name = "zzconformance7685"
  slug = "zzconformance7686"
}

resource "netbox_device" "dep_5" {
  device_type_id = netbox_device_type.dep_2.id
  role_id        = netbox_device_role.dep_3.id
  site_id        = netbox_site.dep_4.id
}

resource "netbox_manufacturer" "dep_6" {
  name = "zzconformance7692"
  slug = "zzconformance7693"
}

resource "netbox_device_type" "dep_7" {
  manufacturer_id = netbox_manufacturer.dep_6.id
  model           = "zzconformance7694"
  slug            = "zzconformance7695"
}

resource "netbox_device_role" "dep_8" {
  name = "zzconformance7697"
  slug = "zzconformance7698"
}

resource "netbox_site" "dep_9" {
  name = "zzconformance7700"
  slug = "zzconformance7701"
}

resource "netbox_device" "dep_10" {
  device_type_id = netbox_device_type.dep_7.id
  role_id        = netbox_device_role.dep_8.id
  site_id        = netbox_site.dep_9.id
}

resource "netbox_virtual_device_context" "dep_11" {
  device_id = netbox_device.dep_10.id
  name      = "zzconformance7688"
  status    = "active"
}

resource "netbox_manufacturer" "dep_12" {
  name = "zzconformance7707"
  slug = "zzconformance7708"
}

resource "netbox_device_type" "dep_13" {
  manufacturer_id = netbox_manufacturer.dep_12.id
  model           = "zzconformance7709"
  slug            = "zzconformance7710"
}

resource "netbox_device_role" "dep_14" {
  name = "zzconformance7712"
  slug = "zzconformance7713"
}

resource "netbox_site" "dep_15" {
  name = "zzconformance7715"
  slug = "zzconformance7716"
}

resource "netbox_device" "dep_16" {
  device_type_id = netbox_device_type.dep_13.id
  role_id        = netbox_device_role.dep_14.id
  site_id        = netbox_site.dep_15.id
}

resource "netbox_manufacturer" "dep_17" {
  name = "zzconformance7721"
  slug = "zzconformance7722"
}

resource "netbox_device_type" "dep_18" {
  manufacturer_id = netbox_manufacturer.dep_17.id
  model           = "zzconformance7723"
  slug            = "zzconformance7724"
}

resource "netbox_device_role" "dep_19" {
  name = "zzconformance7726"
  slug = "zzconformance7727"
}

resource "netbox_site" "dep_20" {
  name = "zzconformance7729"
  slug = "zzconformance7730"
}

resource "netbox_device" "dep_21" {
  device_type_id = netbox_device_type.dep_18.id
  role_id        = netbox_device_role.dep_19.id
  site_id        = netbox_site.dep_20.id
}

resource "netbox_module_bay" "dep_22" {
  device_id = netbox_device.dep_21.id
  name      = "zzconformance7731"
}

resource "netbox_manufacturer" "dep_23" {
  name = "zzconformance7734"
  slug = "zzconformance7735"
}

resource "netbox_module_type" "dep_24" {
  manufacturer_id = netbox_manufacturer.dep_23.id
  model           = "zzconformance7736"
}

resource "netbox_module" "dep_25" {
  device_id      = netbox_device.dep_21.id
  module_bay_id  = netbox_module_bay.dep_22.id
  module_type_id = netbox_module_type.dep_24.id
}

resource "netbox_mac_address" "dep_26" {
  mac_address = "aa:bb:00:1e:3f:01"
}

resource "netbox_vlan" "dep_27" {
  name = "zzconformance7753"
  vid  = 1
}

resource "netbox_vlan_translation_policy" "dep_28" {
  name = "zzconformance7755"
}

resource "netbox_wireless_lan" "dep_29" {
  ssid = "zzconformance7758"
}

resource "netbox_vrf" "dep_30" {
  name = "zzconformance7760"
}

resource "netbox_owner_group" "dep_31" {
  name = "zzconformance7764"
}

resource "netbox_owner" "dep_32" {
  group_id = netbox_owner_group.dep_31.id
  name     = "zzconformance7762"
}

resource "netbox_tag" "dep_33" {
  name = "zzconformance7766"
  slug = "zzconformance7767"
}

resource "netbox_device_interface" "subject" {
  description                = "zzconformance7748"
  device_id                  = netbox_device.dep_5.id
  duplex                     = "half"
  enabled                    = false
  label                      = "zzconformance7738"
  mark_connected             = false
  mgmt_only                  = false
  mode                       = "access"
  module_id                  = netbox_module.dep_25.id
  mtu                        = 7741
  name                       = "zzconformance7737"
  owner_id                   = netbox_owner.dep_32.id
  primary_mac_address_id     = netbox_mac_address.dep_26.id
  speed                      = 7744
  tags                       = [netbox_tag.dep_33.name]
  tx_power                   = -40
  type                       = "virtual"
  untagged_vlan_id           = netbox_vlan.dep_27.id
  vdc_ids                    = [netbox_virtual_device_context.dep_11.id]
  vlan_translation_policy_id = netbox_vlan_translation_policy.dep_28.id
  vrf_id                     = netbox_vrf.dep_30.id
  wireless_lan_ids           = [netbox_wireless_lan.dep_29.id]
  wwn                        = "aa:bb:cc:00:1e:42:00:00"
}
