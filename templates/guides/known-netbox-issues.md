---
page_title: "Known NetBox issues"
subcategory: ""
description: |-
  Bugs in particular NetBox releases that affect this provider, what to do about each, and the release that fixes it.
---

# Known NetBox issues

A few bugs in the earliest NetBox 4.6 releases break parts of this provider.
NetBox fixed each in a later 4.6 release, so NetBox 4.6.2 or later avoids
them all.

| NetBox | What happens | What to do | Fixed in |
|---|---|---|---|
| 4.6.0 | NetBox does not return a new token's secret, so a `netbox_token` whose secret NetBox generates can't be used by anyone ([netbox#22081](https://github.com/netbox-community/netbox/issues/22081)). | Choose the secret yourself, with `token_wo` or `token`. | 4.6.1 |
| 4.6.0 | Creating a `netbox_table_config` without `ordering` fails with HTTP 500, `'NoneType' object is not iterable` ([fix](https://github.com/netbox-community/netbox/commit/90c371dee2c052df5916003d142551f66e5c74e0)). | Set `ordering`; `[]` is enough. | 4.6.1 |
| 4.6.0, 4.6.1 | Creating a `netbox_custom_field_choice_set` with `base_choices` fails with HTTP 500, `'list' object has no attribute 'values'` ([netbox#22325](https://github.com/netbox-community/netbox/issues/22325)). | Use `extra_choices` only, or upgrade NetBox. | 4.6.2 |

The acceptance tests skip the cases these bugs break on the releases they
affect.
