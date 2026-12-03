resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance9932"
  slug = "zzconformance9933"
}

resource "netbox_rack_type" "subject" {
  form_factor     = "2-post-frame"
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance9934"
  slug            = "zzconformance9935"
}
