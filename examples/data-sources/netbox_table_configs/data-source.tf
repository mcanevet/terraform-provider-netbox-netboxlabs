data "netbox_table_configs" "example" {
  filters = {
    q = ["example"]
  }
}
