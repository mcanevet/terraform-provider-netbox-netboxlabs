resource "netbox_rir" "dep_1" {
  name = "zzconformance3464"
  slug = "zzconformance3465"
}

resource "netbox_asn" "dep_2" {
  asn    = 3462
  rir_id = netbox_rir.dep_1.id
}

resource "netbox_event_rule" "subject" {
  action_object_id   = netbox_asn.dep_2.id
  action_object_type = "ipam.asn"
  action_type        = "notification"
  event_types        = ["object_created"]
  name               = "zzconformance3458"
  object_types       = []
}
