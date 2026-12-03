resource "netbox_saved_filter" "example" {
  name         = "example-12436"
  object_types = []
  parameters = jsonencode({
    conformance = "example-12438"
  })
  slug = "example-12437"
}
