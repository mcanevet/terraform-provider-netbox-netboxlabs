resource "netbox_provider" "dep_1" {
  name = "zzconformance0767"
  slug = "zzconformance0768"
}

resource "netbox_circuit_type" "dep_2" {
  name = "zzconformance0770"
  slug = "zzconformance0771"
}

resource "netbox_circuit" "dep_3" {
  cid         = "zzconformance0765"
  provider_id = netbox_provider.dep_1.id
  type_id     = netbox_circuit_type.dep_2.id
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance0782"
  slug = "zzconformance0783"
}

resource "netbox_site" "dep_5" {
  name = "zzconformance0787"
  slug = "zzconformance0788"
}

resource "netbox_location" "dep_6" {
  name    = "zzconformance0784"
  site_id = netbox_site.dep_5.id
  slug    = "zzconformance0785"
}

resource "netbox_circuit_termination" "subject" {
  circuit_id       = netbox_circuit.dep_3.id
  description      = "zzconformance0779"
  mark_connected   = false
  port_speed       = 775
  pp_info          = "zzconformance0778"
  tags             = [netbox_tag.dep_4.name]
  term_side        = "A"
  termination_id   = netbox_location.dep_6.id
  termination_type = "dcim.location"
  upstream_speed   = 776
  xconnect_id      = "zzconformance0777"
}
