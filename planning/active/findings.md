# Findings — Backlog sweep 2026-12-02 (#561)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Frozen set

The 49 open issues of step 4's re-list (2026-12-02), one a line; the build writes them to `$GD/backlog_frozen.txt` when that file is absent.

#2
#20
#21
#52
#83
#115
#130
#132
#133
#169
#201
#203
#213
#224
#270
#322
#332
#342
#343
#346
#366
#377
#387
#389
#390
#410
#411
#418
#466
#480
#487
#490
#491
#500
#502
#510
#516
#537
#540
#542
#546
#548
#551
#552
#553
#554
#555
#557
#561

## The draft of `planning/backlog.md`

Step 4's draft, after the Plan review, as a diff (no context lines) against `planning/backlog.md` at `f0b02ad7`. `#90030` stands in for the umbrella step 7 files. Another repository's issue number is masked as `<another repo's issue>` here; the file keeps its own text, so apply the change to the row as the file has it.

```diff
@@ -40,0 +41,11 @@
+**Verified:** 2026-12-02 against 49 open issues · **Produced by:** a read of the three open issues the
+file did not place (#557, #555, #554) and their comments (none carried any); each premise against
+`origin/main` (f0b02ad7, link 0.101.1): `.lnk_barrier_rule_sources` (`R/lnk_barrier_rules.R`) holds two
+sources, the crossing row and the province's PSCIS assessment, and no field-assessment table exists; the
+research check (3 files flagged: `study_area_run.md` at 3,146 words, `accessible_km_divergence.md` at 3,004,
+and the 2026-05-11 parity record on sections, a historical file move 24 left as it is); move 27's open pull
+request (`research/study_area_run.md` at 3,241 words on its branch, not consolidated); #335 closed by PR #559;
+the knowledge repository's flow-method decision and kokanee literature review, and crate's snapshot contract,
+still open; an open-issue and pull-request search in the knowledge, fresh and crate repositories for field
+assessments of crossings (none on this subject) · the pass's own issue, #561
+
@@ -75 +86 @@
-| - [ ] 17 | #502 | 25: province-wide builds at the new tokens, and the host steps before them (2 issues) | **waiting** on the operator's word for the provincial runs | C | 3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27 | opus |
+| - [ ] 17 | #502 | 25: province-wide builds at the new tokens, and the host steps before them (2 issues) | **waiting** on the operator's word for the provincial runs | C | 3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27, 30 | opus |
@@ -85 +96,2 @@
-| - [ ] 28 | #552 | 37: a link-owned table of fish observations (1 issue) | open | E | 23, 26, 27 | fable then opus |
+| - [ ] 30 | #90030 | 39: two research files back under the limit (2 issues) | open | C | 27 | sonnet |
+| - [ ] 28 | #552 | 37, 40: a link-owned table of fish observations, and a barrier rule that reads our own field assessments (2 issues) | open | E | 23, 26, 27 | fable then opus |
@@ -92 +104 @@
-#410, #411, #418, #487 (its sampler shipped in 0.83.0; the fix waits on a captured plan), next #418; a follow-on from #369, hosts finished one at a time so a cloud host's consolidate waited 10.0 min at run 20261103, is for this track), provenance (`track:provenance`; umbrella likewise: #466), publish (`track:publish`; its umbrella is in the knowledge repository: #540, a few target groups drawn on the parent gradient once move 12 lands, and #548, the public read of `habitat/`, which waits on the owner's word after the account's budget and anomaly alerts; #548, #335, #490 and move 12 also carry `track:wedzin-webmap`, whose umbrella is in a private repository; the publish track's other members here, #332, #335, #480 and #490, are placed in their moves and singles) and minimal-run
+#410, #411, #418, #487 (its sampler shipped in 0.83.0; the fix waits on a captured plan), next #418; a follow-on from #369, hosts finished one at a time so a cloud host's consolidate waited 10.0 min at run 20261103, is for this track), provenance (`track:provenance`; umbrella likewise: #466), publish (`track:publish`; its umbrella is in the knowledge repository: #540, a few target groups drawn on the parent gradient once move 12 lands, and #548, the public read of `habitat/`, which waits on the owner's word after the account's budget and anomaly alerts; #548, #490 and move 12 also carry `track:wedzin-webmap`, whose umbrella is in a private repository; the publish track's other members here, #332, #480 and #490, are placed in their moves and singles) and minimal-run
@@ -141,0 +154,2 @@
+| 39 | #90030 | two research files back under the limit: #554, #555 | 2 | — | likely | one research check, one pass; after move 27 merges and before move 17 rewrites the file |
+| 40 | #552 | a barrier rule reads our own field assessments: #557 | 1 | the table and its key to a crossing; how a row is told from the province's; which assessment the rules read | — | batch 37's decision about a link-owned record table settles its first question, and both edit the bundle's override files |
@@ -654,0 +669,16 @@
+
+### 39. Two research files back under the limit
+
+- [ ] Carried by move 30, #90030
+
+**Touches:** `research/study_area_run.md`, `research/accessible_km_divergence.md`
+
+#554 (`research/study_area_run.md`, 3,146 words on `main` and 3,241 on move 27's branch: each run's record grows
+it, so the current answer about study-area and provincial runs is dug out of history; move 24 cut it from 5,318
+and #531's section put it back over, so it recurs), #555 (`research/accessible_km_divergence.md`, 3,004 words,
+four over). Revise each finding in place and delete what a later one superseded. Gate: none. Neither open move
+that edits `research/study_area_run.md` fits #554: move 27's pull request is built and does not consolidate it,
+so folding it there would tick it undone, and move 17 waits on the operator's word. So it is a move of its own,
+after move 27 merges (never beside its build, as #554 asks) and before move 17, whose rewrite after the
+provincial run starts from it. #555 shares the pass and is held only by that batching: its file is in no other
+open batch.
@@ -655,0 +686,16 @@
+### 40. A barrier rule reads our own field assessments
+
+- [ ] Carried by move 28, #552
+
+**Touches:** `R/lnk_barrier_rules.R`, `R/lnk_pipeline_crossings.R`, `R/lnk_pipeline_load.R`, `tests/testthat/test-lnk_barrier_rules.R`, `tests/testthat/test-lnk_pipeline_load.R`, `inst/extdata/configs/dictionary_parameters_barrier_rules.csv`, `inst/extdata/configs/default/parameters_barrier_rules.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default/overrides/README.md`, a new `inst/extdata/configs/default/overrides/crossing_assessments_link.csv`, `data-raw/pretest_inputs.csv`, `data-raw/regen_provenance.R`, `RUNBOOK.md`, `research/barrier_rules.md`
+
+#557 (a bundle's `parameters_barrier_rules.csv` can count a crossing as a human-made barrier, or not, on what
+our own crews measured there: one more entry in `.lnk_barrier_rule_sources`, scoped so a crossing with no field
+assessment reads NULL). Split from move 23, so it joins a move other than that one: move 28, whose batch 37
+edits the bundle's override files and decides the shape of a link-owned record table, which is #557's first
+question. Gate: the table (its own bundle file, or batch 37's table widened) and its key to a crossing; how a
+row is told from the province's once published; where both have assessed a crossing, which the rules read. The
+Touches line is for a bundle-file answer; a table loaded into the database or batch 37's table widened changes
+it, and the plan runs `lanes` again. A `barrier` rule moves barrier-below marks, mapping codes and per-crossing
+totals, never access, so it moves no `acc` spec and move 17 need not wait on it.
+
@@ -668 +713,0 @@
-- #335: a webmap of published habitat; claimed on its own branch (2026-12-01), its plan parked at the plan gate; it builds the tiles, and a browser reads them once the public read of `habitat/` lands (#548, on the publish track).
@@ -676,0 +722 @@
+- #335: closed 2026-12-01 by PR #559 (0.101.0), which writes one PMTiles file per config; publishing the tiles is owed on the operator's word (PR #559's "Owed after merge").
```

## Lanes on the draft

New clashes the pass makes (`backlog_moves.sh lanes`, LANES-NEW), both on `research/study_area_run.md`: 27 and 30 (move 30 waits on 27) and 17 and 30 (move 17's `waits on` gains 30). Batch 40's files, folded into move 28, make no new pair. `unplaced` on the draft against the frozen set prints only #561, this pass's own issue.
