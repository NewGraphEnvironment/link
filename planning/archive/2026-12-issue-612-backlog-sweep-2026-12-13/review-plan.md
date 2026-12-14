# Plan review: Backlog sweep 2026-12-13 (#612)

Blockers raised: 2
Owner forks: 1

One synchronous Plan review (2026-12-13, 05:08 UTC spawn), read against the issue, #611, move 39's umbrella and
parked plan, and the tree at 5532336b. Every finding was probed before folding; verdicts below.

## Blocker

- **B1. Batch 54's Touches missed what a new crossing source edits.** Confirmed: `.lnk_crossing_sources`
  (`R/lnk_barrier_rules.R:121`, checked at line 75), the `anthropogenic_unified` view (`R/lnk_barriers_views.R:233`),
  `R/lnk_barriers_unify.R`'s docs, `.lnk_vocabulary_spec_cut()` (names no crossing source), `default`'s rule scopes,
  the barrier-rules dictionary and README, the Rd files, `test-pretest.R`, and under option 2 `NOTICE.md:27` and
  `CLAUDE.md:935`. Folded: the Touches line and prose now list them; `lanes` re-run: new clashes with move 25
  (`R/lnk_barriers_unify.R`, answered by move 25 waiting on 40) and move 17 (`CLAUDE.md`, answered by the open
  decision).
- **B2. "Upstream bcfishpass: none" was false.** Confirmed: `repo:smnorris/bcfishpass is:open user_crossings_misc`
  returns two, the maintainer's own (2026-12-09: natural obstructions counted as road crossings) and the USA dam
  placeholders. Folded in words into the Verified block, batch 54's gate and the report.

## Gap

- **G1. Move 39 would file #611 again.** Confirmed: its parked plan's Phase 4 files the misc-branch issue from a
  draft; #611 postdates the park commit. Folded: a build box comments that on #609; Decided at the gate says so.
- **G2. The Verified block's last clause was fixed text.** Folded: `findings.md`'s draft edits say what changes
  under the open decision's (b).

## Ordering

- **O1. Under (a), move 17 would also wait on moves 29, 37 and 38 through move 40.** Confirmed. Folded into the
  open decision's option (a) text (an owner fork, counted above); the alternative ordering the review offered
  (37 and 38 wait on 40) was declined: it would put move 38, which the owner wants before move 17, behind move 40.
- **O2. `/code-check` ran after the umbrella was filed.** Folded: it runs at the end of Phase 2.

## Assumption

- **A1. Two bundles hold an older 26-row copy.** Confirmed (md5 a91c6534, 11 groups with LNIC). Folded.
- **A2. `config_hash` moves for eight bundles, not four.** Confirmed: `default_mad`, `default_tuned`,
  `default_parent`, `default_minimal` extend `default`. Folded.
- **A3. `.lnk_wsg_downstream_check()` does not exist.** Confirmed; the numbering is `.lnk_dams_usa_sql()`. Folded.
- **A4. The `wc -l` sentence was wrong.** Confirmed. Folded.

## Scope

- **S1. Say why no open move fits #611.** Folded into Decided at the gate and batch 54's prose.

## Acceptance

- **C1.** Phase 1's rewrite of the frozen set every time is what `/planning-init` asks of a sweep build, kept.
  GO-NEW / GO-MERGED reporting and the re-show of a rewritten body: folded into Phases 2 and 3.
- **C2.** No note names another repository's issue by number: held.

## Files the plan names

planning/backlog.md
planning/active/findings.md
planning/active/task_plan.md
R/lnk_crossings_union.R
R/lnk_pipeline_load.R
R/lnk_pipeline_crossings.R
R/lnk_barrier_rules.R
R/lnk_barriers_views.R
R/lnk_vocabulary.R
data-raw/pretest_inputs.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/parameters_barrier_rules.csv
inst/extdata/configs/default/overrides/user_crossings_misc.csv
