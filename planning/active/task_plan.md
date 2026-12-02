# Task: Backlog move 30: Two research files back under the limit (#565)

**If we do it:** `research/study_area_run.md` and `research/accessible_km_divergence.md` state what is known in under 3,000 words each, so move 17's rewrite after the next provincial run starts from a current statement and the research check stops flagging them. **If we never do:** both files are flagged on every pass, and `research/study_area_run.md` keeps growing with each run's record.

One batch (39), one PR: #554 (`research/study_area_run.md`) and #555 (`research/accessible_km_divergence.md`).

## Decided at the gate

- The umbrella's batch 39 says nothing to decide: revise each finding in place and delete what a later one superseded; git and the archive READMEs hold the history (`planning.md`, "One topic file, revised in place").
- Move 27 (the closure line-rule work) has merged (`44cbbaf1`, link 0.102.0), so the move's wait is met; its section on `study_area_run.md` is on `main`.
- Explored and drafted with no plan gate in this pane (2026-12-02); parked for the coordinator's plan gate.
- Mechanism decisions (decided here, not put to the owner):
  - **Headings stay.** `CLAUDE.md`, `NEWS.md`, `RUNBOOK.md`, `data-raw/study_area_packing.R`, `data-raw/logs/packing_259/README.md` and `research/study_area_scope_and_funders.md` cite `study_area_run.md` by section title ("How hosts are packed", "The province-wide `default` run (2026-11-03)", "... `default_minimal` run", "... `default` run (2026-10-23)", "... `default` run" (10-17), and the bullet "Hosts against wall clock"). Every one of those titles survives; bodies shrink under them. The Plan review added more cited strings, which also survive: "Equal packing was right" (`data-raw/study_area_buckets.R:139`, a bold sentence in the "Equal speeds" bullet), the 2026-10-23 subsection title (`data-raw/logs/provincial_361/README.md:6`), the network-path fact (`RUNBOOK.md:3668`), and the 2026-10-23 recompute's 110 min (`data-raw/logs/loadall_260/README.md:96`). `NEWS.md:614` and `CLAUDE.md:814` cite the undated "The province-wide `default` run", ambiguous before this move and unchanged by it.
  - **The "Moved topics" table stays.** The research check does not count table lines, so removing it saves no words and loses the redirects.
  - **Targets with headroom:** `study_area_run.md` at or under 2,500 prose words (move 17 adds a run record after the next provincial run; 2,700 left room for one), with a sentence in "Provincial runs" saying that once a newer run lands, an older run's subsection keeps only what its table row and evidence prefix do not hold, `accessible_km_divergence.md` at or under 2,400. Measured by `research_check.sh`, not `wc`; the `**Verified:**` lines count, so they stay short.
  - **Consolidate, not archive, `accessible_km_divergence.md`.** #555 asks for a trim of restated passages; reducing the file to its Status line and Ruled OUT, or archiving it, is a larger change nobody asked for. Its own Status line ("stays as written") is revised to say the evidence stays and superseded forward-looking text went.
  - **`Bump: patch`, following move 24's precedent**, stated in the PR body.
  - **One NEWS bullet, `Bump: patch`:** move 24's research consolidation took a NEWS line too. Research text only: nothing under `R/`, `inst/` or `data-raw/` changes, so no gate record is voided.

## What the Plan review changed (2026-12-02)

