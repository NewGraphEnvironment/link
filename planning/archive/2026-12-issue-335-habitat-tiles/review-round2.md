# Code-check round 2 — link#335 (habitat tiles), after round 1's fixes

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped), plus "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews", "Documentation Staleness" (3 stand-alone headings read; the rest not read).
- code-check-r.md: "Read-back shape must match write-back shape"; "A database driver's value is not a base R type — and it fails twice"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "Postgres row order is never fixed unless the query fixes it, …"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "Never name a durable artifact by a hash the library reserves the right to change"; "A `data-raw/` script must load the source tree, not the installed package"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`system2(stdout = TRUE)` warns on a non-zero exit …" (9 read; the rest not read).
- code-check-shell.md: "An S3 multipart ETag depends on the uploader's part size, …"; "Quoting" (2 read; the rest not read).
- code-check-spatial.md: "`terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, …"; "FWA `upstream_route_measure` misses the next segment's start"; "GeoJSON in a projected CRS is silently non-portable" (3 read; the rest not read).

Ran in a detached worktree at `410ec2ae` (fresh 0.57.0 library, local fwapg, tippecanoe 2.79.0 on PATH, `NOT_CRAN=true`): `test-lnk_tiles_build.R` 10 tests, `test-lnk_segment_lines.R` 4, `test-lnk_publish.R` 16, `test-lnk_scenario_export.R` 29; 0 failed or errored, 0 skipped. A probe (below, F1) loaded the same tree. Worktree removed; no `zz_lnk_tiles*` or `zzcr2_*` schema left.

## What the tokens stand for, against what the guarded code reads

**Token A — "these tiles are current"**: an entry's `sources` (sorted md5 set of its config's segment parts) must equal the manifest's parts for that config (`.lnk_manifest_tiles_stale()`), and since round 1 an entry at `tiles/v<current>/` must carry this link's `contract_md5` (`.lnk_manifest_tiles_contract_stale()`); the file's own md5 is checked on carry-forward and by `verify_tree()`; `link_dirty` refuses at PUBLISH. Consumers: `.lnk_manifest_previous_tiles()` (carry-forward), `.lnk_manifest_tiles_set()` (sources only), `.lnk_publish_refusals()`.

