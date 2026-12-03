resource "netbox_contact_group" "dep_1" {
  name = "zzconformance1986"
  slug = "zzconformance1987"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance1997"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance1995"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance2000"
  slug = "zzconformance2001"
}

resource "netbox_contact" "subject" {
  address     = "zzconformance1992"
  comments    = "zzconformance1998"
  description = "zzconformance1993"
  email       = "zzconformance1991@example.com"
  group_ids   = [netbox_contact_group.dep_1.id]
  name        = "zzconformance1988"
  owner_id    = netbox_owner.dep_3.id
  phone       = "zzconformance1990"
  tags        = [netbox_tag.dep_4.name]
  title       = "zzconformance1989"
}
