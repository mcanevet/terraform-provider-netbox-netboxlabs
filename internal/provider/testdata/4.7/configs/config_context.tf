resource "netbox_config_context" "subject" {
  data = jsonencode({
    conformance = "zzconformance1193"
  })
  name = "zzconformance1192"
}
