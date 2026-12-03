resource "netbox_service_template" "example" {
  name          = "example-12585"
  port_mappings = ["tcp/80"]
}
