# Written by netbox-migrate. These resources have different type names in this
# provider, so their state moves across to the new names. Keep the file until
# every workspace using this configuration has applied it.

moved {
  from = netbox_available_asn.a
  to   = netbox_asn.a
}

moved {
  from = netbox_available_ip_address.next
  to   = netbox_ip_address.next
}

moved {
  from = netbox_available_prefix.child
  to   = netbox_prefix.child
}

moved {
  from = netbox_available_vlan.v
  to   = netbox_vlan.v
}

moved {
  from = netbox_circuit_provider.cp
  to   = netbox_provider.cp
}

moved {
  from = netbox_device_front_port.fp
  to   = netbox_front_port.fp
}

moved {
  from = netbox_device_front_port.fp2
  to   = netbox_front_port.fp2
}

moved {
  from = netbox_device_rear_port.rp
  to   = netbox_rear_port.rp
}

moved {
  from = netbox_device_rear_port.rp2
  to   = netbox_rear_port.rp2
}

moved {
  from = netbox_primary_ip.d4
  to   = netbox_device_primary_ip4.d4
}

moved {
  from = netbox_primary_ip.vm6
  to   = netbox_virtual_machine_primary_ip6.vm6
}
