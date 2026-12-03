resource "netbox_ike_proposal" "example" {
  authentication_method = "preshared-keys"
  encryption_algorithm  = "aes-128-cbc"
  group                 = 1
  name                  = "example-5071"
}
