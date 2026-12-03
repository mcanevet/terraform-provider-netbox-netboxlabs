data "netbox_jobs" "example" {
  filters = {
    job_id__ic = ["example"]
  }
}
