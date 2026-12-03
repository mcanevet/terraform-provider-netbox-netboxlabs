resource "netbox_provider" "dep_1" {
  name = "zzconformance12035"
  slug = "zzconformance12036"
}

resource "netbox_provider_network" "dep_2" {
  name        = "zzconformance12037"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "zzconformance12039"
  slug = "zzconformance12040"
}

resource "netbox_virtual_circuit" "dep_4" {
  cid                 = "zzconformance12032"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}

resource "netbox_manufacturer" "dep_5" {
  name = "zzconformance12046"
  slug = "zzconformance12047"
}

resource "netbox_device_type" "dep_6" {
  manufacturer_id = netbox_manufacturer.dep_5.id
  model           = "zzconformance12048"
  slug            = "zzconformance12049"
}

resource "netbox_device_role" "dep_7" {
  name = "zzconformance12051"
  slug = "zzconformance12052"
}

resource "netbox_site" "dep_8" {
  name = "zzconformance12054"
  slug = "zzconformance12055"
}

resource "netbox_device" "dep_9" {
  device_type_id = netbox_device_type.dep_6.id
  role_id        = netbox_device_role.dep_7.id
  site_id        = netbox_site.dep_8.id
}

resource "netbox_device_interface" "dep_10" {
  device_id = netbox_device.dep_9.id
  name      = "zzconformance12056"
  type      = "virtual"
}

resource "netbox_tag" "dep_11" {
  name = "zzconformance12060"
  slug = "zzconformance12061"
}

resource "netbox_virtual_circuit_termination" "subject" {
  description        = "zzconformance12058"
  interface_id       = netbox_device_interface.dep_10.id
  role               = "peer"
  tags               = [netbox_tag.dep_11.name]
  virtual_circuit_id = netbox_virtual_circuit.dep_4.id
}
