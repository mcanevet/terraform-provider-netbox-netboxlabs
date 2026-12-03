resource "netbox_provider" "dep_1" {
  name = "zzconformance12009"
  slug = "zzconformance12010"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance12011"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance12013"
  slug = "zzconformance12014"
}

resource "netbox_virtual_circuit" "dep_4" {
  cid                 = "zzconformance12006"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}

resource "netbox_manufacturer" "dep_5" {
  name = "zzconformance12019"
  slug = "zzconformance12020"
}

resource "netbox_device_type" "dep_6" {
  manufacturer_id = netbox_manufacturer.dep_5.id
  model           = "zzconformance12021"
  slug            = "zzconformance12022"
}

resource "netbox_device_role" "dep_7" {
  name = "zzconformance12024"
  slug = "zzconformance12025"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance12027"
  slug = "zzconformance12028"
}

resource "netbox_device" "dep_9" {
  device_type_id = netbox_device_type.dep_6.id
  role_id        = netbox_device_role.dep_7.id
  site_id        = netbox_site.dep_8.id
}

resource "netbox_device_interface" "dep_10" {
  device_id = netbox_device.dep_9.id
  name      = "zzconformance12029"
  type      = "virtual"
}

resource "netbox_virtual_circuit_termination" "subject" {
  interface_id       = netbox_device_interface.dep_10.id
  virtual_circuit_id = netbox_virtual_circuit.dep_4.id
}
