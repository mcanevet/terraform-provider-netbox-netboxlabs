# A configuration for the community provider's 6.0 that
# TestAccMigrateFromEBreuninger applies, migrates with netbox-migrate, and
# then requires this provider to plan no changes for. PFX becomes a unique
# prefix for each run. 6.0 supports NetBox 4.6.8 to 4.6.10.
terraform {
  required_providers {
    netbox = {
      source  = "netboxlabs/netbox"
      version = ">= 0.1.0"
    }
  }
}

provider "netbox" {}

resource "netbox_tag" "edge" {
  name  = "PFX-edge"
  slug  = "PFX-edge"
  color = "ff5722"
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
  time_zone = "Europe/Amsterdam"
  tags      = [netbox_tag.edge.slug]
}

resource "netbox_manufacturer" "m" {
  name = "PFX-maker"
  slug = "pfx-maker"
}

resource "netbox_device_type" "dt" {
  model           = "PFX-model"
  manufacturer_id = netbox_manufacturer.m.id
  slug            = "pfx-model"
}

resource "netbox_device_role" "r" {
  name  = "PFX-role"
  color = "00ff00"
  slug  = "pfx-role"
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
  address              = "192.0.2.10/24"
  status               = "active"
  vrf_id               = netbox_vrf.v.id
  assigned_object_id   = netbox_device_interface.eth[0].id
  assigned_object_type = "dcim.interface"
}

resource "netbox_device_primary_ip4" "d4" {
  device_id      = netbox_device.d.id
  primary_ip4_id = netbox_ip_address.mgmt.id
}

resource "netbox_mac_address" "eth0" {
  mac_address          = "00:00:5E:00:53:20"
  assigned_object_id   = netbox_device_interface.eth[0].id
  assigned_object_type = "dcim.interface"
}

resource "netbox_device_interface_primary_mac_address" "eth0" {
  device_interface_id    = netbox_device_interface.eth[0].id
  primary_mac_address_id = netbox_mac_address.eth0.id
}

resource "netbox_prefix" "p" {
  prefix     = "10.20.0.0/16"
  status     = "active"
  vrf_id     = netbox_vrf.v.id
  scope_id   = netbox_site.dc.id
  scope_type = "dcim.site"
}

resource "netbox_prefix" "child" {
  status = "active"
  vrf_id = netbox_vrf.v.id
  allocate_from = {
    prefix        = netbox_prefix.p.id
    prefix_length = 24
  }
}

resource "netbox_ip_address" "next" {
  status = "active"
  vrf_id = netbox_vrf.v.id
  allocate_from = {
    prefix = netbox_prefix.child.id
  }
}

resource "netbox_vlan_group" "vg" {
  name       = "PFX-vg"
  vid_ranges = [[100, 199]]
  slug       = "pfx-vg"
}

resource "netbox_vlan" "v" {
  name   = "PFX-vlan"
  status = "active"
  allocate_from = {
    vlan_group = netbox_vlan_group.vg.id
  }
}

resource "netbox_rir" "rir" {
  name       = "PFX-rir"
  is_private = true
  slug       = "pfx-rir"
}

resource "netbox_asn_range" "range" {
  name   = "PFX-range"
  rir_id = netbox_rir.rir.id
  start  = 4200000000
  end    = 4200009999
  slug   = "pfx-range"
}

resource "netbox_asn" "a" {
  allocate_from = {
    asn_range = netbox_asn_range.range.id
  }
}

resource "netbox_cluster_type" "ct" {
  name = "PFX-ctype"
  slug = "pfx-ctype"
}

resource "netbox_cluster" "c" {
  name       = "PFX-cluster"
  type_id    = netbox_cluster_type.ct.id
  scope_id   = netbox_site.dc.id
  scope_type = "dcim.site"
}

resource "netbox_virtual_machine" "vm" {
  name       = "PFX-vm"
  cluster_id = netbox_cluster.c.id
  memory     = 2048
  vcpus      = 2
}

resource "netbox_virtual_machine_interface" "vmeth" {
  name               = "eth0"
  virtual_machine_id = netbox_virtual_machine.vm.id
}

resource "netbox_ip_address" "vmip6" {
  address              = "2001:db8::20/64"
  status               = "active"
  vrf_id               = netbox_vrf.v.id
  assigned_object_id   = netbox_virtual_machine_interface.vmeth.id
  assigned_object_type = "virtualization.vminterface"
}

resource "netbox_virtual_machine_primary_ip6" "vm6" {
  virtual_machine_id = netbox_virtual_machine.vm.id
  primary_ip6_id     = netbox_ip_address.vmip6.id
}

resource "netbox_virtual_disk" "root" {
  name               = "root"
  size               = 10240
  virtual_machine_id = netbox_virtual_machine.vm.id
}

