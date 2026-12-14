# /code-check branch, round 3 (#553): base 5532336b, head 71c72b00

## Checklist read

- code-check-python.md: read in full (applies only to `decide.py`; standard library only, CSV I/O).
- code-check-r.md: read by heading: `on.exit()` at top level, a `data-raw/` script must load the source tree, `$` partial matching, `match()` NA, `read.csv`/`write.csv` quoting, `system2(stdout = TRUE)`, `Rscript -e`, `load_all()` refuses below the floor.
- code-check-shell.md: read by heading: `if ! cmd; then rc=$?`, a `pgrep -f` waiter, `set -u` traps, a failed `cd`, `a && b || c`, `wait` with no argument, `pipefail` with `head`, Actions `run:` with no `shell:`, `grep -c` exit 1, `mktemp` templates, `&` binding to an `&&` list.
- code-check-spatial.md: read by heading: bcdata `filter()` builds values first, `st_intersection()` geometry collections, `st_make_valid()` rewriting valid geometry (for `ranges_eleven.R`).
- code-check.md: every H3 under `## Mechanisms` (fourteen), plus "A preview flag is only safe if it previews" and "Do not edit files a long test run is reading".
- index, diff and changed files read from file.

## Findings

- **[severity: bug]** research/species_presence.md:3 — the header's Status still reads "the 2026-12-12 check flags 95 cells, all kept". The check that flags 95 is `presence_check_516/after/` (stamp `date: 2026-12-13 04:17 UTC`, `flagged: 95`); the 2026-12-12 check (`presence_check_516/stamp.txt`) flagged 223. Round 2 fixed the same date in the body (line 121, "The 2026-12-13 check, on the decided tables, flags 95 cells") and in the Verified list, but not in this Status clause on the same line.
  - **Rule:** code-check.md, "One fact derived twice" (the fix reached one of two copies); agent-operations §3, "Documents that share an ancestor corroborate nothing" ("when one instance is stale, grep for the sentence, not the file").
- **[severity: bug]** planning/active/progress.md:83 — "KOTL 24.6 vs 4.8 min". `data-raw/logs/kokanee_return_516/build.log` prints `[wsg_run_one] KOTL done in 24.7 min (persist=zz553_ship)`, which the README (24.7) and CLAUDE.md ("about 25") already follow. Third value for one measurement.
  - **Rule:** code-check.md, "One fact derived twice"; writing.md, "State each claim by the code's definition" (a number checked against memory, not the artifact).
- **[severity: fragile]** data-raw/logs/presence_check_516/README.md:11-16 — NO-SOURCE: the `fresh_default.barriers` run id (`20261103_163715-269b585a`, "241 groups, 0.78.2"), "bcfishobs.observations loaded 2026-12-01" and its loader version id, and "(two changed text)" about the seed's refreshed stories appear in no committed artifact of this run. `stamp.txt` and `after/stamp.txt` record the link sha, record counts and tracker counts, but not which barriers build or which observations load the measures read, and the tracker commit (`53395514`) folds the refresh into the decisions, so the "two" cannot be recounted. They were read from the database at the time and cannot be checked later; either drop them or note that they were read live and not stamped.
  - **Rule:** provenance.md, "A recipe identity and a result identity" (the inputs a measurement read belong in its record); code-check.md, "Verification that reads its own output".
- **[severity: fragile]** data-raw/logs/presence_literature_590/README.md:26 — "(none of the eleven cells holds a spawning record)": NO-SOURCE for five of the eleven. `calls.csv`'s `records` column gives a life stage for OKAN ST, TESR CM, BEAV/LIAR/LMUS CM ("no spawning stage" / "none of a spawning stage") and ATLL CH ("rearing location"), but none for KUSR CH, SIML ST, TUTR ST, ULRD CH and ULRD CM, and no committed file records their stages (the claim rests on a live `bcfishobs.observations` read).
  - **Rule:** agent-operations §3, "Documents that share an ancestor corroborate nothing" (check the quantifier "none of the eleven" against per-member evidence).
