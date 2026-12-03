resource "netbox_config_context" "subject" {
  data = jsonencode({
    conformance = "zzconformance1176"
  })
  name = "zzconformance1175"
}
