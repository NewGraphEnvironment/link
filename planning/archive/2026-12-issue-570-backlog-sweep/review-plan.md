Plan review for #570 (backlog sweep 2026-12-03), run 2026-12-03 before the baseline.
Blockers raised: 0
Owner forks: 2

The Plan review read the plan, findings, the draft against `planning/backlog.md`, #564, #542, #502, #510, #490, fresh's NEWS and its v0.57.0 to v0.58.0 compare, and `backlog_moves.sh`. It confirmed the placed count (44), the lanes over the draft, and that nothing fresh 0.58.0 changed reaches a link call. Each finding was probed before being folded in.

## Findings and verdicts

1. Assumption: `lnk_agg_pts` (`R/lnk_aggregate.R:186-202`) already picks the segment fresh 0.57.2 picks, so no per-crossing row should move. Confirmed by reading the LATERAL; folded: batch 41's gate is none and a moved row is a defect.
2. Assumption: 0.58.0 makes the scratch schema settable, not moved. Folded into the batch, umbrella and Verified wording.
3. Gap: move 31 edits `CLAUDE.md` and `NEWS.md` (both earlier pin PRs did). Folded into its Touches.
4. Assumption: "one pre-run gate" was ambiguous. Folded: the gate is owed after the merge.
5. Gap: a row moves `checksum` and `shape_checksum` in `inst/extdata/configs/default/config.yaml` (confirmed, lines 298-302). Folded into move 32's Touches, with `data-raw/regen_provenance.R`.
6. Gap: move 32 edits `CLAUDE.md` and `RUNBOOK.md` too. Folded, with move 32 waiting on move 31 (mechanism).
7. Ordering, owner fork: the row moves the whole `default` family's `config_hash`. Open decision 1; the draft has move 17 waiting on move 32.
8. Scope: the presence check would rewrite the dated `presence_check_402/` record, and leaves decided rows alone. Folded: a new `--out`, the story edited by hand.
9. Acceptance: `data-raw/observations_link_check.R` runs on link's rows (RUNBOOK §7). Folded into batch 42.
10. Gap: move 17's narrowed line missed `data-raw/logs/pretest/`, `data-raw/logs/host_speeds_history.tsv` and #510's host evidence (all confirmed to exist or to be written). Folded.
11. Gap: #502's body carries the old Touches line. Folded into the build's step 7.
12. Scope, owner fork: #548 was deleted and its ask leaves the file, while `CLAUDE.md` still names it. Open decision 2.
13. Public text: a host name in the plan. Removed.
14. Optional: a now-idle warning handler in `tests/testthat/test-lnk_observation_records.R`. Declined: outside #564's ask, left for move 31's plan to notice.

## Files the plan names

planning/backlog.md
