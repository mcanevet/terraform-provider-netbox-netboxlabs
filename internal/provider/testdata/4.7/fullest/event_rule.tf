resource "netbox_owner_group" "dep_1" {
  name = "zzconformance4484"
}

resource "netbox_owner" "dep_2" {
  group_id = netbox_owner_group.dep_1.id
  name     = "zzconformance4482"
}

resource "netbox_tag" "dep_3" {
  name = "zzconformance4486"
  slug = "zzconformance4487"
}

resource "netbox_notification_group" "dep_4" {
  name = "zzconformance4488"
}

resource "netbox_event_rule" "subject" {
  action_object_id   = netbox_notification_group.dep_4.id
  action_object_type = "extras.notificationgroup"
  action_type        = "notification"
  description        = "zzconformance4480"
  enabled            = false
  event_types        = ["object_created"]
  name               = "zzconformance4476"
  object_types       = []
  owner_id           = netbox_owner.dep_2.id
  tags               = [netbox_tag.dep_3.name]
}
