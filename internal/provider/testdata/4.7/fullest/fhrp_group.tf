resource "netbox_owner_group" "dep_1" {
  name = "zzconformance4599"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance4597"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance4602"
  slug = "zzconformance4603"
}

resource "netbox_fhrp_group" "subject" {
  auth_key    = "zzconformance4594"
  auth_type   = "plaintext"
  comments    = "zzconformance4600"
  description = "zzconformance4595"
  group_id    = 4592
  name        = "zzconformance4590"
  owner_id    = netbox_owner.dep_2.id
  protocol    = "vrrp2"
  tags        = [netbox_tag.dep_3.name]
}
