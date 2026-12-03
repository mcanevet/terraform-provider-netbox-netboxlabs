terraform {
  required_providers {
    netbox = {
      source  = "e-breuninger/netbox"
      version = "~> 5.8"
    }
  }
}

provider "netbox" {
  server_url                      = "https://netbox.example.com/"
  strip_trailing_slashes_from_url = true
}

resource "netbox_site" "dc" {
  name          = "dc1"
  slug          = "dc1"
  timezone      = "Europe/Amsterdam"
  region_id     = 7
  asn_ids       = [1, 2]
  custom_fields = { owner = "network" }

  lifecycle {
    ignore_changes = [timezone, region_id]
  }
}

resource "netbox_device_interface" "eth" {
  count     = 2
  name      = "eth${count.index}"
  device_id = 10
  type      = "1000base-t"
  mgmtonly  = true
}

resource "netbox_ip_address" "a" {
  ip_address          = "192.0.2.10/24"
  status              = "active"
  device_interface_id = netbox_device_interface.eth[0].id
}

resource "netbox_device_primary_ip" "v6" {
  device_id          = 10
  ip_address_id      = netbox_ip_address.a.id
  ip_address_version = 6
}

resource "netbox_available_ip_address" "next" {
  prefix_id = 3
  status    = "active"
}

resource "netbox_prefix" "p" {
  prefix  = "10.0.0.0/16"
  status  = "active"
  site_id = netbox_site.dc.id
}

resource "netbox_device_front_port" "f" {
  name         = "f1"
  device_id    = 10
  type         = "8p8c"
  rear_port_id = 4
}

resource "netbox_cable" "c" {
  a_termination {
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.eth[0].id
  }
  b_termination {
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.eth[1].id
  }
  status = "connected"
}

resource "netbox_contact" "ops" {
  name     = "Ops"
  group_id = 5
}

resource "netbox_device_tag" "t" {
  device_id = 10
  tag       = "edge"
}

variable "tenant_name" {
  type = string
}

resource "netbox_tenant" "dynamic" {
  name = var.tenant_name
}

resource "netbox_contact_group" "support" {
  name = "Ops & Support -- Team"
}

resource "netbox_virtual_machine" "vm" {
  name       = "vm1"
  cluster_id = 2
  memory_mb  = 2048
}

data "netbox_site" "by_slug" {
  slug = "dc1"
}

data "netbox_site" "by_name" {
  name = "dc1"
}

data "netbox_contact" "ops" {
  name = "ops"
  slug = "ops"
}

data "netbox_devices" "edge" {
  filter {
    name  = "site_id"
    value = netbox_site.dc.id
  }
  filter {
    name  = "role_id"
    value = "3"
  }
  name_regex = "^edge"
  limit      = 10
}

output "zone" {
  value = netbox_site.dc.timezone
}

output "address" {
  value = netbox_available_ip_address.next.ip_address
}

output "found" {
  value = data.netbox_site.by_name.id
}

output "first_edge" {
  value = data.netbox_devices.edge.devices[0].device_id
}

output "vm_memory" {
  value = netbox_virtual_machine.vm.memory_mb
}

resource "netbox_user" "ci" {
  username = "ci"
  password = var.ci_password
}

resource "netbox_token" "ci" {
  user_id = netbox_user.ci.id
  key     = random_password.ci_token.result
}

output "ci_token" {
  value     = netbox_token.ci.key
  sensitive = true
}
