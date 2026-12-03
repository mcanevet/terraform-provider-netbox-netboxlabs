# A configuration for the community provider's 6.0 that
# TestAccMigrateFromEBreuninger applies, migrates with netbox-migrate, and
# then requires this provider to plan no changes for. PFX becomes a unique
# prefix for each run. 6.0 supports NetBox 4.6.8 to 4.6.10.
terraform {
  required_providers {
    netbox = {
      source  = "e-breuninger/netbox"
      version = "6.0.1"
    }
  }
}

provider "netbox" {}

resource "netbox_tag" "edge" {
  name      = "PFX-edge"
  slug      = "PFX-edge"
  color_hex = "ff5722"
}

resource "netbox_tenant" "t" {
  name = "PFX-tenant"
  slug = "PFX-tenant"
}

resource "netbox_region" "eu" {
  name = "PFX-eu"
  slug = "PFX-eu"
}

resource "netbox_site" "dc" {
  name      = "PFX-dc"
  slug      = "PFX-dc"
  status    = "active"
  region_id = netbox_region.eu.id
  tenant_id = netbox_tenant.t.id
  timezone  = "Europe/Amsterdam"
  tags      = [netbox_tag.edge.slug]
}

resource "netbox_manufacturer" "m" {
  name = "PFX-maker"
}

resource "netbox_device_type" "dt" {
  model           = "PFX-model"
  manufacturer_id = netbox_manufacturer.m.id
}

resource "netbox_device_role" "r" {
  name      = "PFX-role"
  color_hex = "00ff00"
}

resource "netbox_device" "d" {
  name           = "PFX-device"
  device_type_id = netbox_device_type.dt.id
  role_id        = netbox_device_role.r.id
  site_id        = netbox_site.dc.id
  tenant_id      = netbox_tenant.t.id
  status         = "active"
  tags           = [netbox_tag.edge.slug]
}

resource "netbox_device_interface" "eth" {
  count     = 3
  name      = "eth${count.index}"
  device_id = netbox_device.d.id
  type      = "1000base-t"
}

resource "netbox_vrf" "v" {
  name           = "PFX-vrf"
  enforce_unique = false
}

resource "netbox_ip_address" "mgmt" {
  ip_address          = "192.0.2.10/24"
  status              = "active"
  vrf_id              = netbox_vrf.v.id
  device_interface_id = netbox_device_interface.eth[0].id
}

resource "netbox_primary_ip" "d4" {
  device_id     = netbox_device.d.id
  ip_address_id = netbox_ip_address.mgmt.id
}

resource "netbox_mac_address" "eth0" {
  mac_address         = "00:00:5E:00:53:20"
  device_interface_id = netbox_device_interface.eth[0].id
}

resource "netbox_device_interface_primary_mac_address" "eth0" {
  device_interface_id = netbox_device_interface.eth[0].id
  mac_address_id      = netbox_mac_address.eth0.id
}

resource "netbox_prefix" "p" {
  prefix  = "10.20.0.0/16"
  status  = "active"
  vrf_id  = netbox_vrf.v.id
  site_id = netbox_site.dc.id
}

resource "netbox_available_prefix" "child" {
  parent_prefix_id = netbox_prefix.p.id
  prefix_length    = 24
  status           = "active"
  vrf_id           = netbox_vrf.v.id
}

resource "netbox_available_ip_address" "next" {
  prefix_id = netbox_available_prefix.child.id
  status    = "active"
  vrf_id    = netbox_vrf.v.id
}

resource "netbox_vlan_group" "vg" {
  name       = "PFX-vg"
  vid_ranges = [{ start = 100, end = 199 }]
}

resource "netbox_available_vlan" "v" {
  name     = "PFX-vlan"
  group_id = netbox_vlan_group.vg.id
  status   = "active"
}

resource "netbox_rir" "rir" {
  name       = "PFX-rir"
  is_private = true
}

resource "netbox_asn_range" "range" {
  name   = "PFX-range"
  rir_id = netbox_rir.rir.id
  start  = 4200000000
  end    = 4200009999
}

resource "netbox_available_asn" "a" {
  asn_range_id = netbox_asn_range.range.id
}

resource "netbox_cluster_type" "ct" {
  name = "PFX-ctype"
}

resource "netbox_cluster" "c" {
  name            = "PFX-cluster"
  cluster_type_id = netbox_cluster_type.ct.id
  site_id         = netbox_site.dc.id
}

resource "netbox_virtual_machine" "vm" {
  name       = "PFX-vm"
  cluster_id = netbox_cluster.c.id
  memory_mb  = 2048
  vcpus      = 2
}

resource "netbox_virtual_machine_interface" "vmeth" {
  name               = "eth0"
  virtual_machine_id = netbox_virtual_machine.vm.id
}

resource "netbox_ip_address" "vmip6" {
  ip_address                   = "2001:db8::20/64"
  status                       = "active"
  vrf_id                       = netbox_vrf.v.id
  virtual_machine_interface_id = netbox_virtual_machine_interface.vmeth.id
}

resource "netbox_primary_ip" "vm6" {
  virtual_machine_id = netbox_virtual_machine.vm.id
  ip_address_id      = netbox_ip_address.vmip6.id
}

resource "netbox_virtual_disk" "root" {
  name               = "root"
  size_mb            = 10240
  virtual_machine_id = netbox_virtual_machine.vm.id
}

