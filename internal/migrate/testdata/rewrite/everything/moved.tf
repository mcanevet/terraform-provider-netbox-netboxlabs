# Written by netbox-migrate. These resources have different type names in this
# provider, so their state moves across to the new names. Keep the file until
# every workspace using this configuration has applied it.

moved {
  from = netbox_available_ip_address.next
  to   = netbox_ip_address.next
}

moved {
  from = netbox_device_front_port.f
  to   = netbox_front_port.f
}

moved {
  from = netbox_device_primary_ip.v6
  to   = netbox_device_primary_ip6.v6
}
