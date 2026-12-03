resource "netbox_provider" "dep_1" {
  name = "zzconformance11390"
  slug = "zzconformance11391"
}

resource "netbox_provider_account" "subject" {
  account     = "zzconformance11392"
  provider_id = netbox_provider.dep_1.id
}
