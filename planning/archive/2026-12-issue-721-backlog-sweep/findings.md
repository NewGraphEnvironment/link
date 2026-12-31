# Findings — Backlog sweep 2026-12-30 (#721)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## The checks

Each claim the draft makes, with its source, read 2026-12-30 at `origin/main` 4ad4bb03 (link 0.127.0).

| claim | source | verdict |
|---|---|---|
| the old address stands in five places | `git grep fresh-bc.s3` outside `planning/` and `data-raw/logs/`: `R/lnk_bucket_get.R:57`, `R/lnk_bucket_log.R:36`, `R/lnk_log.R:896`, `data-raw/sync_bcfishpass_csvs.R:74`, `data-raw/sync_bcfishpass_csvs_verify.py:42`, plus the two generated help pages | held; #720 lists four |
| both addresses serve the same files | HEAD of the flow manifest, `log.json` and `csvs/wsg_species_presence.csv`: same ETag and `x-amz-version-id`; sha256 of the manifest and the CSV equal; the private `habitat/fwa/v1/manifest.json` answers 403 | held |
| the new address was not caching | two GETs in a row of each of the three files: `x-cache: Miss from cloudfront` six times | held at that read; its cache settings were not read, and only the manifest carries `Cache-Control` |
| two proof scripts compare `log_input.artifact_url`, the flow table's row included; the package does not | `git grep artifact_url` over the R, shell, SQL and Python files: `data-raw/logs/rearing_limits_690/proof.R` and `data-raw/logs/elk_review_700/proof.R` compare it between two builds; `data-raw/logs/grad_parent_463/after.sh` joins it to `provenance.source_artifact`, which holds no row for the flow table; `.lnk_export_inputs()` reads it for the four tables of `.lnk_export_input_tables()` | corrected in code-check round 1: the plan had read it as compared nowhere |
| `R/lnk_log.R` voids a gate record; the bucket files do not | `data-raw/pretest_inputs.csv` rows 11 (`any`), 74 and 75 (`none`); `PRETEST_LINK_PATHS` in `data-raw/pretest.R` names no sync script | held |
| no test holds the default address | every call in `tests/testthat/test-lnk_bucket.R` passes `prefix` | held |
| #707's four lines | `test-study_area_legs.R` 146, 147, 242, 291 | held: in three tests |
| the same failure was seen in October | `CLAUDE.md`, the status on persistent workers: the "burn mid-run" test failed twice in seven runs under load | held |
| #715's test runs on this pass's database | `FWA_LocateAlong(360611439, 1153.64)` returns 0 rows there | held |
| a stand-in reaches the fallback | in a transaction rolled back: a schema with an `fwa_locatealong(integer, float)` that returns no row, first on the search path. `.lnk_sql_locate()` then gave the gap the same point as before | held |
| the fallback is far off in the middle of a segment | the same probe at measure 1500: 168 m from the function's point | held; it orders segments by their nearest end |
| fwapg's fix has merged on its `newgraph` branch | the pull request #715 names, merged 2026-12-30 | held |
| `RUNBOOK.md` asks for a grant on `habitat/` | lines 2152 to 2161, two adjacent paragraphs | held |
| both tuned configs are in `habitat/fwa/v1/` | a listing of `segment/`: `default`, `default_tuned_parent`, `default_tuned_review` | held |
| `CLAUDE.md` has no working rule on `Remotes:` | `grep Remotes CLAUDE.md`: dated sections and one generated convention | held |
| fresh's half of #719 is an open pull request | that repository's open pull request on its `gq` tag | held |
| the operator's word for the runs is given | #502, `## Decisions`, 2026-12-30 | held |
| #717's third option moves `default` and what `default_mad` draws | #717's open decision, option (c) | held by its text |

## Umbrella body

The head below, then the script's output for the move.

**Backlog move 55: Published files at their new address, two tests that depend on the machine, two lines of documentation**

> **If we do it:** link reads the published files at the address they are now served from, a red test suite means a defect on a busy machine too, one written instruction names the right prefix, and a missing one is added. **If we never do:** the reads keep working from the old address, and full test runs on a loaded machine go on failing at random.
>
> Move 55 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 55, and places it nowhere in the backlog file.

## Research issue

**Re-verify research/observation_breaks.md**

> **If we do it:** `research/observation_breaks.md` says where a fish record breaks a stream as the code stands, with a current `**Verified:**` date. **If we never do:** it keeps listing work as owed that is done, and every backlog pass flags it.
>
> The research check flags it on `age`: its `**Verified:**` line reads 2026-10-30, more than 60 days ago (read 2026-12-30; 2,080 words). Stale at the read, against `origin/main` (4ad4bb03):
>
> - "Owed" says every persisted `default` group re-segments at the next provincial run. `fresh_default` was built again province-wide on 2026-11-03 (link 0.78.2).
> - "Owed" lists #398, #400, #402 and #403 as open. All four are closed.
> - Since 0.84.0 (#470) a species' records include its alias codes, so its highest record on a line can be another code's, and a record's date can keep it out. The file predates that rule.
>
> Re-read each section against `R/lnk_pipeline_break.R`, `R/lnk_observation_records.R` and `RUNBOOK.md` §2c, keep the 2026-10 measurements as dated measurements, correct what moved, and date the line.

## Bodies edited by hand in step 7

Skip an edit whose new text is already there. `<umbrella>` is move 55's number.

- **#720**, last lines: "The address stands in a fifth place, `PREFIX` in `data-raw/sync_bcfishpass_csvs_verify.py`, which moves with `data-raw/sync_bcfishpass_csvs.R`." and "Batch 75 of backlog move 55 (<umbrella>). Its line in `R/lnk_log.R` merges before move 17's (#502) pre-run gate or after its runs."
- **#707**, a last line: "Batch 76 of backlog move 55 (<umbrella>)."
- **#715**, a last line: "Batch 76 of backlog move 55 (<umbrella>), by the first of the two ways."
- **#718** and **#719**, a last line each: "Batch 77 of backlog move 55 (<umbrella>)."
- **#502**, its title: drop " (waiting)" from the end.
- **#717**, a last line, only while it is open: "If decision 1 is answered (c), this merges before the pre-run gate of backlog move 17 (#502), or those builds are owed again."

`UMBRELLA-LOST` lines read at the plan, with the draft: move 17's start line loses "The operator's word for the provincial runs was given on 2026-12-30 (Decisions, below)", which its head and its Decisions both still say; and batch 25's old prose, which the new prose replaces. Nothing has to be carried.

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
#707
#712
#713
#715
#717
#718
#719
#720
#721

frozen: 2026-12-30T17:41:42Z 4ad4bb03c0ea16dd3c8a3bd7f1c59a73bb3ccd8d
since: 2026-12-30T17:49:10Z 4ad4bb03c0ea16dd3c8a3bd7f1c59a73bb3ccd8d
state: MOVE-STATE: move 15 (#500) unclaimed
state: MOVE-STATE: move 17 (#502) unclaimed
state: MOVE-STATE: move 25 (#537) unclaimed
state: MOVE-STATE: move 53 (#712) claimed on 712-backlog-move-53-bull-trout-s-rearing-gra
state: MOVE-STATE: move 54 (#713) claimed on 713-backlog-move-54-research-recompute-cost
state: MOVE-STATE: move 55 (#90001) new, no umbrella yet
state: GO-TRACKED: #490 track:wedzin-webmap
state: GO-TRACKED: #490 track:habitat-map
