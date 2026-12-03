package provider

import (
	"bytes"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"math/big"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"

	"github.com/hashicorp/terraform-plugin-testing/helper/resource"
	"github.com/hashicorp/terraform-plugin-testing/plancheck"
	"github.com/hashicorp/terraform-plugin-testing/tfjsonpath"
)

// The scenarios cover behaviour no single recorded fixture reaches: tags by
// name, list data sources, attachments and allocation. Each takes its own
// name prefix and VRF, so they can run against a NetBox other tests use.

func scenario(config string) string {
	return strings.ReplaceAll(config, "PFX", uniquePrefix())
}

func TestAccTagsByName(t *testing.T) {
	base := scenario(`
provider "netbox" {
  default_tags = ["PFX-default"]
}

resource "netbox_tag" "default" {
  name = "PFX-default"
  slug = "PFX-default"
}

resource "netbox_tag" "a" {
  name = "PFX-a"
  slug = "PFX-a"
}

data "netbox_site" "read" {
  id         = netbox_site.s.id
  depends_on = [netbox_site.s]
}
`)
	tagged := base + strings.ReplaceAll(`
resource "netbox_site" "s" {
  name       = "SITE"
  slug       = "SITE"
  tags       = [netbox_tag.a.name]
  depends_on = [netbox_tag.default]
}
`, "SITE", uniquePrefix())
	untagged := regexp.MustCompile(`\n  tags += \[netbox_tag.a.name\]`).ReplaceAllString(tagged, "")

	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				Config: tagged,
				Check: resource.ComposeAggregateTestCheckFunc(
					// The default tag is applied but not shown on the resource.
					resource.TestCheckResourceAttr("netbox_site.s", "tags.#", "1"),
					resource.TestCheckTypeSetElemAttrPair("netbox_site.s", "tags.*", "netbox_tag.a", "name"),
					resource.TestCheckResourceAttr("data.netbox_site.read", "tags.#", "2"),
					resource.TestCheckTypeSetElemAttrPair("data.netbox_site.read", "tags.*", "netbox_tag.default", "name"),
				),
			},
			{
				Config:            tagged,
				ResourceName:      "netbox_site.s",
				ImportState:       true,
				ImportStateVerify: true,
			},
			{
				Config: untagged,
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckNoResourceAttr("netbox_site.s", "tags.#"),
					resource.TestCheckResourceAttr("data.netbox_site.read", "tags.#", "1"),
					resource.TestCheckTypeSetElemAttrPair("data.netbox_site.read", "tags.*", "netbox_tag.default", "name"),
				),
			},
		},
	})
}

func TestAccListDataSources(t *testing.T) {
	// One object per page, so reading three exercises pagination.
	saved := pageSize
	pageSize = 1
	t.Cleanup(func() { pageSize = saved })

	config := scenario(`
resource "netbox_site" "a" {
  name = "PFX-a"
  slug = "PFX-a"
}

resource "netbox_site" "b" {
  name = "PFX-b"
  slug = "PFX-b"
}

resource "netbox_site" "c" {
  name = "PFX-c"
  slug = "PFX-c"
}

data "netbox_sites" "all" {
  filters    = { name__isw = ["PFX-"] }
  depends_on = [netbox_site.a, netbox_site.b, netbox_site.c]
}

data "netbox_sites" "two" {
  filters    = { name__isw = ["PFX-"] }
  limit      = 2
  depends_on = [netbox_site.a, netbox_site.b, netbox_site.c]
}

data "netbox_sites" "either" {
  filters    = { slug = ["PFX-a", "PFX-c"] }
  depends_on = [netbox_site.a, netbox_site.b, netbox_site.c]
}

data "netbox_sites" "none" {
  filters = { name = ["PFX-missing"] }
}
`)
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				Config: config,
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr("data.netbox_sites.all", "results.#", "3"),
					resource.TestCheckResourceAttrPair("data.netbox_sites.all", "results.0.id", "netbox_site.a", "id"),
					resource.TestCheckResourceAttrPair("data.netbox_sites.all", "results.2.name", "netbox_site.c", "name"),
					resource.TestCheckResourceAttr("data.netbox_sites.two", "results.#", "2"),
					resource.TestCheckResourceAttr("data.netbox_sites.either", "results.#", "2"),
					resource.TestCheckResourceAttrPair("data.netbox_sites.either", "results.1.id", "netbox_site.c", "id"),
					resource.TestCheckResourceAttr("data.netbox_sites.none", "results.#", "0"),
				),
			},
		},
	})
}

