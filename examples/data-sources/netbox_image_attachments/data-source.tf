data "netbox_image_attachments" "example" {
  filters = {
    q = ["example"]
  }
}