| input the tiles at a key depend on | in the token? | recorded? | compared? |
|---|---|---|---|
| segment part bytes (rows, values, species set) | yes, `sources` | — | yes |
| which parts (catalog subset) | yes (set equality vs manifest parts) | — | yes |
| contract YAML (layer, columns, bands, zooms, extra tippecanoe args) | `contract_md5`, current-version keys only | yes, but taken at the build's end (F3) | against this link's file only, never against what the published key was built under (**F1**) |
| link code: pivot SQL, cut SQL | no | `link_sha` | no — **accepted** |
| link code: `.lnk_tiles_features_sql()` (4326 transform, `ST_AsGeoJSON(…, 7)`, `json_strip_nulls`, the minzoom CASE), `.lnk_tiles_species_cols()` naming, `.lnk_tippecanoe_args()` hard-coded flags | no | `link_sha`, `tippecanoe_args` | no; outside the RUNBOOK's bump rule (**F4**) |
| tippecanoe binary version | no | `build$tippecanoe` | no (**F4**) |
| FWA geometry of the building database | no | `features_md5` | no — **accepted** |
| PostGIS / PROJ / liblwgeom behaviour (`ST_LocateBetween`, the NAD83→WGS84 operation PROJ picks for `ST_Transform(…, 4326)`, GeoJSON number formatting) | no | not recorded; shows only inside `features_md5`, which cannot tell it from an FWA change | no (table only: the effect is sub-metre to ~1 m and lands in the same unrecorded-comparison bucket as FWA) |
| session `extra_float_digits` (`row_to_json` prints the double measures) | no | no | no (table only: 1 on this database, which round-trips exactly; tippecanoe kept a 16-digit measure exactly, probed; a role or database setting ≤ 0 would round the `downstream_route_measure` property to 15 digits and break an exact lookup into the parquet) |
| export column types (`.lnk_export_cols()`, from crate) deciding the `::int` cast | no | no | no (table only: the parts' own types fix this in practice) |
| the tiles file bytes on disk | `md5` | yes | yes (carry-forward, `verify_tree()`) |

**Token B — PUBLISH skip**: the listing's ETag for the key equals the entry's `md5`.

| what the skipped put would have set | covered? |
|---|---|
| object bytes | yes: a single-part SSE-S3 ETag is the body md5; a multipart or KMS ETag never equals an md5, so it re-puts (safe direction) |
| object metadata (`Content-Type: application/vnd.pmtiles`, no `Content-Encoding`/`Cache-Control`) | no: a skip keeps whatever an earlier writer of that key set. Table only: only this script writes `tiles/` |
| version id | from a later `list-object-versions` `IsLatest`, the pattern per-group parts already use |

Token B covers what it guards. Token A's uncovered inputs outside the accepted pair are F1, F3 and F4.

## Findings

- **[severity: fragile]** R/lnk_tiles_build.R:402-417 (`.lnk_manifest_tiles_contract_stale`), R/lnk_publish.R:63-64, data-raw/habitat_publish.R:195-197 — round 1's fix compares each entry's `contract_md5` with **this link's** copy of the contract, never with the contract the **published** key was built under. So the case round 1 named ("published tiles under a changed contract") is still open whenever every config in the root is rebuilt: edit `tiles_habitat_v1.yaml` inside v1 (a band's minzoom, a column), BUILD `--tiles` the root's configs (today the bucket's `default` alone, so no carried entry exists to trip the check), and PUBLISH overwrites `tiles/v1/config=default.pmtiles` with other-contract contents: no refusal, no regression, no stale-delete involvement. That is exactly the "never new contents at v1's" key the YAML header and RUNBOOK §6d promise, and what a map pinned to v1 depends on. Probed at `410ec2ae`: a live entry at `tiles/v1/config=default.pmtiles` with a different `contract_md5`, replaced by an entry at the same key under the current contract, gives `.lnk_manifest_tiles_lost()` 0, `.lnk_manifest_tiles_contract_stale()` 0 and `.lnk_manifest_tiles_stale()` 0. Nothing hard-codes v1's md5 either: every test derives the expected md5 from the file (`test-lnk_publish.R:302`, `test-lnk_scenario_export.R:365,440`, `test-lnk_tiles_build.R:213`), so an edit to the v1 file moves the expectation with it. The contract version is a contract this repo chose, so pin it: a test asserting the v1 file's md5 equals a literal (editing v1 then reddens CI and forces the bump), and/or in PUBLISH refuse a new entry whose `build$contract_md5` differs from the live manifest's entry at the same key.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** R/lnk_tiles_build.R:390-392 (`.lnk_manifest_tiles_lost` message) and :413 (`.lnk_manifest_tiles_contract_stale` message), with R/lnk_scenario_export.R:1181-1182, data-raw/habitat_publish.R:396-409 — the remedy both messages print, "rebuild them: --tiles", does not work for the cases the round-1 fixes were written for. (a) v1 lost to v2, the reason `tiles_lost` moved to keys: BUILD `--tiles` builds only `.lnk_tiles_key(config)` at the current contract version, the export unlinks every version's file of a named config (`tiles/v*/config=<cf>.pmtiles`), and `.lnk_manifest_tiles_set()` replaces entries by config, so no BUILD can put the v1 key back and the refusal repeats after following the remedy. The only exit is `LNK_PUBLISH_REPLACE=1`, which also silences `.lnk_manifest_regressions()` (lost configs, pairs, newer builds, recomputes) for that publish, and then step 6 deletes `tiles/v1/…` from the bucket: the outcome the by-key check exists to stop. (b) A carried-forward entry refused at export for another contract (or other parts) belongs to a config the export does **not** name; rerunning the same BUILD with `--tiles` builds only the named configs and stops identically. The working remedy is to name that config in `--configs` too. Latent for (a) until a v2 exists; (b) fires on the first in-v1 contract edit that rebuilds only some configs.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_tiles_build.R:291 vs :342-347 — the contract is read at the start (`ct <- .lnk_tiles_contract(contract_path)`), but `contract_md5`, `link_sha` and `link_dirty` are computed when the entry is built, after the load, the GeoJSON and tippecanoe (about 30 min on the province). Under `load_all()` (`habitat_publish.R` BUILD) the contract path is the checkout's `inst/extdata/`. If the checkout moves during the build by a commit, a pull or a branch switch (which `link_dirty` does not see, unlike an uncommitted edit), the entry records the new contract's md5 and the new sha for tiles built under the old contract, and token A then vouches for them. Take the md5 and the stamp before reading the contract (or read the YAML from the bytes whose md5 is recorded).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "Written data outlives the fix"

- **[severity: fragile]** RUNBOOK.md:1760-1762 ("A change to the cut or pivot SQL … bump the contract version with it") against R/lnk_tiles_build.R `.lnk_tiles_features_sql()`, `.lnk_tiles_species_cols()`, `.lnk_tippecanoe_args()` — the accepted tradeoff rests on a bump rule naming only the cut and pivot SQL, but the rest of the tiles path decides what the key holds just as much and is neither in `contract_md5` nor named by the rule: the WGS84 transform and 7-digit coordinate precision, `json_strip_nulls` (which is what makes "not modelled" read as absent, a contract clause), the minzoom CASE built from the bands, the `<sp>_<col>` property names, and the hard-coded tippecanoe flags (any added `--drop-*` or `--simplification` changes which features a zoom holds). The tippecanoe binary version is recorded (`build$tippecanoe`) and never compared, so tiles from two tippecanoe versions sit at one key across configs, or replace each other at a key, with no signal. Widen the RUNBOOK sentence to "any code on the tiles path or the tippecanoe version", or put `tippecanoe` and `tippecanoe_args` into the comparison beside `contract_md5`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

index, diff and changed files read from file
