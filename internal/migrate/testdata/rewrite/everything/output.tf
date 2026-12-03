terraform {
  required_providers {
    netbox = {
      source  = "netboxlabs/netbox"
      version = ">= 0.1.0"
    }
  }
}

provider "netbox" {
  server_url = "https://netbox.example.com/"
  # netbox-migrate: strip_trailing_slashes_from_url: this provider handles a trailing slash in server_url itself
  # strip_trailing_slashes_from_url = true
}

resource "netbox_site" "dc" {
  name          = "dc1"
  slug          = "dc1"
  time_zone     = "Europe/Amsterdam"
  region_id     = 7
  asn_ids       = [1, 2]
  custom_fields = jsonencode({ owner = "network" })

  lifecycle {
    ignore_changes = [time_zone, region_id]
  }
}

resource "netbox_device_interface" "eth" {
  count     = 2
  name      = "eth${count.index}"
  device_id = 10
  type      = "1000base-t"
  mgmt_only = true
}

resource "netbox_ip_address" "a" {
  address              = "192.0.2.10/24"
  status               = "active"
  assigned_object_id   = netbox_device_interface.eth[0].id
  assigned_object_type = "dcim.interface"
}

resource "netbox_device_primary_ip6" "v6" {
  device_id      = 10
  primary_ip6_id = netbox_ip_address.a.id
}

resource "netbox_ip_address" "next" {
  status = "active"
  allocate_from = {
    prefix = 3
  }
}

resource "netbox_prefix" "p" {
  prefix     = "10.0.0.0/16"
  status     = "active"
  scope_id   = netbox_site.dc.id
  scope_type = "dcim.site"
}

resource "netbox_front_port" "f" {
  name      = "f1"
  device_id = 10
  type      = "8p8c"
  rear_ports = [{
    position           = 1
    rear_port          = 4
    rear_port_position = 1
  }]
}

resource "netbox_cable" "c" {
  status = "connected"
  a_terminations = [{
    object_id   = netbox_device_interface.eth[0].id
    object_type = "dcim.interface"
  }]
  b_terminations = [{
    object_id   = netbox_device_interface.eth[1].id
    object_type = "dcim.interface"
  }]
}

resource "netbox_contact" "ops" {
  name      = "Ops"
  group_ids = [5]
}


variable "tenant_name" {
  type = string
}

resource "netbox_tenant" "dynamic" {
  name = var.tenant_name
  slug = lower(trim(replace(replace(var.tenant_name, "/[^\\w\\s-]/", ""), "/[\\s-]+/", "-"), "-"))
}

resource "netbox_contact_group" "support" {
  name = "Ops & Support -- Team"
  slug = "ops-support-team"
}

resource "netbox_virtual_machine" "vm" {
  name       = "vm1"
  cluster_id = 2
  memory     = 2048
}

data "netbox_site" "by_slug" {
  slug = "dc1"
}

data "netbox_site" "by_name" {
  name = "dc1"
}

data "netbox_contacts" "ops" {
  filters = {
    name = ["ops"]
  }
  # netbox-migrate: slug: NetBox contacts have no slug, and 5.x looked contacts up by name only
  # slug = "ops"
}

data "netbox_devices" "edge" {
  filters = {
    site_id     = [netbox_site.dc.id]
    role_id     = ["3"]
    name__regex = ["^edge"]
  }
  limit = 10
}

output "zone" {
  value = netbox_site.dc.time_zone
}

output "address" {
  value = netbox_ip_address.next.address
}

output "found" {
  value = data.netbox_site.by_name.id
}

output "first_edge" {
  value = data.netbox_devices.edge.results[0].id
}

output "vm_memory" {
  value = netbox_virtual_machine.vm.memory
}

resource "netbox_user" "ci" {
  username    = "ci"
  password_wo = var.ci_password
}

resource "netbox_token" "ci" {
  user_id       = netbox_user.ci.id
  write_enabled = false
  # netbox-migrate: key: NetBox 4.7 chooses a token's secret and ignores one sent, so the token keeps the secret it has; see Tokens in the migration guide
  # key = random_password.ci_token.result
}

output "ci_token" {
  value     = netbox_token.ci.key
  sensitive = true
}
# netbox-migrate: netbox_device_tag.t has no equivalent here: add the tag to the netbox_device's tags instead.
# Drop it from the state with `terraform state rm netbox_device_tag.t` before planning.
# resource "netbox_device_tag" "t" {
#   device_id = 10
#   tag       = "edge"
# }

