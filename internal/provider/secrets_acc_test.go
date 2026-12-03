package provider

import (
	"context"
	"fmt"
	"net/url"
	"os"
	"testing"

	"github.com/hashicorp/terraform-plugin-testing/helper/resource"
	"github.com/hashicorp/terraform-plugin-testing/plancheck"
	"github.com/hashicorp/terraform-plugin-testing/terraform"

	"github.com/netboxlabs/terraform-provider-netbox/internal/client"
)

// testClient talks to the acceptance tests' NetBox directly, to check what a
// write-only value did, which Terraform's state cannot show.
func testClient(t *testing.T) *client.Client {
	t.Helper()
	c, err := client.New(client.Options{ServerURL: os.Getenv("NETBOX_SERVER_URL"), Token: os.Getenv("NETBOX_API_TOKEN")})
	if err != nil {
		t.Fatal(err)
	}
	return c
}

// TestAccTokenPlaintext creates a token and checks the plaintext NetBox
// returns once is kept through refreshes, by authenticating with it.
func TestAccTokenPlaintext(t *testing.T) {
	skipForNetBoxBug(t, netboxVersion(t))
	name := uniquePrefix()
	config := fmt.Sprintf(`
resource "netbox_user" "u" {
  username    = %q
  password_wo = "Token-owner-1234"
}

resource "netbox_token" "t" {
  user_id = netbox_user.u.id
}
`, name)
	// A v2 token authenticates as nbt_<key>.<token>: NetBox returns the
	// public key and the secret half separately.
	authenticates := func(s *terraform.State) error {
		rs, ok := s.RootModule().Resources["netbox_token.t"]
		if !ok || rs.Primary.Attributes["token"] == "" {
			return fmt.Errorf("netbox_token.t has no token in its state")
		}
		credential := "nbt_" + rs.Primary.Attributes["key"] + "." + rs.Primary.Attributes["token"]
		c, err := client.New(client.Options{ServerURL: os.Getenv("NETBOX_SERVER_URL"), Token: credential})
		if err != nil {
			return err
		}
		if _, err := c.Do(context.Background(), "GET", "users/tokens/", nil, nil); err != nil {
			return fmt.Errorf("authenticating with the stored token: %w", err)
		}
		return nil
	}
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{Config: config, Check: authenticates},
			{RefreshState: true, Check: authenticates},
			{Config: config, PlanOnly: true},
		},
	})
}

// TestAccTokenVersionKept imports a v1 token, as every token created before
// NetBox 4.5 now is, with a configuration that leaves version unset. NetBox
// refuses to change a token's version, so the plan must keep it; setting
// version = 2 replaces the token.
func TestAccTokenVersionKept(t *testing.T) {
	skipForNetBoxBug(t, netboxVersion(t))
	name := uniquePrefix()
	user := fmt.Sprintf(`
resource "netbox_user" "u" {
  username    = %q
  password_wo = "Token-owner-1234"
}
`, name)
	token := func(version string) string {
		return user + fmt.Sprintf(`
resource "netbox_token" "t" {
  user_id     = netbox_user.u.id
  description = %q
%s}
`, name, version)
	}
	var id string
	createV1 := func() {
		c := testClient(t)
		users, err := c.Do(context.Background(), "GET", "users/users/", url.Values{"username": {name}}, nil)
		if err != nil {
			t.Fatal(err)
		}
		results, _ := objectField(users, "results").([]any)
		if len(results) != 1 {
			t.Fatalf("found %d users named %s", len(results), name)
		}
		out, err := c.Do(context.Background(), "POST", "users/tokens/", nil,
			map[string]any{"user": objectField(results[0], "id"), "version": 1, "description": name})
		if err != nil {
			t.Fatal(err)
		}
		id = fmt.Sprint(objectField(out, "id"))
	}
	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{Config: user},
			{
				PreConfig:          createV1,
				Config:             token(""),
				ResourceName:       "netbox_token.t",
				ImportState:        true,
				ImportStateIdFunc:  func(*terraform.State) (string, error) { return id, nil },
				ImportStatePersist: true,
			},
			{Config: token(""), PlanOnly: true},
			{
				Config: token("  version     = 2\n"),
				ConfigPlanChecks: resource.ConfigPlanChecks{
					PreApply: []plancheck.PlanCheck{
						plancheck.ExpectResourceAction("netbox_token.t", plancheck.ResourceActionReplace),
					},
				},
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr("netbox_token.t", "version", "2"),
					resource.TestCheckResourceAttrSet("netbox_token.t", "token"),
				),
			},
		},
	})
}

