resource "netbox_config_context" "example" {
  data = jsonencode({
    conformance = "example-1193"
  })
  name = "example-1192"
}
