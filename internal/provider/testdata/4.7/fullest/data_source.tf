resource "netbox_owner_group" "dep_1" {
  name = "zzconformance3510"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance3508"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance3513"
  slug = "zzconformance3514"
}

resource "netbox_data_source" "subject" {
  comments     = "zzconformance3511"
  description  = "zzconformance3503"
  enabled      = false
  ignore_rules = "zzconformance3506"
  name         = "zzconformance3499"
  owner_id     = netbox_owner.dep_2.id
  parameters = jsonencode({
    conformance = "zzconformance3505"
  })
  source_url    = "zzconformance3501"
  sync_interval = 1
  tags          = [netbox_tag.dep_3.name]
  type          = "local"
}
