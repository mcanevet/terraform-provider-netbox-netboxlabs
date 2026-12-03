resource "netbox_user" "dep_1" {
  password_wo = "Example-13005"
  username    = "example-13004"
}

resource "netbox_token" "example" {
  user_id = netbox_user.dep_1.id
}
