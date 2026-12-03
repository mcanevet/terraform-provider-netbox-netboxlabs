resource "netbox_provider" "dep_1" {
  name = "zzconformance0543"
  slug = "zzconformance0544"
}

resource "netbox_circuit_type" "dep_2" {
  name = "zzconformance0546"
  slug = "zzconformance0547"
}

resource "netbox_circuit" "subject" {
  cid         = "zzconformance0541"
  provider_id = netbox_provider.dep_1.id
  type_id     = netbox_circuit_type.dep_2.id
}
