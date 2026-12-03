resource "netbox_provider" "dep_1" {
  name = "zzconformance0784"
  slug = "zzconformance0785"
}

resource "netbox_circuit_type" "dep_2" {
  name = "zzconformance0787"
  slug = "zzconformance0788"
}

resource "netbox_circuit" "dep_3" {
  cid         = "zzconformance0782"
  provider_id = netbox_provider.dep_1.id
  type_id     = netbox_circuit_type.dep_2.id
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance0799"
  slug = "zzconformance0800"
}

resource "netbox_site" "dep_5" {
  name = "zzconformance0804"
  slug = "zzconformance0805"
}

resource "netbox_location" "dep_6" {
  name    = "zzconformance0801"
  site_id = netbox_site.dep_5.id
  slug    = "zzconformance0802"
}

resource "netbox_circuit_termination" "subject" {
  circuit_id       = netbox_circuit.dep_3.id
  description      = "zzconformance0796"
  mark_connected   = false
  port_speed       = 792
  pp_info          = "zzconformance0795"
  tags             = [netbox_tag.dep_4.name]
  term_side        = "A"
  termination_id   = netbox_location.dep_6.id
  termination_type = "dcim.location"
  upstream_speed   = 793
  xconnect_id      = "zzconformance0794"
}
