resource "netbox_user" "dep_1" {
  password_wo = "Example-0221"
  username    = "example-0220"
}

resource "netbox_rir" "dep_2" {
  name = "example-0224"
  slug = "example-0225"
}

resource "netbox_asn" "dep_3" {
  asn    = 222
  rir_id = netbox_rir.dep_2.id
}

resource "netbox_bookmark" "example" {
  object_id   = netbox_asn.dep_3.id
  object_type = "ipam.asn"
  user_id     = netbox_user.dep_1.id
}
