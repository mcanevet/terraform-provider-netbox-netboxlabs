resource "netbox_owner_group" "dep_1" {
  name = "zzconformance14785"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance14783"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance14787"
  slug = "zzconformance14788"
}

resource "netbox_webhook" "subject" {
  additional_headers = "zzconformance14777"
  body_template      = "zzconformance14778"
  description        = "zzconformance14773"
  http_content_type  = "zzconformance14776"
  http_method        = "GET"
  name               = "zzconformance14772"
  owner_id           = netbox_owner.dep_2.id
  payload_url        = "http://example.invalid/zzconformance"
  secret             = "zzconformance14779"
  ssl_verification   = false
  tags               = [netbox_tag.dep_3.name]
  timeout            = 1
}
