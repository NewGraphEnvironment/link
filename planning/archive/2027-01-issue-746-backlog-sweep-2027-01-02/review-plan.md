# Plan review: backlog sweep 2027-01-02 (#746)

Blockers raised: 4
Owner forks: 0

One review, 2027-01-02, over the plan, the draft, the issues, #745's and move 17's plans, and the code each batch names, by reading alone. It matched both umbrella drafts with the generator and the frozen set with GitHub. Each finding was read against its source before it was folded. No second review: this is a sweep's plan, which the owner reads either way.

| finding | kind | verdict |
|---|---|---|
| The proof of #743 cannot read scratch schemas: a parent bundle takes its minimal network's schema from that bundle | Blocker | held. The proof now uses a pair of bundles that stand on the branch for the test alone |
| Waiting for move 17 loses the source data the stored networks were cut on, since its later runs load it again | Blocker | held. The proof builds its group new on one load, so it needs no old copy |
| "The whole province" is owed for parent bundles: #744 says the 19 groups, and the token check is group by group | Blocker | held. Corrected in batch 81, the plan and the hand edit |
| Umbrella 57 promised that builds cut at every barrier they should, while another fault is open in fresh | Blocker | held. Reworded to the 19 groups |
| The driver refuses cloud machines without a reload, and the check compares machines with each other | Gap | held. Batch 83 (4) |
| One pre-run gate is not enough: the release voids its record | Gap | held. Batch 82 (5) |
| "#744's first four boxes" breaks once a box is added | Gap | held. Reworded |
| Who files the rebuild issue was said two ways | Gap | held. The build does, before the pull request |
| The dictionary has more stale line references than two | Gap | held, and it is eleven by count, not ten |
| Batch 82 (3) misdescribed fresh's rule and dropped the tolerance | Gap | held. Restated |
| Batch 83's own effects on the gate and on parent pairs were missing | Gap | held. (7) |
| Move 57 before 58 is the costly order | Ordering | no longer so: the proof does not depend on it. The rows stay as they are |
| Move 58 relied on #745 only through move 17 | Ordering | held. Named in (1) |
| "The newest release" could bring larger moves with nobody asked | Scope | held. v0.69.0, and a release holding either open fault goes to the owner |
| The size of the rebuild, and overwriting a stored group, are the owner's | Scope | held. The rebuild's issue asks, and no stored group is overwritten |
| Gate answer (b) left #743 open and placed nowhere, and gave no hours | Acceptance | held. The proof becomes an issue of its own, and the time is called an estimate |
| #744's test groups were not named | Acceptance | held. Named |
| Batch 83 (6) stated a hope as fact | Assumption | held. Reworded |
| The shared library is not the reason in batch 81 (1) | Assumption | held. Move 17 runs from a library of its own; the sentence is gone |
| Touches: four files missing from batch 81 or 83, one without need, and no place for batch 82's timings | Gap | held. Lines rebuilt |

## Files the plan names

planning/backlog.md
DESCRIPTION
RUNBOOK.md
R/lnk_preflight_fresh.R
R/lnk_pipeline_prepare.R
R/lnk_gradient_parent.R
inst/extdata/vocabulary.csv
inst/extdata/configs/dictionary_parameters_fresh.csv
inst/extdata/configs/default_parent/README.md
tests/testthat/test-lnk_pipeline_prepare.R
tests/testthat/test-lnk_vocabulary.R
data-raw/barriers_seed.R
data-raw/study_area_run.sh
data-raw/study_area_hosts.sh
data-raw/schema_consolidate.R
data-raw/snapshot_bcfp.sh
data-raw/pretest.R
data-raw/pretest_inputs.csv
research/species_paused.md
