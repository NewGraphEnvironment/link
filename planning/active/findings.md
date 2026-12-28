# Findings — Backlog sweep 2026-12-28 (#688)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## The edits

`planning/active/backlog_edits.py <file>` is the whole pass, seven edits in place: the `**Verified:**` block, move 17's row, batch 25's `## Order` row, and its Touches line, prose, move 52 sentence and `Members:` sentence. Run over origin's file at d0045d3c it gives the draft this report was read from; run over its own output it refuses and writes nothing. It uses no stand-in number, since the pass files no umbrella.

## The checks

| claim | read |
|---|---|
| Move 17 builds a bundle that reads wet | `default_mad/config.yaml`: `discharge_source: wet`; batch 25 carries its province-wide run |
| Which bundles read wet | the `config.yaml` files: `default_mad`, `default_minimal_mad` and `default_tuned` set it; `default_tuned_xing` and `default_tuned_parent` extend `default_tuned` |
| The script exits where any load is present | `data-raw/discharge_wet_load.R`: `current` is the preflight's `ok`, unless `--expect-load` names another load |
| The old table is refused | `wet_db_load()` compares the table's columns with the parts', at the release link pins (v0.4.7) and on wet's main |
| The pinned release reads the new build | v0.4.7's `wet_catalog()` run on the published manifest (built 2026-12-27): 512 parts, 43 of them the monthly segment table |
| The script restores the annual pick alone | `wet_db_load(..., months = 0, pick_only = TRUE)`; its own failure message says a full table needs `wet::wet_db_load(conn, wet::wet_catalog())` |
| A database holds the full table | local fwapg, 2026-12-27: 29 GB, a comment with no `; subset`, 7,906,976 annual rows of which 4,532,843 are the pick |
| Which load the December builds read | `log_input` in `fresh_default_mad`, `fresh_default_tuned` and `fresh_default_tuned_parent`: built 2026-10-24 |
| The bucket keeps a replaced monthly part for 30 days | its lifecycle rules and version list, read 2026-12-28 UTC. For the Fraser's two parts the earliest version left is wet's 2026-11-14 build, not the 2026-10-24 one, so the bucket is no exact copy of the load the December builds read (code-check round 4) |
| A database still holds that load whole | the comment on the local table, read 2026-12-28 UTC: built 2026-10-24, no `; subset` |
| wet's blended balance came later | wet's NEWS: live since 2026-12-15 |
| The `default_minimal_mad` run is owed | #601's archive README, "Owed"; `CLAUDE.md`'s 2026-12-14 status; absent from batch 25 and from #502 |
| An export after the reload mixes loads | `R/lnk_scenario_export.R`, `.lnk_export_wet_load()`: `mad_m3s` comes from the table as it is now, and `matches` says whether the builds logged that load |
| What each host does | the cloud host prep script in `data-raw/` loads with `--expect-load`, the dispatcher's load, and stops on another; `data-raw/worker_prep.sh` checks and never loads |
| A change to `pretest_inputs.csv` voids a gate record | `data-raw/pretest.R`: `PRETEST_RULES` covers `data-raw/pretest*` |
| #332 plans rows there | its plan on its branch, Phase 1 |
| Open work elsewhere | issue and pull-request searches of the organization, `is:open`, for `area_source`, `wet discharge reload` and `default_minimal_mad`: the reload of this table is open in two other repositories (a third has a check of its sites open, and reads the published parts), and a retune waits on the `default_minimal_mad` run |

## Bodies to edit in step 7

