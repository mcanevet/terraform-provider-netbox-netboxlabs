resource "netbox_ipsec_proposal" "subject" {
  encryption_algorithm = "aes-128-cbc"
  name                 = "zzconformance4365"
}
