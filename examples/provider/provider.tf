terraform {
  required_providers {
    netbox = {
      source  = "netboxlabs/netbox"
      version = ">= 0.1.0"
    }
  }
}

# server_url and api_token can also come from NETBOX_SERVER_URL and
# NETBOX_API_TOKEN.
provider "netbox" {
  server_url = "https://netbox.example.com"
  api_token  = var.netbox_api_token
}

variable "netbox_api_token" {
  type      = string
  sensitive = true
}
