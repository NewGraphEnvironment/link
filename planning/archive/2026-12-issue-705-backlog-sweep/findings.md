# Findings — Backlog sweep 2026-12-29 (#705)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## The checks

Each claim the draft makes, with its source, read 2026-12-29 at `origin/main` 53a97613 (link 0.122.0). Read again at the go, at c5152d18 (0.126.0): see "The go's re-read".

| claim | source | verdict |
|---|---|---|
| `default`'s BT `rear_gradient_max` is 0.1049; both tuned bundles read the same number | the `BT` row of each `parameters_habitat_thresholds.csv` | held |
| #697's edit leaves both tuned files as they are | `data-raw/thresholds_knowledge_fill.R` run on a copy with the cell at 0.15, once plain and once with `--underpowered=WCT_rear`; `cmp` against the committed files | held |
| no output token moves; five tests fail, all in one file | the six test files `lnk_config`, `thresholds_knowledge_fill`, `lnk_review_build`, `lnk_vocabulary`, `dictionaries` and `lnk_pipeline_classify` run on that copy | held: `test-lnk_config.R` 5 of 54 (4 of them only until the checksum in `config.yaml` is rewritten), the rest 0 (one skip each in `lnk_review_build` and `lnk_vocabulary`). The full suite was not run |
| the PARS vignette stops its own build at 0.15 | its `tuned-load` chunk: `stopifnot(setequal(moved, ...))` over the two bundles' bull trout rows, with no `rear_gradient_max` in the set | held (found by the Plan review) |
| nine bundles' `config_hash` moves | the `extends:` lines: `default` and eight that reach it | held by reading; the hashes were not computed |
| the evidence merged at d32fe530 and the register reads 0.15 | the merged pull request and the register file on that repository's main branch | held |
| seven more sources are to be read there | that repository's open issue on them, placed in one of its moves | held |
| link's held-out test takes 13.49 % and not 14.49 % | `research/habitat_scoring.md`, the verdict table | held |
| `CLAUDE.md`: 335,165 bytes, 2,234 lines, 117 Status sections of 289,585 bytes, 68 "Owed" paragraphs above the marker | counted by script | held |
| what points into `CLAUDE.md` | `git grep 'CLAUDE.md'`: `RUNBOOK.md`, comments in two `data-raw/` scripts (one of them the host-prep script) and four `research/` files | held |
| `research/provincial_run_runbook.md` names a heading that is gone | it cites "bcfishpass tunnel rebuild cadence"; the heading reads "bcfishpass reference rebuild cadence" | held |
| three files within 50 words of the limit | the research check: 2,991, 2,987 and 2,955 of 3,000 | held |
| `research/recompute_cost.md`'s three stale statements | the file; `research/study_area_run.md` (156.2 and 126.8 min); `R/lnk_pipeline_access.R` (`obs_walk(observations, "distinct")`) | held |
| the later builds' recompute minutes can be read from an export | `.lnk_export_recompute_files()` writes `provenance/recompute_id=<id>/log_recompute.parquet` | held in the code, and `data-raw/habitat_publish.R` never deletes `provenance/`; no published file was opened |
| five schemas read the flow load of 2026-10-24 | each schema's `log` (`discharge_source` wet, builds of 2026-12-05 to 2026-12-29) and the flow table's comment, which still names that load | held on the database that holds them |
| the review map's data has landed and the map is open | #332, #694 and #700 closed as completed; the map's own issue, in another repository, open | held |

## The go's re-read

