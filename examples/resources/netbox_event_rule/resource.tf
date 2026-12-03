resource "netbox_notification_group" "dep_1" {
  name = "example-4474"
}

resource "netbox_event_rule" "example" {
  action_object_id   = netbox_notification_group.dep_1.id
  action_object_type = "extras.notificationgroup"
  action_type        = "notification"
  event_types        = ["object_created"]
  name               = "example-4471"
  object_types       = []
}