// TestAccListFilterChecked rejects a filter NetBox would ignore, which would
// otherwise return every object.
func TestAccListFilterChecked(t *testing.T) {
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{{
			Config: `
data "netbox_sites" "typo" {
  filters = { regin_id = ["1"] }
}
`,
			PlanOnly:    true,
			ExpectError: regexp.MustCompile(`does not filter by "regin_id"`),
		}},
	})
}

// pngFile writes a one-pixel PNG of the given colour and returns its SHA-256.
func pngFile(t *testing.T, name string, c color.RGBA) string {
	t.Helper()
	img := image.NewRGBA(image.Rect(0, 0, 1, 1))
	img.Set(0, 0, c)
	var buf bytes.Buffer
	if err := png.Encode(&buf, img); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(name, buf.Bytes(), 0o600); err != nil {
		t.Fatal(err)
	}
	sum := sha256.Sum256(buf.Bytes())
	return hex.EncodeToString(sum[:])
}

// TestAccFileUploads uploads a device type's front image, changes the file,
// clears it, and creates an image attachment, whose image is required.
func TestAccFileUploads(t *testing.T) {
	dir := t.TempDir()
	front, photo := filepath.Join(dir, "front.png"), filepath.Join(dir, "photo.png")
	var red, green, blue string
	withImage := strings.NewReplacer("FRONT", front, "PHOTO", photo).Replace(scenario(`
resource "netbox_manufacturer" "m" {
  name = "PFX-m"
  slug = "PFX-m"
}

resource "netbox_device_type" "t" {
  manufacturer_id = netbox_manufacturer.m.id
  model           = "PFX-t"
  slug            = "PFX-t"
  front_image     = "FRONT"
}

resource "netbox_site" "s" {
  name = "PFX-s"
  slug = "PFX-s"
}

resource "netbox_image_attachment" "a" {
  object_type = "dcim.site"
  object_id   = netbox_site.s.id
  name        = "PFX-photo"
  image       = "PHOTO"
}
`))
	withoutImage := regexp.MustCompile(`\n  front_image += "[^"]*"`).ReplaceAllString(withImage, "")
	pngURL := regexp.MustCompile(`^https?://.+\.png$`)

	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				PreConfig: func() {
					red = pngFile(t, front, color.RGBA{R: 255, A: 255})
					blue = pngFile(t, photo, color.RGBA{B: 255, A: 255})
				},
				Config: withImage,
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttrWith("netbox_device_type.t", "front_image_sha256", func(v string) error {
						if v != red {
							return fmt.Errorf("got %s, want %s", v, red)
						}
						return nil
					}),
					resource.TestMatchResourceAttr("netbox_device_type.t", "front_image_url", pngURL),
					resource.TestCheckNoResourceAttr("netbox_device_type.t", "rear_image_url"),
					resource.TestMatchResourceAttr("netbox_image_attachment.a", "image_url", pngURL),
					resource.TestCheckResourceAttrWith("netbox_image_attachment.a", "image_sha256", func(v string) error {
						if v != blue {
							return fmt.Errorf("got %s, want %s", v, blue)
						}
						return nil
					}),
					resource.TestCheckResourceAttr("netbox_image_attachment.a", "image_width", "1"),
				),
			},
			{
				// The same path with new contents is a new upload.
				PreConfig: func() { green = pngFile(t, front, color.RGBA{G: 255, A: 255}) },
				Config:    withImage,
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{
						plancheck.ExpectResourceAction("netbox_device_type.t", plancheck.ResourceActionUpdate),
						plancheck.ExpectUnknownValue("netbox_device_type.t", tfjsonpath.New("front_image_url")),
					},
				},
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttrWith("netbox_device_type.t", "front_image_sha256", func(v string) error {
						if v != green {
							return fmt.Errorf("got %s, want %s", v, green)
						}
						return nil
					}),
					resource.TestMatchResourceAttr("netbox_device_type.t", "front_image_url", pngURL),
				),
			},
			{
				Config: withoutImage,
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckNoResourceAttr("netbox_device_type.t", "front_image"),
					resource.TestCheckNoResourceAttr("netbox_device_type.t", "front_image_url"),
				),
			},
			{
				Config:                  withoutImage,
				ResourceName:            "netbox_image_attachment.a",
				ImportState:             true,
				ImportStateVerify:       true,
				ImportStateVerifyIgnore: []string{"image", "image_sha256"},
			},
		},
	})
}

