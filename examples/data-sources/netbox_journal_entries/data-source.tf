data "netbox_journal_entries" "example" {
  filters = {
    q = ["example"]
  }
}