resource "netbox_circuit_provider" "cp" {
  name = "PFX-carrier"
}

resource "netbox_circuit_type" "ct" {
  name = "PFX-transit"
}

resource "netbox_circuit" "ci" {
  cid                 = "PFX-circuit"
  circuit_provider_id = netbox_circuit_provider.cp.id
  circuit_type_id     = netbox_circuit_type.ct.id
  status              = "active"
  commit_rate_kbps    = 10000
}

resource "netbox_circuit_termination" "a" {
  circuit_id = netbox_circuit.ci.id
  term_side  = "A"
  site_id    = netbox_site.dc.id
}

resource "netbox_service" "ssh" {
  name      = "ssh"
  device_id = netbox_device.d.id
  protocol  = "tcp"
  ports     = [22]
}

resource "netbox_user" "u" {
  username  = "PFX-user"
  password  = "Migrated-pass-1234"
  is_active = true
}

resource "netbox_device_rear_port" "rp" {
  device_id = netbox_device.d.id
  name      = "rear1"
  type      = "8p8c"
  positions = 1
}

resource "netbox_device_front_port" "fp" {
  device_id          = netbox_device.d.id
  name               = "front1"
  type               = "8p8c"
  rear_port_id       = netbox_device_rear_port.rp.id
  rear_port_position = 1
}

resource "netbox_device_rear_port" "rp2" {
  device_id = netbox_device.d.id
  name      = "rear2"
  type      = "8p8c"
  positions = 2
}

resource "netbox_device_front_port" "fp2" {
  device_id = netbox_device.d.id
  name      = "front2"
  type      = "8p8c"
  positions = 2
  rear_ports = [
    { position = 1, rear_port_id = netbox_device_rear_port.rp2.id, rear_port_position = 1 },
    { position = 2, rear_port_id = netbox_device_rear_port.rp2.id, rear_port_position = 2 },
  ]
}

resource "netbox_cable" "patch" {
  a_side = {
    object_type = "dcim.interface"
    ids         = [netbox_device_interface.eth[1].id]
  }
  b_side = {
    device_interface_ids = [netbox_device_interface.eth[2].id]
  }
  status = "connected"
}

resource "netbox_custom_field_choice_set" "colours" {
  name          = "PFX-colours"
  extra_choices = [{ value = "red", label = "Red" }, { value = "blue", label = "Blue" }]
}

resource "netbox_token" "ci" {
  user_id = netbox_user.u.id
}

resource "netbox_token" "chosen" {
  user_id = netbox_user.u.id
  token   = sha1("PFX-chosen")
}

# NetBox returns a token's secret only when creating it, so this fails to
# plan, or plans a change, if the migration loses either secret.
resource "terraform_data" "token_consumer" {
  input = [sha256(netbox_token.ci.token), sha256(netbox_token.chosen.token)]
}

resource "netbox_virtual_chassis" "vc" {
  name = "PFX-vc"
}

resource "netbox_device" "member" {
  name                     = "PFX-member"
  device_type_id           = netbox_device_type.dt.id
  role_id                  = netbox_device_role.r.id
  site_id                  = netbox_site.dc.id
  virtual_chassis_id       = netbox_virtual_chassis.vc.id
  virtual_chassis_position = 1
}

resource "netbox_virtual_chassis_master" "vc" {
  virtual_chassis_id = netbox_virtual_chassis.vc.id
  device_id          = netbox_device.member.id
}

data "netbox_site" "by_name" {
  name       = netbox_site.dc.name
  depends_on = [netbox_site.dc]
}

# 6.0.1's lookups, which this provider's netbox_device does not take, so the
# migration searches netbox_devices with NetBox's names for them.
data "netbox_device" "by_slugs" {
  site_slug   = netbox_site.dc.slug
  role_slug   = netbox_device_role.r.slug
  tenant_slug = netbox_tenant.t.slug
  depends_on  = [netbox_device.d, netbox_device.member]
}

data "netbox_devices" "at_site" {
  filters    = [{ name = "site_id", value = tostring(netbox_site.dc.id) }]
  depends_on = [netbox_device.d]
}

data "netbox_virtual_machines" "match" {
  filters = [{ name = "name", value = netbox_virtual_machine.vm.name }]

  lifecycle {
    postcondition {
      condition     = length(self.virtual_machines) == 1
      error_message = "found ${length(self.virtual_machines)}"
    }
  }

  depends_on = [netbox_virtual_machine.vm]
}

locals {
  nb_vm = data.netbox_virtual_machines.match.virtual_machines[0]
}

data "netbox_ip_address" "primary4" {
  id = netbox_ip_address.mgmt.id

  lifecycle {
    postcondition {
      condition     = self.ip_address != ""
      error_message = "no address on ${self.ip_address}"
    }
  }
}

output "site" {
  value = data.netbox_site.by_name.id
}

output "device_name" {
  value = data.netbox_devices.at_site.devices[0].name
}

output "device_by_slugs" {
  value = data.netbox_device.by_slugs.name
}

output "vm_memory" {
  value = local.nb_vm.memory_mb
}

output "address" {
  value = data.netbox_ip_address.primary4.ip_address
}

output "zone" {
  value = netbox_site.dc.timezone
}

output "allocated" {
  value = netbox_available_ip_address.next.ip_address
}
