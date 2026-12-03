resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance11946"
  slug = "zzconformance11947"
}

resource "netbox_rack_type" "subject" {
  form_factor     = "2-post-frame"
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance11948"
  slug            = "zzconformance11949"
}
