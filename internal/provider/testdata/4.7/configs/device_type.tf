resource "netbox_manufacturer" "dep_1" {
  name = "zzconformance4389"
  slug = "zzconformance4390"
}

resource "netbox_device_type" "subject" {
  manufacturer_id = netbox_manufacturer.dep_1.id
  model           = "zzconformance4391"
  slug            = "zzconformance4392"
}
