# Code-check round 3: backlog pass #640 (branch `640-backlog-sweep-2026-12-18`, HEAD d296e632)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose (no table rows) of all 14 H3s under `## Mechanisms`: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". No other heading: the diff is Markdown only.
- `code-check-r.md`: 1 heading read ("Tests that silently do not run", since batch 61 is about skipped tests); 135 not read (no R code in the diff).
- `code-check-shell.md`: 0 read, 77 not read (no shell in the diff).
- `code-check-spatial.md`: 0 read, 101 not read (no spatial code in the diff).

## Findings

- **[severity: bug, minor]** `planning/backlog.md:204-205` (the new `**Verified:**` paragraph): "skipped 618 tests, 380 of them because `data-raw/`, `scripts/`, `R/` or the git checkout is not in the built package". The skip report of both 2026-12-18 runs on `main` (Actions runs 50331514001 at 3c1f97f5 and 50363000653 at 68ed873c) puts 5 of those 380 under other causes: `bundled taxonomy YAML not present in test working dir` (1, `research/bcfp_divergence_taxonomy.yml`, `tests/testthat/test-lnk_parity_annotate.R:320`) and `default thresholds absent` (4, the source tree's `inst/extdata/configs/default/parameters_habitat_thresholds.csv` read through `test_path("..", "..", "inst", ...)`, `tests/testthat/test-thresholds_knowledge_fill.R:16-19`). The total (380) and the partition sum (380+223+7+7+1 = 618) are right; the four-way list of causes is not exhaustive. Batch 61's own wording ("380 of the 618 skips were for a missing source file", line 1319) is correct, so nothing the move plans from is wrong; only this provenance sentence over-quantifies. Fix: "because a file of the source checkout (`data-raw/`, `scripts/`, `R/`, `research/`, the source `inst/` path) or the git checkout is not where the test looks", or "for a missing source file".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing else. Not a finding, recorded for the build: `origin/main` moved 4 to 6 minutes after the pass commit (PR #643 merged 2026-12-19T08:30:53Z, closing #627 and #623, then 126eeedf ticks move 42 and batch 56). `git merge-tree --write-tree HEAD origin/main` is clean (rc 0); after the merge move 42 is ticked, so `next`/`free` stop offering `/planning-init #627`, and the Verified paragraph's "placed in batch 56" stays true as history. The branch needs that merge before the PR.

## Enumeration 1: every sentence the diff added to `planning/backlog.md` with a number, version, date, path or issue

Verified paragraph (lines 200-225):

| claim | source | verdict |
|---|---|---|
| Verified 2026-12-18 against 32 open issues | open now 31; minus #641, #644, #645 (filed later), plus #623, #626, #627, #637 (open then) = 32 | holds |
| the file did not place #635, #636 | `unplaced` on `git show 3c1f97f5:planning/backlog.md` with the 32 then-open: #635, #636, #640 (#640 the pass's own) | holds |
| #616, which #636 names; comments carried none | #636 body "Relates to #616" | holds (comments not re-read) |
| `origin/main` 3c1f97f5, link 0.112.2 | `git show 3c1f97f5:DESCRIPTION` Version 0.112.2 | holds |
| CI runs `R CMD check` alone; `.github/workflows/R-CMD-check.yaml` calls the shared check workflow | workflow at 3c1f97f5 `uses: NewGraphEnvironment/flows/.github/workflows/r-cmd-check.yaml@v1`; pkgdown runs no tests | holds |
| latest run on `main` (2026-12-18) skipped 618 | runs 50331514001 and 50363000653: `SKIP 618` | holds |
| 380 because `data-raw/`, `scripts/`, `R/` or the git checkout | 375 of 380; 5 are `research/` and source `inst/` | **wrong (minor), above** |
| database 223, CI 7, tippecanoe 7, locale 1 | 219+3+1 = 223; "On CI" 7; tippecanoe 7; cs_CZ collation 1 | holds |
| `.frs_connected_waterbody()` same at fresh v0.58.0, v0.60.1 (link's pin), v0.61.2 (latest release) | function body extracted from `R/frs_habitat.R` at each tag: md5 7b8e1137… all three; DESCRIPTION pins v0.60.1; latest release v0.61.2 (2026-12-15) | holds |
| BABL under `default` 5.7 to 5.9 min on v0.60.1 before kokanee | `known_habitat_573` logs: default_branch/arm 5.7, 5.8, 5.8, 5.9 (stamps: fresh 0.60.1); default_before 6.9 on 0.58.0 | holds |
| zz608_main: kokanee 1,176 rearing segments, sockeye 1,276 | database only | unverifiable (accepted) |
| kokanee's `spawn_connected_lake_adjacent` blank, sockeye `no` in `default`'s `dimensions.csv` | KO '' , SK 'no'; `rules.yaml` SK `lake_adjacent: false`, KO none (fresh default TRUE, `R/lnk_rules_build.R:675-685`) | holds |
| sockeye takes the same arm under `bcfishpass` | `bcfishpass/dimensions.csv` SK 'yes' | holds |
| BABL under `bcfishpass` 70 to 73 min (`data-raw/logs/known_habitat_573/`) | 70.2, 71.1, 73.2 | holds |
| SHUL's `INSERT INTO pg_temp.frs_qual_spawn_sk` at least 41 of its 43.7 min (`data-raw/logs/snap_tie_478/before_bcfishpass_SHUL.log`) | query_start 16:29:23Z, last sample 17:10:31Z = 41.1 min; "SHUL done in 43.7 min" | holds |
| fresh `is:open kokanee` none; `connected`: an open move on the connectivity step, same file, may edit the same function | search: kokanee 0; connected: fresh#355 (move 10, Touches `R/frs_habitat.R`; #352's option changes `.frs_connected_waterbody()`) | holds |
| knowledge `is:open kokanee` none | search: 0 | holds |
| flows `is:open tests`: two issues, setup time and article-only skip | flows#3 (stalled apt mirror in setup), flows#4 (skip tests on article-only pushes) | holds |
| crate's snapshot contract (move 15), fwapg default downstream walk (#366), fresh `id_segment` move (#203), all open | crate#66 open; fwapg#36 open; fresh#322 open | holds |
| research check 2 files flagged: `upstream_input_provenance.md` on age (batch 56), 2026-05-11 parity record on sections | `research_check.sh` in a worktree at 3c1f97f5: 2 FLAG, exactly those | holds |
| pass's own issue #640; umbrellas for moves 45 and 46 | #640 title; #644, #645 titles "Backlog move 45/46" | holds |
| #616 leaves the speed track's queue for batch 60 | track line now "#616 (placed in batch 60, move 45)"; row 60 names it | holds |
| move 17 waits on move 45 | Moves row 17 `waits on` ends `, 45`; #502 body updated | holds |
| at the go (2026-12-19) #626, #637 closed with move 43's merge (PR #642); #641 filed after, left | PR #642 merged 2026-12-18T18:38:22Z; #626, #637 closed 18:38:23Z; #641 open, `unplaced` lists it | holds |

Moves table, Order table, prose:

| line | claim | verdict |
|---|---|---|
| 264 | move 17 `waits on` gains 45 | holds |
| 289 | move 45, #644, batch 60, 2 issues, open, lane Q, `—`, opus | holds (#636, #616); new lane letter |
| 290 | move 46, #645, batch 61, 1 issue, open, lane R, `—`, sonnet | holds (#635) |
| 295 | #616 "(placed in batch 60, move 45)" | holds |
| 366 | Order 60: #644, members #636, #616, 2 | holds |
| 367 | Order 61: #645, member #635, 1 | holds |
| 725 | move 45 "stopped 13 groups of the 2026-12-16 run" | holds (#636 lists 13) |
| 1284-1286 | #636: BABL about two hours since #553, 5.7 to 6.9 before, 2026-12-16 run, 60 min bound, 13 groups, `INSERT INTO pg_temp.frs_qual_spawn_ko` in `.frs_connected_waterbody()` | holds (#636 body: 123.9 / 121.8 min) |
| 1286-1287 | #616 KOTL about five times; KOTL one of the 13 | holds (24.7 vs 4.8; listed) |
| 1289-1291 | three parts: spawning against rearing, clustering, distance to lake polygons | holds (`fwa_upstream`, `ST_ClusterDBSCAN`, `ST_DWithin(..., 2)` under `lake_adjacent`) |
| 1292-1294 | bcfishpass BABL 70 to 73, SHUL 44 to 46; default BABL 5.7 to 6.9 | holds (SHUL 43.7, 45.6) |
| 1296-1297 | pin moves `R/frs_habitat.R` refs in `dictionary_parameters_fresh.csv`; no test reads them | holds (11 refs; `test-dictionaries.R:273` checks only five other dictionaries' line refs) |
| 1305 | BABL 5.7 to 6.9, KOTL 4.8 | holds |
| 1306-1307 | other 11 groups; KOTL 24.7 min in #553; statement passed 60 | holds |
| 1280, 1312 | carry lines move 45 #644, move 46 #645 | holds |
| 1282 | Touches paths (60) | holds (`lanes` on the real file: no UNKNOWN) |
| 1314 | Touches `.github/workflows/R-CMD-check.yaml` | holds |
| 1316-1318 | #635: #622's merge left `test-dictionaries.R` failing on main, CI green | holds (#635 body) |
| 1318-1319 | 380 of 618 skips for a missing source file, `main`'s run 2026-12-18 | holds |
| 1322-1323 | vocabulary append-only test reads `origin/main` | holds (CLAUDE.md, #414 status) |
| 1327-1328 | `dictionary_presence_groups.csv` names `R/` line numbers | holds (`R/lnk_presence.R:164`, `:165`; test at `test-dictionaries.R:273`) |
| 1342 | #637 closed 2026-12-18 by PR #642 (0.112.3) | holds (NEWS 0.112.3 names #626, #637) |
| 1343 | #626 closed 2026-12-18 by PR #642 (0.112.3), batch 57 | holds |

Parser (`backlog_moves.sh`, published e3c8296): `list` reads all rows, no WARN; `lanes` on the real file: no UNKNOWN; new pairs `CLASH 17 45: CLAUDE.md · ordered 17 waits on 45`, `CLASH 44 45: data-raw/pretest_inputs.csv, RUNBOOK.md · UNORDERED` (a CLASH is no wait per the parser's header; recorded in `task_plan.md`); `next` `/planning-init #627` (stale after main's tick, above); `free` #627, #638, #644, #645; `unplaced` over the 31 open issues: #640, #641 only.

## Enumeration 2: every open issue (31, 2026-12-19) and where the file places it

| issue | placed |
|---|---|
| #83 | batch 34 (move 25) |
| #201 | batch 34 (move 25) |
| #203 | Singles |
| #224 | Singles |
| #270 | Singles |
| #332 | Singles |
| #366 | Singles |
| #377 | speed track line |
| #410 | speed track |
| #411 | speed track |
| #418 | speed track, minimal-run track |
| #466 | provenance track |
| #487 | speed track |
| #490 | batch 25 (move 17); publish track names it as placed there |
| #491 | batch 23 (move 15) |
| #500 | umbrella, move 15 |
| #502 | umbrella, move 17 |
| #510 | batch 25 (move 17) |
| #537 | umbrella, move 25 |
| #540 | publish track |
| #577 | publish track |
| #616 | batch 60 (move 45); the speed line now points there, not a second placement |
| #630 | batch 58 (move 44) |
| #631 | batch 59 (move 44) |
| #635 | batch 61 (move 46) |
| #636 | batch 60 (move 45) |
| #638 | umbrella, move 44 |
| #640 | the pass's own issue (exempt) |
| #641 | nowhere, deliberately (next pass) |
| #644 | umbrella, move 45 |
| #645 | umbrella, move 46 |

No issue is placed twice; none but #640 and #641 is unplaced. Nothing private in the added lines (scan for hosts, ports, addresses, tunnels, env files, private-repo links: none new).

index, diff and changed files read from file
