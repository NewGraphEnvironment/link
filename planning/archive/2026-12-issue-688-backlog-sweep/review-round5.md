## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms (table rows and evidence blocks skipped), "Documentation Staleness", "A preview flag is only safe if it previews", "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An assertion that matches an interpolated value cannot see the claim around it"; 21 other headings not read.
- `code-check-shell.md`: "`aws s3 cp` cannot tell a missing key from a missing bucket", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" and "Git plumbing calls whose default answers a different question" (its first part); 74 other headings not read.
- `code-check-r.md`: "A database driver's value is not a base R type — and it fails twice" and "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it" (the first part of each); 137 other headings not read.
- `code-check-spatial.md`: "FWA lookup area follows watershed codes, so side channels get the river's" and "FWA main flow is not edge type 1000 alone"; 101 other headings not read.
- index, diff and changed files read from file

## Clean

No issues found.

The cut left nothing dangling that a later session would act on. The four numbered points stand under "what it has to know", no sentence refers to a step that is gone, and no "both" or pronoun has lost what it named. One record still says what was cut: `review-plan.md` item 10 says the batch states "that nothing warns of an old load", which it no longer does. It records what the plan review folded on 2026-12-27, it goes to the archive, and no instruction rests on it, so it is noted here and is not a finding.

Private text: searched every line the branch adds for network addresses, home paths, email-like strings and ssh targets, key and token shapes, passwords and local settings files, with a positive control for the first three; none found.

## The operator's walk

| case | what the passage has the session do | verdict |
|---|---|---|
| A host still on the 2026-10-24 load, every month and source | reads the comment, copies the pick, checks the manifest, drops, loads with the full call | safe; the old flow is kept |
| The same load, the annual pick alone | the same, and the script loads, since no load is present after the drop | safe |
| A host another repository already reloaded | reads the comment, which names another load, so there is nothing to copy | safe |
| The script run without a drop | exits (a load is present), or under `--force` is refused by the loader before anything is deleted | safe |
| Persistent worker behind the dispatcher | refused at its prep; the passage has it reloaded by hand | held |
| Cloud host | loads the published build at its prep and stops where that is not the dispatcher's | held |
| A build made on the old load, after the reload | not exported | held |
| The count | the plan of move 17 defines it, told of the limits, the near-river minimums and the other changes | held |

## The set

**Size: 98 members, each with a verdict: 97 held (two of them in part "not re-run, nothing contradicts") and 1 stale record (member 93, above).** Part A is 49: the added lines of `planning/backlog.md`, split by script at sentence ends, colons, semicolons and the `·` marks, numbered in file order. (The script cut once inside a code span, so 35 and 36 are one sentence.) Part B is 11: what `since_round4.diff` adds outside the review files. Part C is 38: the copies elsewhere, by walking the files and bodies the task names. `backlog_edits.py` was run on a copy of origin's file and gives the committed `planning/backlog.md` byte for byte, and #502's section was compared with the file by script and is equal, so each verdict in A holds for those two copies too. "GitHub", "bucket" and "manifest" mean read live in this round.

### A. The added sentences of `planning/backlog.md`

