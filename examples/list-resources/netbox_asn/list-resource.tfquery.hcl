list "netbox_asn" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      q = ["example"]
    }
  }
}
