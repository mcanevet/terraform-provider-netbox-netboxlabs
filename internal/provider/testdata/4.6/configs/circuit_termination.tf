resource "netbox_provider" "dep_1" {
  name = "zzconformance0751"
  slug = "zzconformance0752"
}

resource "netbox_circuit_type" "dep_2" {
  name = "zzconformance0754"
  slug = "zzconformance0755"
}

resource "netbox_circuit" "dep_3" {
  cid         = "zzconformance0749"
  provider_id = netbox_provider.dep_1.id
  type_id     = netbox_circuit_type.dep_2.id
}

resource "netbox_site" "dep_4" {
  name = "zzconformance0762"
  slug = "zzconformance0763"
}

resource "netbox_location" "dep_5" {
  name    = "zzconformance0759"
  site_id = netbox_site.dep_4.id
  slug    = "zzconformance0760"
}

resource "netbox_circuit_termination" "subject" {
  circuit_id       = netbox_circuit.dep_3.id
  term_side        = "A"
  termination_id   = netbox_location.dep_5.id
  termination_type = "dcim.location"
}
