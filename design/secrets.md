# Secrets

NetBox holds a handful of secrets: a user's password, the keys of IKE policies,
FHRP groups and wireless networks, a webhook's signing secret, and a data
source's backend credentials. NetBox's API returns all but the password as
ordinary strings, so without care the provider would store them in state and
print them in every plan.

## The convention

They follow HashiCorp's convention for secrets, in one of two shapes, decided
by whether NetBox returns the value.

**NetBox never returns it** (`User.password`). The attribute is write-only:
sent to NetBox, never written to Terraform's plan or state. It is named
`<name>_wo`, so `password` becomes `password_wo`. Because Terraform never
stores the value, it cannot see it change, so `<name>_wo_version` beside it
triggers an update: change the number, and the next apply sends the value
again. A write-only value is sent on create, and on update only when its
version changed.

**NetBox returns it** (the other six). The attribute keeps NetBox's name and is
marked sensitive, here and in the data sources, so plans and outputs hide it.
NetBox returns it, so state holds it. For practitioners who want it out of
state, a write-only `<name>_wo` and `<name>_wo_version` sit beside it,
conflicting with the plain attribute. When the configuration uses the
write-only form, the provider records that in the resource's private state,
and a refresh, which has no configuration to look at, leaves the value out.
Moving from one form to the other works in either direction; moving to the
write-only form takes the value out of state on the next apply.

These names differ from NetBox's on purpose. With references, which end in
`_id` and `_ids`, they are the exceptions to the rule that attribute names
follow NetBox's API.

## Where secrets come from

The data model marks the fields NetBox's own code treats as secrets (format
1.13.0): `sensitive: true` on the password, the IKE pre-shared key, both
wireless pre-shared keys and the webhook secret, and `sensitive_keys` on a
data source's `parameters`, naming the keys each backend treats as secret:
`password` for Git, `aws_secret_access_key` for S3. A field with
`sensitive_keys` is treated as sensitive as a whole, because Terraform cannot
hide part of a value.

`schema/operations.yaml` adds what the provider treats as a secret although
NetBox does not, which today is the FHRP group's `auth_key`: NetBox neither
hides nor uses it, but it is the key a router's HSRP, VRRP or GLBP is
configured with. It also lists the fields whose names suggest a secret but
that hold none (`Token.key`, a v2 token's public identifier). These are
Terraform-side decisions layered on the data model, like allocation and the
attachments, not corrections to it, so they do not belong in
`schema/overrides.yaml`. `compile_ir.py` refuses an entry the data model marks
already, so the list holds only the provider's own decisions.

`compile_ir.py` stops when a field whose name has a secret-sounding part
(`password`, `secret`, `key`, `token`, `psk` and a few more) is marked
nowhere and not reviewed as safe. The data model's absence of a mark means
unknown rather than safe, so the check stays, and a NetBox release that adds
such a field cannot reach the provider until someone decides.
`TestSecretsClassified` repeats the check when `build/ir.json` is present, and
skips when it is not, because the list of reviewed non-secrets is not part of
the generated model. `TestSecretSchemas` checks every secret has the shape
above, from that model.

A secret nothing can write, such as a token's plaintext on NetBox 4.7, which
NetBox returns once when the token is created, is only marked sensitive: with
no write, there is no write-only form. The data model records the plaintext as
a response-only field (format 1.16.0), and the provider keeps the value from
the create response in state, because every later read returns null; it is
the one secret in state that NetBox cannot give back, as with other
providers' generated keys. An imported token has none; one migrated from the
community provider's 6.0 keeps the plaintext 6.0 recorded. A v2 token
authenticates as `nbt_<key>.<token>`, which `TestAccTokenPlaintext` checks.

NetBox 4.6 also lets a client choose the plaintext, so there the token has
`token_wo` beside `token`, but only when creating the token: NetBox refuses a
new value for an existing one. A secret fixed at creation like that replaces
the object when it changes, and so does a change to its `_wo_version`, since
sending the new value is impossible otherwise.

## Why not keep NetBox's names

A configuration written against NetBox's API docs looks for `password`, and
finds `password_wo`. That cost is small next to what the convention buys:
reviewers and practitioners recognise `_wo` as a value Terraform never stores,
the version attribute makes rotating a secret possible at all, and the plain
name stays free for a stored, sensitive form if one is ever wanted. Renaming
after the first release would break every configuration that set the field,
so the decision was made before it.
