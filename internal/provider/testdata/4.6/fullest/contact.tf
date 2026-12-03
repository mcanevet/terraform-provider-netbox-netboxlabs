resource "netbox_contact_group" "dep_1" {
  name = "zzconformance1969"
  slug = "zzconformance1970"
}

resource "netbox_owner_group" "dep_2" {
  name = "zzconformance1980"
}

resource "netbox_owner" "dep_3" {
  group_id = netbox_owner_group.dep_2.id
  name     = "zzconformance1978"
}

resource "netbox_tag" "dep_4" {
  name = "zzconformance1983"
  slug = "zzconformance1984"
}

resource "netbox_contact" "subject" {
  address     = "zzconformance1975"
  comments    = "zzconformance1981"
  description = "zzconformance1976"
  email       = "zzconformance1974@example.com"
  group_ids   = [netbox_contact_group.dep_1.id]
  name        = "zzconformance1971"
  owner_id    = netbox_owner.dep_3.id
  phone       = "zzconformance1973"
  tags        = [netbox_tag.dep_4.name]
  title       = "zzconformance1972"
}
