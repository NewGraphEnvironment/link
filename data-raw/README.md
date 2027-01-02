# `data-raw/` — pipeline drivers, analysis scripts, generated artifacts

Scripts that drive the link pipeline, generate package data, and produce
research artifacts. Anything that's NOT exported R code from `R/`.

Naming convention for new files: **noun first, then the action**
(`<noun>_<verb>[-detail]`, as `schema_consolidate.R`, `wsg_compare.R`,
`study_area_run.sh`, `host_vintage.R`): the subject sorts the directory and
reads left-to-right. Forward-only: the older verb-first scripts below keep
their names because research files, archive records, `R/`, tests and the weekly
workflow cite them by path, and a rename would break that evidence.

## Bootstrap

One-time setup so `lnk_pipeline_crossings()` (link#138) and parity comparisons can run against a local fwapg without a tunnel.

| Script | Purpose |
|--------|---------|
| `snapshot_bcfp.sh` | Loads bcfp dependencies into the local Postgres from public sources only. PSCIS via Python `bcdata bc2pg`, CABD dams via CABD GeoJSON API, modelled crossings + observations from bchamp objectstore. Optional `--with-bcfp-views` also pulls Simon's bcfp output views from `s3://newgraph` for parity comparison. Stamps `data-raw/logs/bcfp_baselines.csv` with the upstream build identifier (link#117 ledger). |

### Prereqs

- Local Postgres with PostGIS. `PGUSER`/`PGPASSWORD`/`PGHOST`/`PGPORT`/`PGDATABASE` env vars (or a single `DATABASE_URL`). A host's settings file (`data-raw/scheduler/README.md`) decides over these, unless `SNAPSHOT_BCFP_CONN=caller` is set. The script prints which database it uses before it writes, without the password.
- Python `bcdata` CLI: `uv tool install bcdata==0.16.0.post1`.
- GDAL `ogr2ogr` with GeoJSON + Parquet drivers.
- `curl`, `unzip`.
- `aws` CLI (only for `--with-bcfp-views`; anonymous read works).
- R with link package installed (for the baseline-stamp step).

#### Install paths by host

| Host | GDAL | bcdata | Canonical installer |
|------|------|--------|---------------------|
| A Mac | Homebrew (`brew install gdal`) | `uv tool install bcdata==0.16.0.post1` | Homebrew; uv with `brew install uv`; `psql` with `brew install libpq && brew link --force libpq` |
| A cloud host (Ubuntu) | conda-forge via micromamba | `uv tool install bcdata==0.16.0.post1` | its cloud-init |

#### Verify your setup

```bash
bcdata --version
ogr2ogr --formats | grep -i parquet
psql --version
curl --version
aws --version          # only needed for --with-bcfp-views
```

The script checks these at startup and exits with a clear error if anything is missing.

### Quick start

```bash
cd ~/Projects/repo/link

# Primitives only (~5 min):
bash data-raw/snapshot_bcfp.sh

# Plus parity-comparison views (~7 min):
bash data-raw/snapshot_bcfp.sh --with-bcfp-views
```

### What lands in your local DB

- `whse_fish.pscis_assessment_svw`, `pscis_design_proposal_svw`, `pscis_habitat_confirmation_svw`, `pscis_remediation_svw` (BCDC PSCIS)
- `cabd.dams` (CABD public API)
- `fresh.modelled_stream_crossings` (bchamp gpkg)
- `bcfishobs.observations` (bchamp parquet — same artifact bcfp's `jobs/load_observations` consumes)
- `data-raw/logs/bcfp_baselines.csv` — appended row stamping which upstream build the snapshot reflects.

With `--with-bcfp-views`:

- `fresh.crossings_bcfp`, `fresh.streams_bcfp` (bcfp output, dumped weekly Sun by Simon's `dump_weekly`; aligned with the most recent Tue rebuild SHA between Wed and the next Tue).

After running this script, `lnk_pipeline_crossings()` (link#138) and `lnk_pipeline_access(barrier_sources = list(...))` work end-to-end against locally-loaded primitives.

## Pipeline drivers (top-down)

`study_area_run.sh` is the one runner. The older `wsgs_*` / `trifecta_*` dispatch path was retired in 0.89.0 (it kept per-WSG RDS caches and a fallback split that no longer applied).

| Script | Calls | Purpose |
|--------|-------|---------|
| `study_area_run.sh` | `study_area_wsgs.R`, `wsg_run_bucket.sh`, `wsg_run_one.R`, `schema_consolidate.R`, `study_area_compare.R` | **Lean tunnel-free, one machine as dispatcher** study-area parity runner (link#175). No second Mac, no `:63333`. Drainage-closed DS-first buckets (one study area per host), per-WSG soft-fail, consolidate cloud hosts→dispatcher, burn, tunnel-free `lnk_compare_mapping_code` → CSV. Full procedure + gotchas: `research/study_area_run.md`. |
| `wsg_run_bucket.sh` | `wsg_run_one.R` | The loop over one host's groups, the same on every host. It builds a group once more, straight away, when the statement bound cancelled its first try (exit status 75, `wsg_run_try.R`). RUNBOOK §8d, "A stuck group is built once more". |
| `compare_bcfishpass_wsg.R` | `lnk_pipeline_*` family | Single-WSG end-to-end runner. Sources both connections (local fwapg + bcfp tunnel), runs the 6-phase pipeline, persists, emits comparison rollup tibble (link vs bcfp). The atomic unit of work in every multi-WSG run above. |

## Pipeline support

Run-adjacent helpers (planning, consolidation across hosts).

| Script | Purpose |
|--------|---------|
| `schema_consolidate.R` | Per-table, bucket-filtered `COPY` from each source host over ssh into the dispatcher. The rows are loaded into a staging schema first and replace the bucket's in the destination's persist tables in one transaction, once every table has arrived, so a failed copy leaves the old rows; the three log tables it copies (`log`, `log_input`, `log_recompute`) are history, so on the destination their rows are replaced by primary key and never deleted by group, and a source is refused if a group that has a destination log row has an older or no log row on the source (#354). `ok = TRUE` requires every table's COPY to succeed and the source to have sent persist rows. |

## Analysis (post-run)

Read persistent state, emit comparisons / methodology evidence.

| Script | Purpose |
|--------|---------|
| `streams_parent_build.R` | Builds `<schema>.streams_parent` (each full segment's minimal parent, `lnk_streams_parent()`) for every group two persist schemas both hold, after judging the pair once (`streams_parent.R`, over `pretest.R`): closed clean builds, one code, config, fresh and token set per schema, `cut-min` (or a numbered successor) against `cut-full-*`, the same species, and no modelling-path change between the two `link_sha`s (#444). `--verify` names groups a re-model has left stale. Args: `--schema=`, `--schema-minimal=`, `--out=` (no default), `[--wsgs=]`, `[--verify]`. |
| `query_mad_width_equivalent.R` | The modelled channel width at which streams in a persist schema reach a mean annual discharge: the reverse of `query_width_mad_equivalent.R` (#364; 3 m³/s → 15 m). Writes `mad_width_*` to `--out` (default `data-raw/logs/wetland_door_364/`). |
| `query_schema_delta.R` | Compares per-species spawn / rear km between two persistent fresh schemas. Province-wide totals + per-WSG breakdowns + shift breadth. Replaces inline `Rscript -e '…'` SQL — schema-vs-schema deltas are versioned now. Args: `<baseline_schema> <experiment_schema> [species_csv]`. |

## Data preparation / artifacts

Generate package-shipped data, hex sticker, vignette inputs.

| Script | Purpose |
|--------|---------|
| `build_rules.R` | Regenerates `inst/extdata/configs/<bundle>/rules.yaml` from each bundle's `dimensions.csv` via `lnk_rules_build()`. Run after editing dimensions. |
| `sync_bcfishpass_csvs.R` | Pulls the latest bcfishpass CSVs from `s3://fresh-bc/bcfishpass/csvs/` into the `bcfishpass` and `default` bundles' `overrides/`. The weekly workflow (`sync-bcfishpass-csvs.yml`) runs it. RUNBOOK, "The weekly sync". |
| `sync_bcfishpass_csvs_verify.py` | Checks the files that run hands to the workflow's `commit` job against the bucket, then writes them. Standard library only; `python3 -I`. |
| `source_tests_run.R` | Runs the test suite from the checkout and stops on a failure or a skip for a reason not on its list. `R-CMD-check.yaml`'s `source-tests` job and the weekly sync run it. |
| `regen_provenance.R` | Recomputes `provenance:` checksums in each bundle's `config.yaml` after data file edits. Audited by `audit_configs.R`. It also rebuilds `rules.yaml` in the three bundles that build one, whose `# Generated:` date moves their checksums and so `config_hash`: after editing one data file, write that file's checksum by hand (`digest::digest(file = <path>, algo = "sha256")`). |
| `audit_configs.R` | Drift audit across rules / dimensions / parameters / overrides / provenance for every config bundle. Run before any provincial trifecta to catch staleness. |
| `testdata.R` | Generates test fixtures committed to `inst/testdata/`. |
| `make_hexsticker.R` | Renders the package hex sticker. One-shot. |

## Targets / experiments / regression tests

Research scratchpad and one-off verification scripts.

| Script | Purpose |
|--------|---------|
| `_targets.R` | The (legacy) targets pipeline that pre-dated the study-area runner. Kept for the multi-WSG comparison harness. |
| `exp_gradient_extra_breaks.R` | Experimental script that prototyped the orphan-class break source via in-line `frs_break_apply` before it was absorbed into `lnk_pipeline_prep_minimal()` (link v0.28.0). Kept as the smoke-test reference. |
| `rule_flexibility_demo.R` / `rule_flexibility_render.R` | Demonstration of rules.yaml format flexibility, rendered as RMarkdown. |
| `regress_dams_isolation.R` | One-off regression test for the dams-isolation work (link #109). |
| `test_sequential_breaking.R` | Break-order experiment script (research). |

## Naming conventions

New scripts are `<noun>_<verb>[-detail]` (noun first: `wsg_run_one.R`,
`schema_consolidate.R`, `streams_parent_build.R`). Verbs in use: `run`,
`compare`, `query`, `build`, `sync`, `check`, `verify`.

Verb-first scripts that predate the rule keep their names, forward-only,
because each is cited by path from `research/`, `planning/archive/`, `R/`,
`tests/`, `inst/` or `.github/`: `build_minutes_append.R`, `build_rules.R`,
`build_species_views.R`, `compare_rollups.R`,
`exp_gradient_extra_breaks.R`, `query_*.R`, `regen_provenance.R`,
`regress_dams_isolation.R`, `rule_flexibility_*.R`, `snapshot_bcfp.sh` (and its
lib), `sync_bcfishpass_csvs.R`, `test_sequential_breaking.R`. `make_hexsticker.R`
is soul's template name.

## Output directories

Run artifacts land in subdirectories of `data-raw/logs/` keyed by topic:

- `provincial_parity/`, `provincial_default/`, `provincial_default_extrabreaks/` — per-WSG RDS + per-WSG times CSV from the retired `wsgs_run_host.R` (old runs only).
- `methodology_delta/` — schema-vs-schema delta RDS from `methodology_delta_query.R`.
- `<TS>_*.txt` — orchestrator + per-host run logs.

The dumps of a persist schema (`pg_dump` custom format) go outside the checkout,
to a private folder: `${XDG_STATE_HOME:-~/.local/state}/link/backup/`.
`study_area_run.sh` leaves one per schema there, the last good run's
(`<schema>_pre_run.dump`), and keeps a failed run's beside it.

Reusable helper scripts read from these directories without hardcoded
filenames where possible (newest-by-mtime wins).

## Disk capacity per worker host

Workers hold short-lived per-WSG scratch + a
single bundle's persistent schema. Rough footprints on a 232-WSG run:

| Working state | Disk on a worker |
|---------------|------------------|
| `working_<wsg>` × 60 (per-WSG scratch) | ~10–15 GB |
| Single bundle persistent schema (no extras) | ~25 GB |
| Single bundle persistent schema (extras — 2.8× row count) | ~30 GB |
| fwapg base data (whse_basemapping, bcfishobs, etc.) | ~30–40 GB |
| **Recommended free disk per worker (single bundle in flight)** | **60 GB minimum** |

The 2026-05-04 cloud-host disk-full incident filled a 96 GB droplet with
3 accumulated bundles + 60 working schemas at once. After the v0.29.0
hygiene fixes (`compare_bcfishpass_wsg(cleanup_working = TRUE)` drops
working schemas on completion; `schema_consolidate(keep_source = FALSE)`
drops source persistent schema after successful pg_restore), a
single-bundle-in-flight worker holds ~60 GB total — comfortable on the
existing 96 GB cloud-host tier.

Per-run footprint is recorded in `data-raw/logs/bcfp_baselines.csv`
(bcfp build + run label) — cross-reference with `du -sh` on
`/var/lib/docker/volumes/<vol>/_data` to track actual disk over time.
