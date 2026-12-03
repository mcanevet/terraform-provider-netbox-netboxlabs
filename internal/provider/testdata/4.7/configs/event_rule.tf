resource "netbox_notification_group" "dep_1" {
  name = "zzconformance4474"
}

resource "netbox_event_rule" "subject" {
  action_object_id   = netbox_notification_group.dep_1.id
  action_object_type = "extras.notificationgroup"
  action_type        = "notification"
  event_types        = ["object_created"]
  name               = "zzconformance4471"
  object_types       = []
}
