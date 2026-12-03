resource "netbox_saved_filter" "subject" {
  name         = "zzconformance10420"
  object_types = []
  parameters = jsonencode({
    conformance = "zzconformance10422"
  })
  slug = "zzconformance10421"
}
