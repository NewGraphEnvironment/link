# Plan review of #606's sweep report (2026-12-11)

Blockers raised: 0
Owner forks: 1

A Plan agent read `task_plan.md`, `findings.md`, `planning/backlog.md`, the three issues and the code they name. Each finding below was probed before it was folded or declined.

## Findings and verdicts

- **G1 (Gap). Batch 52 named a "misc" staging table that does not exist.** Confirmed: the misc crossings are appended straight into `<working>.crossings` (`R/lnk_pipeline_load.R`), and the union has no misc branch. Folded: the batch says `user_crossings_misc` is read by nothing after the change, maps its gate row to `none`, and files an issue for the union's missing misc branch.
- **G2 (Gap). Batch 52's Touches missed what the change breaks or makes stale.** Confirmed: `data-raw/exp_gradient_extra_breaks.R` runs load, prepare, break with no crossings step, as do the `\dontrun` examples of break, classify and connect; `lnk_pipeline_run()`'s description and `research/bcfp_table_map.md` go stale. Folded into Touches and the prose.
- **G3 (Gap). Batch 51's Touches missed three tests that read `default` as keyless**, and `test-lnk_config.R` lines 819-826. Confirmed by grep. Folded, with a done-when line.
- **G4 (Gap). `default`'s README lists its departures from bcfishpass.** Folded into Touches.
- **G5 (Gap). Two tests in `test-lnk_pipeline_load.R` change, not one.** Folded into the prose.
- **A1 (Assumption). The checksum sentence was wrong:** `default`'s `provenance:` block checksums data files only. Folded: the sentence now says no checksum moves.
- **A2. The function is `.lnk_crossings_apply_overrides()`, internal.** Folded.
- **A3. Dropping the `lnk_override()` call drops its orphan and duplicate messages.** Folded as one line.
- **O1 (Ordering). Move 17 waiting on move 38 would also hold it on moves 29 and 37.** Folded as the report's recommendation (move 17 waits on 39 only; 38 lands before it where it can) and written under `## Open decisions` as the owner's choice.
- **O2. Move 17 waiting on 39 is sound.** Kept.
- **O3. Batch 25's prose lists move 17's waits.** Folded: it gains move 39 and the reason move 38 is not a wait.
- **S1 (Scope). Models.** `opus` for 38 kept; `sonnet` for 39 kept now that G1 and G2 are settled in the text.
- **AC1, AC2 (Acceptance).** Folded: batch 52's proof names BULK and USKE or QUES; batch 51 has a done-when line.
- Placed count and the public-repo scan were verified as written.

## Files the plan names

planning/backlog.md
planning/active/findings.md
planning/active/task_plan.md
planning/active/progress.md
