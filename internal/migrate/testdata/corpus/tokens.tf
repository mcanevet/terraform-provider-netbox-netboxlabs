# 5.8.0 cannot create a token on NetBox 4.6, so TestAccMigrateFromEBreuninger
# leaves this file out there.
resource "netbox_token" "ci" {
  user_id = netbox_user.u.id
}