| # | member | source opened | verdict |
|---|---|---|---|
| 1 | 21 open issues | the frozen set counted, 21; GitHub's open list, 24, less #689, #690 and PR #691, all created after the read | held |
| 2 | #687 the one unplaced, no comments; the placed bodies read | GitHub: 0 comments on #687; which bodies were read cannot be tested | held |
| 3 | the premise at d0045d3c, link 0.117.1 | `git show d0045d3c:DESCRIPTION` | held |
| 4 | five bundles read wet; the script exits where any load is present; the loader refuses a table without `area_source`; no host reloads unasked; #687 open | every bundle's `config.yaml` (three set `wet`, two extend `default_tuned`, no other does); `data-raw/discharge_wet_load.R`; `lnk_preflight_discharge()`; `wet_db_load()` at v0.4.7 and on wet's main; both prep scripts; GitHub | held |
| 5 | the pinned release reads the new manifest | `DESCRIPTION` (v0.4.7); v0.4.7's `wet_catalog()` run on the live manifest: 512 parts, 43 monthly, built 2026-12-27 | held |
| 6 | the search named | run again on GitHub: the same subject | held |
| 7 | the same reload open in two, one table; the retune waits; owed since #601; named by no issue here before | fresh#420, knowledge#541; a third repository's issue asks only for a check and reads the published parts; knowledge#348 and knowledge#491; #601's archive README; a search for the bundle's name finds #502 alone here, which this pass wrote | held |
| 8 | the outside waits re-read | 9 | held |
| 9 | the three are still open | GitHub: crate#66 and the downstream-walk decision, both open; #332 open, its branch holding a plan and no code | held |
| 10 | fresh v0.67.0 latest, pin v0.62.0, no issue asks for more | GitHub's latest release; `DESCRIPTION`; every open body searched for later versions: only #377 matches, on link's own | held |
| 11 | every move in move 17's `waits on` is ticked | parsed from the table: 21, none unticked | held |
| 12 | no open move claimed, no pull request open, #332 claimed and not built | origin's branch list; the last pull requests by date: PR #691 opened after the read, the one before it merged; #332's branch has one commit | held at the read |
| 13 | the research check, 2 files flagged | the check run over `research/` at 2026-12-27: 2 flags | held |
| 14 | which two, and why; one issue filed | the same run: sections on the 2026-05-11 record, age on `research/recompute_cost.md`; #689 | held |
| 15 | the pass's own issue, #688 | GitHub | held |
| 16 | no umbrella filed | GitHub's open list: none newer than #537 | held |
| 17 | move 17's row: 3 issues | 49; the row's other cells are unchanged in the diff | held |
| 18 | batch 25's `## Order` row: three members, the added decision | 44, 49 | held |
| 19 | the Touches line | the two research files exist; none of the four "new" directories does | held |
| 20 | the gate watches `R/lnk_discharge.R`; merged 2026-12-26, PR #685 | `data-raw/pretest_inputs.csv` (its row, on the `segments` input) and `PRETEST_LINK_PATHS`; the merge commit's date and the pull request's | held |
| 21 | #687 is a host step of this move | #502's table; the batch's prose | held |
| 22 | the `default_mad` run reads wet, so the reload comes before its gate, or before any sooner build that reads wet | `default_mad/config.yaml`; its method table, 246 groups on `mad` | held |
| 23 | it may be done alone | neither the script nor the loader reads anything the move makes | held |
| 24 | the plan settles how | an instruction | held |
| 25 | what it has to know | an introduction; points 1 to 4 follow it | held |
| 26 | the comment names the load | `COMMENT ON TABLE` in the loader, both versions; `.lnk_discharge_wet_load_id()` | held |
| 27 | read it on each host first | an instruction; it writes nothing | held |
| 28 | other repositories reload this table; hosts can hold different loads | fresh#420, knowledge#541; wet's network-join report prints the comment of a table on the 2026-12-27 build, while the live habitat manifest's `current` named the 2026-10-24 one | held |
| 29 | the December builds in the three schemas read the 2026-10-24 load | the live habitat manifest, `default_tuned_parent`: logged load built 2026-10-24; `default_mad`'s build is dated 2026-12-05 in its evidence README; `log_input` for the other two not re-run, nothing contradicts | held |
| 30 | copy the pick, its predicate, about 4.5 M rows, before the drop | `.lnk_discharge_sources()`: the same predicate; wet#163's archive: 3,213,337 and 1,319,506 picks, 4,532,843 together | held |
| 31 | the parts replaced since, more than once; the count needs the old flow | the bucket's versions: monthly parts written 2026-11-14 (2), 2026-12-15 (30) and 2026-12-27 (43); #687's second box | held |
| 32 | read the manifest, then drop by hand when nothing reads it | `wet_catalog()` stops on a manifest it cannot read, and touches no database | held |
| 33 | a load that fails after the drop leaves no table | the loader creates and fills in one transaction, both versions | held |
| 34 | the script alone does not reload | its `current` test and `--force`; the loader's column check comes before its `DELETE` | held |
| 35, 36 | a comment ending in `; subset` and a filter means a part; the script restores the annual pick | the comment's `sprintf()`, both versions; `months = 0, pick_only = TRUE` | held |
| 37 | without it, every month and source, which other work reads; only the full call restores it | the loader's defaults; the manifest's one scenario, `historical`; knowledge's `data-raw/chinook_window_flow.R` reads `source` and `month` from the table; the script has no other call | held |
| 38 | the dispatcher first, then each worker by hand; a worker's prep only checks | `data-raw/worker_prep.sh`: compares the load and stops, no load call; `data-raw/study_area_run.sh` passes the dispatcher's load to it | held |
| 39 | a cloud host loads at its prep, and stops on another build | `data-raw/cypher_prep.sh` (`--expect-load`); the script's exit 1 | held |
| 40 | export no build that read the old load | 41 | held |
| 41 | an export takes the flow from the table as it is now; `matches` then reads false | `.lnk_export_discharge_stage()` and its two callers; `.lnk_export_wet_load()`: `matches` compares the logged load with the current comment | held |
| 42 | the count is the plan's to define | #687's second box asks for it and sets no method | held |
| 43 | upper limits and near-river minimums as well as floors; more than one change; wet's NEWS lists them | `default`'s and `default_tuned`'s thresholds (`rear_mad_max` 100, 40, 60 and 40, `spawn_mad_max` 59.15, the `*_river_discharge_min` columns); wet's NEWS 0.4.35 (the Nechako Reservoir placed), 0.11.0 (the blended balance) and 0.16.0 (the flow at the segment) | held |
| 44 | the plan asks at its gate about the `default_minimal_mad` run | the `## Order` row carries the same decision | held |
| 45 | owed since #601 on the operator's word; reads wet; the retune waits | #601's archive README, "Owed"; `default_minimal_mad/config.yaml`; knowledge#348 | held |
| 46 | if not, the plan files it | an instruction | held |
| 47 | #332 plans rows there; any change voids a record; so before the gate or after the runs | #332's plan on origin, Phase 1; `PRETEST_RULES` covers `data-raw/pretest*`, and the record check refuses on any file in it | held |
| 48, 49 | Members: #490, #510, #687 | the row, the `## Order` row and #502's table agree; all three open | held |

