resource "netbox_provider" "dep_1" {
  name = "zzconformance14037"
  slug = "zzconformance14038"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance14039"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance14041"
  slug = "zzconformance14042"
}

resource "netbox_virtual_circuit" "dep_4" {
  cid                 = "zzconformance14034"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}

resource "netbox_manufacturer" "dep_5" {
  name = "zzconformance14047"
  slug = "zzconformance14048"
}

resource "netbox_device_type" "dep_6" {
  manufacturer_id = netbox_manufacturer.dep_5.id
  model           = "zzconformance14049"
  slug            = "zzconformance14050"
}

resource "netbox_device_role" "dep_7" {
  name = "zzconformance14052"
  slug = "zzconformance14053"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance14055"
  slug = "zzconformance14056"
}

resource "netbox_device" "dep_9" {
  device_type_id = netbox_device_type.dep_6.id
  role_id        = netbox_device_role.dep_7.id
  site_id        = netbox_site.dep_8.id
}

resource "netbox_device_interface" "dep_10" {
  device_id = netbox_device.dep_9.id
  name      = "zzconformance14057"
  type      = "virtual"
}

resource "netbox_virtual_circuit_termination" "subject" {
  interface_id       = netbox_device_interface.dep_10.id
  virtual_circuit_id = netbox_virtual_circuit.dep_4.id
}
