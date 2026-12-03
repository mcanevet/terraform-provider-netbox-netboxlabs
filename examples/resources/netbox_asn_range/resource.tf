resource "netbox_rir" "dep_1" {
  name = "example-0116"
  slug = "example-0117"
}

resource "netbox_asn_range" "example" {
  end    = 119
  name   = "example-0113"
  rir_id = netbox_rir.dep_1.id
  slug   = "example-0114"
  start  = 118
}