Run 2026-12-29 (Vancouver) at `origin/main` c5152d18, link 0.126.0, after four releases (PRs #708, #709, #710, #702).

- No frozen issue closed or was edited, no move is claimed, and no wait is met: crate's snapshot contract, fwapg's decision on the downstream walk and the review map's own issue are still open.
- #707 (a test that orders events by clock time) and #711 (the Bulkley and Morice under the outlet-drop rule) were filed since the freeze. The next pass places them. #711 builds `default`, so it reads the value move 53 decides.
- PR #702 merged, so its three sentences left the draft (the `**Verified:**` block, batch 74's `## Order` row and its prose).
- `CLAUDE.md` above the marker, by the same script: 337,747 bytes, 2,251 lines, 118 Status sections of 292,122 bytes, 68 "Owed" paragraphs and 8 list items.
- `RUNBOOK.md`'s changes (loads, consolidate, the CSV sync) reach none of the places batches 34, 72 and 74 name. `CLAUDE.md` is still pointed at from `RUNBOOK.md`, two `data-raw/` scripts and four `research/` files.
- The umbrellas are #712 (move 53) and #713 (move 54). #502 and #537 were written back from the file, and the five hand edits below are made.

## Cut in the review

Two passages of batch 72 were found short of their source again after a rewording, so they are cut to what is settled:

- The gate's summary of the published evidence (rounds 1, 2 and 3). The batch now sends the plan to #697's own list.
- What else moves the PARS km in a new build (rounds 2 and 3). The batch keeps the instruction alone: old value against 0.15, from one commit.

## Umbrella bodies

Each body is the head below, then the script's output for the move.

**Backlog move 53: Bull trout's rearing gradient in `default` from the literature**

> **If we do it:** `default`'s bull trout rearing gradient rests on a number with a recorded source, and the province-wide builds of move 17 carry it. **If we never do:** those builds are made at 10.49 %, which has no recorded source, and are owed again if the value is adopted later.
>
> Move 53 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 53, and places it nowhere in the backlog file.

**Backlog move 54: `research/recompute_cost.md` re-read, and `CLAUDE.md` cut to its working rules**

> **If we do it:** a session here starts with the rules it needs, and what a recompute costs is stated as the code stands. **If we never do:** every session loads about 338 KB of repo-specific text first, most of it history, and most releases add more.
>
> Move 54 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 54, and places it nowhere in the backlog file.

## Bodies edited by hand in step 7

Skip an edit whose new text is already there.

- **#502's head.** "Every move named below had merged by 2026-12-26, and PR #663" becomes "Every move named below but move 53 had merged by 2026-12-26, and PR #663". The script writes its `**Waits on:**` line.
- **#537's head.** "(its target-group build, #540, and its grades landed on 2026-12-26; its habitat layer, #332, is to come)" becomes "(its builds, grades, habitat layer and tiles have landed, the last on 2026-12-29; the map that reads them is to come)".
- **#697**, a last line: "Batch 72 of backlog move 53. It lands before move 17's province-wide builds."
- **#695**, a last line: "Batch 74 of backlog move 54, after batch 73 (#689)."
- **#689**, a last line: "Batch 73 of backlog move 54, before batch 74 (#695)."

`UMBRELLA-LOST` lines read at the plan, with the draft: move 17, the batch's old prose, which the new prose replaces; move 25, the old "Why here", Touches and gate lines. The gate line held one thing the file lacked (what the departure does to the exact-reproduction bar), and an edit now puts it in batch 34. Nothing else has to be carried.

## Frozen set

#203
#224
#270
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#537
#577
#678
#687
#689
#695
#697
#705

frozen: 2026-12-29T18:25:21Z 53a97613ffbed096db1464c96803c386de0fda0d
since: 2026-12-29T18:25:21Z 53a97613ffbed096db1464c96803c386de0fda0d
state: MOVE-STATE: move 15 (#500) unclaimed
state: MOVE-STATE: move 17 (#502) unclaimed
state: MOVE-STATE: move 25 (#537) unclaimed
state: MOVE-STATE: move 53 (#90001) new, no umbrella yet
state: MOVE-STATE: move 54 (#90002) new, no umbrella yet
state: GO-TRACKED: #490 track:wedzin-webmap
state: GO-TRACKED: #490 track:habitat-map
