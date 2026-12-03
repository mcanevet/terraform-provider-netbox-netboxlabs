resource "netbox_provider" "dep_1" {
  name = "example-14037"
  slug = "example-14038"
}

resource "netbox_provider_network" "dep_2" {
  name        = "example-14039"
  provider_id = netbox_provider.dep_1.id
}

resource "netbox_virtual_circuit_type" "dep_3" {
  name = "example-14041"
  slug = "example-14042"
}

resource "netbox_virtual_circuit" "dep_4" {
  cid                 = "example-14034"
  provider_network_id = netbox_provider_network.dep_2.id
  type_id             = netbox_virtual_circuit_type.dep_3.id
}

resource "netbox_manufacturer" "dep_5" {
  name = "example-14047"
  slug = "example-14048"
}

resource "netbox_device_type" "dep_6" {
  manufacturer_id = netbox_manufacturer.dep_5.id
  model           = "example-14049"
  slug            = "example-14050"
}

resource "netbox_device_role" "dep_7" {
  name = "example-14052"
  slug = "example-14053"
}

resource "netbox_site" "dep_8" {
  name = "example-14055"
  slug = "example-14056"
}

resource "netbox_device" "dep_9" {
  device_type_id = netbox_device_type.dep_6.id
  role_id        = netbox_device_role.dep_7.id
  site_id        = netbox_site.dep_8.id
}

resource "netbox_device_interface" "dep_10" {
  device_id = netbox_device.dep_9.id
  name      = "example-14057"
  type      = "virtual"
}

resource "netbox_virtual_circuit_termination" "example" {
  interface_id       = netbox_device_interface.dep_10.id
  virtual_circuit_id = netbox_virtual_circuit.dep_4.id
}
