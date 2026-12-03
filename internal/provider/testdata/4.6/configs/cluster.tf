resource "netbox_cluster_type" "dep_1" {
  name = "zzconformance0891"
  slug = "zzconformance0892"
}

resource "netbox_cluster" "subject" {
  name    = "zzconformance0889"
  type_id = netbox_cluster_type.dep_1.id
}
