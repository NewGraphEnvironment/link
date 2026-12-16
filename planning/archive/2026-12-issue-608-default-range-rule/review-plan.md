# Plan review for #608 (backlog move 38), 2026-12-15

Blockers raised: 0
Owner forks: 0

Reviewer: a Plan agent, read-only, given the plan, both issue bodies, `data-raw/logs/known_habitat_573/` and the code and tests the plan names. Each finding below was probed before it was folded or declined.

## Claims the review confirmed

- No vocabulary token moves: no spec in `R/lnk_vocabulary.R:200-260` reads `habitat_range_mode`.
- `default/config.yaml`'s `provenance:` checksums data files only; `config_hash` moves for `default` and its five children (`R/lnk_log.R:84-87`).
- Nothing on `cfg` caches the mode but `attr(, "range_mode")` on the gate's overlay table.
- The five tests named are the complete set that assumes `default` has no key.

## Findings and verdicts

- Gap: override cases become no-ops when they set the chosen rule (gate :194, connect :138, classify :337, config :803-808 and :820). Folded: each sets a mode other than the chosen rule.
- Gap: the reason for the NULL form was incomplete (`default_extrabreaks` and `default_rearbreaks` have the overlay on and no key). Folded: the plan says why they are not used, and prefers a `habitat_range_mode: ~` child through the loader.
- Gap: `habitat_range_mode: ~` in a child silently returns to `contain` (`R/lnk_config.R:271-273`), unlike `break_order: ~`. Probed and folded: a test and a RUNBOOK sentence.
- Gap: `CLAUDE.md:70` (move 34) still owes "the owner's choice of `default`'s range rule (#603 …)". Probed and folded.
- Gap: the BULK and MORR trial tiles under `default` predate the rule. Folded into Owed.
- Gap: `NEWS.md` has no development heading (line 1 is `# link 0.111.0`). Probed and folded.
- Ordering: the branch arm needs the config change committed first; `vocabulary.txt` was written before its directory. Folded.
- Assumption: the seeds from `fresh_default` predate `acc-v10` and kokanee, so absolute km are not what the provincial runs will build. Folded: the README claims the differences between arms only.
- Assumption: option 1 (a) said `contain_round` credits no segment past a reach; the gate fixture credits one starting 0.4 m before its reach (`tests/testthat/test-lnk_habitat_gate.R`). Probed and folded: "within half a metre".
- Assumption: option 1 (b)'s 0.03 km is measured for sockeye only, and MORR's `overlap` extras were missing. Probed against `km_default_arms.csv` (CO 3.071 − 2.471, SK 1.588 − 0.47, PK 0.624) and folded.
- Scope: drop the `main` arm. Declined: the every-table comparison between arms is what shows only spawning moves at today's code; the reason is in the plan.
- Scope: hazards in reusing `build.sh` (shared `working_<wsg>`, `LNK_SCHEMA`, guard, run label, stall). Folded into the measurement step.
- Acceptance: `default_minimal` and `default_minimal_mad` already have pipeline-equality tests; only three children need explicit asserts. Folded.

## Files the plan names
DESCRIPTION
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/README.md
inst/extdata/configs/default_extrabreaks/config.yaml
inst/extdata/configs/default_rearbreaks/config.yaml
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_parent/config.yaml
inst/extdata/configs/default_minimal/config.yaml
inst/extdata/configs/default_mad/config.yaml
inst/extdata/configs/default_minimal_mad/config.yaml
inst/extdata/configs/bcfishpass/config.yaml
inst/extdata/vocabulary.csv
R/lnk_config.R
R/lnk_vocabulary.R
R/lnk_habitat_gate.R
R/lnk_pipeline_classify.R
R/lnk_pipeline_connect.R
R/lnk_log.R
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_habitat_gate.R
tests/testthat/test-lnk_pipeline_classify.R
tests/testthat/test-lnk_pipeline_connect.R
tests/testthat/test-lnk_log.R
RUNBOOK.md
NEWS.md
CLAUDE.md
data-raw/wsg_run_one.R
data-raw/logs/known_habitat_573/README.md
data-raw/logs/known_habitat_573/km_default_arms.csv
data-raw/logs/known_habitat_573/babl_sk_default_before.csv
data-raw/logs/known_habitat_573/babl_sk_default_contain_round_BABL.csv
data-raw/logs/known_habitat_573/babl_sk_default_overlap_BABL.csv
data-raw/logs/known_habitat_573/schema_groups.csv
data-raw/logs/known_habitat_573/seed.R
data-raw/logs/known_habitat_573/build.sh
data-raw/logs/known_habitat_573/measure.R
data-raw/logs/known_habitat_573/compare.R
data-raw/logs/known_habitat_573/bundles/default_contain_round/config.yaml
data-raw/logs/known_habitat_573/bundles/default_overlap/config.yaml
data-raw/logs/known_habitat_603/
