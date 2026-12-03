resource "netbox_permission" "subject" {
  actions = ["zzconformance8127"]
  constraints = jsonencode({
    conformance = "zzconformance8128"
  })
  description  = "zzconformance8124"
  enabled      = false
  name         = "zzconformance8123"
  object_types = []
}