### B. What the last fix added outside the review files

| # | member | source opened | verdict |
|---|---|---|---|
| 50 | `backlog_edits.py`'s new passage | run on a copy of origin's file: equal to the committed file | held, as A |
| 51 | `findings.md`: the bucket keeps a replaced monthly part for 30 days | the bucket's lifecycle rule on `discharge/`: 30 days | held |
| 52 | for the Fraser's two parts the earliest version left is the 2026-11-14 build | the version list: both `part-100` files, oldest version 2026-11-14; wet#163's archive names the same two | held |
| 53 | so the bucket is no exact copy of that load | 52 | held |
| 54 | a database still holds that load whole, read from its comment | not re-run, nothing contradicts; the live habitat manifest's `current` named the same load with no `; subset` | held |
| 55 | `findings.md`, #687's new text: the December builds read a load built 2026-10-24 | as 29 | held |
| 56 | the same: wet has changed its flow more than once since, so the count holds more than this change and says so | as 43 | held |
| 57 | the same: copy the old pick before the drop, since wet replaces its parts in place | as 30, 31 | held |
| 58 | `task_plan.md`: the old flow has to be copied before the drop | as 30, 31; nothing left of the claim that the count cannot be made | held |
| 59 | `task_plan.md`: the December builds' load, and more than this change | as 29, 43 | held |
| 60 | `review-plan.md` item 6's parenthesis: cut at round 4, the upper limits, the plan defines the count | the diff since round 4; as 42, 43 | held |

### C. The copies elsewhere

