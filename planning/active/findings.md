# Findings — Backlog move 54: `research/recompute_cost.md` re-read, and `CLAUDE.md` cut to its working rules (#713)

## Issue context

> **If we do it:** a session here starts with the rules it needs, and what a recompute costs is stated as the code stands. **If we never do:** every session loads about 338 KB of repo-specific text first, most of it history, and most releases add more.
>
> Move 54 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 54, and places it nowhere in the backlog file.
>
> **Waits on:** no other move.
>
> ## Batch 73: `research/recompute_cost.md` re-read against the code
>
> **Why here:** first in the move: batch 74 moves `CLAUDE.md`'s findings on the same subject into this file
>
> **Touches:** `research/recompute_cost.md`, `research/README.md`
>
> #689 (the file's `**Verified:**` line reads 2026-10-27, and three of its statements are out of date). Read against
> `origin/main` on 2026-12-29: "The provincial share is not measured here" is out of date, since
> `research/study_area_run.md` records two provincial recomputes after it (156.2 and 126.8 min summed, on builds of about half the segments, so the fall is not the
> walks' alone); the upstream
> observation walk is still listed among the walks that keep arrays, while `R/lnk_pipeline_access.R` asks it for the
> distinct species; and the row counts come from a build that held a gradient barrier once per group on its line. The issue
> also asks for the recompute minutes of two later `default` builds, exported on 2026-11-14 and 2026-12-25: an export
> carries its builds' recompute rows (`log_recompute.parquet` under `provenance/`), and a publish replaces the first export's
> parts but never deletes `provenance/`, so both builds' rows should still be in the published root, found by their
> recompute ids (not opened by this pass). The 2026-10 measurements stay, as dated measurements. Gate: none. Closes when each section is re-read, its own list is met and the research check no
> longer flags the file.
> Members: #689.
>
> | issue | title |
> |---|---|
> | #689 | Re-verify research/recompute_cost.md |
>
> ## Batch 74: `CLAUDE.md` cut to its working rules
>
> **Why here:** every session loads the file, and most moves add to it
>
> **Touches:** `CLAUDE.md`, `RUNBOOK.md`, `research/`, `data-raw/recompute_schedule_sim.R`, and the comment of one host-prep script that cites this file
>
> #695 (keep working rules, commands and one-line pointers above the conventions marker; move a finding that still holds
> to `research/`; drop a dated status another file already records, after checking that it does). What the plan has to know:
> (1) Most of the text is dated Status sections (118 at 0.126.0). Each goes only once its content is found elsewhere (`NEWS.md`,
> `research/`, `RUNBOOK.md`, the issue's archive) or moved there, and the plan's notes keep one line per section saying
> which.
> (2) 68 paragraphs and 8 list items open with "Owed". An owed step that is still open goes into the issue or batch that will do it, or an
> issue of its own, before its section goes. A line about one machine's scratch goes to that machine's own notes, never
> into an issue here.
> (3) `RUNBOOK.md`, comments in two `data-raw/` scripts and four `research/` files point into `CLAUDE.md`; search for its name and set each
> pointer right (`research/provincial_run_runbook.md` already names a heading that is gone).
> (4) `research/habitat_thresholds.md`, `research/barrier_rules.md` and `research/species_presence.md` are within 50 words
> of the research check's limit, so a finding for one of them needs room made first.
> (5) The local database section names `docker start` for a stopped container, and `docker compose up` for the first start
> alone.
> (6) The file says where a release's record goes from now on, or the sections come back.
> A finding moved to a new research file gets its row in `research/README.md`. Gate: none. Closes when the four items of its proposed solution are
> met; the pull request gives the size before and after.
> Members: #695.
>
> | issue | title |
> |---|---|
> | #695 | Trim CLAUDE.md to working rules: about 329 KB sits above the conventions marker |
>

### #689, Re-verify research/recompute_cost.md

> **If we do it:** `research/recompute_cost.md` says what a group's recompute costs as the code and the province-wide runs stand, with a current `**Verified:**` date. **If we never do:** it keeps telling a reader that the province-wide cost is not measured, and every backlog pass flags it.
>
> The research check flags it on `age`: its `**Verified:**` line reads 2026-10-27, more than 60 days ago (read 2026-12-27; 1,401 words). Stale at the read, against `origin/main` (d0045d3c):
>
> - "The provincial share is not measured here" points at the next province-wide run. `research/study_area_run.md` records two since: their recomputes took 156.2 min summed (`default`, 2026-11-03) and 126.8 min (`default_minimal`, 2026-11-02), against 839 min on 2026-10-23. Those builds also hold about half the segments (5.55 M against 11.39 M for `default`), so the fall is not the walks' alone. Later `default` builds of 241 groups were exported on 2026-11-14 and 2026-12-25 (`CLAUDE.md`), and `research/study_area_run.md` has no row for either: read their recompute minutes too, the second above all, since it is the one after 0.93.0.
> - "Measured since #394" lists the upstream observation walk among the walks that keep arrays. Since 0.73.0 (#401) it asks for the distinct species instead (`result = "distinct"`, `R/lnk_pipeline_access.R`).
> - Its row counts (7.24 M rows for the chinook view) come from a build that held a copy of a gradient barrier for each group on a line. Since 0.93.0 (#479) one group holds each position.
>
> Re-read each section against `R/lnk_pipeline_access.R`, `R/lnk_access.R` and `data-raw/wsg_recompute_one.R`, keep the 2026-10 measurements as dated measurements, correct what moved, and date the line.
>
> Batch 73 of backlog move 54 (#713), before batch 74 (#695).

### #695, Trim CLAUDE.md to working rules: about 329 KB sits above the conventions marker

> **If we do it:** a session in this repo starts with the working rules it needs and little else. **If we never do:** every session loads about 329 KB of repo-specific text first, most of it history, and the rules that matter stay hard to find.
>
> ## Problem
>
> `CLAUDE.md` holds 2,210 lines, about 329 KB, above the shared-conventions marker (2026-12-28). Most of it is dated Status sections: what a release changed, what a run measured, which issue came next. `NEWS.md`, `research/` and `planning/archive/` already have a place for each of those.
>
> One line in it is also risky as written. The local database section says to bring the database up with `docker compose up -d db`. For a container that exists and has only stopped, `docker start` is the safe command, since `up` can recreate it on another image or with other settings.
>
> ## Proposed Solution
>
> - Keep working rules, commands and one-line pointers in `CLAUDE.md`.
> - Move a finding that still holds to `research/<topic>.md`, with its row in `research/README.md`.
> - Drop a dated status that `NEWS.md` or the issue's archive already records, after checking that it does.
> - In the local database section, name `docker start` for a stopped container and keep `docker compose up` for the first start.
>
> Batch 74 of backlog move 54 (#713), after batch 73 (#689).

## Measured while planning (2026-12-30, at `d77b2957`)

**`CLAUDE.md`.** 339,829 bytes above the marker in 2,262 lines; 119 Status sections hold about 294 KB of them and
45,625 are other sections (Working Conventions 21,422, Exported Functions 8,386). The Status sections carry 497
bullets under "Facts not worth re-deriving" and 77 paragraphs or list items that open with "Owed".

**How much is already recorded.** For each fact bullet, the share of its backticked names and numbers found
in `NEWS.md`, `RUNBOOK.md`, `research/`, the archives or a log README: 393 of the 429 bullets that carry one
reach 80 %. The match is by token, so it says where to look and never that the statement is there.

**Recompute minutes in the published export** (read only; `date_end - date_start` summed over groups):

| run | link | fresh | groups | summed min | median | longest | most at once |
|---|---|---|---|---|---|---|---|
| 2026-11-14 | 0.82.0 | 0.52.0 | 241 | 128.5 | 0.45 | SETN 5.1 | 8 |
| 2026-12-09 | 0.107.1 | 0.58.0 | 241 | 181.2 | 0.59 | SETN 8.1 | 8 |
| 2026-12-25 | 0.115.3 | 0.62.0 | 241 | 166.0 | 0.56 | SETN 9.4 | 8 |

Run ids: `20261114_171303-7d4d486c`, `20261209_131519-291f2ca4`, `20261225_090537-5117538f`. All three ran on
one cloud host. `research/study_area_run.md` holds the four before them: 597 (2026-10-17), 839 (2026-10-23),
126.8 (`default_minimal`, 2026-11-02) and 156.2 (2026-11-03).

**Row counts.** The 2026-12-25 export's `default` barriers hold 7,746,602 rows in 241 groups, 7,242,030 of them
gradient. Rows of a natural or user-definite source that block chinook: 7,245,550 before overrides. The file says 7.24 M
for 2026-10. The two totals come from different builds, so they do not size the copies;
`research/barrier_rules.md` does, at 1,864 rows a group held without owning the segment.

**The observation walk.** `R/lnk_pipeline_access.R` asks for `"distinct"`; `lnk_access()`, which the recompute
calls, passes `observations = NULL`, so a recompute never makes that walk.

**The pre-run gate.** Neither script whose comment changes is on the gate's watched list
(`PRETEST_LINK_PATHS`, `data-raw/pretest.R`), and `RUNBOOK.md` and `CLAUDE.md` are not either, so this
branch voids no gate record.

**Research check.** `research/recompute_cost.md` is flagged on age. `research/observation_breaks.md` is
flagged on age too (2026-10-30); re-verifying it is not this move's work, though its one pointer changes.