func TestAccPrimaryIPAttachments(t *testing.T) {
	config := scenario(`
resource "netbox_vrf" "v" {
  name = "PFX-v"
}

resource "netbox_manufacturer" "m" {
  name = "PFX-m"
  slug = "PFX-m"
}

resource "netbox_device_type" "t" {
  manufacturer_id = netbox_manufacturer.m.id
  model           = "PFX-t"
  slug            = "PFX-t"
}

resource "netbox_device_role" "r" {
  name = "PFX-r"
  slug = "PFX-r"
}

resource "netbox_site" "s" {
  name = "PFX-s"
  slug = "PFX-s"
}

resource "netbox_device" "d" {
  name           = "PFX-d"
  device_type_id = netbox_device_type.t.id
  role_id        = netbox_device_role.r.id
  site_id        = netbox_site.s.id
}

resource "netbox_device_interface" "eth0" {
  device_id = netbox_device.d.id
  name      = "eth0"
  type      = "virtual"
}

resource "netbox_ip_address" "d4" {
  address              = "192.0.2.10/24"
  vrf_id               = netbox_vrf.v.id
  assigned_object_type = "dcim.interface"
  assigned_object_id   = netbox_device_interface.eth0.id
}

resource "netbox_ip_address" "d6" {
  address              = "2001:db8::10/64"
  vrf_id               = netbox_vrf.v.id
  assigned_object_type = "dcim.interface"
  assigned_object_id   = netbox_device_interface.eth0.id
}

resource "netbox_device_primary_ip4" "d" {
  device_id      = netbox_device.d.id
  primary_ip4_id = netbox_ip_address.d4.id
}

resource "netbox_device_primary_ip6" "d" {
  device_id      = netbox_device.d.id
  primary_ip6_id = netbox_ip_address.d6.id
}

resource "netbox_cluster_type" "ct" {
  name = "PFX-ct"
  slug = "PFX-ct"
}

resource "netbox_cluster" "c" {
  name    = "PFX-c"
  type_id = netbox_cluster_type.ct.id
}

resource "netbox_virtual_machine" "vm" {
  name       = "PFX-vm"
  cluster_id = netbox_cluster.c.id
}

resource "netbox_virtual_machine_interface" "vm0" {
  virtual_machine_id = netbox_virtual_machine.vm.id
  name               = "eth0"
}

resource "netbox_ip_address" "vm4" {
  address              = "192.0.2.20/24"
  vrf_id               = netbox_vrf.v.id
  assigned_object_type = "virtualization.vminterface"
  assigned_object_id   = netbox_virtual_machine_interface.vm0.id
}

resource "netbox_virtual_machine_primary_ip4" "vm" {
  virtual_machine_id = netbox_virtual_machine.vm.id
  primary_ip4_id     = netbox_ip_address.vm4.id
}

resource "netbox_mac_address" "eth0" {
  mac_address          = "00:00:5E:00:53:01"
  assigned_object_type = "dcim.interface"
  assigned_object_id   = netbox_device_interface.eth0.id
}

resource "netbox_device_interface_primary_mac_address" "eth0" {
  device_interface_id    = netbox_device_interface.eth0.id
  primary_mac_address_id = netbox_mac_address.eth0.id
}

resource "netbox_mac_address" "vm0" {
  mac_address          = "00:00:5E:00:53:02"
  assigned_object_type = "virtualization.vminterface"
  assigned_object_id   = netbox_virtual_machine_interface.vm0.id
}

resource "netbox_virtual_machine_interface_primary_mac_address" "vm0" {
  virtual_machine_interface_id = netbox_virtual_machine_interface.vm0.id
  primary_mac_address_id       = netbox_mac_address.vm0.id
}

data "netbox_device" "read" {
  id         = netbox_device.d.id
  depends_on = [netbox_device_primary_ip4.d, netbox_device_primary_ip6.d]
}

data "netbox_virtual_machine" "read" {
  id         = netbox_virtual_machine.vm.id
  depends_on = [netbox_virtual_machine_primary_ip4.vm]
}

data "netbox_device_interface" "read" {
  id         = netbox_device_interface.eth0.id
  depends_on = [netbox_device_interface_primary_mac_address.eth0]
}

data "netbox_virtual_machine_interface" "read" {
  id         = netbox_virtual_machine_interface.vm0.id
  depends_on = [netbox_virtual_machine_interface_primary_mac_address.vm0]
}
`)
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				Config: config,
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttrPair("netbox_device_primary_ip4.d", "id", "netbox_device.d", "id"),
					resource.TestCheckResourceAttrPair("data.netbox_device.read", "primary_ip4_id", "netbox_ip_address.d4", "id"),
					resource.TestCheckResourceAttrPair("data.netbox_device.read", "primary_ip6_id", "netbox_ip_address.d6", "id"),
					resource.TestCheckResourceAttrPair("data.netbox_virtual_machine.read", "primary_ip4_id", "netbox_ip_address.vm4", "id"),
					resource.TestCheckResourceAttrPair("data.netbox_device_interface.read", "primary_mac_address_id", "netbox_mac_address.eth0", "id"),
					resource.TestCheckResourceAttrPair("data.netbox_virtual_machine_interface.read", "primary_mac_address_id", "netbox_mac_address.vm0", "id"),
				),
			},
			{
				// The parent's own plan must not try to undo the attachment.
				Config: config,
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{plancheck.ExpectEmptyPlan()},
				},
			},
			{
				Config:            config,
				ResourceName:      "netbox_device_primary_ip4.d",
				ImportState:       true,
				ImportStateVerify: true,
			},
			{
				Config:            config,
				ResourceName:      "netbox_device_interface_primary_mac_address.eth0",
				ImportState:       true,
				ImportStateVerify: true,
			},
		},
	})
}

