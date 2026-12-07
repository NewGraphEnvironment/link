# Code-check round 2: #593 change tiles (branch a3e0b879...4adb62a8)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Of the standalone rules: none read in full (the index lines showed no tool, shape or pattern this diff uses); about 30 not read.
- code-check-r.md, by heading: "A database driver's value is not a base R type — and it fails twice", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "Postgres row order is never fixed unless the query fixes it...", "`ifelse()` with an all-NA test returns a logical vector...", "jsonlite writes an empty name as the element's position", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising...". The rest not read (about 190).
- code-check-shell.md: no headings read. The diff has no shell code, only an R driver.
- code-check-spatial.md: no headings read. The SQL shared with v1 (`.lnk_segment_lines_sql`, ST_Transform) is unchanged.
- Read from file: the index, the diff, the changed files, and round1_fixes.diff.

## What the fingerprint covers (`.lnk_tiles_diff_fingerprint()`)

| What `lnk_tiles_diff_build()` reads, generates or decides on | Covered? |
|---|---|
| Contract YAML bytes (layer, segment, compare and same cols, bands, zooms) | yes |
| Join SQL: the pivot via `.lnk_tiles_pivot_sql`, the export column types, side, seg_differ, n_variants, cells, n_one_sided, n_same_absent, n_same_differ, n_gained, n_lost | yes: inside the check SQL and the features SQL, both built for two species |
| Check SQL (the counts it refuses on) | yes |
| Features SQL (props, minzoom CASE, `.lnk_segment_lines_sql`, json shape, order) | yes |
| tippecanoe arguments, `-N` included | yes |
| `.lnk_tiles_diff_refusals` names and text | yes (round 1 fix c) |
| **The refusal decision itself, `.lnk_tiles_diff_refuse()`**: which counts are compared, `n > 0`, the `segments == 0` check | **no**: finding 1 |
| The species list (`sort(unique(src$species))` over both configs' parts) and which config the builder passes as `from` and `to` | no. This is builder code; v1 is the same (its `species` and `config` are not covered either) |
| `.lnk_tiles_source_load()` / `lnk_db_load()` | no (accepted, shared with v1) |
| `.lnk_tiles_features_write()`: line_status and n_variants refusal, row filter | no (accepted, shared with v1) |
| Key format `.lnk_tiles_diff_key()` (`<to>~<from>`) | no. v1's `.lnk_tiles_key()` is not covered either; the entry records `from` and `to` |
| tippecanoe version | recorded, not fingerprinted (as for v1) |

At HEAD (measured in a detached worktree): `.lnk_tiles_diff_fingerprint()` = `69879ee38c95a18cd3238d6808c057fa` (= pinned), `.lnk_tiles_fingerprint()` = `2df30b283b50cb8195b64802009a05fa` (= pinned).

## Findings

- **[severity: fragile]** R/lnk_tiles_diff.R:258-276 (`.lnk_tiles_diff_refuse`), with :82-95 (`.lnk_tiles_diff_fingerprint`). Round 1 fix (c) fingerprints the table of refusal causes, not the rule that refuses on them. The docstring says "what a key promises is that none of them was above zero", but `any(n > 0)`, the loop over `names(why)` and the `segments == 0` stop are all outside the token. An edit that skips a count (for example `n <- n[names(n) != "same_absent"]`, or `n > 1`) leaves both the fingerprint and the pin test green, while keys built afterwards may hold what v1 promises they do not. This is the same assumption one step over: the fix made the list of causes data, but the decision stays code the token cannot see. The fingerprint has no clean way to cover a function body, so a test is the guard that can bite here: give each refusal name a check row in which that count alone is 1, and require `.lnk_tiles_diff_refuse()` to stop on each one.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_tiles_diff.R:262 `why <- vapply(.lnk_tiles_diff_refusals, sprintf, character(1), from, to)`. Round 1 fix (c) runs every cause through `sprintf(fmt, from, to)`, but five of the seven formats have no conversion. R warns "2 arguments not used by format ..." for each one, so every call warns five times, including every successful build. Measured at HEAD: `.lnk_tiles_diff_refuse(ok, "aa", "bb")` gave 5 warnings. A BUILD then ends with "There were 5 warnings" per pair, which can hide a real warning (tippecanoe thinning, a duckdb or driver warning). It fails outright under `options(warn = 2)`, and a future cause text containing a literal `%` would error. Use `sprintf()` only for formats that contain `%`, or use `gsub("%1$s", from, fixed = TRUE)` and the same for `%2$s`.
  - **Rule:** none

- **[severity: fragile]** R/lnk_tiles_diff.R:178 `first <- sprintf("%s_%s", rep(sp, each = length(same)), cmp[1])` is paired element by element with `same_cells <- as.vector(outer(sp, same, ...))`, which varies species fastest. `rep(..., each =)` varies it slowest, so the pairing is right only while `same_cols` has one entry. With two (measured: `same_cols = access, stream_order`, species AA and BB), the SQL gates `bb_access IS NULL` on `aa_spawning` and `aa_stream_order` on `bb_spawning`. A species both configs model, with access NULL on both sides, then passes wherever the other species is absent from the segment. That is round 1's defect (a) again, one axis over. `.lnk_tiles_diff_contract()` accepts such a contract, and a v2 contract that adds a same column would pin this SQL into its released fingerprint. v1 (one same column) is unaffected. Fix: `rep(sp, times = length(same))`, or build both from one `expand.grid`.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Notes (not findings)

- `$tiles` now has a prefix sibling, `$tiles_diff`. On a parsed manifest with no `tiles` key, every `m$tiles` read (`lnk_catalog`'s `m$tiles %||% list()`, `.lnk_manifest_tiles_stale`, `.lnk_manifest_tiles_lost`/`_redefined`, the PUBLISH loops) would partial-match `tiles_diff`. No reachable path today: `.lnk_manifest_write` always writes both keys, and manifests from before #335 hold neither. It becomes live only for a hand-built or hand-edited manifest (code-check-r.md "`$` on a list partial-matches, so a longer sibling key answers for a missing one").
- Compared each `m$tiles` site in R/lnk_publish.R, R/lnk_scenario_export.R, R/lnk_catalog.R and data-raw/habitat_publish.R (verify_tree, refusals, the lost, later and redefined checks, ETag same, put, version listing, version_id, the stale delete under `tiles/`, read-back) with its `tiles_diff` counterpart. Every one has one. The remaining gaps are counts in step messages only.
- Round 1 fix (a) holds for v1. Export flags are `coalesce(h.<flag>, false)`, so `<sp>_spawning` is NULL exactly where the species has no row, and NULL access on both sides now refuses (the live test covers it). Fix (b) holds: the `later` attribute has the same length as the output, is set when empty, and is unioned at PUBLISH before the REPLACE gate.

index, diff and changed files read from file
