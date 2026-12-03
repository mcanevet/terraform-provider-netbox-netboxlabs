# Terraform Provider for NetBox

Manage [NetBox](https://netboxlabs.com/docs/netbox/) with Terraform. Every
resource and data source is derived from NetBox's own data model, so the
provider covers the whole API: for NetBox 4.6 and 4.7, 132 resources, 10
attachment resources, 138 data sources that read one object, 138 that list
them, and 132 list resources for Terraform Search.

<!-- preview -->
> **Public preview.** This provider is in public preview until it reaches
> general availability in January 2027. Try it on configurations and NetBox
> instances you can experiment with, expect changes before general
> availability, and tell us what you find in
> [GitHub issues](https://github.com/netboxlabs/terraform-provider-netbox/issues).
>
> **Coming from `e-breuninger/netbox`?** This provider manages the same NetBox
> objects as that community provider. `netbox-migrate` moves a configuration
> and its state from the community provider's 5.x or 6.0 releases without
> recreating anything in NetBox; see
> [Migrating from e-breuninger/netbox](docs/guides/migrating-from-e-breuninger.md).
> During the preview, try it on a copy of your configuration and state first.
<!-- /preview -->

Install it from the Terraform Registry:

```hcl
terraform {
  required_providers {
    netbox = {
      source  = "netboxlabs/netbox"
      version = ">= 0.1.0"
    }
  }
}

provider "netbox" {
  server_url = "https://netbox.example.com"
  # api_token from NETBOX_API_TOKEN
}

resource "netbox_site" "dc1" {
  name   = "dc1"
  slug   = "dc1"
  status = "active"
  tags   = ["production"]
}

# NetBox chooses the address: the first free one in the prefix.
resource "netbox_ip_address" "gateway" {
  allocate_from = { prefix = netbox_prefix.mgmt.id }
  status        = "active"
}

data "netbox_devices" "dc1" {
  filters = { site_id = [netbox_site.dc1.id], status = ["active"] }
}
```

- **Tags** are set by name, and `default_tags` in the provider block adds tags
  to everything the provider creates.
- **`allocate_from`** has NetBox choose an IP address (from a prefix or IP
  range), a prefix, a VLAN or an ASN, in one call that also sets every other
  attribute.
- **Primary and out-of-band IPs** are set with `netbox_device_primary_ip4` and
  its siblings for virtual machines and virtual device contexts, because NetBox
  only accepts an address on the object's own interfaces, which in turn
  depend on the object.
- **List data sources** such as `netbox_devices` take NetBox's REST API
  filters, checked at plan time, since NetBox ignores one it does not know.
- **Terraform Search** finds existing objects with the same filters, through a
  list resource for each of the 132 resources, so `terraform query` can generate
  their configuration and import blocks.
- **Secrets** follow Terraform's write-only convention: a user's password is
  `password_wo`, never stored in state, and secrets NetBox returns, such as a
  webhook's, are sensitive, with a write-only alternative.
- **Files**, such as a device type's images, are uploaded from a local path.
- **Migrating from the community provider**, `e-breuninger/netbox`, takes
  `netbox-migrate` and three commands, without recreating anything; see the
  [guide](docs/guides/migrating-from-e-breuninger.md).

## Requirements

- Terraform 1.12 or later, or OpenTofu 1.12 or later; Terraform Search needs
  Terraform 1.14 or later
- NetBox 4.6.x or 4.7.x; 4.6.0 and 4.6.1 have bugs that affect a few
  resources, listed in [Known NetBox issues](docs/guides/known-netbox-issues.md)

## How it works

The provider contains no per-resource code. It is generated from a
machine-readable description of NetBox's data model. `make ir` compiles that
description into `build/ir.json` and writes the values the provider reads as
Go in `internal/ir/models_gen.go`, which is committed. A few generic
implementations interpret those values. The model is the union of every
supported NetBox version, with per-version facts that let the provider check
a plan against the version it is connected to.
`schema/operations.yaml` adds what the data model cannot describe: the
allocation endpoints, the dependency cycles that need attachment resources,
and the secrets the data model does not mark.

- [design/architecture.md](design/architecture.md): the pipeline, and how
  data-model annotations become provider behaviour
- [design/version-compatibility.md](design/version-compatibility.md): how one
  provider serves several NetBox versions, and what a release is
- [design/allocation.md](design/allocation.md): "next available" IPs, prefixes,
  VLANs and ASNs in a declarative model
- [design/secrets.md](design/secrets.md): write-only and sensitive attributes
- [design/migration.md](design/migration.md): moving state and configuration
  from the community provider
- [COVERAGE.md](COVERAGE.md): acceptance-test results per resource, and every
  place the provider is approximate

## Development

### Building from source

Build the provider and point Terraform at that binary with a development
override:

```bash
make install    # installs terraform-provider-netbox into $(go env GOPATH)/bin
cat > dev.tfrc <<EOF
provider_installation {
  dev_overrides {
    "netboxlabs/netbox" = "$(go env GOPATH)/bin"
  }
  direct {}
}
EOF
export TF_CLI_CONFIG_FILE=$PWD/dev.tfrc   # then terraform plan, without terraform init
```

```bash
make netbox-up               # disposable NetBox 4.7.6 in Docker, or NETBOX_VERSION=4.6.10; credentials in testing/.env
make testacc                 # every resource: apply, import, data sources, update, clear, destroy
make test                    # unit tests
python3 tooling/docs.py      # regenerate docs/ and examples/
python3 tooling/coverage.py  # COVERAGE.md from the last acceptance run
go run ./cmd/netbox-migrate -check DIR   # what migrating DIR from e-breuninger/netbox would change
```

`internal/ir/models_gen.go` and the acceptance fixtures are committed, so
building and testing the provider needs nothing else. `make ir`,
`python3 tooling/docs.py` and `python3 tooling/coverage.py` read the data
models through `NETBOX_DATA_MODELS` in `local.mk` (not committed) and
`build/ir.json` (not committed).

Behaviour NetBox exhibits but the data model does not yet record lives in
`schema/overrides.yaml`, each entry with the evidence for it, until the data
model records it. It currently records that NetBox 4.7.6 still sets a user's
`last_login` on login, which that version's data model misses.

[AGENTS.md](AGENTS.md) lists the conventions that are easy to break, for
people and coding agents alike.

A `v*` tag runs GoReleaser (`.github/workflows/release.yml`) and opens a draft
GitHub release. Publishing that draft is what the Terraform Registry reads.
Listing the provider on the OpenTofu registry is a separate submission.

## License

[Apache License 2.0](LICENSE.md)
