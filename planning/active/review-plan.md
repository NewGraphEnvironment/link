# Plan review of #662's sweep, 2026-12-23

Blockers raised: 0
Owner forks: 0

One Plan review (read-only), run before the baseline; each finding checked against the issues and the code before folding.

1. **Assumption, folded.** Batch 65 cited the owner's 2026-11-17 answer on #494 and not that of 2026-11-22, which chose the column layout so that recorded digests stay valid. Confirmed in #494's Decisions. Not a fork: the layout stays, and any digest free of the arrival order changes the recorded ones once. The batch now cites both, and names the message `lnk_downstream_load()`'s comparison prints for earlier builds (`R/lnk_downstream.R`).
2. **Gap, folded.** #502's body says it waits on nothing but the operator's word, and #510's third box gives only the column layout as its reason. Confirmed. Phase 1 now edits both, the text given.
3. **Gap, folded.** Where fresh has released by the build, #657's title and body change too.
4. **Gap, folded.** Where move 48 has merged by the build, one clause and the placement of #656 and #631 change.
5. **Gap, folded.** `CLAUDE.md`'s line on move 14 says every host's digest agrees. Confirmed; added to batch 65's Touches, which makes an ordered clash with move 17.
6. **Assumption, folded.** A `default` run of 2026-12-16 lost 13 groups, and where it wrote is not established here. Batch 67 now has the re-read check it before calling `fresh_default` settled.
7. **Acceptance, folded.** Batch 65's Done when now covers a repeated or missing `cabd_id`, with a test.
8. The 0 closures (seven issues sampled), all 29 placements, the two moves kept apart, and the public text: checked by the review, no change.

## Files the plan names

planning/backlog.md
data-raw/snapshot_bcfp_lib.sh
tests/testthat/test-snapshot_bcfp_lib.R
R/lnk_artifact.R
R/lnk_export_inputs.R
R/lnk_downstream.R
RUNBOOK.md
CLAUDE.md
.gitignore
link_0.48.0.tar.gz
research/upstream_input_provenance.md
research/access_columns.md
research/README.md
inst/extdata/configs/default/parameters_fresh.csv
