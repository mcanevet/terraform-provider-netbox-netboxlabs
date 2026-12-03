resource "netbox_owner_group" "dep_1" {
  name = "zzconformance2499"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance2497"
}

resource "netbox_data_source" "subject" {
  comments     = "zzconformance2500"
  description  = "zzconformance2492"
  enabled      = false
  ignore_rules = "zzconformance2495"
  name         = "zzconformance2488"
  owner_id     = netbox_owner.dep_2.id
  parameters = jsonencode({
    conformance = "zzconformance2494"
  })
  source_url    = "zzconformance2490"
  sync_interval = 1
  type          = "local"
}
