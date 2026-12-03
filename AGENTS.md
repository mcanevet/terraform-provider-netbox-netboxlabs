# AGENTS.md

Guidance for anyone changing this repository, coding agents included. The
design documents in `design/` give the reasoning; this file lists the rules
that are easy to break without noticing.

## How the provider is built

There is no per-resource code. `tooling/compile_ir.py` compiles NetBox's data
models into `build/ir.json`, which is not committed, and `tooling/gen_models.py`
writes the values the provider reads as Go literals in
`internal/ir/models_gen.go`, which is. One generic resource, data source, list
data source, list resource and attachment resource interpret that file. Fix a
behaviour in the generic code or in the generated model, never with a special
case for one model.

## Rules

- **Attribute names follow NetBox's API, except references and secrets.** A
  reference ends in `_id`, or `_ids` for a set (`site_id`, `tagged_vlan_ids`),
  as in Terraform providers generally and in NetBox's own ID filters; one rule
  in `tooling/compile_ir.py` (`reference_attr`) names them all. Resource type
  names stay NetBox's, except where NetBox's API names two endpoints the same:
  then each says whose it is, as `netbox_device_interface` and
  `netbox_virtual_machine_interface` do. Secrets follow
  HashiCorp's write-only convention (`design/secrets.md`): a secret NetBox never
  returns is `<name>_wo`, so `netbox_user`'s `password` is `password_wo`, with
  `<name>_wo_version` beside it; a secret NetBox returns keeps its name, is
  marked sensitive, and gains `<name>_wo` and `<name>_wo_version`. A secret
  NetBox returns only once, a token's plaintext, is read-only and sensitive,
  and state keeps the value from the create. Never rename these back to
  NetBox's names.
- **Secrets come from the data model** (`sensitive`, `sensitive_keys`).
  `schema/operations.yaml` adds the provider's own, under `secrets`, and the
  look-alikes that hold none, under `not_secrets`. `make ir` stops when a field
  whose name suggests a secret is marked nowhere and not reviewed. Classify
  the field there, or ask the extractor to mark it; do not loosen
  `SECRET_WORDS` or the check.
- **Two overlays, two purposes.** `schema/overrides.yaml` corrects the data
  model in the data model's own keys, with evidence, until the data model
  records the fact; it is not for decisions. Terraform-side decisions
  (allocation, attachments, secrets) go in `schema/operations.yaml`.
- **Resource schema versions start at 10** (`schemaVersion` in
  `internal/provider/foreign.go`). Versions below 10 mean the community
  provider's state, which the provider adopts by ID. Never lower it; a change
  that needs a state upgrade bumps it and upgrades from 10.
- **Migration mappings stay complete.** `internal/migrate/e-breuninger.yaml`
 (5.x) and `e-breuninger-6.yaml` (6.0) list only exceptions; tests require
 every attribute of each snapshot version to map, and the provider's
 `foreignMoves` and `foreignAllocations` to agree with them. Add a renamed
 type to the mapping and to `foreignMoves`.
- **One union across NetBox series** (`design/version-compatibility.md`): a new
  NetBox version, in the same series or the next, ships as a provider minor; a
  major comes only when old NetBox versions are dropped or a field changes
  type. Never remove an attribute in a minor; gate it to the versions that
  have it.
- **Gaps in the data model are fixed upstream**, in the extractor; a temporary
  override in `schema/overrides.yaml` carries the evidence until they are. Do
  not work around them here quietly.
- **The repository is public.** Do not link to private repositories, issues or
  documents. Do not commit tokens or keys; `testing/.env` and `local.mk` stay
  untracked. Make no claims of endorsement, partnership or certification in
  repository files.

## Commands

```bash
make ir                      # recompile the IR; needs NETBOX_DATA_MODELS (local.mk)
make test lint               # unit tests and golangci-lint
NETBOX_PORT=8070 testing/netbox.sh up 4.7.6
set -a; . testing/.env; set +a
TF_ACC=1 go test ./...       # acceptance tests, including the migration test
python3 tooling/docs.py      # regenerate docs/ and examples/
python3 tooling/coverage.py  # COVERAGE.md from build/acc.json (go test -json)
```

Prose in this repository is plain and direct: full sentences, no marketing,
and comments only for constraints the code cannot show.
