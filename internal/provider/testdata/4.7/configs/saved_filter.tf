resource "netbox_saved_filter" "subject" {
  name         = "zzconformance12436"
  object_types = []
  parameters = jsonencode({
    conformance = "zzconformance12438"
  })
  slug = "zzconformance12437"
}
