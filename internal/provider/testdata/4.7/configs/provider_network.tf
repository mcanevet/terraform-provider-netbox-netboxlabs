resource "netbox_provider" "dep_1" {
  name = "zzconformance11441"
  slug = "zzconformance11442"
}

resource "netbox_provider_network" "subject" {
  name        = "zzconformance11443"
  provider_id = netbox_provider.dep_1.id
}
