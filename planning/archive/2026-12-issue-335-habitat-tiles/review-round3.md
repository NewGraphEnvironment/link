# Code-check round 3: #335 (tiles tokens)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Most weight on "A guard's scope, escape hatches, and remedies", "Verification that reads its own output", "A guard that fails toward pass" and "Written data outlives the fix". The ~30 "Rules that stand alone", Security and Spreadsheets headings were not read: none names a tool or pattern this diff uses.
- code-check-r.md, by heading: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising", "Postgres row order is never fixed unless the query fixes it", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`tryCatch()` nests its handlers". I did not read the other ~190.
- code-check-spatial.md, by heading: "FWA `upstream_route_measure` misses the next segment's start". I did not read the other ~100.
- code-check-shell.md: no heading read. The diff's shell surface is `system2()` with `shQuote()`, which the accepted list already covers.

## Mechanism

All three rounds share one assumption. Each token is a **hand-picked list of what defines a key's contents**, and each judge compares it against **the running checkout's own copy of that list** rather than against a fixed reference.

- Round 1: `sources` held the parts, but nothing compared the contract, and the loss check compared by config while the identity is the key.
- Round 2: `contract_md5` was compared only against this link's YAML, and covered the YAML but not the SQL or arguments.
- Round 3 (this round): the fingerprint covers YAML, SQL and arguments, but the reference value it should equal (the pin) lives only in a test. At run time, "v1's contract" is whatever the running code computes, so `contract_stale` compares an entry with the code that built it. Within one checkout that comparison can never disagree.

So every judge is only as strong as the last list someone wrote. This round the gap is the reference, not the list. The table below enumerates the list against the code path.

## (a) Inputs to `lnk_tiles_build()`'s output, against what judges them

Key to the judge columns:

- **stale** = `.lnk_manifest_tiles_stale` (sources against parts)
- **cstale** = `.lnk_manifest_tiles_contract_stale`
- **redef** = `.lnk_manifest_tiles_redefined`
- **lost** = `.lnk_manifest_tiles_lost`
- **prev** = `.lnk_manifest_previous_tiles` (export carry-forward)
- **set** = `.lnk_manifest_tiles_set`
- **refus** = `.lnk_publish_refusals`
- **vt / tl_same / del / rb** = PUBLISH's verify_tree, ETag skip, stale delete and read-back

