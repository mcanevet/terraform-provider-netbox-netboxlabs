data "netbox_circuit_group_assignment" "example" {
  group_id    = 1
  member_id   = 1
  member_type = "example"
}