func TestAccVirtualChassisMaster(t *testing.T) {
	base := scenario(`
resource "netbox_manufacturer" "m" {
  name = "PFX-m"
  slug = "PFX-m"
}

resource "netbox_device_type" "t" {
  manufacturer_id = netbox_manufacturer.m.id
  model           = "PFX-t"
  slug            = "PFX-t"
}

resource "netbox_device_role" "r" {
  name = "PFX-r"
  slug = "PFX-r"
}

resource "netbox_site" "s" {
  name = "PFX-s"
  slug = "PFX-s"
}

resource "netbox_virtual_chassis" "vc" {
  name = "PFX-vc"
}

resource "netbox_device" "sw" {
  count              = 2
  name               = "PFX-sw${count.index}"
  device_type_id     = netbox_device_type.t.id
  role_id            = netbox_device_role.r.id
  site_id            = netbox_site.s.id
  virtual_chassis_id = netbox_virtual_chassis.vc.id
  vc_position        = count.index + 1
}

resource "netbox_virtual_chassis_master" "vc" {
  virtual_chassis_id = netbox_virtual_chassis.vc.id
  master_id          = netbox_device.sw[MASTER].id
}

data "netbox_virtual_chassis" "read" {
  id         = netbox_virtual_chassis.vc.id
  depends_on = [netbox_virtual_chassis_master.vc]
}
`)
	config := func(master string) string { return strings.ReplaceAll(base, "MASTER", master) }
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				Config: config("0"),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttrPair("netbox_virtual_chassis_master.vc", "id", "netbox_virtual_chassis.vc", "id"),
					resource.TestCheckResourceAttrPair("data.netbox_virtual_chassis.read", "master_id", "netbox_device.sw.0", "id"),
				),
			},
			{
				// Neither the chassis nor its members may try to undo the attachment.
				Config: config("0"),
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{plancheck.ExpectEmptyPlan()},
				},
			},
			{
				Config: config("1"),
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{
						plancheck.ExpectResourceAction("netbox_virtual_chassis_master.vc", plancheck.ResourceActionUpdate),
					},
				},
				Check: resource.TestCheckResourceAttrPair("data.netbox_virtual_chassis.read", "master_id", "netbox_device.sw.1", "id"),
			},
			{
				Config:            config("1"),
				ResourceName:      "netbox_virtual_chassis_master.vc",
				ImportState:       true,
				ImportStateVerify: true,
			},
		},
	})
}

