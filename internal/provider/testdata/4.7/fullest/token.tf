resource "netbox_user" "dep_1" {
  password_wo = "Zzconformance13009"
  username    = "zzconformance13008"
}

resource "netbox_token" "subject" {
  allowed_ips   = []
  description   = "zzconformance13010"
  enabled       = false
  last_used     = "2020-01-01T00:00:00Z"
  user_id       = netbox_user.dep_1.id
  version       = 1
  write_enabled = false
}
