data "netbox_virtual_machine" "example" {
  cluster_id = 1
  name       = "example"
  tenant_id  = 1
}
