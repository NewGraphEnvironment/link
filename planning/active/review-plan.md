# Plan review of the #549 backlog sweep (2026-12-01)

Blockers raised: 1
Owner forks: 2

A Plan agent read the plan, the draft file, the six issues, the sweep skill's steps 3 to 8, PR #547's and PR #517's diffs and move 23's parked plan, and ran the backlog parser's `list`, `lanes`, `unplaced`, `free` and `prwaits` on the draft. Each finding below was probed before it was folded or declined.

## Blocker

- **B1 (Ordering): the 12–29 clash was left unordered**, against step 4 ("names each pair and which of the two waits") and step 7 ("a `CLASH` pair runs one after the other"). Folded: move 29 waits on 12 by step 4's default; every clash is now ordered in `waits on`.

## Gaps

- **G1: batch 35's Touches lacked `CLAUDE.md`** (#545's option 2 edits the Working Conventions), which hid a clash with move 17; move 23's parked plan edits `tests/testthat/test-lnk_vocabulary.R`, which batch 35 names and batch 32 does not. Folded: `CLAUDE.md` added; 17 waits on 26, and move 23 waits on 26 (ranked first; it should land before move 23's release runs the fill), stated as a changed row in the report.
- **G2: batch 36's Touches lacked what the move it was split from changed.** Probed: `R/lnk_wsg_downstream_check.R`, `R/lnk_downstream.R`, `data-raw/study_area_lines.sh`, `data-raw/study_area_lines_check.R`, `data-raw/wsg_recompute_one.R` exist and are where #546's options reach. Folded, with `research/study_area_run.md`; 17 waits on 27.
- **G3: batch 37's Touches lacked `R/lnk_observation_records.R`** (the record rule) and the readers if the table feeds the model. Folded: the record rule, the break and access readers, `R/lnk_vocabulary.R`, the overrides README and `RUNBOOK.md`.
- **G4: batch 38 copied batch 24's Touches; PR #517, the move it cites as its model, changed more.** Folded: `config.yaml`, `dictionary_species_pooling.csv`, the record rule, the species and presence-measure helpers, `test-lnk_config.R`, `test-lnk_vocabulary.R`, `RUNBOOK.md`. New clash 26–29 ordered (29 waits on 26).
- **G5: the tracks line named only #540 and #548 on the publish track.** Folded: one clause naming #332, #335, #480 and #490 as placed in their moves and singles.

## Assumptions, scope and ordering

- **S1: "the four issues share no files" was wrong** (#542 and #516 share two), and not folding them into move 23 departs from step 3's rule. Folded: the sentence corrected; the departure stated under "Decided at the gate".
- **R2: the reason for no issue on `provincial_parity_2026_05_11.md` misread the check.** Folded: cites the owner's answer at move 24's gate ("may stay flagged `sections`").
- **R3 (owner fork): that historical file names a person's laptop and the reference database's tunnel** in this public repo. Probed: lines 6 and 7. Written under `## Open decisions` as a proposed research issue; move 24's rules allow restating such a line.
- **Owner fork: the consolidate issue for a file four words over the limit.** Written under `## Open decisions`.
- **O1: "lands before move 23's release" was recorded nowhere.** Folded with G1 (23 waits on 26).
- **O2: Phase 4 ran step 8's commit before `/code-check`.** Folded: `prwaits`/`unwait`, then `/code-check` on the staged file, then the commit and push. Step 6's re-show rule added to Phase 2.

## Acceptance (facts in text to be published)

- **A1: "one level adds 12 to 13" was wrong.** Probed `data-raw/logs/study_area_531/closure_line_rule.csv`: one level is 17, 18 and 44 groups. Folded: "one level 17 to 44".
- **A2: "base R and digest" was wrong.** Probed: `digest` is called only at `R/lnk_vocabulary.R:328`, in the `acc` spec. Folded: "base R alone".
- **A3: the recurrence check read 0.98.0 only.** Probed: the 0.99.0 release commit (de0bc02a) did not change `inst/extdata/vocabulary.csv`. Folded into the ranking's line.

## Confirmed, no change

- The placed count: 48 open, 18 batched, 5 umbrellas, 16 singles, 8 on the tracks line, the sweep's own issue; `unplaced` on the draft prints only #549.
- The two consolidate issues follow step 1; no duplicate is open.
- No other repository's issue is named as `<repo>#N` in the plan files; the private repository is described, not named.

## Files the plan names

planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
research/study_area_run.md
research/accessible_km_divergence.md
research/provincial_parity_2026_05_11.md
research/species_presence.md
inst/extdata/vocabulary.csv
data-raw/vocabulary_version_fill.R
R/lnk_vocabulary.R
tests/testthat/test-lnk_vocabulary.R
CLAUDE.md
R/lnk_wsg_resolve.R
R/lnk_wsg_downstream_check.R
R/lnk_downstream.R
data-raw/study_area_wsgs.R
data-raw/study_area_run.sh
data-raw/study_area_lines.sh
data-raw/study_area_lines_check.R
data-raw/wsg_recompute_one.R
data-raw/habitat_variants_build.R
data-raw/logs/study_area_531/closure_line_rule.csv
inst/extdata/configs/default/overrides/observation_exclusions_link.csv
inst/extdata/configs/default/overrides/README.md
inst/extdata/configs/default/config.yaml
R/lnk_observation_records.R
R/lnk_presence_check.R
R/lnk_pipeline_prepare.R
R/lnk_pipeline_access.R
R/lnk_pipeline_break.R
R/lnk_pipeline_species.R
R/lnk_presence_measures.R
RUNBOOK.md
tests/testthat/test-lnk_observation_records.R
tests/testthat/test-lnk_config.R
inst/extdata/configs/default/species_modelled.csv
inst/extdata/configs/default/species_pooling.csv
inst/extdata/configs/dictionary_species_pooling.csv
inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv
inst/extdata/configs/default/wsg_species_presence_review.csv
