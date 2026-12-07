// Package provider exposes the NetBox provider for programs that serve it
// in-process, such as Crossplane providers built with upjet, which cannot
// import internal/provider.
package provider

import (
	fwprovider "github.com/hashicorp/terraform-plugin-framework/provider"

	netbox "github.com/netboxlabs/terraform-provider-netbox/internal/provider"
)

// New returns a constructor for the NetBox provider, as passed to
// providerserver.
func New(version string) func() fwprovider.Provider {
	return netbox.New(version)
}
