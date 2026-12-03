resource "netbox_rir" "dep_1" {
  name = "example-0046"
  slug = "example-0047"
}

resource "netbox_asn" "example" {
  asn    = 44
  rir_id = netbox_rir.dep_1.id
}

# Or have NetBox choose asn:
resource "netbox_asn" "allocated" {
  allocate_from = {
    asn_range = netbox_asn_range.example.id
  }
}
