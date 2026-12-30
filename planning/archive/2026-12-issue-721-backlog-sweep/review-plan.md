# Plan review: backlog sweep 2026-12-30 (#721)

Blockers raised: 0
Owner forks: 0

One review, 2026-12-30, over the plan, the draft, the issues and the claimed branches. It re-made the draft byte for byte, and read the frozen set as GitHub had it. Each finding was read against its source before it was folded.

| finding | kind | verdict |
|---|---|---|
| Batch 76 names the burn as the signal for all three of #707's tests; in two of them the early host is refused and never burned | Gap | held (`refuse:dest_log_newer` in both tests; `hosts_kept_report()` writes a header first). Folded into batch 76 |
| Batch 75 leaves out `data-raw/snapshot_bcfp.sh`, which reads `log.json` through the default being changed | Gap | held (lines 218 and 442). Folded into batch 75 |
| #502's title still ends "(waiting)" | Gap | held. Added to the hand edits |
| No instruction for #717 or move 53 landing before the build | Gap | held. Folded into Phase 1's second item |
| Move 17's state cell repeats the wait on move 53, which goes false on two of that move's answers | Ordering | held (its plan takes 53 out of `waits on` alone). The cell now says only that the word was given |
| Move 17 reads free once move 53 is ticked, even with #717 unanswered | Ordering | held. Batch 25 now says to get the answer before the gate runs |
| Repeated cache misses do not show that the new address never caches | Assumption | held (`log.json` and the CSV carry no `Cache-Control`). Batch 75 asks for the settings or a check after a weekly dump |
| "Nothing compares the logged manifest address" is too broad: the flow table's comment names one and is compared | Assumption | held (`.lnk_discharge_wet_load_id()`, its two readers). Batch 75 now names the column, and the comment beside it |
| The umbrella head says two instructions point at the wrong thing; one is missing instead | Scope | held. Reworded |
| "An open pull request there" does not say where | Scope | held. Reworded |
| Batch 76's closing sentence drops the deadline | Acceptance | held. Added |
| Batch 77's closing sentence does not name the tuned configs | Acceptance | held. Added |
| The umbrella block needs a key for move 17's lines, and the skill has two blocks with that variable | Ambiguity | held. Phase 1 now says which block, and to pass the key |

It challenged the claim that nothing here is the owner's to decide, and found nothing that is.

## Files the plan names

planning/backlog.md
R/lnk_bucket_get.R
R/lnk_bucket_log.R
R/lnk_log.R
R/lnk_export_inputs.R
R/lnk_artifact.R
R/lnk_discharge.R
R/lnk_barriers_unify.R
data-raw/sync_bcfishpass_csvs.R
data-raw/sync_bcfishpass_csvs_verify.py
data-raw/snapshot_bcfp.sh
data-raw/study_area_hosts.sh
data-raw/pretest_inputs.csv
tests/testthat/test-lnk_bucket.R
tests/testthat/test-study_area_legs.R
tests/testthat/test-lnk_barriers_unify.R
research/observation_breaks.md
RUNBOOK.md
CLAUDE.md
