resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance3362"
  slug = "zzconformance3363"
}

resource "netbox_device_type" "subject" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance3364"
  slug            = "zzconformance3365"
}