Each hand edit: the old string occurs once in the live body and the new one is not there yet; where the new one is there, the edit was made by an earlier run, so skip it (each of #687's new strings holds its old one).

**#502.** The umbrella block writes the batch section from the file. The `UMBRELLA-LOST` lines read on 2026-12-27, and why none is carried:

- the paragraph of what each pass added: every wait in it is in batch 25's prose, and all its moves are ticked
- "Why here", "Touches" and "Decided at the gate": the file's `## Order` row and batch section hold each, the pre-run gate per bundle included
- #389's table row: closed; batch 25's prose carries its run

Then its head, by hand:

- old: `Every move named below but move 52 had merged by 2026-12-25, and`
  new: `Every move named below had merged by 2026-12-26, and`

**#687**, its `## Proposed` section, by hand:

- old: `- [ ] Drop and reload the table before the next build with `discharge_source: wet``
  new: `- [ ] Drop and reload the table before the next build with `discharge_source: wet`: batch 25 of backlog move 17 (#502), before the `default_mad` run's gate, or before any such build that starts sooner. Load back what the host held: `data-raw/discharge_wet_load.R` restores the annual pick alone, and a table whose comment has no `; subset` holds every month and source, which `wet::wet_db_load(conn, wet::wet_catalog())` restores`
- old: `so most that cross a discharge floor go below it`
  new: `so most that cross a discharge floor go below it. The builds of December 2026 read a load built on 2026-10-24, and wet has changed its flow more than once since, so old against new holds more than this change, and the count says so. Copy the old annual pick to a side table before the drop, since wet replaces its published parts in place`

**#332**, a comment and no body edit, since another session holds it, and only while it is open: `Backlog pass #688: this branch's rows in data-raw/pretest_inputs.csv void a pre-run gate record, so it merges before move 17's gate (#502) or after its runs. Nothing else to do here.`

**The two sibling reload issues** (fresh#420, knowledge#541), a comment on each, added at code-check round 2: copy the old annual pick to a side table before the drop, since #687's count needs it.

## The research issue, as it will be filed

Title: `Re-verify research/recompute_cost.md`

```markdown
**If we do it:** `research/recompute_cost.md` says what a group's recompute costs as the code and the province-wide runs stand, with a current `**Verified:**` date. **If we never do:** it keeps telling a reader that the province-wide cost is not measured, and every backlog pass flags it.

The research check flags it on `age`: its `**Verified:**` line reads 2026-10-27, more than 60 days ago (read 2026-12-27; 1,401 words). Stale at the read, against `origin/main` (d0045d3c):

- "The provincial share is not measured here" points at the next province-wide run. `research/study_area_run.md` records two since: their recomputes took 156.2 min summed (`default`, 2026-11-03) and 126.8 min (`default_minimal`, 2026-11-02), against 839 min on 2026-10-23. Those builds also hold about half the segments (5.55 M against 11.39 M for `default`), so the fall is not the walks' alone. Later `default` builds of 241 groups were exported on 2026-11-14 and 2026-12-25 (`CLAUDE.md`), and `research/study_area_run.md` has no row for either: read their recompute minutes too, the second above all, since it is the one after 0.93.0.
- "Measured since #394" lists the upstream observation walk among the walks that keep arrays. Since 0.73.0 (#401) it asks for the distinct species instead (`result = "distinct"`, `R/lnk_pipeline_access.R`).
- Its row counts (7.24 M rows for the chinook view) come from a build that held a copy of a gradient barrier for each group on a line. Since 0.93.0 (#479) one group holds each position.

Re-read each section against `R/lnk_pipeline_access.R`, `R/lnk_access.R` and `data-raw/wsg_recompute_one.R`, keep the 2026-10 measurements as dated measurements, correct what moved, and date the line.
```

## Frozen set

#203
#224
#270
#332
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
#688

frozen: 2026-12-28T02:28:42Z d0045d3c63754809e2a0156b8f1ebfb39ddb3b5f
since: 2026-12-28T02:35:10Z d0045d3c63754809e2a0156b8f1ebfb39ddb3b5f
state: MOVE-STATE: move 15 (#500) unclaimed
state: MOVE-STATE: move 17 (#502) unclaimed
state: MOVE-STATE: move 25 (#537) unclaimed
state: GO-TRACKED: #490 track:wedzin-webmap
state: GO-TRACKED: #490 track:habitat-map
