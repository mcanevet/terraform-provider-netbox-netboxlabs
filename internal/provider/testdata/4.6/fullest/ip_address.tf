resource "netbox_vrf" "dep_1" {
  name = "zzconformance4133"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance4135"
  slug = "zzconformance4136"
}

resource "netbox_ip_address" "dep_3" {
  address = "10.16.46.1/24"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance4148"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance4146"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance4151"
  slug = "zzconformance4152"
}

resource "netbox_fhrp_group" "dep_7" {
  group_id = 4154
  protocol = "vrrp2"
}

resource "netbox_ip_address" "subject" {
  address              = "10.16.35.1/24"
  assigned_object_id   = netbox_fhrp_group.dep_7.id
  assigned_object_type = "ipam.fhrpgroup"
  comments             = "zzconformance4149"
  description          = "zzconformance4144"
  dns_name             = "zzconformance4143"
  nat_inside_id        = netbox_ip_address.dep_3.id
  owner_id             = netbox_owner.dep_5.id
  role                 = "loopback"
  status               = "active"
  tags                 = [netbox_tag.dep_6.name]
  tenant_id            = netbox_tenant.dep_2.id
  vrf_id               = netbox_vrf.dep_1.id
}
