---
page_title: "API tokens"
subcategory: ""
description: |-
  Create a NetBox API token for a user, and form the credential a client sends with it.
---

# API tokens

`netbox_token` creates an API token for a NetBox user. NetBox returns the
token's secret once, in its response to the create, and never again, so this
provider keeps it in state as the sensitive attribute `token`. The state then
holds a credential; protect it as you would the token. A token you import has
no `token` in state, because NetBox cannot return it. A token migrated from the
community provider keeps the secret its 6.0 releases recorded; one from 5.x
has none. NetBox 4.6.0 does not return a new token's secret at all; see
[Known NetBox issues](known-netbox-issues).

## Using a token

A token is version 2 unless you set `version`. A v2 token's credential joins
its public identifier, `key`, and its secret, `token`:

```terraform
resource "netbox_user" "ci" {
  username    = "ci"
  password_wo = var.ci_password
}

resource "netbox_token" "ci" {
  user_id       = netbox_user.ci.id
  write_enabled = false
}

output "ci_credential" {
  value     = "nbt_${netbox_token.ci.key}.${netbox_token.ci.token}"
  sensitive = true
}
```

A client sends it as `Authorization: Bearer nbt_<key>.<token>`, and this
provider's `api_token` takes it as it is. NetBox can create a v2 token only
once at least one pepper is set in its `API_TOKEN_PEPPERS` configuration.

NetBox 4.7 always generates the secret. NetBox 4.6 also takes one you choose:
set `token`, or `token_wo` to keep it out of state. NetBox takes it only when
creating the token, so changing `token`, or `token_wo_version`, replaces the
token.

## Rotating a token

Replace the token to issue a new secret:

```shell
terraform apply -replace=netbox_token.ci
```

Terraform deletes the old token first, so anything still using its credential
stops working. With `create_before_destroy` in the resource's `lifecycle`
block, the new token exists before the old one is deleted.

## Version 1 tokens

NetBox 4.6 and 4.7 still accept version 1 tokens, which are deprecated since
NetBox 4.6 and removed in NetBox 5.0. Every token created before NetBox 4.5 is one. A
v1 token has no `key`: its credential is `token` alone, sent as
`Authorization: Token <token>`.

A token's version is fixed when the token is created. Left unset, `version`
keeps the version an existing token has, so importing a v1 token plans no
change. Setting `version = 2` on a v1 token replaces it with a new v2 token,
and so a new credential.

If the token came from the community provider, `e-breuninger/netbox`, see
Tokens under "What changes" in the [migration guide](migrating-from-e-breuninger).
