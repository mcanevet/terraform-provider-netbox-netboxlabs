data "netbox_provider_accounts" "example" {
  filters = {
    account__ic = ["example"]
  }
}
