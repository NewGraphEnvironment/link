Plan review of #335 (PMTiles per build), 2026-12-01, a Plan agent reading the plan against the issue, RUNBOOK §6d, the export and publish code, and read-only SQL on the local fwapg.

Blockers raised: 3
Owner forks: 2

## Findings and verdicts

1. **Blocker: the export rebuilds the manifest and would drop `tiles`.** `.lnk_manifest_write()` (R/lnk_scenario_export.R:741) and `.lnk_manifest_previous()` (1445) know only parts, group_parts, files, dependencies and configs. Confirmed by reading both. Folded: Phase 4 changes the export, with tests in the export suite.
2. **Blocker: the local `habitat.fwa_v1_segment` cannot vouch for source md5s.** Confirmed: its comment names a 2026-10-14 scratch manifest; `default` covers 5 groups and the table has no `access` column; `lnk_db_load()` records no md5s. Folded: the builder loads the root's config itself into a scratch table and records that catalog's md5s.
3. **Blocker: GDAL opens its own Postgres connection.** Accepted (a DBI connection cannot be handed to GDAL; temp tables and rolled-back fixtures are invisible to it). Folded: a DSN argument, committed objects, committed test fixtures dropped after.
4. **Gap: zoom by stream order needs several layers.** Accepted: per-layer `minzoom` is a layer setting and one `-sql` is one layer. Folded: an OGR VRT with one `SrcSQL` layer per band; GDAL's reduction at `MAX_SIZE` / `MAX_FEATURES` detected by counting.
5. **Scope/Ordering: GDAL instead of tippecanoe is the owner's.** Accepted: the issue names tippecanoe and the alternative is a machine change. Written as open decision 5; the province spike moved ahead of the builder's API (Phase 2).
6. **Acceptance: features at max zoom never equal rows.** Accepted (lines split across tiles; sub-unit segments collapse; 591 of 433,143 local `default` segments under 1.4 m). Folded: distinct segment keys, expected loss counted.
7. **Gap: PUBLISH needs tiles in `verify_tree`, calls, versions, read-back, an ETag skip, the 5 GB put limit, a content type; the stale delete would remove the tiles just put.** Confirmed the stale-delete shape (`named` from parts and group_parts, habitat_publish.R:294). Folded into Phase 4 and Phase 2's size check.
8. **Gap: nothing refuses a manifest that drops live tiles.** Folded: a regression in `.lnk_manifest_regressions()`, a stale-source refusal, `--tiles` on BUILD.
9. **Gap: NULL lines are skipped by the MVT writer.** Folded: refuse.
10. **Gap: species as columns need a column pattern; the duplicate-key refusal cannot fire.** Folded: pattern and per-entry species list; the refusal is replaced by a cross-species consistency check (0 inconsistent keys measured).
11. **Gap: no build record on the tiles entry.** Folded: link version, sha, dirty, GDAL version, settings, contract md5; dirty-tree refusal at PUBLISH.
12. **Assumption confirmed: the `linear_feature_id` join and the M axis.** Measured on BULK; `ST_LocateBetween` returns one-part MULTILINESTRING. Folded: single part taken, several refused; tolerances tightened; #332's body and `lnk_db_load()`'s roxygen corrected.
13. **Acceptance: the examples and live tests cannot run in CI.** Accepted (`local_fwapg()` skips on CI). Folded: `\dontrun` examples, DB-free tests for every guard that allows one.
14. **Ordering: tests in the wrong suite; the DB write unlisted.** Folded: export-suite tests; the scratch load is its own Phase 1 step.
15. **Scope: a public key tied to the segment dataset's v1.** Accepted as part of open decision 1: the tiles' contract version goes in the key (recommended `tiles/v1/`).

## Files the plan names

R/lnk_segment_lines.R
R/lnk_tiles_build.R
R/lnk_db_load.R
R/lnk_catalog.R
R/lnk_scenario_export.R
R/lnk_publish.R
data-raw/habitat_publish.R
inst/extdata/tiles_habitat_v1.yaml
tests/testthat/test-lnk_scenario_export.R
tests/testthat/test-lnk_publish.R
tests/testthat/helper-fwapg.R
RUNBOOK.md
NEWS.md
CLAUDE.md
DESCRIPTION
