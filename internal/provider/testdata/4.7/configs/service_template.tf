resource "netbox_service_template" "subject" {
  name          = "zzconformance12585"
  port_mappings = ["tcp/80"]
}
