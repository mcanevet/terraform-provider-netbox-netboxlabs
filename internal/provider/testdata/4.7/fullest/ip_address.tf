resource "netbox_vrf" "dep_1" {
  name = "zzconformance5143"
}

resource "netbox_tenant" "dep_2" {
  name = "zzconformance5145"
  slug = "zzconformance5146"
}

resource "netbox_ip_address" "dep_3" {
  address = "10.20.32.1/24"
}

resource "netbox_owner_group" "dep_4" {
  name = "zzconformance5158"
}

resource "netbox_owner" "dep_5" {
  group_id = netbox_owner_group.dep_4.id
  name     = "zzconformance5156"
}

resource "netbox_tag" "dep_6" {
  name = "zzconformance5161"
  slug = "zzconformance5162"
}

resource "netbox_fhrp_group" "dep_7" {
  group_id = 5164
  protocol = "vrrp2"
}

resource "netbox_ip_address" "subject" {
  address              = "10.20.21.1/24"
  assigned_object_id   = netbox_fhrp_group.dep_7.id
  assigned_object_type = "ipam.fhrpgroup"
  comments             = "zzconformance5159"
  description          = "zzconformance5154"
  dns_name             = "zzconformance5153"
  nat_inside_id        = netbox_ip_address.dep_3.id
  owner_id             = netbox_owner.dep_5.id
  role                 = "loopback"
  status               = "active"
  tags                 = [netbox_tag.dep_6.name]
  tenant_id            = netbox_tenant.dep_2.id
  vrf_id               = netbox_vrf.dep_1.id
}
