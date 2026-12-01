# Code-check round 4: #335 (the enumeration, tiles tokens after round 3's fixes)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Most weight on "A guard's scope, escape hatches, and remedies" (re-read in full this round, the remedies paragraph especially), "Verification that reads its own output", "A guard that fails toward pass" and "Written data outlives the fix". Not read: the "Rules that stand alone", Security and Spreadsheets headings; none names a tool or pattern in this diff.
- code-check-r.md, by heading: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`tryCatch()` nests its handlers", "`paste()` with a zero-length argument returns length ONE, not zero", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "Tests that silently do not run". About 185 others not read.
- code-check-spatial.md, by heading: "FWA `upstream_route_measure` misses the next segment's start". About 100 others not read.
- code-check-shell.md: no heading read. The shell surface is `system2()` with `shQuote()`, which is on the accepted list.

Index, diff and changed files read from file.

## How this round was run

- The code at HEAD `86d31635`, read directly: `R/lnk_tiles_build.R`, `data-raw/habitat_publish.R`, `R/lnk_publish.R:30-66`, `R/lnk_scenario_export.R` (carry-forward at 1509-1534; `.lnk_manifest_regressions` at 1286-1352), `R/lnk_catalog.R`, `R/lnk_segment_lines.R`, `inst/extdata/tiles_habitat_v1.yaml` and `man/lnk_tiles_build.Rd`.
- Probes ran in a detached worktree of HEAD, removed afterwards, with `R_LIBS` set to the fresh 0.57 library:
  - **p1:** the fingerprint at HEAD is `2df30b28…` and equals `.lnk_tiles_fingerprint_pinned()`. `.lnk_manifest_tiles_lost()` gives the (b) text for the current key and the "earlier" text for a `v2` key under a v1 link. `contract_stale()` refuses an entry whose fingerprint is not the pin.
  - **p3:** after a one-space edit to `.lnk_segment_lines_sql()`, the computed fingerprint moved to `7a7123b6…`. `lnk_tiles_build()` refused ("not the one released as v1"), and `contract_stale()` refused an entry carrying the moved value. Round 3's Finding 1 is closed.
  - **The PUBLISH stop message,** built from the driver's own expression in three cases (regressions only, tiles only, both). Tiles-only carries no "Seed the root" text.
  - **The test files.**
    - `test-lnk_tiles_build.R`, with the live tests skipped: 0 failed, 4 skipped, 10 passed.
    - `test-lnk_scenario_export.R`: 0 failed, 29 passed.
    - `test-lnk_publish.R`: 0 failed, 17 passed.
  - **Database side effects.** The first run of those test files also ran their live tests against the local database. They created and dropped their own scratch tables. Afterwards the `working` and `zz_lnk_tiles` schemas exist, and `zz_lnk_tiles` holds no tables. I did not drop either schema because I cannot tell whether this run created them.

## (a) Inputs to `lnk_tiles_build()`'s output, against what judges them (re-walked)

