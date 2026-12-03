resource "netbox_provider" "dep_1" {
  name = "example-0768"
  slug = "example-0769"
}

resource "netbox_circuit_type" "dep_2" {
  name = "example-0771"
  slug = "example-0772"
}

resource "netbox_circuit" "dep_3" {
  cid         = "example-0766"
  provider_id = netbox_provider.dep_1.id
  type_id     = netbox_circuit_type.dep_2.id
}

resource "netbox_site" "dep_4" {
  name = "example-0779"
  slug = "example-0780"
}

resource "netbox_location" "dep_5" {
  name    = "example-0776"
  site_id = netbox_site.dep_4.id
  slug    = "example-0777"
}

resource "netbox_circuit_termination" "example" {
  circuit_id       = netbox_circuit.dep_3.id
  term_side        = "A"
  termination_id   = netbox_location.dep_5.id
  termination_type = "dcim.location"
}
