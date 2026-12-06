# Plan review for #585 (move 35), 2026-12-05

Blockers raised: 1
Owner forks: 1

A `Plan` agent read `task_plan.md` and `findings.md` against #575, #582, the test, the stub, `R/lnk_publish.R`, `R/lnk_tiles_build.R`, `data-raw/habitat_publish.R`, the research file, the tracker, the overlay and the citing files. Each finding below was probed or read before it was folded or declined; the probes are named.

## Blocker

- **B1. findings.md called a current fact superseded.** "Okanagan and Similkameen steelhead and the four Yukon cells wait for the literature" still holds: OKAN ST, SIML ST, ATLL CH, KUSR CH, TESR CM, TUTR ST are `keep`, #402, 2026-11-01, stories "left unmarked until the literature review" (probed: read from the tracker CSV). Only TURN ST was settled by #515. **Folded:** the plan keeps these cells, and findings.md is corrected. The question of which issue carries that review went to `## Open decisions` (the owner fork).

## Gaps

- **G1. "Reached the stub" cannot tell causes apart.** The three pre-pool aws calls run in-process, so a pool start-up failure still leaves log lines; the stub logs a call only when it ends. **Folded:** read failures by the last `step_done` line and the logged ops.
- **G2. "4 expectations failed" means the first publish failed at or before its manifest put, and transiently.** **Folded** as the prior in "Decided at the gate".
- **G3. Unnamed causes: a library installed beside a child's `load_all`, process spawn under load.** **Folded** into the reading.
- **G4. An outer `LNK_PUBLISH_JOBS` never reaches the child** (line 219 overrides it). **Folded:** patch the copy's `run_publish(jobs =)`.
- **G5. A port collision needs a deliberate trigger** (port formula probed in `parallel:::initDefaultClusterOptions`). **Folded:** a targeted probe with a held port.
- **G6. Two loops need separate evidence directories.** **Folded.**
- **G7. Save the log after each publish:** tests unlink it before their second publish. **Folded.**
- **G8. A worktree of a checked-out branch fails.** **Folded:** `git worktree add --detach`.
- **G9. The two `info = r$out` scopes disagreed.** Nine sites were probed by grep. **Folded:** all nine, and test-side fixes that hide a driver cause are forbidden.
- **G10. 223 comes from a check-run stamp, not the tracker.** Probed: `presence_check_542/stamp.txt`. **Folded.**
- **G11. Missed supersessions:** the eight BT and two CT cells, and the UTRE CH overlay row. **Folded.**
- **G12. Number sources beyond the tracker and overlay.** **Folded:** the source list is extended, and measurements stay dated.
- **G13. Facts that must survive.** These are the Watersheds-layer overwrite, which #516 cites, independence, E-Fauna, and the kokanee figures. **Folded.**
- **G14. The merged heading must name no issue.** **Folded.**

## Ordering

- **O1. The load loop is required.** **Folded.**
- **O2. Count publishes, not runs:** 13 publishes per run, with a 3/N bound. **Folded.**
- **O3. Batch 46 can run during the loops.** The plan records what else ran rather than claiming idle. **Folded.**

## Assumptions

- **A1. Does a forced reproduction justify a driver fix?** **Decided in the plan:** no. A forced-only mechanism is filed as its own issue naming move 35. This is a mechanism call within the umbrella's own rule, so it is not an owner fork.
- **A2. "Measures before a record counts" stays, so `CLAUDE.md` 517 does not move.** The grep is case-sensitive on quoted names. **Folded.**
- **A3. No pre-run gate record is voided.** Confirmed in the plan.

## Scope

- **S1. The open literature-review cells.** Owner fork, under `## Open decisions`.
- **S2. Two stale `CLAUDE.md` lines (540, 283).** **Folded** as an owed item named in the PR body, not fixed here.
- **S3. A driver defect too big for the PR becomes its own issue.** Already the plan's rule.

## Acceptance

- **AC1. The word target must not cost facts.** **Folded:** a claim enumeration before writing; under 3,000 words is the pass.
- **AC2. "Restore the bug" needs a deterministic trigger for a race.** **Folded.**
- **AC3. findings.md holds the loops' evidence.** **Folded.**

## Files the plan names

planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
tests/testthat/test-lnk_publish.R
tests/testthat/fixtures/publish_488/aws
R/lnk_publish.R
R/lnk_tiles_build.R
data-raw/habitat_publish.R
data-raw/pretest.R
data-raw/pretest_inputs.csv
research/species_presence.md
research/README.md
inst/extdata/configs/default/wsg_species_presence_review.csv
inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv
inst/extdata/configs/default/parameters_fresh.csv
data-raw/logs/presence_check_402/summary.csv
data-raw/logs/presence_check_501/README.md
data-raw/logs/presence_check_542/stamp.txt
data-raw/logs/presence_check_542/disagreements.csv
data-raw/logs/record_rule_470/lifts_427.csv
CLAUDE.md
data-raw/wsg_species_presence_map.R
data-raw/logs/presence_range_515/README.md
RUNBOOK.md
NEWS.md
