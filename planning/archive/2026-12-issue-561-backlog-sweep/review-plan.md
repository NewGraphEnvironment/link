# Plan review of the backlog sweep (#561), 2026-12-02

Blockers raised: 1
Owner forks: 2

One synchronous Plan review of the first draft (move 31 for #557, move 30 for #554 and #555), against the three issues, umbrellas #502, #551, #552 and #553, PR #562, `backlog_moves.sh` and the code the batches name. Each finding was probed before it was folded.

## Findings and verdicts

- **Blocker: #557 belonged in move 28, and "split, so it joins a move of its own" misstated the rule.** Confirmed: batch 37 touches `config.yaml`, `overrides/README.md` and `RUNBOOK.md`, #557's files, and decides the record table's shape, #557's first question; the split rule asks only for a move other than move 23. Folded: batch 40 is in move 28; move 31 is gone, with it the 27–31, 28–31 and 29–31 pairs and the #553 edit. The own-move alternative is open decision 1.
- **Gap: batch 40's Touches missed files.** Confirmed by grep: the barrier-rules dictionary refuses a third `source_table`; the bundle and overrides READMEs list link's own override files; `data-raw/pretest_inputs.csv` and `data-raw/regen_provenance.R` name `observation_exclusions_link.csv`; a CSV reaches the SQL join only through `R/lnk_pipeline_load.R`'s staging; "which wins" is a rules-file edit. Folded, with `lanes` re-run: no new pair.
- **Gap: "a rule it adds moves the `acc` spec" was false.** Confirmed: `R/lnk_vocabulary.R:302-308` drops `outcome == "barrier"` rows. Folded: no `acc` move; move 17 does not wait on batch 40.
- **Gap: #554's placement did not say why neither open move fits.** Folded into the report, batch 39 and the umbrella body.
- **Gap: #551's dependents line left out.** Folded into step 7's edits.
- **Gap: the tiles PUBLISH owed by PR #559 is tracked by no open issue.** Confirmed from PR #559 and #548's scope. Open decision 2.
- **Ordering: row 30 after row 29 would make `next` name move 28 first.** Folded: row 30 sits after row 27; lane C.
- **Scope: #555 waits on move 27 only by batching.** Said in the report and batch 39; kept batched (one pass).
- **Assumption: batch 40's Touches assume the bundle-file answer.** Folded as a stated condition: another answer re-runs `lanes` at the plan.
- **Acceptance: Verified line sha and search wording.** Folded: `f0b02ad7`, "open-issue and pull-request search".
- **Acceptance: build phases.** Folded: tick, `lanes` and model checks as items; merge main if PR #562 merges first; the `umbrella` label; `/code-check` before step 8.
- **Acceptance: no private text, no other repository's issue in `planning/active/`.** Confirmed; the draft diff masks the file's existing cross-repository numbers.

## Files the plan names

planning/backlog.md
research/study_area_run.md
research/accessible_km_divergence.md
R/lnk_barrier_rules.R
R/lnk_vocabulary.R
inst/extdata/configs/dictionary_parameters_barrier_rules.csv
