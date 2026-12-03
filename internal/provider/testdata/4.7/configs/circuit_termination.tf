resource "netbox_provider" "dep_1" {
  name = "zzconformance0768"
  slug = "zzconformance0769"
}

resource "netbox_circuit_type" "dep_2" {
  name = "zzconformance0771"
  slug = "zzconformance0772"
}

resource "netbox_circuit" "dep_3" {
  cid         = "zzconformance0766"
  provider_id = netbox_provider.dep_1.id
  type_id     = netbox_circuit_type.dep_2.id
}

resource "netbox_site" "dep_4" {
  name = "zzconformance0779"
  slug = "zzconformance0780"
}

resource "netbox_location" "dep_5" {
  name    = "zzconformance0776"
  site_id = netbox_site.dep_4.id
  slug    = "zzconformance0777"
}

resource "netbox_circuit_termination" "subject" {
  circuit_id       = netbox_circuit.dep_3.id
  term_side        = "A"
  termination_id   = netbox_location.dep_5.id
  termination_type = "dcim.location"
}
