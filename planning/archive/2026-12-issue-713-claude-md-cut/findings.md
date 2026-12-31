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

## Owed steps, placed (Phase 2b, 2026-12-30)

302 `owed` rows in the ledger. Most were done or already in an open issue's body. Added under `## Also owed here` in
the bodies of #270, #377, #418, #490, #491, #502, #510 and #577, and one row in the table of #487.

**The one new issue** (#725), as first filed; a fifth step was added when the review found that an overlay on the thresholds is
logged and never modelled:

> **Title:** Four small steps the old CLAUDE.md held and no issue did
>
> **If we do it:** four small gaps close: provisional presence calls are checked against the book they were made without, a merge
> stops needing a hand step, and the export's contents are a decision and not an accident. **If we never do:** the eleven
> calls stay provisional, each release that adds a vocabulary row waits on someone remembering a script, and a reader
> of the published barriers cannot see which records lifted one.
>
> Each was in a status section of `CLAUDE.md` (cut in #695) and in no open issue.
>
> - [ ] Read McPhail (2007), *The Freshwater Fishes of British Columbia*, against the eleven presence calls #590 settled without
>   it, all provisional (`data-raw/logs/presence_literature_590/README.md`), and correct any it contradicts. It waits for the book.
> - [ ] With it, decide whether a native-or-introduced table per species by major drainage, and the "Provincial Fish Ranges -
>   Watersheds" download, are still wanted. Neither was built or read (`research/species_presence.md`, "Range sources").
> - [ ] Decide whether the habitat export carries `barrier_override_evidence`, the records behind each lifted barrier. It ships
>   `barriers` and `barrier_overrides` only (`.lnk_export_group_tables()`), and #473, which was to carry it, closed without it.
> - [ ] Declare `data-raw/vocabulary_version_fill.R` as a release hook, a tracked `.claude/release_hook`, so a merge fills
>   `next` in `inst/extdata/vocabulary.csv` by itself. `CLAUDE.md`'s rule on `next` then drops its hand step.
>
> Relates to #590, #473, #523, #695

**Dropped, with the reason.** UNRS in the list of known differences from bcfishpass (#175): seven months old, and its bull
trout mapping code matched. The first rows of link's own field assessments (#557): a row is entered when an assessment exists.

**Drafts that wait for the owner's word, not filed:** `state_clean.sh`'s last check prints blank counts for a remote
host; `study_area_run.sh --seed-from` (`planning/archive/2026-12-issue-480-thresholds-from-knowledge/findings.md`); fresh's
deprecation message fires with every argument given; river-polygon segments with no channel width fail the rule meant to skip the
width test (`planning/archive/2026-09-issue-284-ch-bt-habitat-thresholds/draft_issue_riverpoly_null_width.md`); each threshold
variant's output tokens in `built.csv`; for bcfishpass, the three excluded records (NewGraphEnvironment/bcfishpass#18) and
the Keogh dam whose `cabd_id` matches no dam in CABD.

**Notes to other repositories, drafted here, none posted:**

- knowledge: "link's `default` carries your kokanee rule since #553 and your grayling and chinook rows since #583. Rainbow
  trout is modelled again, and steelhead records count for it (#501). link keeps its own field assessments of crossings in
  `overrides/crossing_assessments_link.csv` (#557). The Nazko coho change is in release 0.116.0 (#674). After the next provincial
  run, `<schema>.pscis` holds the crossings with their gradients for your check (#529)." Its issue 148 is still open; whether any of
  this was told before could not be settled by searching.
- fwapg: nothing to ask; link's gate runs the head-measure tests once its issue 41's functions are on a shared database.
- Two repositories that are not public, about the trial tiles, the build image and access to the export: kept out of this
  file.

**Living files found wrong while reading, and corrected:** `RUNBOOK.md` (§5 override wiring, §7 residence and method tables, §6b token
table and which job runs the append-only test, §8d fresh pin), `research/output_vocabulary.md`, `research/crossing_snap.md`,
`research/habitat_rearing_km.md`, `research/habitat_rearing_rules.md`, `research/study_area_run.md`, the header of
`data-raw/habitat_variants_build.R`, and `NEWS.md` 0.90.0, which said a digest comparison had matched when its builds were never
finished (`data-raw/logs/fresh_pin_507/README.md`). **Left alone:** the comments in `data-raw/study_area_run.sh`
("WITHOUT a post-consolidate recompute"; it recomputes) and `R/lnk_pipeline_break.R` ("zero-cost"; the three tables are always built),
because both files are on the pre-run gate's list and an edit there voids its records.

## The proof, first pass (Phase 3, 2026-12-30)

- **Ledger check:** 982 facts in 119 Status sections and 116 in the other sections above the marker, every one with a
  row, every quotation found in its file (0 bad). `origin/main` has added no Status section since `d77b2957`.
- **Marker:** the bytes from it down equal `origin/main`'s. Above it: 339,830 bytes before, under 27,000 after.
- **First sample,** 24 sections drawn by a seeded script, 357 rows: no fact lost, 3 wrong verdicts. A scratch schema
  marked dropped still exists (every other row claiming a drop was then checked against the database: none
  false); one spin time was quoted against a comment that says otherwise; one row rested on a dated log for something
  that has changed. So the 126 rows resting on `data-raw/logs/` were read again and got their own kind, `log`, and two
  rules found among them were moved to `RUNBOOK.md` §8d. A second sample follows.
- **The other sections, old against new:** 19 findings, all acted on. Six were conditions or meanings the shorter text
  had lost (reinstall or `LNK_LOAD=loadall` before a trial run; model before scoring parity; ask, not say, before
  shipping without the sweep; only a skill may file unasked; name the reference a comparison read; an overlay and never a
  forked file). Four were wrong in the old text too.
- **Second sample,** 24 other sections, 280 rows: 1 wrong sentence, new in `CLAUDE.md` (a crossing was said never to close
  access; a user-definite barrier at its measure does), and 3 small facts with no living home, all fixed. Two of them sat in the
  `log` rows already read again, so the sampling stops there: a fresh reader takes every fact whose only
  record is an archive or a dated log (211), not a sample of them.
- **The suite:** 118 files, 2,005 tests, 11,156 expectations passed, 0 failed, 0 errors, 5 skipped, each file in its own
  process from the source tree with no `PG*` variable set.
- **Every fact with no living home, read in full** (211, 89 of them only the line "Facts not worth re-deriving"): 6 were still needed.
  They are in `RUNBOOK.md` §6d, §7 and §8d and in `research/observation_breaks.md`, which said the opposite of the code about cutthroat
  aliases. Found with it: only 2 of the 14 rows in the dam corrections file match a dam in the loaded CABD table.
  `inst/extdata/tiles_habitat_v2.yaml`'s comment ("every segment is in every tile at maxzoom") is not quite true and stays, because the
  contract's fingerprint covers the comment. The limit is in `RUNBOOK.md`.
- **`/code-check branch`:** round 1 found 7, round 2 found 3, one of them inside a round 1 fix, so round 3 gave a verdict to
  every sentence, table row and command the branch wrote or changed (632 items, two reviewers) and found 7. The worst was a rule in the new `CLAUDE.md`
  that would have put a threshold change where the model does not read it. Round 4 did the same for
  the sentences round 3's fixes changed and found 4; round 5, for round 4's, found 1: a section now pointed to for where thresholds are
  changed did not say it for most bundles. That is now a table of all 13 bundles, taken from what `lnk_config()` resolves.
  Round 6 checked the table (every row right) and found 2 sentences beside it that forgot inheritance. The loop then ended by an
  enumeration: the 95 sentences in `RUNBOOK.md` and `CLAUDE.md` that say each, every, all, no or a bundle or config, read against the files all 13
  bundles resolve to. Three depended on who inherits what, all three corrected; the others hold.

## Move 53 merged while the pull request was open (2026-12-31 UTC)

It added one dated section to `CLAUDE.md`. The section went through the ledger like the others (5 facts, 11 rows), its two steps
that no issue held went to #502, and the section was not kept. `CLAUDE.md` was resolved to this branch's text above the marker and
`main`'s below it; `NEWS.md` keeps this branch's bullets under the development heading, above 0.128.0. One more note for the
knowledge repository, not posted: "link's `default` holds bull trout's rearing gradient at 0.1349, the owner's value; your register proposes 0.15."

## #717 merged while the pull request was open (2026-12-31 UTC)

Link 0.129.0 opened westslope cutthroat rearing's upper flow limit in `default` and `default_tuned`. It added no section to
`CLAUDE.md`. Two files met. `NEWS.md` keeps this branch's bullets under the development heading, above 0.129.0. In
`research/habitat_validation.md` one long bullet had been edited on both sides: it takes `main`'s list of the flow maxima that still
bind and keeps this branch's two sentences, on a `cw` predicate over a `mad` run and on `no_mad_threshold` as a floor. `main` also
reworded one `RUNBOOK.md` sentence the ledger quotes, so row L48.1 quotes the new words.
