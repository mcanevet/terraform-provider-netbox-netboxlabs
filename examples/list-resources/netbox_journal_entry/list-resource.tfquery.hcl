list "netbox_journal_entry" "example" {
  provider         = netbox
  include_resource = true

  config {
    filters = {
      q = ["example"]
    }
  }
}
