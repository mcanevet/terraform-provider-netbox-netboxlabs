resource "netbox_rir" "dep_1" {
  name = "zzconformance0116"
  slug = "zzconformance0117"
}

resource "netbox_asn_range" "subject" {
  end    = 119
  name   = "zzconformance0113"
  rir_id = netbox_rir.dep_1.id
  slug   = "zzconformance0114"
  start  = 118
}
