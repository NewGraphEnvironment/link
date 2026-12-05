# Code-check round 3: #579 backlog pass (enumeration round)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped; plus "Documentation Staleness". The other stand-alone and Security/Spreadsheet headings not read (the diff is planning prose and issue text; no tool or pattern they name).
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: no heading read; the diff adds no R, shell or spatial code (all headings unread).

Index, diff and changed files read from file.

## Mechanism

Every finding in rounds 1 to 3 has one shape: **a sentence names a source for a fact (the research check, a label, the release list, the code path config_hash takes, the merge state, the gate) and the value was written from a stand-in for that source rather than read from it at the moment of writing.** The stand-ins were: intuition about code (config_hash "for those three"), an earlier listing ("v0.60.0 the latest"), an earlier state ("move 12 in flight"), the previous file's wording carried forward ("move 12 also carries track:wedzin-webmap"), and here a different counter (`wc -w` in place of `research_check.sh`'s prose-word count). Each round's fix re-read only the source the reviewer named, so the claims left on stand-ins survived. This is "A proxy is not the property" crossed with "One fact derived twice": the attribution in the sentence says one artifact, the number came from another.

The candidate set it implies is every added or changed sentence that names a source or a state; enumerated below against `origin/main` at `6256ee7d` (fetched 2026-12-05; the branch's merge base, nothing newer on main) and live GitHub.

## Parser checks

- `list`: parses, rc 0; moves 33, 34, 35 open; 15, 17, 25, 29 waiting.
- `next`: `/planning-init #583`. `free`: #583 (lane E), #585 (lane J).
- `unplaced` fed `gh issue list --state open` (45 issues): prints only `#579`.
- `tick` on a copy, each move not ticked (583, 584, 585, 500, 502, 537, 553): all `TICKED`, rc 0, no stderr about a missing batch section.
- `lanes`: four CLASH lines (33/34 on default/config.yaml; 33/29; 34/29; 35/29), each covered by a `waits on` (34 waits 33; 29 waits 33, 34, 35). `prwaits`: empty.

## Enumeration

Backlog line numbers are of `planning/backlog.md` at HEAD; "A" numbers index the diff's added lines in order.

| # | where | claim | verdict | evidence |
|---|---|---|---|---|
| 1 | Verified (A1) | 2026-12-04 against 46 open issues | holds (history) | issues created before and open at 2026-12-04T12:00Z, 2026-12-05T00:00Z and 07:30Z: 46 each (`gh api issues?state=all`) |
| 2 | Verified (A1-2) | four open issues the file did not place (#580, #577, #575, #573), none with comments | holds | each `comments=0`; none named at 6256ee7d's backlog |
| 3 | Verified (A3) | origin/main b424bbdf, link 0.105.0, pin fresh v0.58.0 | holds (history) | `git show b424bbdf:DESCRIPTION`: Version 0.105.0, `fresh (>= 0.58.0)`, `fresh@v0.58.0` |
| 4 | Verified (A3-4), batch 44, #584 | fresh v0.59.0 (2026-12-03) ships the overlay's `range_mode` and exported `frs_habitat_connect(known =)` | holds | fresh release v0.59.0 2026-12-03T21:22Z; fresh NEWS 0.59.0 |
| 5 | Verified (A5), batch 44, #584 | v0.60.0 (2026-12-04) gives the tables fresh writes a unique key | holds | release 2026-12-04T05:06Z; NEWS 0.60.0 |
| 6 | Verified (A5), batch 44 heading/body, #584 | v0.60.1 (2026-12-04) the latest, adds a test pinning the (four) internals link calls | holds | `gh release list`: v0.60.1 Latest, 2026-12-04T17:33Z; NEWS 0.60.1 "A contract test pins the four fresh internals link calls" |
| 7 | Verified (A5-6) | `lnk_pipeline_connect()` still reaches `.frs_run_connectivity` | holds | origin/main `R/lnk_pipeline_connect.R:101` |
| 8 | Verified (A6) | `default`'s GR row still 0.0349 and 4 | holds | origin/main default thresholds GR row: rear_gradient_max 0.0349, spawn_channel_width_min 4 |
| 9 | Verified (A6-7) | `default_tuned` overrides the whole thresholds file, so #580 reaches default, default_minimal, default_parent | holds (history, at b424bbdf; default_mad did not exist there) | `git ls-tree b424bbdf inst/extdata/configs/`; default_tuned GR row there 0.96/0.97 MAD, own file |
| 10 | Verified (A7-8), batch 45 | stub S3 is the script `tests/testthat/fixtures/publish_488/aws`, copied into place by the test | holds | `git ls-tree` (100755); `test-lnk_publish.R:92-93` |
| 11 | Verified (A8), tracks line (A24) | #566 in flight on its own branch | holds | branch `566-habitat-map-tiles`, PR #578 open, label `in-flight` |
| 12 | Verified (A8-9), batch 46 (A91), #582 | research check flags `species_presence.md` at 3,867 words (#582: "3,867 prose words against 3,000 (`research_check.sh`, 2026-12-04)") | **false** | `research_check.sh research/species_presence.md` → `words=3093 ... FLAG words`; identical in all ten cached versions of the check; file unchanged b424bbdf→origin/main (`git diff --stat` empty); `wc -w` gives 3867 |
| 13 | Verified (A9-10) | the 2026-05-11 parity record flagged on sections, left by move 24 | holds | research_check: `provincial_parity_2026_05_11.md ... FLAG sections`; the only other FLAG |
| 14 | Verified (A10-11), #583 | knowledge has an open read of grayling's FISS workbook records | holds | knowledge#345 open ("the workbook second source"), search `is:open grayling` |
| 15 | Verified (A11-12) | fresh open work on the overlay's indicator matching | holds | fresh#351 open |
| 16 | Verified (A12), singles (A96-98) | #212 closed (2026-11-23), #204 closed (2026-11-27) | holds | `gh issue view`: closedAt 2026-11-23T15:19Z, 2026-11-27T17:40Z |
| 17 | Verified (A13), single #203 (A96) | fresh's two id_segment issues closed, its id_segment-at-assignment move open | holds | fresh#231 closed 2026-11-22, fresh#218 closed 2026-12-04T05:05Z; fresh#322 "Backlog move 5: id_segment identity at assignment" open |
| 18 | Verified (A13-14) | #579's body carries the owner's answers (move 33 first; 17 and 29 wait; 17 provided 33 starts soon; 35 on opus; no FISS wait) | holds | #579 body lines 11-15 |
| 19 | Verified (A14-15) | three umbrellas for moves 33-35 and one research issue | holds | #583, #584, #585 (label umbrella), #582 |
| 20 | Verified (A15-17) | merged after move 12 landed (PR #586, link 0.106.0, 2026-12-05); default_tuned's file is default's with knowledge's fitted cells; default_mad reads default's; both every group on mad | holds | PR #586 merged; origin/main DESCRIPTION 0.106.0; default_tuned/config.yaml description; default_mad has no thresholds file; both method tables 246 `mad` |
| 21 | Moves (A19-21) | rows 33, 34, 35, umbrellas, batch numbers, issue counts, 34 waits 33 | holds | `list`; #583 1 issue, #584 2, #585 2 |
| 22 | Moves (A22) | move 17 waits on 33 and 34 | holds | CLAUDE of #579 answer 2; batch 44 refuses-dup / output moves |
| 23 | Moves (A23), move 29 text (A32) | move 29 waits on 33, 34, 35, which edit its files | holds | `lanes`: CLASH 33/29, 34/29, 35/29 |
| 24 | tracks (A24) | #566, the BULK and MORR tiles trial | holds | #566 title |
| 25 | tracks (A24) | #577, the province's tiles PUBLISH, waits on an export carrying `access` and on the operator's word | holds | #577 body ("An export that carries `access`"; "Waits on: the operator's word") |
| 26 | tracks (A24) | #566, #577, #490 and move 12 also carry `track:wedzin-webmap` | **false** for move 12 | #480 timeline: `unlabeled track:wedzin-webmap 2026-12-04T00:36:44Z`; `gh issue list --label track:wedzin-webmap`: 577, 566, 490 open, 335 and 334 closed; no move-12 member carries it |
| 27 | tracks (A24) | #540 ... "once move 12 lands" | stale (older clause, out of scope by the repo conventions) | move 12 merged (PR #586) |
| 28 | knowledge-waits line (A25) | #346 in batch 17, closed by move 12; #343 a single; #580 in batch 43 | holds | #346 closed 2026-12-05T19:34Z; single line A99; batch 43 |
| 29 | batch table (A26-29) | rows 43-46: tracking issues, member issues, counts, gates | holds | consistent with sections and issue bodies |
| 30 | move 17 text (A30-31) | waits on move 34: "move 34's pin, fresh v0.60.0 or later, refuses duplicate keys" | **contradicts the gate** | batch 44 gate (A67) and #584: "the pin (0.60.1 ... else 0.59.0)"; v0.59.0 does not refuse duplicates (fresh NEWS 0.60.0 introduces it) |
| 31 | move 17 text (A31) | move 33 moves the default family's config_hash again | holds | row 37 |
| 32 | batch 43 (A39-40), #583 | #580: GR rear gradient 0.0349→0.0549, spawning width 4→3, the other four GR values stay | holds | #580 body table (six rows, four unchanged) |
| 33 | batch 43 (A40-41), #583 | values reach default, default_minimal, default_parent, default_mad, which read default's thresholds file | holds | minimal/parent/mad config.yaml declare no thresholds file; `extends: default` |
| 34 | batch 43 (A41-44), #583 | default_tuned's copy written by `data-raw/thresholds_knowledge_fill.R` from default's with knowledge's fitted cells; GR rear gradient already 0.0549, spawning width 4 | holds | script header; default_tuned GR row `0.0249,4,...,0.0549` |
| 35 | batch 43 (A44-46), #583 | default_tuned and default_mad put every group on `mad`; GR spawning sized by `spawn_mad_min` 0.2, converted from 4 m | holds | method tables; both GR rows `spawn_mad_min` 0.2; default provenance "MAD ranges ... converted from the width minima; link#307" |
| 36 | batch 43 (A46-47), #583 | config_hash moves for every default-family bundle: each hashes default's config.yaml, which holds the thresholds file's checksum | holds | `R/lnk_log.R` `.lnk_config_files()`: every config.yaml on the extends chain; default/config.yaml:243-251 checksum for `parameters_habitat_thresholds.csv` |
| 37 | batch 43 (A48), #583 | no output token moves | holds | `R/lnk_vocabulary.R:13`: threshold tuning gets no token |
| 38 | batch 43 (A48-50), #583 | the issue names a branch commit; gate cites the merged commit | holds | #580 cites knowledge `a6211b35` "at knowledge's branch commit"; that commit is now in knowledge main (compare: behind 131, ahead 0); knowledge#280 closed |
| 39 | batch 43 (A52), #583 | `README.md` prints GR's values in force | holds | origin/main README.md:41 (`GR 0.0249 4 0.0349 1.5`) |
| 40 | batch 43 (A52), #583 | PARS vignette prints its cached run's values, rebuilt by move 12 (PR #586) | holds | PR #586 files: `inst/vignette-data/pars*.{gpkg,rds}`, `data-raw/wsg_vignette_data.R` |
| 41 | batch 43 (A53) | move 17 waited on move 32 | holds | 6256ee7d's move 17 waits list |
| 42 | batch 43 Touches (A37) | every listed path exists | holds | `git cat-file -e` on each |
| 43 | batch 44 (A61-63), #584 | #573: range_mode per bundle, contain when absent, gate's containment same rule, BABL sockeye measurement | holds | #573 body checklist |
| 44 | batch 44 (A63-66), #584 | #132: call `frs_habitat_connect(known =)` for `.frs_run_connectivity`, bcfishpass lists BT, CH, CO, ST, WCT rearing / BT upstream; MORR ST; April figure | holds | #132 shipped-shape note; figure from the 2026-04-30 MORR work (`research/dimensions_audit.md`), issue filed 2026-05-05 |
| 45 | batch 44 (A69) | `.frs_run_connectivity` leaves the pinned internals | holds (plan consequence) | `R/lnk_preflight_fresh.R:230` lists it |
| 46 | batch 44 (A69-71), #584 | the range rule reaches the gate through `.lnk_habitat_gate_overlay(cfg, loaded)`, which every caller of `lnk_habitat_gate()` already uses | holds for every runtime caller | `R/lnk_pipeline_run.R:415`, `data-raw/habitat_variants_build.R:922,1075`, `data-raw/wsg_recompute_one.R:136`; the unit test passes its own frame and is on the Touches line |
| 47 | batch 44 (A71-72), #584 | v0.60.0 refuses a table holding duplicate keys; known-spawning choice can move output | holds | fresh NEWS 0.60.0, 0.59.0 |
| 48 | batch 44 Touches (A59) | every listed path exists | holds | `git cat-file -e` |
| 49 | #584 "If we do it" | the provincial runs read the latest fresh | **contradicts the gate** (as row 30) | gate's 0.59.0 alternative is not the latest |
| 50 | batch 45 (A80-81), #585 | the test name; exited 1 once, then passed 105 reruns | holds | `test-lnk_publish.R:401`; #575 body "105 of 105 times over three reruns" |
| 51 | batch 46 (A92-93), #585 | `data-raw/wsg_species_presence_map.R`, `data-raw/logs/presence_range_515/README.md` and CLAUDE.md status blocks cite sections by heading | holds, and complete | `git grep species_presence.md`: headings cited only there (map.R:19, presence_range_515 README:7, CLAUDE.md three headings); NEWS, RUNBOOK, presence_check_402 cite the file only; research/README.md on Touches |
| 52 | #582 | under 3,000 words is the limit | holds | `research_check.sh` `WORDS_MAX=3000` |
| 53 | #582 | move 29 (#553) edits this file | holds | batch 38 Touches; CLASH 35/29 |
| 54 | #583 "If we never do" | rearing stops at 3.49 % where the catch rate holds to 5.49 % | holds | #580 body |
| 55 | singles (A99-100) | #343 and #322 left open in batch 17 by move 12, done by hand once the drafted knowledge issue is filed, on the owner's word | holds | PR #586 body: "Relates to #343 and #322 ... mark each done by hand once the knowledge issue is filed"; both open |
| 56 | single #389 (A101) | `default_mad` written and proved on five groups by move 12; province-wide run rides move 17 on the operator's word | holds | PR #586 body lines 4, 16, 31; #389 open |
| 57 | private refs | no host, tunnel, port or private repo name in added lines or bodies | holds | grep over the diff's `+` lines and the four bodies |

## Findings

- **[severity: bug]** planning/backlog.md:72 (Verified block), planning/backlog.md:843 (batch 46), and #582's body — the research check does not report 3,867 words for `research/species_presence.md`; it reports 3,093 prose words (`research_check.sh` → `words=3093 sections=0 verified=2026-11-29 FLAG words`, the same in every cached version of the check; the file is unchanged since b424bbdf). 3,867 is `wc -w`, which counts table rows the check excludes. #582 states it explicitly as "3,867 prose words against 3,000 (`research_check.sh`, 2026-12-04)", and the same figure is in `planning/active/task_plan.md:92` and `findings.md:63`. The file is 93 words over the limit, not 867, which changes how much move 35's batch 46 has to cut. Fix: 3,093 in all four places and in #582.
  - **Rule:** code-check.md, A proxy is not the property

- **[severity: fragile]** planning/backlog.md:552-553 (move 17's waits) and #584's opening — "move 34's pin, fresh v0.60.0 or later, refuses duplicate keys" and "the provincial runs read the latest fresh" state the pin as decided, while batch 44's gate (backlog line 819 and #584) leaves it open: "0.60.1 once link's working tables are shown to hold no duplicate key, else 0.59.0". Under the 0.59.0 outcome both sentences are false (0.59.0 neither refuses duplicates nor is the latest). Fix: "move 34's pin (0.60.1, or 0.59.0 if link's working tables hold duplicate keys)" and drop or condition "the latest".
  - **Rule:** code-check.md, One fact derived twice

- **[severity: fragile]** planning/backlog.md:139 (tracks line) — "#566, #577, #490 and move 12 also carry `track:wedzin-webmap`": move 12's umbrella #480 lost that label at 2026-12-04T00:36Z (timeline `unlabeled`), before the pass read at b424bbdf, and no move-12 member carries it (`gh issue list --label track:wedzin-webmap`: 577, 566, 490 open). The "move 12" part is the older clause, but the diff rewrote this exact list (adding #577) without re-reading the labels, so it re-asserted it. Fix: "#566, #577 and #490 also carry". (The same line's "#540 ... once move 12 lands" is stale too; it is an older clause the conventions put out of scope.)
  - **Rule:** code-check.md, Written data outlives the fix
