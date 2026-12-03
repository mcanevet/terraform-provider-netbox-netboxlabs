resource "netbox_provider" "dep_1" {
  name = "zzconformance9392"
  slug = "zzconformance9393"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance9400"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance9398"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance9403"
  slug = "zzconformance9404"
}

resource "netbox_provider_account" "subject" {
  account     = "zzconformance9395"
  comments    = "zzconformance9401"
  description = "zzconformance9396"
  name        = "zzconformance9394"
  owner_id    = netbox_owner.dep_3.id
  provider_id = netbox_provider.dep_1.id
  tags        = [netbox_tag.dep_4.name]
}
