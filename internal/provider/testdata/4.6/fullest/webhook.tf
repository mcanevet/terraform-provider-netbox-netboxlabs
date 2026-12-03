resource "netbox_owner_group" "dep_1" {
  name = "zzconformance12836"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance12834"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance12838"
  slug = "zzconformance12839"
}

resource "netbox_webhook" "subject" {
  additional_headers = "zzconformance12829"
  body_template      = "zzconformance12830"
  description        = "zzconformance12825"
  http_content_type  = "zzconformance12828"
  http_method        = "GET"
  name               = "zzconformance12824"
  owner_id           = netbox_owner.dep_2.id
  payload_url        = "http://example.invalid/zzconformance"
  secret             = "zzconformance12831"
  ssl_verification   = false
  tags               = [netbox_tag.dep_3.name]
}
