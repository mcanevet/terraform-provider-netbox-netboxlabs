resource "netbox_owner_group" "dep_1" {
  name = "zzconformance2123"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance2121"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance2126"
  slug = "zzconformance2127"
}

resource "netbox_contact_role" "subject" {
  comments    = "zzconformance2124"
  description = "zzconformance2119"
  name        = "zzconformance2117"
  owner_id    = netbox_owner.dep_2.id
  slug        = "zzconformance2118"
  tags        = [netbox_tag.dep_3.name]
}
