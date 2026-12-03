resource "netbox_provider" "dep_1" {
  name = "zzconformance9388"
  slug = "zzconformance9389"
}

resource "netbox_provider_account" "subject" {
  account     = "zzconformance9390"
  provider_id = netbox_provider.dep_1.id
}
