# default_tuned_parent config

The `default_tuned` bundle classified on each full segment's minimal parent's gradient. It is a **thin** bundle: `config.yaml` declares `extends: default_tuned` and sets two `pipeline:` keys.

| Key | Value | Role |
|---|---|---|
| `schema` | `fresh_default_tuned_parent` | Persist schema, beside `fresh_default_tuned` and `fresh_default_minimal_mad` |
| `gradient` | `source: parent`, `minimal_config: default_minimal_mad`, `schema_full: fresh_default_tuned` | Classify on the gradient of the `default_minimal_mad` segment each segment lies in, read from `fresh_default_tuned.streams_parent` |

Everything else is inherited, so its output tokens are `default_tuned`'s except for the gradient (`lnk_vocabulary_resolve(lnk_config("default_tuned_parent"))`).

## Why

`default_tuned` carries the thresholds the knowledge repository tunes against fish observations. They were tuned on the minimal network, where a segment is cut only where access changes. On the full network the same place is cut at fish records and crossings too, so each piece has a gradient of its own and a tuned rule reads another number. This bundle keeps the full network's segments and gives each one its parent's gradient, as [`default_parent`](../default_parent/README.md) does for `default`'s thresholds.

The parents come from `default_minimal_mad` rather than `default_minimal`: a parent is read only from a minimal network on the same discharge, and `default_tuned` reads wet's with main stems filled.

The near-river distances stay each segment's own, not its parent's (RUNBOOK §6b).

## Running it

Both networks and the table between them come first, at one link commit and one fresh:

```bash
bash data-raw/study_area_run.sh --config=default_minimal_mad --schema=fresh_default_minimal_mad ...
bash data-raw/study_area_run.sh --config=default_tuned --schema=fresh_default_tuned ...
Rscript data-raw/streams_parent_build.R --schema=fresh_default_tuned \
  --schema-minimal=fresh_default_minimal_mad --wsgs=<groups> --out=<new dir>
bash data-raw/study_area_run.sh --config=default_tuned_parent --schema=fresh_default_tuned_parent \
  --focal=<groups> --buckets-exact ...
```

A build reads the barriers of the groups downstream of it. For a few groups, load those rows from the `default_tuned` build with `data-raw/barriers_seed.R` instead of modelling them again: the parent gradient reaches no barrier row, and this bundle cannot model a group with no parent rows. Every host that runs it needs wet's discharge table (`data-raw/discharge_wet_load.R`).
