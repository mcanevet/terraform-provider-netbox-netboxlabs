data "netbox_contact_assignment" "example" {
  contact_id  = 1
  object_id   = 1
  object_type = "example"
  role_id     = 1
}
