resource "netbox_webhook" "subject" {
  name        = "zzconformance12822"
  payload_url = "http://example.invalid/zzconformance"
}