func TestAccAllocation(t *testing.T) {
	// A block of ten in the private 32-bit ASN space, 4200000000-4294967294.
	start, err := rand.Int(rand.Reader, big.NewInt(9_000_000))
	if err != nil {
		t.Fatal(err)
	}
	asnStart := 4_200_000_000 + start.Int64()*10
	common := scenario(fmt.Sprintf(`
resource "netbox_vrf" "v" {
  name = "PFX-v"
}

resource "netbox_prefix" "p" {
  prefix = "10.0.0.0/24"
  vrf_id = netbox_vrf.v.id
}

resource "netbox_ip_range" "r" {
  start_address = "10.0.1.10/24"
  end_address   = "10.0.1.20/24"
  vrf_id        = netbox_vrf.v.id
}

resource "netbox_ip_address" "b" {
  allocate_from = { prefix = netbox_prefix.p.id, prefix_length = 32 }
  depends_on    = [netbox_ip_address.a]
}

resource "netbox_ip_address" "c" {
  allocate_from = { ip_range = netbox_ip_range.r.id }
}

resource "netbox_prefix" "child" {
  allocate_from = { prefix = netbox_prefix.p.id, prefix_length = 28 }
}

resource "netbox_vlan_group" "g" {
  name = "PFX-g"
  slug = "PFX-g"
}

resource "netbox_vlan" "v" {
  name          = "PFX-vlan"
  allocate_from = { vlan_group = netbox_vlan_group.g.id }
}

resource "netbox_rir" "rir" {
  name = "PFX-rir"
  slug = "PFX-rir"
}

resource "netbox_asn_range" "ar" {
  name   = "PFX-ar"
  slug   = "PFX-ar"
  rir_id = netbox_rir.rir.id
  start  = %d
  end    = %d
}

resource "netbox_asn" "asn" {
  allocate_from = { asn_range = netbox_asn_range.ar.id }
}
`, asnStart, asnStart+9))
	first := common + `
resource "netbox_ip_address" "a" {
  allocate_from = { prefix = netbox_prefix.p.id }
  description   = "first"
}
`
	described := strings.Replace(first, `"first"`, `"first, renamed"`, 1)
	reallocated := strings.Replace(described, "allocate_from = { prefix = netbox_prefix.p.id }",
		"allocate_from = { prefix = netbox_prefix.p.id, prefix_length = 25 }", 1)

	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				Config: first,
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr("netbox_ip_address.a", "address", "10.0.0.1/24"),
					resource.TestCheckResourceAttrPair("netbox_ip_address.a", "vrf_id", "netbox_vrf.v", "id"),
					resource.TestCheckResourceAttr("netbox_ip_address.b", "address", "10.0.0.2/32"),
					resource.TestCheckResourceAttr("netbox_ip_address.c", "address", "10.0.1.10/24"),
					resource.TestCheckResourceAttr("netbox_prefix.child", "prefix", "10.0.0.0/28"),
					resource.TestCheckResourceAttrPair("netbox_prefix.child", "vrf_id", "netbox_vrf.v", "id"),
					resource.TestCheckResourceAttr("netbox_vlan.v", "vid", "1"),
					resource.TestCheckResourceAttrPair("netbox_vlan.v", "group_id", "netbox_vlan_group.g", "id"),
					resource.TestCheckResourceAttr("netbox_asn.asn", "asn", fmt.Sprint(asnStart)),
					resource.TestCheckResourceAttrPair("netbox_asn.asn", "rir_id", "netbox_rir.rir", "id"),
				),
			},
			{
				Config:                  first,
				ResourceName:            "netbox_ip_address.a",
				ImportState:             true,
				ImportStateVerify:       true,
				ImportStateVerifyIgnore: []string{"allocate_from"},
			},
			{
				// Other changes leave the allocation alone.
				Config: described,
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{
						plancheck.ExpectResourceAction("netbox_ip_address.a", plancheck.ResourceActionUpdate),
					},
				},
				Check: resource.TestCheckResourceAttr("netbox_ip_address.a", "address", "10.0.0.1/24"),
			},
			{
				// A different allocation is a new object.
				Config: reallocated,
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{
						plancheck.ExpectResourceAction("netbox_ip_address.a", plancheck.ResourceActionReplace),
					},
				},
				Check: resource.TestCheckResourceAttr("netbox_ip_address.a", "address", "10.0.0.1/25"),
			},
		},
	})
}

// TestAccAllocationAdoption imports an address that was allocated earlier into
// a configuration that allocates it: the address must be kept, not replaced.
func TestAccAllocationAdoption(t *testing.T) {
	pool := scenario(`
resource "netbox_vrf" "v" {
  name = "PFX-v"
}

resource "netbox_prefix" "p" {
  prefix = "10.0.0.0/24"
  vrf_id = netbox_vrf.v.id
}
`)
	allocated := `
resource "netbox_ip_address" "a" {
  allocate_from = { prefix = netbox_prefix.p.id }
}
`
	forgotten := `
removed {
  from = netbox_ip_address.a
  lifecycle {
    destroy = false
  }
}
`
	imported := `
data "netbox_ip_addresses" "found" {
  filters = { vrf_id = [netbox_vrf.v.id], address = ["10.0.0.1/24"] }
}

import {
  to = netbox_ip_address.a
  id = data.netbox_ip_addresses.found.results[0].id
}
`
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{Config: pool + allocated, Check: resource.TestCheckResourceAttr("netbox_ip_address.a", "address", "10.0.0.1/24")},
			{Config: pool + forgotten},
			{
				Config: pool + allocated + imported,
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{
						plancheck.ExpectResourceAction("netbox_ip_address.a", plancheck.ResourceActionUpdate),
					},
				},
				Check: resource.TestCheckResourceAttr("netbox_ip_address.a", "address", "10.0.0.1/24"),
			},
		},
	})
}