| # | Input (where read) | Token that carries it | Judges that compare it | Verdict |
|---|---|---|---|---|
| A1 | Parts' bytes (`lnk_db_load`, md5-checked before read) | `sources[].md5` | stale (in prev, set, refus) | covered |
| A2 | Part to species mapping (Hive `species` from the key; `lnk_db_load` writes `catalog$species[i]`, not from the bytes) | `sources[].key` recorded | none: stale compares the md5 **multiset**, not (key, md5) pairs | gap in the token, unreachable through link's writers: kept parts are copied verbatim (`.lnk_manifest_previous`), and a re-exported config loses its tiles. Not raised |
| A3 | Which parts (the catalog rows for the config) | md5 multiset, its count included | stale | covered |
| A4 | `lnk_db_load` column handling (an older tree's `access` loads NULL) | parts md5 plus the export's own checks | (export) | accepted |
| A5 | config (pivot literal, `-N` description, key) | entry `config`, `key`, args | lost, redef by key | covered |
| A6 | Contract YAML bytes | `contract_fingerprint` | cstale (this link), redef (live), **pin only in the test** | covered against this link and live; **gap against the pin (Finding 1)** |
| A7 | `.lnk_export_cols()` types (logical cast to int) | in the fingerprinted SQL | cstale, redef | covered (crate contract accepted) |
| A8 | Pivot, feature and segment-line SQL generators (`.lnk_tiles_pivot_sql`, `.lnk_tiles_features_sql`, `.lnk_segment_lines_sql`, FWA table name) | fingerprint, for one fixed input (`zz.t`, `cfg`, `AA`/`BB`) | cstale, redef | covered for today's uniform generator. A species- or count-dependent branch would be a sample. Same pin gap as A6 (Finding 1) |
| A9 | FWA geometry in the building DB | `features_md5` recorded | none | accepted |
| A10 | PostGIS, PROJ and Postgres (`ST_AsGeoJSON`, `ST_Transform`, float8 text in `row_to_json` under `extra_float_digits`) | `features_md5` recorded | none | accepted (DB environment) |
| A11 | `.lnk_tiles_features_write` (which rows become features: `ok` and `n_variants == 1`; `enc2utf8`, `writeLines`) and `.lnk_segment_lines_refuse` | none: R code, not fingerprinted | none | not in any token. Today it writes every row or refuses, and that behaviour is pinned by `test-lnk_tiles_build.R:278-304`, which has the same strength as the fingerprint's own pin (a test). Not raised; it is the same mechanism if that test is ever relaxed |
| A12 | Species order (`sort(method = "radix")`) | species set in `sources` | — | JSON key order only; meaning does not move |
| A13 | tippecanoe arguments | fingerprint, plus `tippecanoe_args` recorded | cstale, redef | covered |
| A14 | tippecanoe binary and version | `tippecanoe` recorded | none | accepted |
| A15 | tippecanoe environment (TMPDIR, threads under `--read-parallel`) | none | none | accepted with A14 (bytes, not meaning) |
| A16 | link code at run time (sha) | `link_sha`, snapshot at start and end | start/end only | covered within the build; not compared later, by design |
| A17 | link tree cleanliness | `link_dirty`, read at `lnk_tiles_build` start and end | refus (ALLOW-bypassable) | covered, **but read after BUILD's export has written the root (Finding 3)** |
| A18 | `cache_dir` contents | md5-checked by `lnk_db_load` | (A1) | covered |
| A19 | Scratch table contents | must not exist; pid-named; dropped on exit | build | covered |
| A20 | `ct` parsed (line 311) and fingerprint read (line 316) from two reads of one file | — | start/end compare | a window of milliseconds; not raised |

## (b) Each judge, against the tokens it reads

| Judge | md5 on disk | sources against parts | fp against this link | fp against live | fp against pin | dirty | by key or config |
|---|---|---|---|---|---|---|---|
| prev (export carry-forward) | yes | yes (kept parts) | yes (current-version keys only) | no | **no** | no (left to PUBLISH) | config, for keep |
| set (BUILD) | new entries only (kept entries were checked by prev earlier in the same process) | yes | no (just built) | no | **no** | no | config: replaces every key of the config; lost catches it at PUBLISH |
| stale | — | md5 multiset | — | — | — | — | per entry |
| cstale | — | — | yes | — | **no** | — | current-version prefix |
| lost | — | — | — | — | — | — | (config, key) |
| redef | — | — | — | yes, by key | **no** | — | key |
| refus | — | via stale | via cstale | — | **no** | yes | — |
| verify_tree | bytes and md5 | — | — | — | — | — | key |
| tl_same skip | ETag equals md5 under single-PUT SSE-S3 (equal bytes; multipart or KMS never equal, so the put happens, the safe direction) | — | — | — | — | — | key |
| stale delete (tiles/) | — | — | — | — | — | — | key not named; only after lost and redef passed or REPLACE |
| read-back | key and md5 list | — | — | — | — | — | key |

Notes:

- `stale` and `cstale` sit in `.lnk_publish_refusals`, so `LNK_PUBLISH_ALLOW`, a provenance override, also passes an integrity mismatch: tiles not from the manifest's parts. stale is reachable only by a hand edit (set and prev both refuse it first), so it is not raised. With Finding 1 fixed, cstale would fire only for an off-pin build, which the build itself would then refuse.
- PMTiles size: the province build is about 1.46 GB, under the 5 GB single `put-object` limit, so `tl_same`'s ETag-equals-md5 premise holds.

## (c) Each message a tiles refusal prints, and whether its remedy resolves it

| Message (site) | Inputs that reach it | Does the remedy resolve every input? |
|---|---|---|
| contract lacks / names columns / bands (`.lnk_tiles_contract`) | edited YAML | developer-facing; yes |
| "species codes must be upper-case letters" | catalog species | only by fixing the data; fine |
| "N segments carry different segment columns…" | parts from mixed builds | implied remedy (re-export from one schema) resolves |
| "… with no line from their FWA feature: …" | DB FWA lacks features | names the cause; loading the FWA the build had resolves it |
| "no segments to tile", "catalog has no parts for config" | empty input | yes |
| tippecanoe missing or below 2.17 | PATH | yes |
| "<table> exists: …" | leftover or given table | dropping it or passing another resolves |
| "tippecanoe failed (exit N)" | tippecanoe error | no remedy text; fine |
| "link's checkout or its tiles contract changed during the build…; build them again" | checkout moved mid-build | yes, once nothing moves |
| prev: "lists K, which is missing or changed; rebuild the tiles of config 'X' or start from an empty root" | file gone or edited, including a swap loop that died after `unlink()` of tiles (pre-existing swap shape) | yes: name X in BUILD with `--tiles` (the wording "rebuild the tiles" has no tiles-only path, but naming X works), or an empty root |
| prev, refus: "…built under another tiles contract (export config 'X' again with BUILD --tiles)" | entry at the current version's key built off this link's fingerprint | yes locally; PUBLISH's redef then judges it against live, legitimately |
| stale: "…built from other parts than the manifest lists" | hand edit only | no remedy text; ALLOW-bypassable (above) |
| refus: "tiles built from a dirty link tree" | dirty or unknown tree, **or a root inside the checkout (Finding 3)** | rebuilding from a clean tree does **not** resolve the in-checkout-root case |
| lost (a): "…for another key: … LNK_PUBLISH_REPLACE=1's call" | local has the config's tiles at another key | yes |
| lost (b): "…drops its tiles K (build them: BUILD --tiles)" | local has no tiles for the config | **only when K is the current contract version's key** (Finding 2) |
| redef: "K would be filled under another tiles contract than the published one: a contract change is a new version's key" | local fp differs from live fp at one key | developer pointer; correct |
| PUBLISH stop suffix: "Seed the root from the bucket (aws s3 sync) and re-export, or set LNK_PUBLISH_REPLACE=1" (appended to every lost or redef line) | every tiles line | **no for tiles lines** (Finding 2) |
| "the published manifest does not list the local tiles" | read-back mismatch | diagnostic; fine |

## Findings

- **[severity: fragile]** R/lnk_tiles_build.R:55-63, 316, 467-482; tests/testthat/test-lnk_tiles_build.R:33: v1's pinned fingerprint exists only in the test.
  - **What happens at run time.** "This contract's fingerprint" is whatever `.lnk_tiles_fingerprint()` computes in the running checkout.
    - `lnk_tiles_build()` records that value.
    - `.lnk_manifest_tiles_contract_stale()` compares an entry against the same computation. Within the checkout that built the entry, it cannot disagree.
    - `.lnk_manifest_tiles_redefined()` compares only against live tiles. The live manifest (2026-11-14) has none, so the first tiles PUBLISH has nothing to compare against.
  - **What gets past it.** Any change to a fingerprinted generator reaches a BUILD without the suite having run, and BUILD runs no tests. `.lnk_segment_lines_sql()` invites this: its roxygen declares it shared with #332, so a GeoPackage edit there moves the tiles fingerprint. Such a BUILD writes `tiles/v1/` under a new meaning, and every runtime judge passes.
  - **Probe** (worktree at HEAD, one-space edit to the segment-lines SQL):
    - the fingerprint moved from `2df30b28…` to `77abc753…`;
    - `contract_stale()` on the resulting entry returned `character(0)`;
    - `redefined()` against a live manifest with no tiles returned `character(0)`.
  - **Consequence.** v1 is published under a fingerprint the pinned code does not produce. From then on, main's link can fill that key only with `LNK_PUBLISH_REPLACE=1`.
  - **Remedy.** The pin is a contract this repo chose, so hold it in R:
    - a per-version constant, `c("1" = "2df30b283b50cb8195b64802009a05fa")`;
    - have `lnk_tiles_build()` refuse when the computed fingerprint differs, and have `.lnk_manifest_tiles_contract_stale()` compare against the constant;
    - have the test assert that the computed value equals the constant.
  - **Rule:** code-check.md "Verification that reads its own output" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_tiles_build.R:428-433; data-raw/habitat_publish.R:196-202: two tiles remedies do not resolve the cases they are printed for.
  - **(1) lost (b) after a contract bump.** "drops its tiles K (build them: BUILD --tiles)" is printed for any K. After a contract bump (link at v2, live at v1), following it builds `tiles/v2/` and the same refusal comes back as (a), which only REPLACE clears.
    - Probe: `.lnk_manifest_tiles_lost(v1-live, none, "default")` printed the (b) text; with a v2 entry in its place, it printed the (a) text.
    - Cost: about a 30-minute province rebuild per config spent on a refusal it cannot clear.
  - **(2) The generic suffix on the PUBLISH stop.** "Seed the root from the bucket (aws s3 sync) and re-export, or set LNK_PUBLISH_REPLACE=1" is appended to every lost and redefined line, the tiles lines included. Neither half of the seed-and-re-export remedy clears a tiles line:
    - a re-export of the config unlinks its tiles (`lnk_scenario_export`, `unlink(Sys.glob(.../config=<cf>.pmtiles))`), so the line comes back unless `--tiles` is passed;
    - for a redefined line, a rebuild with the same link computes the same, other fingerprint.
  - **Remedy.** Print the tiles remedy by case:
    - (b) when K's version is the current contract's;
    - REPLACE, or keeping the live key, when it is not;
    - for a redefined line, the link whose fingerprint matches live, or a new contract version.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_tiles_build.R:317-318, 357: the tiles' `link_dirty` is read after BUILD's export has written the root.
  - **Mechanism.** In BUILD, `lnk_scenario_export()` reads `exported_by$link_dirty` before `dir.create(root)` (R/lnk_scenario_export.R:979-985), then fills the root. `lnk_tiles_build()` reads `link_dirty` afterwards. With a root inside the link checkout, the untracked export makes `git status --porcelain -- ':(top,exclude)data-raw/logs'` non-empty, since untracked files are counted by design. The roxygen example uses the relative `root = "habitat_v1"`.
  - **Effect.** On a first export into a new in-checkout root, the parts read clean and every tiles entry reads dirty, so PUBLISH refuses the tiles ("tiles built from a dirty link tree"). Rebuilding from a clean tree cannot clear that, only `LNK_PUBLISH_ALLOW` can.
  - **Probe.** In a clean worktree, porcelain lines went from 0 to 1 after creating `habitat_v1/manifest.json`.
  - **Caveat.** A re-export into such a root is already dirty for the parts too (pre-existing), so this is an asymmetry on a first build rather than a new class.
  - **Remedy.** Take the dirty flag (and the sha) once, before the export. BUILD could pass them in, or `lnk_tiles_build()` could take them as arguments. Alternatively, refuse a root inside the checkout.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Not raised

These are recorded in the tables above:

- A2: the md5 multiset ignores keys and species. It is unreachable through link's writers.
- A11: the R-side feature selection is not fingerprinted. A behavioural test pins it.
- stale and cstale sit under the ALLOW-able refusals.
- A20: a read race of milliseconds.

index, diff and changed files read from file
