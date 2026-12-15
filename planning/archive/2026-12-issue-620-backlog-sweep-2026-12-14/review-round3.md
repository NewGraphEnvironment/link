# Code-check round 3: backlog pass for #620 (move 41, batch 55, #616 on the speed track, #593 closed)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped). No standalone-rule heading names a tool or shape this diff uses (the diff is planning markdown and two issue bodies), so none read beyond the index.
- `code-check-r.md`: "Cross-function consistency for label/string normalization" (the diff's subject is a case-folding mismatch between `is_present()` and `.lnk_presence_fn()`). The rest not read: the diff adds no R code; every other heading (about 150) names a tool or shape the diff does not use.
- `code-check-shell.md`: no heading read; the diff adds no shell. All headings unread (about 110).
- `code-check-spatial.md`: no heading read; nothing spatial. All headings unread (about 110).

index, diff and changed files read from file

## The mechanism

Rounds 1 to 3 found one shape: a sentence about *which routes* carry species codes into `is_present()` was written from one route (the issue's cited lines, or `lnk_pipeline_run()`'s) and then stated as if that route were the whole population. Round 2's "every reader passes lower case" generalised the pipeline's route to every exported reader; this round's instance is the converse, a parenthetical that names only the pipeline as the route by which the package's own runs reach `lnk_pipeline_access()`, when the recompute and the variants build reach it through the exported `lnk_access()`.

Where it reaches (every sentence that names a route or a caller population for `is_present()`): batch 55's "own runs" parenthetical (B9), its "all exported, pass ... as given" sentence (B11), the outside-caller consequence (B12), the refusal consequence (B14), the Order row's why-here (O1), the Verified paragraph's readers clause (V7), and the umbrella's copy of batch 55 (U4). Each was executed against `origin/main` below; only B9 (and its copy in U4) is short.

Callers enumerated by grep, not by the issue: `git grep -n 'is_present\|lnk_pipeline_access(\|lnk_access(\|lnk_mapping_code(\|\.lnk_mapping_code_persist(' origin/main -- R/ data-raw/*.R` gives: `lnk_pipeline_access()` reached from `R/lnk_pipeline_run.R:378` (species `tolower`ed at :373) and from `R/lnk_access.R:200,213` (species `tolower`ed at :129); `lnk_access()` called by `data-raw/wsg_recompute_one.R:200` and `data-raw/habitat_variants_build.R:906`; mapping code reached only through `.lnk_mapping_code_persist()` (`R/lnk_mapping_code.R:242` `tolower`, residence sets lower-cased by `.lnk_species_residence()`), from `R/lnk_pipeline_run.R:424` and `data-raw/wsg_recompute_one.R:224`.

## Findings

- **[severity: fragile]** `planning/backlog.md:1108-1109` (batch 55), and the same sentence in the drafted umbrella body (`umbrella_41.md`, "Why here") — "The package's own runs pass lower-case codes (the pipeline lower-cases species before `lnk_pipeline_access()`'s three calls, and the persist path's caller lower-cases them before mapping code asks)". The conclusion holds, but the parenthetical that gives its evidence names one of two routes into `lnk_pipeline_access()`. The recompute (`data-raw/wsg_recompute_one.R:200`) and the variants build (`data-raw/habitat_variants_build.R:906`) reach it through the exported `lnk_access()`, which lower-cases at `R/lnk_access.R:129` (`sp_set <- tolower(species)`), not through the pipeline. A move 41 planner checking "no persisted output moves" from this sentence would check `lnk_pipeline_run.R` and miss the recompute's route, which is the one that rewrites `streams_access` and `streams_mapping_code` province-wide; and it leaves unsaid why `lnk_access()`, also exported, is rightly absent from the next sentence's list of three. The findings draft named it (`R/lnk_pipeline_run.R`, `R/lnk_access.R`); the rewrite dropped it. Suggested: "(the pipeline and `lnk_access()`, which the recompute calls, lower-case species before `lnk_pipeline_access()`'s three calls, and ...)". Fix both copies before the umbrella is filed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (the restatement that names a population by member list)

## Enumeration

Every sentence or claim-bearing cell the diff adds or changes in `planning/backlog.md`, every sentence of the two draft bodies, and each copy of a fact the diff states.

| id | where | claim | verdict | evidence |
|---|---|---|---|---|
| V1 | Verified | 2026-12-14 against 31 open issues | holds | frozen set in findings.md lists 31; #593 closing later is stated at V14 |
| V2 | Verified | read the two open issues the file did not place (#615, #616); neither had comments | holds | `unplaced` on the written file prints only #620; `gh issue view 615/616 --json comments` length 0 each |
| V3 | Verified | premises against `origin/main` c53bfc39, link 0.109.0 | holds | `git show c53bfc39:DESCRIPTION` Version 0.109.0; `git diff --stat c53bfc39 origin/main -- R/` touches only catalog, publish, scenario_export, tiles files, none cited |
| V4 | Verified | `is_present` is `function(sp) sp %in% present` | holds | `git show origin/main:R/lnk_presence.R` line 126 |
| V5 | Verified | `present` holds the table's species column names, lower case in every bundled table | holds | `R/utils.R:187` `.lnk_presence_species_cols()` = `setdiff(names(x), ...)`; headers of all four bundled `wsg_species_presence.csv` lower case; both overlays' `column` values lower case |
| V6 | Verified | `"BT"` reads FALSE, no warning | holds | follows from V4/V5; #615 body |
| V7 | Verified | own runs pass the readers (three calls in access.R; mapping code via `.lnk_presence_fn()`) lower-case codes | holds | access.R:175, :218, :239; run.R:373 and access.R:129 `tolower`; mapping_code.R:242 and `.lnk_species_residence()` `tolower` |
| V8 | Verified | kokanee README records KOTL 24.7 vs 4.8 min, one build each, no step timed | holds | `kokanee_return_516/README.md:52`; #616 body "Not measured: which step" |
| V9 | Verified | crate snapshot contract, fwapg default-walk decision, fresh `id_segment` move all still open | holds | crate#66 open; link#366 open, its single waits on fwapg#36, open; fresh#322 open |
| V10 | Verified | no open fresh or knowledge work on these subjects (four searches each) | holds | re-run: 0 for each of 8 queries; positive control `repo:.../knowledge is:open presence` returns 7 |
| V11 | Verified | research check flags 2 files, provenance on age (2026-10-13), parity record on sections | holds | `research_check.sh`: two FLAG lines, exactly these |
| V12 | Verified | a search found no issue on the provenance file | holds | `search/issues repo:.../link is:issue upstream_input_provenance` total 0 |
| V13 | Verified | parity record is a historical file move 24 left as it is | holds | same wording on six earlier Verified paragraphs (backlog.md:37, 46, 60, 72, 94, 108) |
| V14 | Verified | #593 closed by PR #618 (0.110.0) after the report, before the go | holds | #593 closedAt 17:47:08Z; PR 618 mergedAt 17:47:06Z; park commit ca3e3598 at 17:27Z; NEWS 0.110.0 cites #593; resume merge eda70fd1 at 03:46Z next day |
| V15 | Verified | one umbrella filed, for move 41; #616 joins the speed track | holds (as the build will leave it) | plan phase 3 files the umbrella and attaches #616 |
| M1 | Moves row | `- [ ] 41`, #99041, batch 55, open, lane M, no waits, sonnet; 7 cells | holds | `list` parses it; 7 cells; lane M used by no other row; `lanes` FREE against 15, 17, 25, 37, 38, 40 |
| O1 | Order row 55 | one function and its test; own runs pass lower case, so no output moves; a refusal goes to the owner and the build is then not headless; 7 cells | holds | true of the fold path the plan expects, refusal path named in the same cell; 7 cells; "own runs" as V7 |
| T1 | speed track | #616: KOTL's `default` build took about five times as long once kokanee was modelled, cause not measured | holds | 24.7 / 4.8 = 5.1; #616 title and body |
| T2 | speed track | a step-timed rebuild says which step, the next provincial run's per-group minutes whether other kokanee groups slowed | holds | #616 body, its last paragraph, same split |
| T3 | publish track | #593 ... (closed by PR #618) | holds | #593 CLOSED; PR 618 merged |
| B1 | batch 55 | heading; carried by move 41, #99041 | holds | matches M1 and O1 |
| B2 | batch 55 | Touches: five files | holds | all five exist on origin/main; `lanes` reads them |
| B3 | batch 55 | #615: `is_present(sp)` is `sp %in% present`, lower case in every bundled table, `is_present("BT")` FALSE, as one evidence script read every species absent during move 29 | holds | V4, V5; #615 body "during #553"; move 29 is #553 (`list`) |
| B4 | batch 55 | the issue's two options: fold (`tolower(sp)`) or refuse | holds | #615 body "Options:" |
| B5 | batch 55 | a mechanism, so the plan decides it | holds | gate `—` in O1 |
| B6 | batch 55 | the issue calls folding the smaller change | holds | #615 "Folding is the smaller change" |
| B7 | batch 55 | `.lnk_presence_fn()`'s named-logical branch folds, from #351, and a test holds it equal to `lnk_presence()` | holds | pipeline_mapping_code.R:275-276 `tolower`; test-lnk_pipeline_mapping_code.R:77 "(#351)" `expect_identical(..., mc_build(presence = pres))` |
| B8 | batch 55 | so a refusal edits that reader and its test too | holds (a plan consequence, per the cross-function consistency rule) | B7 |
| B9 | batch 55 | own runs pass lower case (the pipeline lower-cases before access's three calls, the persist path's caller before mapping code) | **short**: conclusion holds, the parenthetical omits `lnk_access()`, the recompute's and variants build's route | access.R:129; wsg_recompute_one.R:200; habitat_variants_build.R:906 |
| B10 | batch 55 | so no persisted output and no token moves | holds | every persisting route lower-cases (B9's evidence, run.R:373, mapping_code.R:242) |
| B11 | batch 55 | `lnk_pipeline_access()`, `lnk_pipeline_mapping_code()`, `lnk_mapping_code()`, all exported, pass their species to `is_present()` as given | holds | NAMESPACE exports all three; access.R uses `names(barriers_per_sp)` raw; `.lnk_mc_species()` returns caller species unchanged (cfg-derived ones lower-cased) and the loop calls `present_fn(sp)` |
| B12 | batch 55 | an outside caller passing upper case with an `lnk_presence()` object gets a silent skip or an empty mapping code | holds | access.R:239 `next`; pipeline_mapping_code.R `present_fn(sp)` FALSE writes `""` |
| B13 | batch 55 | Done when: answers or refuses, a test pins it, `@return` bullet and example say which | holds | lnk_presence.R roxygen has `@return` bullet for `is_present` and the example at line 62 |
| B14 | batch 55 | under refusal those callers get an error where they got FALSE, a skip or an empty code, so the plan puts it to the owner, not headless | holds | follows from B11, B12; matches O1 |
| B15 | batch 55 | no open move touches these files | holds | `lanes`: FREE for 41 against every open move |
| C1 | Closed | #593 closed 2026-12-14 by PR #618 (0.110.0), on the publish track, change tiles of `default` against `default_tuned` on BULK and MORR, after the report and before the go | holds | V14; NEWS 0.110.0 first bullet |
| U1 | umbrella | If we do it / If we never do | holds | same as #615's own opening; move 29 = #553 |
| U2 | umbrella | move 41 of `planning/backlog.md` (#620's pass); `/planning-init` | holds | M1 |
| U3 | umbrella | a batch too big for one PR is split, the rest filed unplaced | holds (process text) | the sweep's umbrella template |
| U4 | umbrella | Why here | identical to batch 55 word for word (B3 to B15), so B9's shortfall is here too | word-level diff of the two texts: no difference |
| U5 | umbrella | Touches | identical to B2 | |
| U6 | umbrella | decided at the gate: nothing yet; the plan picks, a refusal to the owner | holds | B5, B14 |
| U7 | umbrella | table row #615 and its title | holds | title matches `gh issue view 615` exactly |
| R1 | research body | If we do it / If we never do: the file tells a reader `bcfishobs_sha` pins the bcfishobs code, which 0.82.0 retired | holds | `research/upstream_input_provenance.md:149` row `bcfishobs_sha`; NEWS 0.82.0 "`log.bcfishobs_sha` is retired (#451)" |
| R2 | research body | flagged on age, Verified 2026-10-13, more than 60 days, 1,027 prose words, 1 section | holds | `research_check.sh`: words=1027 sections=1 verified=2026-10-13 FLAG age; 62 days to 2026-12-14 |
| R3 | research body | 0.82.0 (#474, #451) retired `bcfishobs_sha`, added `log.bcfp_date_completed` and one bcfp pin rule | holds | NEWS 0.82.0 (#474 umbrella; pin rule and column under #446, #266 in the same release) |
| R4 | research body | 0.88.0 changed how `cabd.dams` loads | holds | NEWS 0.88.0 first bullet (#494) |
| R5 | research body | the table under "What pins each input today" reads stale in at least its bcfishobs row | holds | heading at line 141, row at 149 |
| R6 | research body | re-read against `R/lnk_log.R`, `R/lnk_artifact.R`, `data-raw/snapshot_bcfp.sh` | holds | all three exist on origin/main |

Private facts: none found in the diff or the two bodies (no host, port, tunnel or private repository named by number; the skills, knowledge and private repositories are named in words, as the earlier paragraphs do).
