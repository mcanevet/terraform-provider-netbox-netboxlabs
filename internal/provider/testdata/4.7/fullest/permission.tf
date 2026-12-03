resource "netbox_permission" "subject" {
  actions = ["zzconformance10129"]
  constraints = jsonencode({
    conformance = "zzconformance10130"
  })
  description  = "zzconformance10126"
  enabled      = false
  name         = "zzconformance10125"
  object_types = []
}
