resource "netbox_owner_group" "dep_1" {
  name = "zzconformance12591"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance12589"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance12594"
  slug = "zzconformance12595"
}

resource "netbox_service_template" "subject" {
  comments      = "zzconformance12592"
  description   = "zzconformance12587"
  name          = "zzconformance12586"
  owner_id      = netbox_owner.dep_2.id
  port_mappings = ["tcp/80"]
  tags          = [netbox_tag.dep_3.name]
}
