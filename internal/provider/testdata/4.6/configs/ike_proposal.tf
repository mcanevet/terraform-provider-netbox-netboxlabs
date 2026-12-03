resource "netbox_ike_proposal" "subject" {
  authentication_method = "preshared-keys"
  encryption_algorithm  = "aes-128-cbc"
  group                 = 1
  name                  = "zzconformance4061"
}
