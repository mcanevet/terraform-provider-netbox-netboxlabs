resource "netbox_rir" "dep_1" {
  name = "zzconformance0180"
  slug = "zzconformance0181"
}

resource "netbox_aggregate" "subject" {
  prefix = "10.0.178.0/24"
  rir_id = netbox_rir.dep_1.id
}
