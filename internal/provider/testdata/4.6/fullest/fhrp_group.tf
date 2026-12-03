resource "netbox_owner_group" "dep_1" {
  name = "zzconformance3589"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance3587"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance3592"
  slug = "zzconformance3593"
}

resource "netbox_fhrp_group" "subject" {
  auth_key    = "zzconformance3584"
  auth_type   = "plaintext"
  comments    = "zzconformance3590"
  description = "zzconformance3585"
  group_id    = 3582
  name        = "zzconformance3580"
  owner_id    = netbox_owner.dep_2.id
  protocol    = "vrrp2"
  tags        = [netbox_tag.dep_3.name]
}