resource "netbox_provider" "cp" {
  name = "PFX-carrier"
  slug = "pfx-carrier"
}

resource "netbox_circuit_type" "ct" {
  name = "PFX-transit"
  slug = "pfx-transit"
}

resource "netbox_circuit" "ci" {
  cid         = "PFX-circuit"
  provider_id = netbox_provider.cp.id
  type_id     = netbox_circuit_type.ct.id
  status      = "active"
  commit_rate = 10000
}

resource "netbox_circuit_termination" "a" {
  circuit_id       = netbox_circuit.ci.id
  term_side        = "A"
  termination_id   = netbox_site.dc.id
  termination_type = "dcim.site"
}

resource "netbox_service" "ssh" {
  name               = "ssh"
  parent_object_id   = netbox_device.d.id
  protocol           = "tcp"
  ports              = [22]
  parent_object_type = "dcim.device"
}

resource "netbox_user" "u" {
  username    = "PFX-user"
  password_wo = "Migrated-pass-1234"
  is_active   = true
}

resource "netbox_rear_port" "rp" {
  device_id = netbox_device.d.id
  name      = "rear1"
  type      = "8p8c"
  positions = 1
}

resource "netbox_front_port" "fp" {
  device_id = netbox_device.d.id
  name      = "front1"
  type      = "8p8c"
  rear_ports = [{
    position           = 1
    rear_port          = netbox_rear_port.rp.id
    rear_port_position = 1
  }]
}

resource "netbox_rear_port" "rp2" {
  device_id = netbox_device.d.id
  name      = "rear2"
  type      = "8p8c"
  positions = 2
}

resource "netbox_front_port" "fp2" {
  device_id = netbox_device.d.id
  name      = "front2"
  type      = "8p8c"
  positions = 2
  rear_ports = [
    { position = 1, rear_port = netbox_rear_port.rp2.id, rear_port_position = 1 },
    { position = 2, rear_port = netbox_rear_port.rp2.id, rear_port_position = 2 },
  ]
}

resource "netbox_cable" "patch" {
  a_terminations = [{ object_type = "dcim.interface", object_id = netbox_device_interface.eth[1].id }]
  b_terminations = [{ object_type = "dcim.interface", object_id = netbox_device_interface.eth[2].id }]
  status         = "connected"
}

resource "netbox_custom_field_choice_set" "colours" {
  name          = "PFX-colours"
  extra_choices = [["red", "Red"], ["blue", "Blue"]]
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
  name               = "PFX-member"
  device_type_id     = netbox_device_type.dt.id
  role_id            = netbox_device_role.r.id
  site_id            = netbox_site.dc.id
  virtual_chassis_id = netbox_virtual_chassis.vc.id
  vc_position        = 1
}

resource "netbox_virtual_chassis_master" "vc" {
  virtual_chassis_id = netbox_virtual_chassis.vc.id
  master_id          = netbox_device.member.id
}

data "netbox_site" "by_name" {
  name       = netbox_site.dc.name
  depends_on = [netbox_site.dc]
}

# 6.0.1's lookups, which this provider's netbox_device does not take, so the
# migration searches netbox_devices with NetBox's names for them.
data "netbox_devices" "by_slugs" {
  filters = {
    site   = [netbox_site.dc.slug]
    role   = [netbox_device_role.r.slug]
    tenant = [netbox_tenant.t.slug]
  }
  depends_on = [netbox_device.d, netbox_device.member]
}

data "netbox_devices" "at_site" {
  filters = {
    site_id = [tostring(netbox_site.dc.id)]
  }
  depends_on = [netbox_device.d]
}

data "netbox_virtual_machines" "match" {
  filters = {
    name = [netbox_virtual_machine.vm.name]
  }

  lifecycle {
    postcondition {
      condition     = length(self.results) == 1
      error_message = "found ${length(self.results)}"
    }
  }

  depends_on = [netbox_virtual_machine.vm]
}

locals {
  nb_vm = data.netbox_virtual_machines.match.results[0]
}

data "netbox_ip_address" "primary4" {
  id = netbox_ip_address.mgmt.id

  lifecycle {
    postcondition {
      condition     = self.address != ""
      error_message = "no address on ${self.address}"
    }
  }
}

output "site" {
  value = data.netbox_site.by_name.id
}

output "device_name" {
  value = data.netbox_devices.at_site.results[0].name
}

output "device_by_slugs" {
  value = one(data.netbox_devices.by_slugs.results).name
}

output "vm_memory" {
  value = local.nb_vm.memory
}

output "address" {
  value = data.netbox_ip_address.primary4.address
}

output "zone" {
  value = netbox_site.dc.time_zone
}

output "allocated" {
  value = netbox_ip_address.next.address
}
