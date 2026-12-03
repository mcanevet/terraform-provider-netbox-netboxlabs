resource "netbox_cluster_type" "dep_1" {
  name = "zzconformance0908"
  slug = "zzconformance0909"
}

resource "netbox_cluster" "subject" {
  name    = "zzconformance0906"
  type_id = netbox_cluster_type.dep_1.id
}