func TestAccAllocationExhausted(t *testing.T) {
	config := scenario(`
resource "netbox_vrf" "v" {
  name = "PFX-v"
}

resource "netbox_prefix" "p" {
  prefix = "10.0.0.0/30"
  vrf_id = netbox_vrf.v.id
}

resource "netbox_ip_address" "ip" {
  count         = 3
  allocate_from = { prefix = netbox_prefix.p.id }
}
`)
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{{
			Config:      config,
			ExpectError: regexp.MustCompile(`Nothing left to allocate`),
		}},
	})
}

func TestAccAllocationConflicts(t *testing.T) {
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{{
			Config: `
resource "netbox_ip_address" "ip" {
  address       = "10.9.9.9/24"
  allocate_from = { prefix = 1 }
}
`,
			PlanOnly:    true,
			ExpectError: regexp.MustCompile(`Set address or allocate_from, not both`),
		}},
	})
}

// TestAccGenericForeignKeyHalves sets an IP address's assigned object type
// without its ID, which NetBox refuses, so the plan must refuse it first.
func TestAccGenericForeignKeyHalves(t *testing.T) {
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{{
			Config: `
resource "netbox_ip_address" "ip" {
  address              = "10.9.9.10/24"
  assigned_object_type = "dcim.interface"
}
`,
			PlanOnly:    true,
			ExpectError: regexp.MustCompile(`NetBox takes assigned_object_type only together with\s+assigned_object_id`),
		}},
	})
}

// TestAccServicePorts writes a service the way NetBox's API did before port
// mappings, with ports and protocol, and changes its ports: NetBox fills
// port_mappings again from them, so the plan must not promise the old value.
func TestAccServicePorts(t *testing.T) {
	if netboxSeries(t) == "4.6" {
		t.Skip("port_mappings is NetBox 4.7's; a 4.6 service takes ports and protocol, which its fixture covers")
	}
	pfx := uniquePrefix()
	config := func(ports string) string {
		return strings.ReplaceAll(`
resource "netbox_manufacturer" "m" {
  name = "PFX-m"
  slug = "PFX-m"
}

resource "netbox_device_type" "t" {
  manufacturer_id = netbox_manufacturer.m.id
  model           = "PFX-t"
  slug            = "PFX-t"
}

resource "netbox_device_role" "r" {
  name = "PFX-r"
  slug = "PFX-r"
}

resource "netbox_site" "s" {
  name = "PFX-s"
  slug = "PFX-s"
}

resource "netbox_device" "d" {
  device_type_id = netbox_device_type.t.id
  role_id        = netbox_device_role.r.id
  site_id        = netbox_site.s.id
}

resource "netbox_service" "ssh" {
  name               = "ssh"
  parent_object_type = "dcim.device"
  parent_object_id   = netbox_device.d.id
  protocol           = "tcp"
  ports              = `+ports+`
}
`, "PFX", pfx)
	}
	address := "netbox_service.ssh"
	// With neither port_mappings nor the ports NetBox fills it from, NetBox
	// refuses the service; the plan says so first.
	bare := strings.Replace(config("[22]"), "  protocol           = \"tcp\"\n  ports              = [22]\n", "", 1)
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				Config:      bare,
				PlanOnly:    true,
				ExpectError: regexp.MustCompile(`refuses a service without port_mappings`),
			},
			{
				Config: config("[22]"),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr(address, "port_mappings.#", "1"),
					resource.TestCheckResourceAttr(address, "port_mappings.0", "tcp/22"),
				),
			},
			{
				Config: config("[22, 2222]"),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr(address, "port_mappings.#", "2"),
					resource.TestCheckTypeSetElemAttr(address, "port_mappings.*", "tcp/2222"),
				),
			},
		},
	})
}