| # | member | source opened | verdict |
|---|---|---|---|
| 61 | `findings.md`: seven edits; refuses its own output | the script: "7 edits applied"; a second run refuses, exit 1 | held |
| 62 | checks: move 17 builds a wet bundle | as 22 | held |
| 63 | checks: which bundles read wet | as 4 | held |
| 64 | checks: the script exits, unless `--expect-load` names another load | the script's `current` | held |
| 65 | checks: the old table is refused, both versions | as 4 | held |
| 66 | checks: the pinned release reads the build, 512 and 43 parts | as 5 | held |
| 67 | checks: the script restores the pick; its message names the full call | the script | held |
| 68 | checks: a database holds the full table, its size and rows | not re-run, nothing contradicts; the 4,532,843 picks equal wet#163's two counts summed | held |
| 69 | checks: which load the December builds read | as 29 | held |
| 70 | checks: the blended balance live since 2026-12-15 | wet's NEWS 0.13.1; 30 monthly parts and a manifest dated that day in the bucket | held |
| 71 | checks: the `default_minimal_mad` run is owed | as 45; `CLAUDE.md`'s 2026-12-14 status | held |
| 72 | checks: an export after the reload mixes loads | as 41 | held |
| 73 | checks: what each host does | as 38, 39 | held |
| 74 | checks: a change to `pretest_inputs.csv` voids a record; #332 plans rows there | as 47 | held |
| 75 | checks: open work elsewhere, the reload open in two, a third that reads the parts | as 7 | held |
| 76 | `findings.md`: #502's head, #687's two boxes, the #332 comment, the research issue | each compared with the live body by script: present, word for word | held |
| 77 | `findings.md`: the two sibling comments | GitHub, both | held |
| 78 | `task_plan.md`: #687 joins batch 25; move 17 stays waiting; the gate question; one research issue | as 14, 21, 44 | held |
| 79 | `task_plan.md`: 21 read, 19 placed, #687 placed here, #688 the pass's own | counted | held |
| 80 | `task_plan.md`: a full table, and the script restores the pick alone | as 35 to 37 | held |
| 81 | `task_plan.md`: `--force` stops on the old table until it is dropped | as 34 | held |
| 82 | `task_plan.md`: an export after the reload | as 41 | held |
| 83 | `task_plan.md`: four owed builds wait on move 17, and now the reload | the batch: `default`, `default_minimal`, `default_parent`, `default_mad` | held |
| 84 | `task_plan.md`: the three waits; #203 read again at v0.64.0, the pin v0.62.0 | the rows of moves 15, 17 and 25; `planning/backlog.md` on #203; `DESCRIPTION` | held |
| 85 | `task_plan.md`: no open move claimed, #332 claimed, no pull request open | as 12 | held at the read |
| 86 | `task_plan.md`: two research files flagged | as 13, 14 | held |
| 87 | `task_plan.md`: two others have the reload open, one table per database, copy first, any time | as 7, 23, 30; "for all" is per database, and the batch's point 1 says hosts differ | held |
| 88 | `progress.md`: 7 edits, 21/21, both #687 asks edited, the comment on #332, #689 filed | 61, 1, 76 | held |
| 89 | `review-plan.md` items 1 to 3: two repositories, copy before the drop, the export | as 7, 30, 41 | held |
| 90 | `review-plan.md` item 4: the order of hosts | as 38, 39 | held |
| 91 | `review-plan.md` items 8 and 9: the move 52 sentence, the Touches line | as 20, 19 | held |
| 92 | `review-plan.md` items 11 and 12: the manifest first; the plan files the run | as 32, 46 | held |
| 93 | `review-plan.md` item 10: the batch says the reload may be done alone, and that nothing warns of an old load | the first half as 23; the second half was cut at round 4 | **stale as a record**; no action rests on it |
| 94 | #502's batch section | compared with the file by script | equal, held as A |
| 95 | #502's `Waits on` list, its table and its head ("by 2026-12-26") | the row, 21 moves; three open members; every named move ticked | held |
| 96 | #687's two boxes | as 22, 35 to 37, 29 to 31, 43 | held |
| 97 | #689's flag: age, 2026-10-27, 1,401 words | the check's own line | held |
| 98 | the comments on #332, fresh#420 and knowledge#541 | as 47; as 30, 31, and one table per database | held |
