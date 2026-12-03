# Findings — Backlog sweep 2026-12-03 (#570)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

## The read (2026-12-03, at 143ab167, link 0.103.0)

- First listing: 45 open; `backlog_moves.sh unplaced`: #570 (this issue), #564, #542. Re-list: 44 open; #548 answers HTTP 410 (deleted).
- #564: `R/lnk_aggregate.R` line 213 still carries `ref.linear_feature_id = p.ref_lfid AND`; fresh's double-count issue closed 2026-12-02, and fresh v0.57.2's NEWS says it fixes it (3,531 of ADMS's 11,520 segment starts change in fresh's own output). fresh v0.57.3 is documentation only; v0.58.0 changes readers to 2D, scratch defaults to `working`, adds `frs_db_query(params)`. link calls `frs_break_find()` (`R/lnk_pipeline_prepare.R:470`), `frs_barriers_minimal()` (`:860`) and `frs_point_snap()` (`R/lnk_points_snap.R:165`) with `to`. The pin is written in `DESCRIPTION` (lines 33, 45), `RUNBOOK.md:2674`, and a comment at `R/lnk_preflight_fresh.R:208`.
- #542: PR #569 settled the table; `overrides/observations_link.csv` holds its header only. The one open ask is the Duncan cutthroat row, waiting on the owner's date, place, observer and method. DUNC CT's tracker row (`wsg_species_presence_review.csv` line 63) is `keep`, resting on the sighting in its story.
- Research check: one flag, `research/provincial_parity_2026_05_11.md` on sections (historical; not proposed).
- Peer work: the knowledge repository's open record-set issues (`repo:NewGraphEnvironment/knowledge is:open observations`) do not touch the first row; fresh holds no open work on `frs_aggregate`.
- Lanes over the draft: before narrowing move 17's Touches, both new moves clashed with it through `data-raw/logs/`; after, only clashes between moves that wait on each other remain.

## Frozen set

#2
#20
#21
#52
#83
#115
#130
#132
#133
#169
#201
#203
#213
#224
#270
#322
#332
#342
#343
#346
#366
#377
#387
#389
#390
#410
#411
#418
#466
#480
#487
#490
#491
#500
#502
#510
#516
#537
#540
#542
#553
#564
#566
#570
