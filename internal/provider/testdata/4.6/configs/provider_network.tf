resource "netbox_provider" "dep_1" {
  name = "zzconformance9439"
  slug = "zzconformance9440"
}

resource "netbox_provider_network" "subject" {
  name        = "zzconformance9441"
  provider_id = netbox_provider.dep_1.id
}
