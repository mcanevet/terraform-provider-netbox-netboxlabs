resource "netbox_rir" "dep_1" {
  name = "zzconformance0046"
  slug = "zzconformance0047"
}

resource "netbox_asn" "subject" {
  asn    = 44
  rir_id = netbox_rir.dep_1.id
}
