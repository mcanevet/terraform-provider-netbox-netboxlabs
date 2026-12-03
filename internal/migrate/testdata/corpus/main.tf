# A configuration for the community provider that TestAccMigrateFromEBreuninger
# applies, migrates with netbox-migrate, and then requires this provider to
# plan no changes for. PFX becomes a unique prefix for each run.
terraform {
  required_providers {
    netbox = {
      source  = "e-breuninger/netbox"
      version = "5.8.0"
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
  tags      = [netbox_tag.edge.name]
}

resource "netbox_manufacturer" "m" {
  name = "PFX-maker"
  slug = "PFX-maker"
}

resource "netbox_device_type" "dt" {
  model           = "PFX-model"
  slug            = "PFX-model"
  manufacturer_id = netbox_manufacturer.m.id
}

resource "netbox_device_role" "r" {
  name      = "PFX-role"
  slug      = "PFX-role"
  color_hex = "00ff00"
}

resource "netbox_device" "d" {
  name           = "PFX-device"
  device_type_id = netbox_device_type.dt.id
  role_id        = netbox_device_role.r.id
  site_id        = netbox_site.dc.id
  tenant_id      = netbox_tenant.t.id
  status         = "active"
  tags           = [netbox_tag.edge.name]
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

resource "netbox_device_primary_ip" "p4" {
  device_id     = netbox_device.d.id
  ip_address_id = netbox_ip_address.mgmt.id
}

resource "netbox_prefix" "p" {
  prefix  = "10.10.0.0/16"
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
  slug       = "PFX-vg"
  vid_ranges = [[100, 199]]
}

resource "netbox_available_vlan" "v" {
  name     = "PFX-vlan"
  group_id = netbox_vlan_group.vg.id
  status   = "active"
}

resource "netbox_cluster_type" "ct" {
  name = "PFX-ctype"
  slug = "PFX-ctype"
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

resource "netbox_interface" "vmeth" {
  name               = "eth0"
  virtual_machine_id = netbox_virtual_machine.vm.id
}

resource "netbox_ip_address" "vmip" {
  ip_address                   = "192.0.2.20/24"
  status                       = "active"
  vrf_id                       = netbox_vrf.v.id
  virtual_machine_interface_id = netbox_interface.vmeth.id
}

resource "netbox_primary_ip" "vm4" {
  virtual_machine_id = netbox_virtual_machine.vm.id
  ip_address_id      = netbox_ip_address.vmip.id
}

resource "netbox_mac_address" "eth0" {
  mac_address         = "00:00:5E:00:53:10"
  device_interface_id = netbox_device_interface.eth[0].id
}

resource "netbox_device_interface_primary_mac_address" "eth0" {
  interface_id   = netbox_device_interface.eth[0].id
  mac_address_id = netbox_mac_address.eth0.id
}

resource "netbox_mac_address" "vmeth" {
  mac_address                  = "00:00:5E:00:53:11"
  virtual_machine_interface_id = netbox_interface.vmeth.id
}

resource "netbox_virtual_machine_interface_primary_mac_address" "vmeth" {
  interface_id   = netbox_interface.vmeth.id
  mac_address_id = netbox_mac_address.vmeth.id
}

resource "netbox_virtual_disk" "root" {
  name               = "root"
  size_mb            = 10240
  virtual_machine_id = netbox_virtual_machine.vm.id
}

resource "netbox_circuit_provider" "cp" {
  name = "PFX-carrier"
  slug = "PFX-carrier"
}

resource "netbox_circuit_type" "ct" {
  name = "PFX-transit"
  slug = "PFX-transit"
}

resource "netbox_circuit" "ci" {
  cid         = "PFX-circuit"
  provider_id = netbox_circuit_provider.cp.id
  type_id     = netbox_circuit_type.ct.id
  status      = "active"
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

resource "netbox_contact_group" "cg" {
  name = "PFX-cgroup"
}

resource "netbox_contact" "ops" {
  name     = "PFX-ops"
  group_id = netbox_contact_group.cg.id
}

resource "netbox_user" "u" {
  username = "PFX-user"
  password = "Migrated-pass-1234"
  active   = true
}

resource "netbox_webhook" "w" {
  name        = "PFX-hook"
  payload_url = "https://example.invalid/hook"
}

resource "netbox_rack_role" "rr" {
  name      = "PFX-rrole"
  slug      = "PFX-rrole"
  color_hex = "0000ff"
}

resource "netbox_rack" "rk" {
  name     = "PFX-rack"
  site_id  = netbox_site.dc.id
  status   = "active"
  role_id  = netbox_rack_role.rr.id
  width    = 19
  u_height = 42
}

resource "netbox_vpn_tunnel_group" "tg" {
  name = "PFX-tgroup"
  slug = "PFX-tgroup"
}

resource "netbox_vpn_tunnel" "tu" {
  name            = "PFX-tunnel"
  encapsulation   = "gre"
  status          = "active"
  tunnel_group_id = netbox_vpn_tunnel_group.tg.id
}

# Front and rear ports are left out: version 5.8.0 sends NetBox 4.6's
# rear_port fields, which NetBox 4.7 ignores, so the front port it creates has
# no rear port, and this provider's first plan restores the mapping.
resource "netbox_cable" "patch" {
  a_termination {
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.eth[1].id
  }
  b_termination {
    object_type = "dcim.interface"
    object_id   = netbox_device_interface.eth[2].id
  }
  status = "connected"
}

resource "netbox_custom_field" "owner" {
  name          = "PFXowner"
  type          = "text"
  content_types = ["dcim.site"]
}

resource "netbox_device_role" "minimal" {
  name      = "PFX-minimal-role"
  color_hex = "123456"
}

resource "netbox_device_type" "minimal" {
  model           = "PFX Minimal Model"
  manufacturer_id = netbox_manufacturer.m.id
}

resource "netbox_ipam_role" "role" {
  name = "PFX-iprole"
  slug = "PFX-iprole"
}

data "netbox_site" "by_name" {
  name       = netbox_site.dc.name
  depends_on = [netbox_site.dc]
}

data "netbox_devices" "at_site" {
  filter {
    name  = "site_id"
    value = netbox_site.dc.id
  }
  depends_on = [netbox_device.d]
}

output "site" {
  value = data.netbox_site.by_name.id
}

output "device_name" {
  value = data.netbox_devices.at_site.devices[0].name
}

output "zone" {
  value = netbox_site.dc.timezone
}

output "allocated" {
  value = netbox_available_ip_address.next.ip_address
}