// TestAccSecrets covers both shapes of secret: netbox_user's write-only
// password, and a readable secret used plainly and through its write-only
// alternative.
func TestAccSecrets(t *testing.T) {
	name := uniquePrefix()
	user := func(password string, version int) string {
		return fmt.Sprintf(`
resource "netbox_user" "u" {
  username            = %q
  password_wo         = %q
  password_wo_version = %d
}
`, name, password, version)
	}
	// NetBox issues a token to whoever knows the password, which is the only
	// way to see that a write-only password arrived.
	canLogIn := func(password string) resource.TestCheckFunc {
		return func(*terraform.State) error {
			_, err := testClient(t).Do(context.Background(), "POST", "users/tokens/provision/", nil,
				map[string]any{"username": name, "password": password})
			if err != nil {
				return fmt.Errorf("logging in as %s with the configured password: %w", name, err)
			}
			return nil
		}
	}
	ike := func(body string) string {
		return fmt.Sprintf("\nresource \"netbox_ike_policy\" \"p\" {\n  name    = %q\n  version = 2\n%s}\n", name, body)
	}
	// netboxHolds checks the key NetBox stores, which the state may not show.
	netboxHolds := func(want string) resource.TestCheckFunc {
		return func(s *terraform.State) error {
			rs, ok := s.RootModule().Resources["netbox_ike_policy.p"]
			if !ok {
				return fmt.Errorf("netbox_ike_policy.p is not in the state")
			}
			out, err := testClient(t).Do(context.Background(), "GET", "vpn/ike-policies/"+rs.Primary.ID+"/", nil, nil)
			if err != nil {
				return err
			}
			if got := objectField(out, "preshared_key"); got != want {
				return fmt.Errorf("NetBox holds preshared_key = %v, want %q", got, want)
			}
			return nil
		}
	}

	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: testProviders,
		Steps: []resource.TestStep{
			{
				Config: user("First-pass-1234", 1),
				Check: resource.ComposeAggregateTestCheckFunc(
					canLogIn("First-pass-1234"),
					resource.TestCheckNoResourceAttr("netbox_user.u", "password_wo"),
				),
			},
			// A new password alone plans nothing; the version sends it.
			{Config: user("Second-pass-1234", 1), PlanOnly: true},
			{Config: user("Second-pass-1234", 2), Check: canLogIn("Second-pass-1234")},

			{
				Config: ike("  preshared_key = \"plain-1\"\n"),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr("netbox_ike_policy.p", "preshared_key", "plain-1"),
					netboxHolds("plain-1"),
				),
			},
			// Moving to the write-only alternative takes the secret out of
			// state, and a refresh does not bring it back.
			{
				Config: ike("  preshared_key_wo         = \"wo-1\"\n  preshared_key_wo_version = 1\n"),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckNoResourceAttr("netbox_ike_policy.p", "preshared_key"),
					resource.TestCheckNoResourceAttr("netbox_ike_policy.p", "preshared_key_wo"),
					netboxHolds("wo-1"),
				),
			},
			{Config: ike("  preshared_key_wo         = \"wo-1\"\n  preshared_key_wo_version = 1\n"), PlanOnly: true},
			{Config: ike("  preshared_key_wo         = \"wo-2\"\n  preshared_key_wo_version = 1\n"), PlanOnly: true},
			{
				Config: ike("  preshared_key_wo         = \"wo-2\"\n  preshared_key_wo_version = 2\n"),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckNoResourceAttr("netbox_ike_policy.p", "preshared_key"),
					netboxHolds("wo-2"),
				),
			},
			{
				Config: ike("  preshared_key = \"plain-2\"\n"),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr("netbox_ike_policy.p", "preshared_key", "plain-2"),
					netboxHolds("plain-2"),
				),
			},
		},
	})
}