It raised no blocker. Folded: the cited strings it found missing, the grep moved before the edits, H1/H3 and FINA-only kept in Ruled OUT, the superseded Verdict and fix sections, the stale tmp path, the restatements in "What a run does", a 2,500 target with a shrink rule, and the NEWS heading main lacks. Two items it offered to the owner are decided above as mechanism (consolidate, not archive, because #555 asks for a trim; the patch bump by precedent). Full verdicts: `planning/active/review-plan.md`.

## Phase 1: Batch 39 — two research files back under the limit

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 565 565-backlog-move-30-two-research-files-back --batch 39` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Baseline: `research_check.sh research/study_area_run.md research/accessible_km_divergence.md` (expect 3,241 and 3,004 words, both FLAG words); record in `findings.md`.
- [x] **#555, `research/accessible_km_divergence.md`** (historical record; the defect closed by #223 and #326):
  - Delete "Narrowed hypotheses" and "Next steps (pick up here)": the RESOLVED and ROOT CAUSE sections settled H2 and the fix shipped. First fold into "Ruled OUT" one short item: H1 (barrier-set composition) and H3 (access trace) are excluded by the confusion matrix (`link_only` 0 km, access agreeing at 99.99 %, over-credit equal to bcfishpass's finer-only blocked km in 3 of 3 groups), never tested directly; and add to Ruled out #4 that the positional check covers FINA only (Next steps item 3 never ran). The raw-versus-minimal note is the misdiagnosis ROOT CAUSE corrects, so it goes.
  - Put "Verdict + implications" and "The fix (separate branch)" in the past tense, pointing at the Status line (#223, #326, within 0.11 %): the #221 decision, "fix in a separate branch" and "Validate: rerun" are superseded.
  - Replace the stale `/tmp/blk_proof.png` with the committed `research/blk359209845_bt_accessible_km.png`.
  - Cut the TL;DR to the symptom, the verdict and pointers to the two sections below it (it restates them now).
  - Cut the "Session log" to what no section above holds (the figure's provenance: committed as `research/blk359209845_bt_accessible_km.png`), or drop it where nothing is left.
  - Keep as written: the confusion-matrix table, the blk 359209845 evidence and figure, "Ruled OUT" (the file's stated purpose), the environment table map and gotchas, trimmed only where they restate.
  - Update the header line: `**Verified:** <date>` naming what was cut and that nothing was re-run.
- [x] **#554, `research/study_area_run.md`**:
  - "What a run does": cut what `RUNBOOK.md` §8d already holds (line 5 says mechanics live there), step 2's restatement of the one-level closure rule, and line 27's restatement of the 2026-10-23 four-hour statement and KTSU's stall.
  - The recompute section's line-rule bullet: state the current rule (line rule; one level added in closure mode with a narrow check, #546; the transitive reach and the #527/#531 pre-spend check) once, as the current answer, deleting the step-by-step history that #531 and #546 superseded.
  - "Provincial runs": keep the table and all four subsection headings; cut the 2026-10-17 and 2026-10-23 subsections to what is still current knowledge (the split test's verdict, the unreproduced four-hour statement, the 110 min recompute); the #347/#348 lessons are already in steps 4, 5 and 7, so they go, since the runs table and their evidence prefixes hold the numbers.
  - "How hosts are packed" and "Facts from running it that still hold": cut restatements; keep the "Hosts against wall clock" bullet and the sentence "Equal packing was right" by those words. A phrase that moves gets a "Moved topics" row (table rows cost no words).
  - Read every sentence touched against `data-raw/study_area_run.sh` and its helpers where it states a current behaviour; update the `**Verified:**` line.
- [x] `research_check.sh` on both files: OK, at or under the targets above.
- [x] `grep -nE 'Narrowed hypotheses|Next steps|\bH1\b|\bH3\b|/tmp/blk_proof' research/accessible_km_divergence.md` prints only the folded Ruled OUT item's H1/H3 (no dangling section references).
- [x] `research/README.md`: both index lines still hold (the review read them); no edit expected.
- [x] NEWS.md: open a `# link (development version)` heading above `# link 0.102.0` (main has none) and add one bullet (both files consolidated, word counts before and after, no code change).
- [x] Grep the repo for each section title of `study_area_run.md` cited elsewhere (list above) and confirm each still resolves.

## Validation

- [x] Tests pass (no code change: `devtools::test()` not required; confirm `git diff --stat origin/main` touches only `research/`, `planning/` and `NEWS.md`)
- [x] `/code-check` clean (one reviewer round on claims; findings fixed, no further rounds: prose-only) (once over the branch with `/code-check branch`, three-round floor, ending on a claim-by-evidence list of every sentence that states a quantity or a scope)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] `/gh-pr-push`, PR body `Closes #554`, `Closes #555`, `Closes #565`; `Bump: patch`

Verification: `research_check.sh` gives the word counts; the cited-string grep and the dangling-reference grep are mechanical; a `git diff --word-diff` read (a judgement read, not mechanical) of each file confirms every deleted sentence is either restated in a kept section or superseded by one (listed in `findings.md`).
