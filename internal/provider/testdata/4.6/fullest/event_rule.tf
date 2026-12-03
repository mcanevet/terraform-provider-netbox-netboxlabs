resource "netbox_owner_group" "dep_1" {
  name = "zzconformance3476"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance3474"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance3478"
  slug = "zzconformance3479"
}

resource "netbox_rir" "dep_4" {
  name = "zzconformance3482"
  slug = "zzconformance3483"
}

resource "netbox_asn" "dep_5" {
  asn    = 3480
  rir_id = netbox_rir.dep_4.id
}

resource "netbox_event_rule" "subject" {
  action_object_id   = netbox_asn.dep_5.id
  action_object_type = "ipam.asn"
  action_type        = "notification"
  description        = "zzconformance3472"
  enabled            = false
  event_types        = ["object_created"]
  name               = "zzconformance3467"
  object_types       = []
  owner_id           = netbox_owner.dep_2.id
  tags               = [netbox_tag.dep_3.name]
}
