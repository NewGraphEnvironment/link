# Code-check round 3: backlog sweep 2026-12-01 (#549)

## Checklist read

- code-check.md: every H3 under `## Mechanisms` read in prose, table rows skipped (14: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), plus "Documentation Staleness". Not read: the other 24 H3s under `## Rules that stand alone`, `## Security`, `## Spreadsheets and PDFs` (no code, secret, spreadsheet or PDF in the diff).
- code-check-shell.md: read `` `gh` CLI `` (issue bodies written and edited with gh). Not read: the other 75 headings (the diff holds no shell code).
- code-check-r.md: none read, 134 not (no R in the diff).
- code-check-spatial.md: none read, 99 not (no spatial code in the diff).

Checks run: `backlog_moves.sh list`, `next` (#550), `free` (#550, #551), `lanes` (every CLASH ordered in `waits on`), `unplaced` over the live open list (54 open; prints #549, #554, #555 only). Bodies of #535, #545, #546, #542, #516, #548, #540 and #550 to #555 read; labels of #535, #335, #332, #480, #490, #540, #548 and the label lists `track:publish` (#332, #335, #480, #490, #540, #548) and `track:wedzin-webmap` (#335, #480, #490, #548); comment counts of the six newly placed issues (all 0); knowledge#304 and knowledge#139 (open), crate#66 (open); `git fetch origin`: branches `535-backlog-move-23-...` (397e876c, build commits, its task_plan's file list) and `335-webmap-...` (23699350, baseline only, its task_plan); `RUNBOOK.md` lines 1139-1145 and 2342-2362; `data-raw/snapshot_bcfp.sh:13`; `R/lnk_vocabulary.R:57-140` (the fill's internals call only each other, base R and `utils`).

## The mechanism

Every fact this pass wrote about another move is a hand-made copy, made once from the nearest stand-in, and only one consumer (`lanes`/`free`) reads any of it mechanically, and that one reads only the Touches and `waits on` cells. Three stand-ins, each a proxy for the property:

1. **Touches = the files the issue body names**, not the files the build will edit. What the conventions add to every such build (RUNBOOK in-commit when mechanics change; the token test beside every `vocabulary.csv` row, RUNBOOK.md:1144; a dictionary and `configs/README.md` beside a new bundle file) and what each gate option reaches never enter the line, so `lanes` prints FREE for pairs that will edit one file. R1 and R2 each fixed one instance (the token test, batches 32 and 37); the same omission sits elsewhere in the Touches lines.
2. **State = the label or the plan's first-read status**, not the branch: "parked" for a building move (R2), "building the tiles now" for a parked one (below).
3. **A fact copied into several artifacts is fixed only in the copy a reviewer named**: backlog rows, Order rows, batch sections, six umbrella bodies, #535's body, task_plan.md's report. Each round's fix landed in the backlog and sometimes the umbrella, not in the others.

## Findings

- **[severity: fragile]** planning/backlog.md:617 (batch 36's **Touches:**) and #551's body: move 27 changes what a closure run resolves, and `RUNBOOK.md:2362` states the current mechanics ("Closure mode does not add those groups ..."; §8c, which `CLAUDE.md`'s #531 status names as the mechanics, and which move 19 edited for the same mechanism). The repo's rule is to update the RUNBOOK in the commit that changes the mechanics, so move 27 edits `RUNBOOK.md`, which batches 37 and 38 name. `lanes` prints `FREE 27 28`, and nothing orders the pair: 28 waits on 23 and 26, and 12 waits on both 27 and 28. Once 23 and 26 tick, `free` offers 27 and 28 together. (27 and 29 are ordered through 12.) Batch 35 may join it: option 2 of #545 documents a release-host requirement, and `RUNBOOK.md:1139-1145` ("Adding a token") is where the fill is described; if move 26 edits it, 26 and 27, both offered by `free` today, clash unseen too.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** planning/backlog.md:631 (batch 37's **Touches:**) and #552's body: the gate's other shape, "a dataset loaded into the database beside bcfishobs", edits the loader that loads bcfishobs, `data-raw/snapshot_bcfp.sh` (line 13: "bchamp observations (parquet) -> bcfishobs.observations"), which batch 23 (move 15) names. `lanes` prints `FREE 15 28` and no wait orders them. The option "also ... the lifts" reaches `R/lnk_lift_rules.R` / `R/lnk_barrier_overrides.R`, and a new declared bundle file needs its `dictionary_*.csv`, `inst/extdata/configs/README.md` and `tests/testthat/test-dictionaries.R`; none is listed, though those clash only with moves already ordered (23, 29) or with none.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** issue #535's body (edited by this pass): the appended "Owed at the release" section says "the backlog has this move wait on it", but the body's own opening still reads "Waits on moves 22 ... and 24", and its **Touches:** line lacks `tests/testthat/test-lnk_vocabulary.R`, which round 1 added to batch 32 in the backlog. Two copies of move 23's waits and Touches now disagree with the backlog's row 80 (`22, 24, 26`) and batch 32, in the body the build session reads.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/active/task_plan.md (the report, which the archive keeps as the record of what the owner approved): the heading at line 98 says the umbrella drafts were "filed at step 7 as shown, changed only where the go changes them", but #550 ("Moves 17, 23, 28 and 29"; "may be the next"), #552 (Touches with the token test; "and move 26"), #554 ("Moves 17 (#502) and 27 (#551)") were filed or edited differently after the go, by the code-check rounds. The draft edits beside it are stale in the same way: the move 28 row (`23`, the file has `23, 26`), the tracks line ("#548 and move 12 also carry", the file names #335 and #490 too), Order row 35 ("move 23's is the next"), the `## Singles` line for #335 and the sentence about it in "The moves and their batches"; the lanes table omits 23-26 and 26-28, which `lanes` now prints; "Ranked top three", item 1 (line 52), still says move 23's release is the next token release and runs the fill, which the file and #550 now qualify ("may be"). `findings.md:24`'s lanes list is stale the same way (labelled as the draft's, so lesser). Either record that the rounds changed the filed text, or bring the report to what was filed.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/backlog.md:668 (`## Singles`, #335): "in flight on its own branch (2026-12-01), building the tiles now". The branch on origin holds only `23699350 Initialize PWF baseline for #335 (parked)`, and its plan parks for the coordinator's plan gate with five open owner decisions (the tileset key, the attributes, tiles-only scope, Standard-IA, GDAL against tippecanoe; Phase 2 may stop the build). Nothing is being built; the `in-flight` label is the stand-in, the mirror of round 2's "parked" for a move that was building. Something like "in flight on its own branch, its plan parked at the gate; it makes the tiles, and a browser reads them once ..." matches the branch.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** issue #552's body (filed by this pass): "move 12 waits on this move" omits move 29, which waits on 28 (backlog row 86). #550 and #551 list every move waiting on them (17, 23, 28, 29; 12, 17), so a reader takes #552's list as complete too.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:86 (move 29's state) and #553's body: the wait is spelled "the knowledge repository's literature review telling kokanee from sockeye records" with no issue number, while #516's body names it, NewGraphEnvironment/knowledge#304, and the sibling waits name theirs (knowledge#139, crate#66). Whoever checks whether move 29 is still waiting (the next pass, the coordinator) has a search to run instead of one issue's state; the `**Verified:**` line records only the search terms.
  - **Rule:** none

## Enumeration

### (a) Touches against what each batch's member issue and gate options edit, and against the open batches

| place | verdict |
|---|---|
| Batch 35 (#545): option 1, source `R/lnk_vocabulary.R` alone | covered: the fill's internals (`:57`, `:88`, `:99`) call only each other, base R and `utils`, so the file need not change; the script and the token test are listed |
| Batch 35: option 2, a Working Conventions line | covered (`CLAUDE.md`); a RUNBOOK line ("Adding a token", `RUNBOOK.md:1139-1145`) is possible, unlisted: folded into finding 1 |
| Batch 36 (#546): the three options (one level; load from an export, `R/lnk_downstream.R`; a narrower walk) and the variants base | code covered; `RUNBOOK.md` missing: **finding 1** |
| Batch 36: its tests (`test-lnk_wsg_resolve.R`, `test-lnk_wsg_downstream_check.R`) | unlisted, named by no other batch: no clash |
| Batch 37 (#542): bundle-file shape | `observations_link.csv`, `config.yaml`, overrides README listed; dictionary, `configs/README.md`, `test-dictionaries.R` missing, each clashing only with moves already ordered (23 through vocabulary.csv; 29): noted in **finding 2** |
| Batch 37: database shape | `data-raw/snapshot_bcfp.sh` missing, shared with batch 23 (move 15), unordered: **finding 2** |
| Batch 37: feeds the presence check | `R/lnk_presence_check.R` listed; `R/lnk_presence_measures.R` (the review's measures) unlisted, shared with batch 38, ordered (29 waits on 28) |
| Batch 37: feeds breaks, code 2, lifts | prepare, break, access listed; `R/lnk_lift_rules.R`, `R/lnk_barrier_overrides.R` unlisted, named by no open batch: no clash |
| Batch 37: token | `vocabulary.csv`, `test-lnk_vocabulary.R` listed (R2); `test-lnk_log.R` accepted |
| Batch 38 (#516): four questions | pooling, overlay, review, modelled, dictionary, records, measures, species listed; 1(b) moves the cut spec (`R/lnk_vocabulary.R`), unlisted, shared with 37, ordered |
| Batch 38: presence digest pin `tests/testthat/test-lnk_csv_sync.R` | unlisted, named by no batch: no clash |
| Batch 32 (move 23) against its own plan on its branch | plan also edits `default`'s `config.yaml`, `test-dictionaries.R`, `test-lnk_log.R`; `config.yaml` is shared with 37 and 38, both already ordered behind 23 by `vocabulary.csv`: no unordered clash |
| Batch 18 (move 12) mints a token, names `vocabulary.csv`, not `test-lnk_vocabulary.R` | pre-existing; ordered behind 26 through 28 and 23: no unordered clash |
| New paths against open batches 17, 18, 19, 23, 25, 32, 34 | `habitat_variants_build.R` (12-27), `research/study_area_run.md` (17-27), `CLAUDE.md` (17-26), `vocabulary.csv` and the token test: all printed by `lanes` and ordered |
| Every `lanes` CLASH (12-23, 12-27, 12-28, 12-29, 17-26, 17-27, 23-26, 23-28, 23-29, 26-28, 26-29, 28-29) | each ordered in `waits on`; no cycle |

### (b) Statements about another move's or issue's current state

| statement | verdict |
|---|---|
| `**Verified:**` 2026-12-01: six unplaced, none with comments | holds (0 comments each) |
| #540's wait on move 19 met (PR #547) | holds (merged) |
| Move 12 waiting on knowledge#139 | holds (open) |
| Move 23 `open`, waits 22, 24, 26; "its build was under way" | holds (branch 397e876c, `in-flight`) |
| Batch 35: "#535's body says so" | holds in its owed section; its header disagrees: **finding 3** |
| Move 26 `open: start here` | holds (`next` = #550) |
| Move 29 waiting on the knowledge review | holds (knowledge#304 open); unnamed: **finding 7** |
| Tracks line: publish umbrella in the knowledge repository | holds (#540 names knowledge#301) |
| Tracks line: #540 once move 12 lands | holds (#540 waits on #480) |
| Tracks line: #548 waits on the owner's word after the alerts | holds (#548 body) |
| Tracks line: `track:wedzin-webmap` on #548, #335, #490, move 12 | holds (the label's full open list) |
| Tracks line: publish's other members #332, #335, #480, #490 | holds (the label's full open list) |
| Single #335: in flight, building the tiles now | fails: **finding 5** |
| Batch 36: split from move 19; 12 and 17 wait on it | holds |
| Batch 37: knowledge building per-stream record sets | holds (knowledge#228, #289 open) |
| Batch 38: owner 2026-11-29 at move 22's gate | holds (#516 body) |
| #550: 17, 23, 28, 29 wait on it | holds |
| #551: 12, 17 wait on it | holds |
| #552: 12 waits on it | incomplete: **finding 6** |
| #554: moves 17 and 27 edit the file | holds (batches 25, 36 only) |
| task_plan.md: move 23 in flight, its build under way | holds |
| task_plan.md: move 23's release is the next to run the fill | stale: **finding 4** |

### (c) Facts with more than one copy

| fact | copies | verdict |
|---|---|---|
| Batch 35 Touches | backlog, #550, task_plan draft, findings.md | agree |
| Batch 36 Touches | backlog, #551, task_plan draft | agree (all lack RUNBOOK: finding 1) |
| Batch 37 Touches | backlog, #552; task_plan draft | backlog and #552 agree; draft stale: **finding 4** |
| Batch 38 Touches | backlog, #553, task_plan draft, findings.md | agree |
| Batch 32 Touches | backlog, #535 | disagree: **finding 3** |
| Move 23 waits | backlog row, batch 35, #550, #535 header, #535 owed, task_plan | #535 header disagrees: **finding 3** |
| Move 28 waits | backlog row, #552, batch 37, task_plan draft row | draft row stale: **finding 4** |
| Moves waiting on 28 | backlog rows 12, 29; #552 | #552 incomplete: **finding 6** |
| Move 23 "may be the next" | Order row 35, batch 35, #550 | agree; task_plan's ranked item 1 and draft row stale: **finding 4** |
| Tracks line | backlog, task_plan draft, report text | draft stale: **finding 4** |
| #335 single | backlog, task_plan draft and report sentence | drafts stale (**finding 4**), backlog wrong (**finding 5**) |
| #554 body | issue, task_plan draft | draft stale: **finding 4** |
| Lanes and their waits | `lanes` output, task_plan table, findings.md:24 | tables omit 23-26, 26-28: **finding 4** |
| Umbrella numbers #550 to #553, #554, #555 | Moves rows, Order rows, carry lines, `**Verified:**` | agree |
| Placed count | task_plan, `unplaced` | agree (only #549, #554, #555 printed) |

index, diff and changed files read from file
