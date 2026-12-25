# Plan review of #673's sweep, 2026-12-25

Blockers raised: 0
Owner forks: 0

One Plan review (read-only), run before the baseline; each finding checked against the issues and the code before folding.

1. **Gap, folded.** Batch 67's Touches missed `research/habitat_thresholds.md`, whose line 11 names `default_tuned`'s live tokens, `acc-v10` among them. Confirmed; the file holds 2,997 words, so the token is swapped in place.
2. **Gap, folded.** #540 waits on nothing outside the backlog since its target groups were chosen on 2026-12-24, and the tracks line still said it did. Confirmed in its body. The line, the `**Verified:**` block and the report now say so.
3. **Ordering, folded.** #540's full and minimal builds must share one `acc` token, which move 51 changes, so it is built after move 51. Phase 1 adds that to its body.
4. **Acceptance, folded.** The presence check writes the tracker only with `--seed-tracker`, and reads the historical zones from an evidence directory a new log directory lacks. Confirmed in the script. The done-when names both flags and says what an unrelated new row means.
5. **Gap, folded.** The tracker row's decision was left open. It is `add`, which the tracker's dictionary defines as marking the species present; no row pairs it with `present_unsupported` yet, and the dictionary allows it.
6. **Acceptance, folded.** "The vocabulary resolves for every bundle" is false today: `default_extrabreaks` and `default_rearbreaks` have no rows by design (`RUNBOOK.md`). Now the seven `default` bundles and `bcfishpass`, with a test line for `default_parent`, which has none.
7. **Acceptance, folded.** Two items fall after the merge with nobody named. Both now name the merging session, and a red exit for drift is said to be the sync's own.
8. **Gap, folded.** The #502 edit gave no old string for the sentence on #631 and #654; it does now, and each old string was found once in its body. Batch 25 still named knowledge#220, closed 2026-11-29 and folded into knowledge#301; its line is corrected.
9. **Assumption, folded.** The presence check needs fresh at link's pin and a local fwapg with `fresh_default`. The batch and the umbrella say so.
10. **Scope, folded.** #203's line: fresh's pin "reaches" v0.64.0, and the match applies where both tables carry the measures.
11. The 0 closures, all 25 placements, the grouping, move 51 before move 17, #671 as a single, and the public text: checked by the review, no change.

## Files the plan names

planning/backlog.md
inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv
inst/extdata/configs/default/overrides/wsg_species_presence.csv
inst/extdata/configs/default/wsg_species_presence_review.csv
inst/extdata/configs/default/config.yaml
inst/extdata/vocabulary.csv
inst/extdata/configs/default_mad/README.md
inst/extdata/configs/default_minimal_mad/README.md
inst/extdata/configs/default_tuned_xing/README.md
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_log.R
tests/testthat/test-lnk_csv_sync.R
data-raw/wsg_species_presence_check.R
data-raw/logs/provincial_246/verify_extra.sql
research/species_presence.md
research/habitat_thresholds.md
.github/workflows/sync-bcfishpass-csvs.yml
CLAUDE.md
DESCRIPTION
