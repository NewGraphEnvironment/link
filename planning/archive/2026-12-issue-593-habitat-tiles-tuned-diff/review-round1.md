# Code-check round 1, #593 change tiles (diff a3e0b879...c1e2b836)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); the 25 standalone/security/spreadsheet headings not read.
- code-check-r.md: 12 headings read ("jsonlite writes an empty name as the element's position", "A database driver's value is not a base R type — and it fails twice", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…", "Postgres row order is never fixed unless the query fixes it…", "`sort()` and `order()` collate by `LC_COLLATE`…", "`$` on a list partial-matches…", "An `information_schema` lookup by the literal table name…", "Under `R CMD check`, tests run from a temp dir…", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`[[` on a named ATOMIC vector with an absent key…", "`paste()` with a zero-length argument returns length ONE…"); 124 not read.
- code-check-spatial.md: 2 headings read ("tippecanoe stamps its command line into the file and tiles past an input it cannot open", "An ogr2ogr load's column order depends on whether it was the database's first"); 99 not read.
- code-check-shell.md: 0 headings read (the diff adds no shell code; tippecanoe is called from R through `system2()`, covered by the R rule); 77 not read.

## The fingerprint and the sources, against what the build reads

Fingerprints computed at HEAD in a scratch worktree: `.lnk_tiles_fingerprint()` = `2df30b283b50cb8195b64802009a05fa` (equals the pinned v1 value, so the shared-helper refactor did not move it), `.lnk_tiles_diff_fingerprint()` = `dcc87462dfb11cfa7a772eedb644455c` (equals `.lnk_tiles_diff_fingerprints[["1"]]`).

| What `lnk_tiles_diff_build()` reads or generates | In `.lnk_tiles_diff_fingerprint()`? | In entry `sources`? |
|---|---|---|
| contract YAML bytes | yes | — |
| join / pivot SQL (`.lnk_tiles_diff_join_sql`, `.lnk_tiles_pivot_sql`, export column types from `.lnk_export_cols()`) | yes (through the check and features SQL) | — |
| check SQL (which counts are computed) | yes | — |
| features SQL (props, bands, `.lnk_segment_lines_sql`) | yes | — |
| tippecanoe arguments (`.lnk_tiles_diff_args` → `.lnk_tippecanoe_args`) | yes | — |
| **which check counts refuse** (`.lnk_tiles_diff_refuse()`, an R list) | **no** (finding 3) | — |
| row filter and refusals in `.lnk_tiles_features_write()` (`line_status == "ok"`, `n_variants == 1`) | no (same gap in v1, shared code) | — |
| how parts load: `lnk_db_load()` NULL-fills a column the tree predates, per-config delete then append | no (same in v1); see finding 1 | parts' bytes, yes |
| both configs' parts (key, md5) | — | yes, exactly what `lnk_db_load()` verified |
| species set | — (data) | implied by part keys |
| FWA geometry from the database | no | no (by design; `features_md5` records it) |
| tippecanoe binary version | no (recorded, by design) | — |

## Findings

- **[severity: bug]** R/lnk_tiles_diff.R:335-339 (`.lnk_tiles_diff_join_sql`, the `one` and `diff_same` terms) — the "same access under both configs" guard fails toward pass when `access` is absent. `n_same_differ` counts a cell only where both sides are NOT NULL, and `n_one_sided` only where exactly one side is NULL, so a pair whose `access` is NULL on both sides passes every row. `lnk_db_load()` (R/lnk_db_load.R, its doc: "A tree exported before a column was added to v1 (`access`, link#423) loads with that column NULL") produces exactly that for any tree exported before the access column existed, which the builder accepts (its catalog may be any root or the bucket; nothing checks the tree's `datasets[].schema.cols` holds the `same_cols`). For such a pair, a difference in access is not refused, and it shows up in the published file as gained/lost spawning and rearing: the very case the guard and its docs (roxygen, RUNBOOK, contract YAML header) say is refused. Refuse when a `same_cols` column is NULL on both sides for a species present on both (or refuse a catalog whose dataset columns lack a `same_cols` column) before trusting the comparison.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/lnk_tiles_diff.R:621-642 (`.lnk_manifest_tiles_diff_lost`) and data-raw/habitat_publish.R:203-213 — the v1 tiles path refuses, even past `LNK_PUBLISH_REPLACE=1`, to drop a later contract version's key that a newer link published (`attr(tl_lost, "later")`, `.lnk_tiles_key_later()`, pinned by the test "PUBLISH will not drop a later contract version's tiles, even past REPLACE"). The change tiles path has no counterpart: a `tiles/diff/v2/...` key published by a newer link is reported only as an ordinary "drops its change tiles" line, which REPLACE passes, after which the stale-key loop (habitat_publish.R, `for (d in c(..., "tiles"))`, which lists `tiles/diff/` too) deletes it. The diff also lacks v1's version-aware remedies (`.lnk_tiles_key_remedy`): every message says "BUILD --tiles-diff", which this link cannot do for another version's key. A behaviour the tiles side added is absent from its sibling, so a newer link's published change tiles can be deleted by an older link's REPLACE publish.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/lnk_tiles_diff.R:265-282 (`.lnk_tiles_diff_fingerprint`) against R/lnk_tiles_diff.R:377-395 (`.lnk_tiles_diff_refuse`) — the fingerprint is documented as what "a change tiles key's contents are defined by", and the builder refuses any checkout whose fingerprint differs from the released one. But the property the key promises (the two configs cut the same network with the same access, so every ±1 is a habitat-rule change) is enforced by the `why` list in `.lnk_tiles_diff_refuse()`, which is R code outside the fingerprint. Removing a cause from that list (say `same_differ`) changes what a v1 key may hold without moving the fingerprint, so the builder and `.lnk_manifest_tiles_diff_contract_stale()` both accept it. The check SQL that computes the counts is covered; the decision on them is not.
  - **Rule:** code-check.md "A proxy is not the property"

index, diff and changed files read from file