| # | Input | Token | Judges | Verdict at HEAD | Evidence |
|---|---|---|---|---|---|
| A1 | Parts' bytes | `sources[].md5` | stale (in prev, set, refus) | covered | `lnk_tiles_build.R:436-440`; `lnk_db_load` checks md5 before reading |
| A2 | Part-to-species mapping (from the Hive key) | `sources[].key` | stale now pairs `key` with `md5` | **covered** (was a gap) | `lnk_tiles_build.R:435-439`. The catalog `key` is the manifest's `p$key` verbatim (`lnk_catalog.R:68`), so legitimate builds match. The swapped-key test is in `test-lnk_scenario_export.R`. Entries from before round 3 (no `key`) read as stale and are refused, the safe direction, and exist only in dev roots |
| A3 | Which parts | the (key, md5) set | stale | covered | as A1 |
| A4 | `lnk_db_load` column handling | parts md5 plus the export's checks | export | accepted | unchanged |
| A5 | Config (pivot literal, `-N`, key) | `config`, `key`, args | lost, redef by key | covered | unchanged |
| A6 | Contract YAML bytes | `contract_fingerprint` | builder against the pin (`:343`), cstale against the pin (`:510`), redef against live | **covered** (pin gap closed) | p3 |
| A7 | `.lnk_export_cols()` types in the pivot cast | inside the fingerprinted SQL | as A6 | accepted (crate) | The cast reads only the types of the tiles' own columns, and crate's v1 grows only by adding columns |
| A8 | Pivot, feature and segment-line SQL generators | fingerprint (one fixed sample input) | builder against the pin, cstale, redef | **covered** for today's uniform generator | p3 moved it with a whitespace edit. The fingerprint samples through `DBI::ANSI()` while the build quotes through RPostgres: driver quoting is environment, not meaning (accepted) |
| A9 | FWA geometry | `features_md5` recorded | none | accepted | |
| A10 | PostGIS, PROJ, Postgres float text | `features_md5` recorded | none | accepted | |
| A11 | R-side feature selection and writing | none | none (behavioural test) | accepted | |
| A12 | Species order | species set | — | covered (key order only) | |
| A13 | tippecanoe arguments | fingerprint, plus `tippecanoe_args` | builder against the pin, cstale, redef | covered | `:81`, `:343` |
| A14 | tippecanoe binary and version | recorded | none | accepted | |
| A15 | tippecanoe environment | none | none | accepted | |
| A16 | link sha | `link_sha` | at build start against `link_state$sha` (`:351-355`); at end (`:391-392`) | covered | the "moved between the caller's read" test |
| A17 | link tree cleanliness | `link_dirty` from `link_state`, read before the export (`habitat_publish.R:399-400`) | refus | **covered** (round 3's Finding 3 closed) | See "The `link_state` fix" below |
| A18 | `cache_dir` contents | md5-checked | (A1) | covered | |
| A19 | Scratch table | must not exist; dropped on exit | build | covered | `:362-369` |
| A20 | `ct` and the fingerprint read from two reads of one file | — | the pin check now also refuses a mismatch | accepted | a window of milliseconds; fails toward refusal |

## (b) Each judge, against the tokens it reads (re-walked)

| Judge | md5 on disk | sources against parts | fp against pin | fp against live | dirty | Grain | Verdict |
|---|---|---|---|---|---|---|---|
| builder (`lnk_tiles_build`) | its own write | — (it writes them) | **yes** (`:343`) | — | records `link_state` or its own start read | — | covered |
| prev (carry-forward, `lnk_scenario_export.R:1516`) | yes | (key, md5) | **yes**, current-version keys only | no | left to PUBLISH | config | covered |
| set (`.lnk_manifest_tiles_set`) | new entries | (key, md5) | the builder's entries already are | no | no | config | covered |
| stale | — | (key, md5) | — | — | — | entry | covered |
| cstale | — | — | **yes** (`:510`) | — | — | current-version prefix | covered. Earlier-version entries are not compared against their own row of `.lnk_tiles_fingerprints`; every published entry comes from a pinned builder, so this is accepted |
| lost | — | — | — | — | — | (config, key) | covered as a check; one remedy defect (Finding 2) |
| redef | — | — | — (the new side is pinned) | yes, by key | — | key | covered; fires only if a pin row changed or live passed under ALLOW (accepted) |
| refus (`lnk_publish.R:57-64`) | — | via stale | via cstale | — | yes | — | covered |
| verify_tree | bytes and md5 | — | — | — | — | key | covered (`habitat_publish.R:108`) |
| tl_same | ETag against md5 | — | — | — | — | key | covered |
| stale delete | — | — | — | — | — | key | covered, after lost and redef or REPLACE |
| read-back | key and md5 | — | — | — | — | key | covered (`:361-367`) |

## (c) Each message a tiles refusal prints, and whether its remedy resolves it (re-walked)

| Message | Inputs that reach it | Resolves? |
|---|---|---|
| builder: "this link's tiles contract v1 … is not the one released as v1: a change to what a key holds is a new contract version" | a checkout with an edited YAML, generator or arguments | yes. For a developer, the remedy is a new version; for an operator, the implied remedy is a released checkout. A crate-side cast change cannot reach it (A7) |
| "tiles contract version N has no released fingerprint" | a version bump with no row | yes (add the row). It fires on every re-export and PUBLISH, since `contract_stale` looks up the pin even with no tiles. Developer state only; accepted |
| "link's checkout moved between the caller's read and this build" | a commit during the export | yes: BUILD again. Fails toward refusal, and the root is left without the config's tiles, which PUBLISH's lost (b) names correctly |
| "… changed during the build …; build them again" | the checkout moved mid-build | yes |
| prev: "lists K, which is missing or changed; rebuild the tiles of config 'X' or start from an empty root" | K at the current version | yes |
| the same message | K at an earlier version's key | **no** (Finding 3) |
| prev and refus: "… built under another tiles contract (export config 'X' again with BUILD --tiles)" | an entry at the current key, fingerprint not the pin | yes: the rebuild is pinned (p3) |
| stale: "… built from other parts than the manifest lists" | hand edit only | no remedy text. ALLOW-able; accepted |
| refus: "tiles built from a dirty link tree" | a dirty tree at BUILD's start | yes |
| the same message | a re-export into a root inside the checkout | no. This is the parts' pre-existing caveat; accepted |
| lost, current key: "drops its tiles K (build them: BUILD --configs naming 'X', with --tiles)" | an export of X without `--tiles`, or a root missing X | yes |
| lost, other key: "… an earlier contract version's key no build makes now … LNK_PUBLISH_REPLACE=1's call" | K at an earlier version | yes (REPLACE is the only route) |
| the same message | K at a **later** version, published by a newer link | **no** (Finding 2) |
| redef: "K would be filled under another tiles contract than the published one …" | a changed pin row, or live published under ALLOW | developer pointer; accepted |
| the PUBLISH stop, which now joins regression lines (with "Seed the root … and re-export") and tiles lines (their own remedies), then "LNK_PUBLISH_REPLACE=1 publishes past all of these." | any | yes. Checked in three cases; tiles-only lines carry no "Seed" text |
| "the published manifest does not list the local tiles" | read-back mismatch | diagnostic; fine |

## The `link_state` fix, against the end-of-build checks

- **The sha.** It is compared with `link_state$sha` at start (`:351-355`) and re-read at the end (`:391-392`) against that same value, so the start and end checks both hold the caller's sha.
- **The end-of-build dirty read is gone.** Before, the flag was dirty at start OR dirty at end. This is sound. The code that ran is in memory from `load_all()` at script start. The only file re-read at the end is the contract YAML, and the fingerprint check covers it. An edit made mid-build therefore does not change what ran, and the record "clean at sha X" stays true of it.
- **Malformed `link_state`.** A missing `sha` is refused. `dirty = NULL` or `NA` records NULL or NA, and `.lnk_publish_refusals` reads either as dirty. Both fail toward refusal.

## Findings

- **[severity: bug]** man/lnk_tiles_build.Rd:7-14: the round 3 fix added `link_state` to `lnk_tiles_build()`'s signature and roxygen (`R/lnk_tiles_build.R:311-314, 330-332`), but the Rd was not regenerated.
  - **What the Rd says now.** `\usage` still ends at `cache_dir` and has no `\item{link_state}` (`grep -c link_state man/lnk_tiles_build.Rd` gives 0).
  - **Consequence.** `R CMD check` reports a codoc mismatch and an undocumented argument, both WARNINGs. The repo's R-CMD-check workflow (`NewGraphEnvironment/flows` r-cmd-check, error-on warning by default) fails on the PR.
  - **Remedy.** Run `devtools::document()` and commit the Rd.
  - **Rule:** none

- **[severity: fragile]** R/lnk_tiles_build.R:464-473: the lost line treats every non-current key as an earlier version.
  - **What it does.** `key == current` is the only test. Any other key gets "an earlier contract version's key no build makes now … dropping it is LNK_PUBLISH_REPLACE=1's call".
  - **The case it misreads.** An older link publishing over a bucket where a newer link published `tiles/v2/`. That is plausible after the first contract bump, since hosts hold link clones of different ages. If the older link re-exports the config, the export globs `tiles/v*/config=<cf>.pmtiles` away (`lnk_scenario_export.R:1181`) and builds `v1`. Nothing else catches it:
    - `.lnk_manifest_regressions` compares no link or contract version;
    - redef does not fire, because the keys differ.
  - **Effect.** The line misnames the key ("earlier", "no build makes now"), and its one remedy, REPLACE, lets the stale delete remove `tiles/v2/`, a key a newer map reads.
  - **Probe.** `.lnk_manifest_tiles_lost(list(tiles = list(<a at tiles/v2/>)), list(tiles = list(<a at tiles/v1/>)), "a")` under the v1 link printed the "earlier contract version's key" text.
  - **Remedy.** Compare the key's version with the current one. For a later version, say "built by a newer link (contract vN): publish from that link", and do not offer REPLACE as the route.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_scenario_export.R:1518-1523: the carry-forward refusal for a missing or changed tiles file always says "rebuild the tiles of config 'X' or start from an empty root".
  - **Why that fails for an earlier version.** A rebuild makes only the current version's key (the mechanism round 3's Finding 2 fixed in the lost line, one axis over). If the file listed is at an earlier version's key (say `tiles/v1/` once link is at v2), following the remedy re-exports X. That drops the `v1` entry and builds `v2`, and PUBLISH then refuses with "an earlier contract version's key … LNK_PUBLISH_REPLACE=1's call".
  - **Effect.** The remedy turns a recoverable missing file into a forced REPLACE. The route that keeps the live key is to restore that file from the bucket (`aws s3 cp` of K, or a sync of the root).
  - **Status.** Latent until a v2 exists, like round 3's Finding 2.
  - **Remedy.** Print the restore-from-bucket remedy when K's version is not the current one, or for every K, since restoring also resolves the current-version case.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Verdict

Not clean.

- **Rounds 1 to 3:** every row in (a) and (b) is now covered or accepted. Round 3's three findings and the A2 gap are closed, and p1 and p3 confirm the fixes.
- **Still open:** one bug (the Rd left behind by the `link_state` fix) and two remedy rows in (c). Both remedy rows are version-axis cases of round 3's Finding 2 and are latent until a v2 contract exists.
