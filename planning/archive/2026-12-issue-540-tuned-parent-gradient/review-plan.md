# Plan review, #540 (2026-12-25)

Blockers raised: 0
Owner forks: 0

Read-only review of the plan against the issue and the code. Each claim marked "checked" was probed before folding.

| # | Kind | Finding | Verdict |
|---|---|---|---|
| 1 | Gap | The near-river cost cannot be read from what the builds persist: the minimal bundle carries one pair, `default_tuned` four, and `mad_m3s` lives only in the working table, which is dropped | Checked; folded: the minimal run keeps its working schemas and the four `streams` tables are copied aside before the next run |
| 2 | Ordering | A branch review after the builds and the publish could void both | Folded: the branch review runs at the end of Phase 1, then `R/`, `inst/` and `DESCRIPTION` are frozen |
| 3 | Gap | The minimal run is refused without `LNK_GUARD_DOWNSTREAM_NOTE`; exported, it would mark the later runs' checks as overridden | Checked; folded: set on that one command only, and the proof asserts the parent run's checks passed, not overrode |
| 4 | Ordering | The reload stamps the reference ledger in the checkout it ran from, which the build worktree would lack | Checked; folded: the ledger row is committed before the worktree is made |
| 5 | Acceptance | #463's `proof.R` omits KO and RB, and hard-codes tokens and one width pair | Folded |
| 6 | Assumption | A publish re-puts all of `default`'s segment parts, same bytes, new version ids | Checked; the decision's sentence corrected |
| 7 | Gap | Export and publish must run from the clean build worktree, and the driver's logs copied back | Folded |
| 8 | Assumption | The seed loads the 27 groups the four read, not 45 | Agrees with the line rule's list; folded |
| 9 | Gap | Missing flags on `streams_parent_build.R`; `--preflight-only` needs the note; `RemoteSha` | Folded |

Checked by the reviewer and found fine: minimal cuts and slopes do not depend on other groups; exempting `gradient` in
the seed is safe; the parent run works on seeded barrier rows; a second config in the live root passes the publish
judgements. One consequence for the hand-off: this config's export cannot feed a one-group run, because the groups
below the four are not exported.

## Files the plan names

R/lnk_gradient_parent.R
R/lnk_streams_parent.R
data-raw/streams_parent.R
data-raw/streams_parent_build.R
data-raw/barriers_seed.R
data-raw/study_area_run.sh
data-raw/habitat_publish.R
data-raw/logs/grad_parent_463/proof.R
