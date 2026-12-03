resource "netbox_provider" "dep_1" {
  name = "zzconformance14063"
  slug = "zzconformance14064"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance14065"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance14067"
  slug = "zzconformance14068"
}

resource "netbox_virtual_circuit" "dep_4" {
  cid                 = "zzconformance14060"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}

resource "netbox_manufacturer" "dep_5" {
  name = "zzconformance14074"
  slug = "zzconformance14075"
}

resource "netbox_device_type" "dep_6" {
  manufacturer_id = netbox_manufacturer.dep_5.id
  model           = "zzconformance14076"
  slug            = "zzconformance14077"
}

resource "netbox_device_role" "dep_7" {
  name = "zzconformance14079"
  slug = "zzconformance14080"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance14082"
  slug = "zzconformance14083"
}

resource "netbox_device" "dep_9" {
  device_type_id = netbox_device_type.dep_6.id
  role_id        = netbox_device_role.dep_7.id
  site_id        = netbox_site.dep_8.id
}

resource "netbox_device_interface" "dep_10" {
  device_id = netbox_device.dep_9.id
  name      = "zzconformance14084"
  type      = "virtual"
}

resource "netbox_tag" "dep_11" {
  name = "zzconformance14088"
  slug = "zzconformance14089"
}

resource "netbox_virtual_circuit_termination" "subject" {
  description        = "zzconformance14086"
  interface_id       = netbox_device_interface.dep_10.id
  role               = "peer"
  tags               = [netbox_tag.dep_11.name]
  virtual_circuit_id = netbox_virtual_circuit.dep_4.id
}