- **[severity: fragile]** planning/active/task_plan.md:22 and :11 — line references that do not point where they say: the hard-coded connection is at `data-raw/wsg_species_presence_check.R:90`, not `:87` (line 87 reads `regions`; it was 90 at the baseline `0ee6d496` too); and `R/lnk_presence_measures.R:439-446` is given for five columns including `n_counting`, which is at line 433.
  - **Rule:** agent-operations §3, "Measure before you characterise" (refs stated from memory).
- **[severity: fragile]** data-raw/logs/kokanee_return_516/build.sh:14 — `mk()` reuses `$TMP/wt_<state>` whenever the directory exists (`[ -d "$d" ] ||`) and never checks that it is checked out at the sha passed in. Rerunning with a new ship sha against the same scratch dir silently builds the old tree, while the README credits the sha given on the command line. Check `git -C "$d" rev-parse HEAD` against `git rev-parse "$2^{commit}"` and refuse a mismatch. (The exit-status handling added in round 2 is correct: in `if ( … ) > log 2>&1; then rc=0; else rc=$?; fi` the `else` branch's `$?` is the condition's own status, errexit is off inside the condition, and a failed `git worktree add` masked inside `$(mk …)` still surfaces as a failed `cd` → `FAILED … rc 1`.)
  - **Rule:** code-check.md, "A proxy is not the property" (a directory's existence stands in for "worktree at this ref").

No remaining machine state (container names, disk space, library paths, absolute home paths) in text the branch added outside the parked `### Resume` block and the accepted host label / hard-coded local connection; the one disk mention left is in `review-plan.md` (accepted).

## Enumeration

Rows: 72. Verdicts: SUPPORTED 65, WRONG 4 (rows 36, 66, 67, 71), NO-SOURCE 3 (rows 44, 47, 53). Database-free checks: config overlay merge in Python (main vs HEAD), `shasum -a 256`, `lnk_vocabulary_resolve()` on all eight bundles from a detached worktree (removed), Zotero sqlite read-only, the knowledge repository's git objects.

| # | file | claim | source | verdict |
|---|---|---|---|---|
| 1 | NEWS.md | KO's rule: lake not on DFO list, or above O. nerka barrier with lake above; `KO` only, introduced counted | knowledge `research/kokanee_sockeye.md` @ eea8bb0a; `kokanee_rule.R` | SUPPORTED |
| 2 | NEWS.md | reproduces every count the review published | `presence_check_516/kokanee_rule.txt` | SUPPORTED |
| 3 | NEWS.md | calls 126 groups present | `kokanee_calls.csv` (126 present) | SUPPORTED |
| 4 | NEWS.md | KOTL, NATR, PARS meet it and stay | `measures.csv` KO rows (37 lake / 132 above; 5 above; 14 / 18) | SUPPORTED |
| 5 | NEWS.md | CARP a test value with no record, removed | `cells.csv` CARP KO `n_records` 0; overlay has no CARP ko row | SUPPORTED |
| 6 | NEWS.md | eleven groups with records stay absent (lake records all known sockeye, or none in lake / above) | `kokanee_calls.csv` undecided rows | SUPPORTED |
| 7 | NEWS.md | KO present in 129 groups | overlay (129 `ko,t`); `after/summary.csv` | SUPPORTED |
| 8 | NEWS.md | all 138 pending tracker rows decided; pauses nothing | tracker (KO 126 add, 11 keep, 1 remove; no pending); `species_modelled.csv` | SUPPORTED |
| 9 | NEWS.md | KUSR CH added, *Field Key* Bennett Lake tributaries; other ten absent | `presence_literature_590/calls.csv` | SUPPORTED |
| 10 | NEWS.md | `acc-v10` for the five `default` bundles; cut/grad/flow unchanged, no other bundle moves | `lnk_vocabulary_resolve()` run on 8 bundles; `vocabulary.csv` | SUPPORTED |
| 11 | NEWS.md | BRID 546.2 km accessible, only KO moves on identical segments | `km.csv` 452.95 + 93.24; `same_seg.csv` | SUPPORTED |
| 12 | NEWS.md | KUSR 1,337.8 km, segments unchanged, only CH | `km.csv`; segments 21,558 both | SUPPORTED |
| 13 | NEWS.md | KOTL KO 1,997.9 km; BT rearing 13 segs 5.0 km, WCT 4 segs 1.4 km | `km.csv` 1493.21 + 504.7; `same_seg.csv` 13 / 5.033, 4 / 1.449 | SUPPORTED |
| 14 | NEWS.md | KO gradient new cuts in 21 groups; 660 lines in 108 groups | `scale.txt`, `scale.csv` | SUPPORTED |
| 15 | CLAUDE.md | Status (2026-12-13); plan gate 2026-12-12 | commit dates (UTC); issue gate | SUPPORTED |
| 16 | CLAUDE.md | 126 added, 3 kept, CARP removed, eleven absent, 129, none pending | as rows 3-8 | SUPPORTED |
| 17 | CLAUDE.md | KUSR CH added, ten kept absent | `calls.csv` | SUPPORTED |
| 18 | CLAUDE.md | 2026-12-12 measures byte-identical to 2026-12-04's | md5 of both `measures.csv` = 554af23a… | SUPPORTED |
| 19 | CLAUDE.md | reproduces every count from the 0.89.0 measures | `kokanee_rule.txt`; `presence_check_501/stamp.txt` 0.89.0 | SUPPORTED |
| 20 | CLAUDE.md | KOTL BT 5.0 km, WCT 1.4 km | `same_seg.csv` | SUPPORTED |
| 21 | CLAUDE.md | KOTL about 25 min against 5 on main | `build.log` 24.7 / 4.8 | SUPPORTED |
| 22 | CLAUDE.md | CH's 0.15 gradient sits where GR's already cut | `parameters_fresh.csv` (CH, GR 0.15); KUSR segments equal | SUPPORTED |
| 23 | RUNBOOK.md | 129 groups at #516; eleven absent | overlay; `kokanee_calls.csv` | SUPPORTED |
| 24 | RUNBOOK.md | `default` pauses nothing since #516 (`acc-v10`); KO from `acc-v5`; RB until #501 (`acc-v7`) | `species_modelled.csv`; old RUNBOOK text | SUPPORTED |
| 25 | RUNBOOK.md | NATR overlay row example: "5 above a barrier…" (2026-12-12) | overlay line 164; `measures.csv` NATR KO above 5 | SUPPORTED |
| 26 | research/kokanee_presence.md | Verified 2026-12-12; measures run 2026-12-12 | `presence_check_516/stamp.txt` | SUPPORTED |
| 27 | research/kokanee_presence.md | paused 2026-11-01 (#432); four test values; 137 groups with records unmarked | main `species_modelled.csv`; `summary.csv` KO absent_recorded 137 | SUPPORTED |
| 28 | research/kokanee_presence.md | knowledge's file at `eea8bb0a` | knowledge git: eea8bb0a ancestor of merge 16d874fb, file unchanged | SUPPORTED |
| 29 | research/kokanee_presence.md | SK records above a barrier would add ADMS and DRIR | knowledge `kokanee_sockeye.md` l.161 | SUPPORTED |
| 30 | research/kokanee_presence.md | 2026-12-12 measures byte-identical to 2026-12-04 | md5 | SUPPORTED |
| 31 | research/kokanee_presence.md | table: 126 / KOTL NATR PARS / 5 sockeye-lake groups / 6 no-lake groups / CARP | `kokanee_calls.csv`; `cells.csv` | SUPPORTED |
| 32 | research/kokanee_presence.md | 129 groups, all in 241-group run | presence copy + overlay: 241 groups with a modelled species, every KO group among them | SUPPORTED |
| 33 | research/kokanee_presence.md | 0.15; 21 groups; 1,310 lines; 660 in 108 groups; counted before exclusions | `scale.txt`, `scale.csv`, `scale.R` header | SUPPORTED |
| 34 | research/species_presence.md:3 | Verified 2026-12-13; 2026-12-12 (`presence_check_516/`), 2026-12-13 (`after/`); literature read 2026-12-13 | both stamps; `decide.py` DATE; `ranges_eleven.csv` committed 04:14 UTC 12-13 | SUPPORTED |
| 35 | research/species_presence.md:3 | Status: 248 added, 12 removed, 96 kept, none pending | tracker counts | SUPPORTED |
| 36 | research/species_presence.md:3 | Status: "the 2026-12-12 check flags 95 cells, all kept" | `after/stamp.txt` 2026-12-13 flagged 95; `stamp.txt` 2026-12-12 flagged 223 | WRONG (2026-12-13) |
| 37 | research/species_presence.md:7 | overlay 262 rows: 120 added, 11 removed, LARL GR + UTRE CH, 129 ko | overlay: 129 ko t, 120 non-ko t, 13 non-ko blank | SUPPORTED |
| 38 | research/species_presence.md:105 | eleven read 2026-12-13; KUSR CH added; ten absent, Liard chum BEAV/LIAR/LMUS | `calls.csv`; `decide.py` | SUPPORTED |
| 39 | research/species_presence.md:117 | CARP removed on 2026-12-12 (#516) | tracker CARP KO `remove`, 2026-12-12 | SUPPORTED |
| 40 | research/species_presence.md:119 | 129 present, eleven absent (2026-12-12) | overlay; calls | SUPPORTED |
| 41 | research/species_presence.md:121 | 2026-12-13 check flags 95, every one decided keep | `after/disagreements.csv` 95 rows, all `keep` in tracker | SUPPORTED |
| 42 | research/README.md | three choices, 129 groups, eleven absent; eleven settled (#590) | as above | SUPPORTED |
| 43 | presence_check_516/README.md | m4, 2026-12-12, 0.108.1 at `f178ae3f` | `stamp.txt` | SUPPORTED |
| 44 | presence_check_516/README.md:12-14 | barriers run `20261103_163715-269b585a` (241, 0.78.2); bcfishobs loaded 2026-12-01, version id | no committed artifact of this run | NO-SOURCE |
| 45 | presence_check_516/README.md:14 | byte-identical to `presence_check_542` (md5 554af23a…) | md5 | SUPPORTED |
| 46 | presence_check_516/README.md:15-16 | seed added no row, refreshed 138 pending rows | `stamp.txt` "0 added, 138 pending refreshed" | SUPPORTED |
| 47 | presence_check_516/README.md:16 | "(two changed text)" | none (refresh committed with the decisions) | NO-SOURCE |
| 48 | presence_check_516/README.md | Numbers table 126 / 11 (named) / 3 / 1 / 129 | `kokanee_calls.csv`, overlay | SUPPORTED |
| 49 | presence_check_516/README.md | no call moved between 0.89.0 and this run | `kokanee_rule.txt` | SUPPORTED |
| 50 | presence_check_516/README.md | reach: 21 named groups; 1,310 lines in all 129; 660 in 108; every KO group in 241 run | `scale.txt`, `scale.csv`; row 32 | SUPPORTED |
| 51 | presence_literature_590/README.md | McPhail (2007) held nowhere; Zotero `44PTFGQ3`, PDF `7X6WHQKN` | Zotero sqlite (title and PDF name match) | SUPPORTED |
| 52 | presence_literature_590/README.md | range layer read 2026-12-13 | `ranges_eleven.csv` commit 2026-12-13 04:14 UTC | SUPPORTED |
| 53 | presence_literature_590/README.md:26 | none of the eleven cells holds a spawning record | `calls.csv` gives stage for 6, not KUSR, SIML, TUTR, ULRD CH/CM | NO-SOURCE (five cells) |
| 54 | presence_literature_590/README.md | per-cell table: pages 124, 83, 96, 95-96; "one record, in a lake"; "each group holds one record" | `calls.csv` | SUPPORTED |
| 55 | kokanee_return_516/README.md | built 2026-12-13, 04:19 to 04:57 UTC, one at a time | `build.log` | SUPPORTED |
| 56 | kokanee_return_516/README.md | main `5532336b` (0.108.1), ship `ffc49ec4`; tokens acc-v9 / acc-v10 | DESCRIPTION at 5532336b; test pins; resolver; no R/ or inst/ change ffc49ec4..HEAD | SUPPORTED |
| 57 | kokanee_return_516/README.md | segments 7,589/7,688; 21,558/21,558; 38,636/39,409 | `km.csv` | SUPPORTED |
| 58 | kokanee_return_516/README.md | km table BRID / KUSR / KOTL | `km.csv` | SUPPORTED |
| 59 | kokanee_return_516/README.md | KO lifts 0/15, 0/0, 55/55 | `lifts.csv` | SUPPORTED |
| 60 | kokanee_return_516/README.md | KUSR's one CH record 1989, before 1990 floor | `calls.csv`; `parameters_fresh.csv` CH 1990-01-01 | SUPPORTED |
| 61 | kokanee_return_516/README.md | BT loses 13 (5.0), WCT gains 3 loses 1 (1.4); three directly, one through a moved line | `same_seg_lines.txt`, `same_seg.csv` | SUPPORTED |
| 62 | kokanee_return_516/README.md | BT rearing 2,166.7 → 2,161.6; spawning 1,027.0 → 1,029.1; accessible unchanged | `km.csv` | SUPPORTED |
| 63 | kokanee_return_516/README.md | KOTL 24.7 min vs 4.8 | `build.log` | SUPPORTED |
| 64 | task_plan.md | moves 12, 23, 26, 27, 28, 31 to 35 done | `planning/backlog.md` moves table | SUPPORTED |
| 65 | task_plan.md | `presence_check_501` md5 234bf7d8…, 0.89.0 `4a3df5ed`, unchanged to v0.95.1 | md5; `presence_check_501/stamp.txt`; git log of the file | SUPPORTED |
| 66 | task_plan.md:11 | `R/lnk_presence_measures.R:439-446` holds the five columns | `n_counting` at line 433 | WRONG (433-446) |
| 67 | task_plan.md:22 | connection hard-coded at `wsg_species_presence_check.R:87`, `wsg_run_one.R:74` | lines 90 and 74 | WRONG (:90) |
| 68 | task_plan.md | other line refs (`:24`, `:285`, `lnk_presence_check.R:442-446`, `lnk_vocabulary.R:213-233`, `lnk_observation_records.R:267-277`, test and RUNBOOK lines at baseline) | files at HEAD / `0ee6d496` | SUPPORTED |
| 69 | task_plan.md | `species_presence.md` 2,820 words tables excluded, ~180 headroom | `wc -w` at `0ee6d496`: 3,594 / 2,820 | SUPPORTED |
| 70 | task_plan.md | main moved only `CLAUDE.md`, `NEWS.md` among plan files (v0.108.1) | `git diff --name-only 5a538df ea197d82` | SUPPORTED |
| 71 | progress.md:83 | "KOTL 24.6 vs 4.8 min" | `build.log` 24.7 | WRONG (24.7) |
| 72 | progress.md / findings.md | 128 cells re-pinned (126 + CARP + KUSR); `presence_check_501` at 0.89.0 `4a3df5ed`; 3,594 words; four `ko,t` rows "#106"; eleven #590 rows `keep` 2026-11-01; 137 + 1 pending KO | overlay merge main vs HEAD (128: 126 ko added, 1 ko removed, 1 ch added); stamps; main tracker | SUPPORTED |


(Row 72 groups the remaining numeric claims in progress.md and findings.md, each checked.)
