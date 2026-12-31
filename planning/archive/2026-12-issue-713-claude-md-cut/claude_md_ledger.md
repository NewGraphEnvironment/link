# Ledger: where each fact of the old CLAUDE.md went (#695)

The text above the conventions marker at `d77b2957`, section by section, newest first. `L<n>` is a section's line in that
file; `L<n>.<k>` is its k-th paragraph, list item or bold-led paragraph. `kept-at`: a living file already says it, in the words
quoted. `log`: a dated record under
`data-raw/logs/` holds it, true of that run and not re-checked since. `moved-to`: this branch put it there. `story`: history, in an archive, a log or `NEWS.md`. `stale`: no longer true, with what
overtook it. `owed`: a step, with the issue that holds it, or `unfiled draft`
(listed in `findings.md` and the pull request, for the owner's word), `machine note`, `done`,
`dropped` (reason in `findings.md`), or another repository's to do. `CLAUDE@base` is the old file itself: a later section of it overtook
the fact. `here`: still in `CLAUDE.md`. Each quotation was checked against
its file by script. 1103 facts, 1732 rows, the section move 53 added included: 874 kept-at, 307 owed, 229 story, 114 log, 108 stale, 62 here, 38 moved-to.


## L16: Status (2026-11-09) — the open issues are batched into moves: `planning/backlog.md` (#468)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L16.1 | story | planning/backlog.md | “Take the first move in **Moves** that is not ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.” |  |

## L20: Status (2026-12-30) — the 0.5 m outlet-drop rule under both models, on the Bulkley and Morice (#711)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L20.1 | kept-at | RUNBOOK.md | “`default_xing` (#711) is `default` under the same rules, a byte copy of the file, and resolves to `default`'s.” |  |
| L20.1 | log | data-raw/logs/crossing_rule_711/README.md | “`default` counts 1,145 of the 1,735 assessed crossings link placed as barriers, 1,039 by the province's result and 106 by a reviewer's correction” |  |
| L20.1 | kept-at | RUNBOOK.md | “One GeoJSON point per PSCIS crossing two builds of the same groups placed: its outlet drop, the province's result, a reviewer's correction, what” |  |
| L20.1 | kept-at | RUNBOOK.md | “The scenario under both models (#711: `default`, `default_xing`, `default_tuned`, `default_tuned_xing`, with the roll-up tabl” |  |
| L20.1 | kept-at | research/README.md | “which crossings are human-made barriers as a rules table, with three measured rule sets compared (the last an outlet drop of 0.5 m alone, on BULK and” |  |
| L20.2 | owed | another repository | A step for a repository that is not public. |  |
| L20.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body (batch 25: the gate runs on each bundle first) |
| L20.2 | owed | done | Drop the four zz711_* schemas. | owner dropped the zz schemas (2026-12-30) |
| L20.2 | owed | done | Remove the build and export worktrees of #711. | neither is in `git worktree list` (2026-12-30) |
| L20.2 | owed | machine note | One machine's scratch. |  |
| L20.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L20.4 | kept-at | RUNBOOK.md | “`barriers_seed.R` seeds it from a `default_xing` build, and refuses one of `default` or `default_tun” |  |
| L20.4 | story | planning/archive/2026-12-issue-711-outlet-drop-rule-both-models/progress.md | “Phase 3 done 07:02 UTC, 191 minutes: `default` 75” |  |
| L20.6 | log | data-raw/logs/crossing_rule_711/README.md | “**The layer leaves out assessments link places on no stream.** 216 lie inside BULK (133 with a measured drop, 16 of those 0.5 m or more)” |  |
| L20.6 | kept-at | inst/extdata/crossing_layer_v1.yaml | “An assessment link places on no stream is not in the layer: no build counts it, whatever its result or drop.” |  |
| L20.5 | story | planning/archive/2026-12-issue-711-outlet-drop-rule-both-models/progress.md | “Phase 3 done 07:02 UTC, 191 minutes: `default` 75” |  |

## L31: Status (2026-12-29) — the cleaning scripts name what they drop

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L31.1 | kept-at | data-raw/state_clean.sh | “With no scope it drops nothing: it lists what --all would drop and kill, and stops with a non-zero status.” |  |
| L31.1 | kept-at | R/lnk_pipeline_run.R | “A schema that holds results is refused before anything is written, because this one is dropped and made again: `fresh`, any `fresh_*`, the config's” |  |
| L31.1 | kept-at | data-raw/schema_consolidate.R | “4.6. Put the staged rows in place of the bucket's, in one transaction.” |  |
| L31.1 | kept-at | data-raw/recompute_parity.sh | “put back however the script ends short of a kill it cannot catch: a pass that fails, a signal, a reader that has gone, or the last line. A start that” |  |
| L31.1 | kept-at | RUNBOOK.md | “A run that ends well renames its own to `<schema>_pre_run.dump`, over the last good run's (`run_backup_keep`)” |  |
| L31.2 | kept-at | RUNBOOK.md | “it skips only where the newest ledger row is current and every table it would load is there (the primitives by their `loader` record” |  |
| L31.2 | kept-at | data-raw/snapshot_bcfp.sh | “111 nothing loaded or dropped: the database could not be reached, or no settings name one.” |  |
| L31.2 | kept-at | scripts/update_hosts.sh | “so a command this script must stop on ends by printing __UH_OK__ and its absence is the failure.” |  |
| L31.2 | kept-at | data-raw/study_area_run.sh | “The trap burns every workspace but one cyphers_up holds, a machine that may have been there before this run” |  |
| L31.3 | kept-at | data-raw/snapshot_bcfp_lib.sh | “split postgresql://user:password@host[:port]/db into SNAP_ADDRESS, the same without the password, and SNAP_PASSWORD” |  |
| L31.3 | kept-at | data-raw/artifact_record.R | “An address with no password takes it from ARTIFACT_PGPASSWORD.” |  |
| L31.3 | kept-at | data-raw/scheduler/README.md | “sets `SNAPSHOT_BCFP_CONN=caller`, and the settings file is then not read: the tables go to the database that script uses.” |  |
| L31.4 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L31.5 | kept-at | data-raw/snapshot_bcfp_lib.sh | “the password in a variable of its own, because R's startup file may set PGPASSWORD over the one given here.” |  |
| L31.6 | kept-at | data-raw/snapshot_bcfp_lib.sh | “A command line is there for every user of the machine to read, and tools print the address they were given, so the address must be one that can be” |  |
| L31.6 | kept-at | data-raw/snapshot_bcfp.sh | “One address with no password in it, and the password in PGPASSWORD, where psql, ogr2ogr and bcdata each read it.” |  |
| L31.7 | kept-at | data-raw/snapshot_bcfp_lib.sh | “bash 3.2's printf -v unsets it for nothing” |  |
| L31.8 | kept-at | data-raw/snapshot_bcfp_lib.sh | “ogr2ogr's exit status does not say so: it commits rows as it goes, and has exited 0 on a download that broke off” |  |
| L31.9 | kept-at | data-raw/snapshot_bcfp.sh | “110 and 111 are clear of what the tools here exit with under `set -e`.” |  |
| L31.10 | kept-at | data-raw/recompute_parity.sh | “Ending a client does not end the statement it started, which could still write after the rows were put back.” |  |
| L31.11 | kept-at | tests/testthat/test-schema_consolidate.R | “The stub ssh runs the remote command here with the destination's name read as the source's, so the script's own SQL runs unchanged.” |  |

## L48: Status (2026-12-29) — the Elk River in the habitat review groups, with cutthroat's tuned rearing rule drawn (#700)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L48.1 | kept-at | RUNBOOK.md | “with WCT's published rearing rule drawn, gradient 0.25 (no upper flow either, but the other two have none since #717). The rule rests on six groups, so no other bundle takes it.” |  |
| L48.1 | kept-at | inst/extdata/review_segment_v1.yaml | “Its grades are withheld because its curve predicts no better than no rule does.” |  |
| L48.1 | log | data-raw/logs/elk_review_700/README.md | “In the Elk River group (ELKR) the rule draws 2,514.9 km of rearing against `default`'s 2,049.3.” |  |
| L48.1 | kept-at | RUNBOOK.md | “for the five groups those grades cover (BULK, ELKR, MORR, PINE, SETN; ELKR since link#700)” |  |
| L48.2 | owed | done | Tell the knowledge repository's review-map umbrella the new config, run, group and WCT's columns. | its umbrella issue names default_tuned_review, run 20261229_065028-3e7a75b1, WCT's columns and the seven limits (read 2026-12-30) |
| L48.2 | owed | another repository | A step for a repository that is not public. |  |
| L48.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L48.2 | owed | machine note | One machine's scratch. |  |
| L48.2 | owed | machine note | One machine's scratch. |  |
| L48.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L48.4 | log | data-raw/logs/elk_review_700/README.md | “Both use `default`'s limits, one read by flow and the other by width, and 263.1 of the 269.4 km are streams under the minimum flow.” |  |
| L48.4 | kept-at | inst/extdata/review_tiles_v1.yaml | “Westslope cutthroat spawning has no tuned rule. Both sides use the default limits, one by a stream's flow and the other by its width” |  |
| L48.5 | kept-at | RUNBOOK.md | “**A rearing gain outside a rule's limits is not yet a fault:** the lake and wetland rules take no slope or flow limit” |  |
| L48.6 | moved-to | RUNBOOK.md | **A chain of runs that must read the same inputs can be refused half way.** |  |

## L59: Status (2026-12-28) — no upper flow limit on chinook, coho and steelhead rearing in the tuned bundles (#690)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L59.1 | kept-at | inst/extdata/configs/default_tuned/README.md | “The rearing MAD maxima of CH, CO and ST are open (9999), where `default` stops at 100, 40 and 60 m³/s. No fish record set those limits and the” |  |
| L59.1 | log | data-raw/logs/rearing_limits_690/README.md | “No rearing is lost, and no segment, slope, access code or barrier moves, nor any other species or stage.” |  |
| L59.1 | story | NEWS.md | “On MORR, BULK, PINE and SETN rearing rises by 255 km for chinook, 364 km for coho and 362 km for steelhead” |  |
| L59.1 | kept-at | RUNBOOK.md | “**After a new build of `default_tuned_review`**, in order (link#690): export it, have the knowledge repository grade it, build this set, then its” |  |
| L59.2 | owed | done | Tell the knowledge repository's review-map umbrella the run of 2026-12-28. | overtaken: its umbrella names the later run of 2026-12-29, which replaced that set and tiles |
| L59.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L59.2 | owed | done | Rebuild the crossing-rule trial maps that showed the old rearing limits. | built again under all four configs on 2026-12-30 at the crossing-rule-2 prefix (crossing_rule_711); the first trial at crossing-rule/ is kept as it was, old limits included |
| L59.2 | owed | #577 | Decide whether the BULK and MORR change tiles at the first trial prefix, which show the old rearing limits, are rebuilt or deleted. | the trial at habitat-trial/fwa/v1 (#593) is as it was; #577 is about the province's tiles |
| L59.2 | owed | done | Drop zz690_before, zz690_kept and zz690_grade. | dropped by the owner (2026-12-30) |
| L59.2 | owed | machine note | One machine's scratch. |  |
| L59.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L59.4 | kept-at | RUNBOOK.md | “Their habitat in `fresh_default_tuned` stays at the old thresholds until they are rebuilt too: read none of it as current.” |  |
| L59.5 | kept-at | inst/extdata/review_segment_v1.yaml | “Young chinook and coho are caught there (above 100 and 40 m3/s). The electrofishing records neither support nor oppose steelhead rearing above 60” |  |
| L59.5 | log | data-raw/logs/rearing_limits_690/README.md | “Rearing drawn on a large river is the whole channel line.” |  |

## L69: Status (2026-12-28) — map tiles of the habitat review set (#694)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L69.1 | kept-at | RUNBOOK.md | “`lnk_review_tiles_build()` makes them from a review set alone, with no database, and `data-raw/habitat_review_tiles_publish.R` builds and publishes” |  |
| L69.1 | kept-at | RUNBOOK.md | “**What is blank in the set is absent in the tiles, never 0.**” |  |
| L69.1 | kept-at | RUNBOOK.md | “PUBLISH refuses tiles whose receipt names another recipe or other bytes than the review set published then” |  |
| L69.1 | kept-at | R/lnk_review_tiles.R | “What each species' rule is, its status and how much of it is drawn go in `keys.json` beside the tiles” |  |
| L69.2 | owed | done | Tell the knowledge repository the tiles' path, layer, column names and keys.json. | its umbrella issue carries the path, the layer habitat_review, the columns and keys.json |
| L69.2 | owed | done | Tell the infrastructure repository that a public read grant on habitat/ must leave out review_tiles/. | an open issue there says review_grade/, review_segment/ and review_tiles/ stay private; #718 carries the wording in RUNBOOK |
| L69.2 | kept-at | RUNBOOK.md | “**Make them again whenever the review set is replaced:**” |  |
| L69.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L69.4 | log | data-raw/logs/review_tiles_694/README.md | “**Look a segment up at zoom 14.** A line too short to draw at a lower zoom is left out of it.” |  |
| L69.5 | kept-at | RUNBOOK.md | “**Compare decoded measures with duckdb or a JSON parser, not `as.numeric()`:** on some machines R's own parser is off in the last bit” |  |

## L79: Status (2026-12-28) — the habitat review set: two configs, the grades and the lines in one GeoParquet (#332)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L79.1 | kept-at | RUNBOOK.md | “`lnk_review_build()` joins the habitat of `default_tuned_review` and `default` to the grades the knowledge repository made from the same build” |  |
| L79.1 | kept-at | RUNBOOK.md | “(66 rows of 1,941,640)” |  |
| L79.2 | owed | done | Tell the knowledge repository the set's path, columns, row count and the four species with no key. | its umbrella issue names the path, segments.parquet and the four species with no tuned rule |
| L79.2 | owed | done | Tell the infrastructure repository that a public read grant on habitat/ must leave out review_grade/ and review_segment/. | an open issue there says so |
| L79.2 | owed | #510 | Install fresh at the pin and a current crate into each host's shared library. | fresh already in body (0.62.0); crate: add |
| L79.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L79.4 | kept-at | RUNBOOK.md | “link models no line without a local watershed code (1,276 of 78,273 km in the five groups, mostly side channels), so a gap on the map is not "no” |  |
| L79.5 | kept-at | R/lnk_review_build.R | “duckdb otherwise reads a GeoParquet column as its own geometry type, which hides the stored one” |  |
| L79.6 | kept-at | RUNBOOK.md | “**So exporting `default` again at other cuts stops it,** and so does a new `default_tuned_review` build until the grades are made from it.” |  |

## L90: Status (2026-12-26) — filled-discharge exports, test schemas named per run, remote drops that report failure (#683)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L90.1 | kept-at | RUNBOOK.md | “A build that fills has each group's discharge read once, into an indexed, analyzed temp table that every species joins” |  |
| L90.1 | kept-at | tests/testthat/helper-schema.R | “Make the schema, and drop it when `env` (the test) ends.” |  |
| L90.1 | story | planning/archive/2026-12-issue-683-discharge-exports-test-schemas/README.md | “Backlog move 52, batches 69 to 71.” |  |
| L90.2 | owed | machine note | One machine's scratch. |  |
| L90.2 | owed | unfiled draft | Fix state_clean.sh's last check (verify_host), which prints blank counts for a remote host. | unfiled; data-raw/state_clean.sh still has verify_host() with its errors sent to /dev/null; no open issue names it |
| L90.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L90.4 | kept-at | tests/testthat/helper-schema.R | “An on.exit() later in the same test needs `add = TRUE`: without it, it replaces the drop and the schema stays.” |  |
| L90.5 | kept-at | R/lnk_scenario_export.R | “Where the statistics lack the group the planner expects 1 segment and loops over the whole group once per segment (35 s on 23,859 segments, growing” |  |

## L100: Status (2026-12-26) — knowledge's tuned thresholds on the parent gradient, `default_tuned_parent`, for four groups (#540)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L100.1 | kept-at | RUNBOOK.md | “A `default_tuned_parent` build passes the same checks against `default_tuned` on MORR, BULK, PINE and SETN” |  |
| L100.1 | log | data-raw/logs/tuned_parent_540/README.md | “Over the four groups together, rearing rises for most species, by 2.7 % at most (coho), and spawning moves by under 0.3 % for all but GR, KO and SK;” |  |
| L100.1 | kept-at | inst/extdata/configs/default_tuned_parent/config.yaml | “The persisted `gradient` is the parent's, the value classify read; the segment's own sits at the same position in `fresh_default_tuned.streams`.” |  |
| L100.2 | owed | done | Tell the knowledge repository the config, schema, run id, address and limits. | its closed grading issue carries them (read 2026-12-30) |
| L100.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L100.2 | owed | done | Drop zz540_minimal. | dropped by the owner (2026-12-30) |
| L100.2 | owed | machine note | One machine's scratch. |  |
| L100.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L100.4 | kept-at | RUNBOOK.md | “`default_tuned_parent` carries four, on more lines, and there the parent's distance would let in up to 175 km of ST rearing, 106 of CH rearing, 91 of” |  |
| L100.5 | kept-at | RUNBOOK.md | “inline, the fill's lookups could run once per segment (over 31 min for one group and species), and with statistics that lack the group the other” |  |
| L100.6 | moved-to | RUNBOOK.md | Every PUBLISH puts every config's segment parts again |  |
| L100.7 | stale | data-raw/logs/recompute_cost_689/README.md | “live at the read named run `20261230_131328-1dc82bc1`.” | the live root's default is now the 2026-12-30 run at link 0.127.0 |
| L100.8 | kept-at | RUNBOOK.md | “An export refuses to carry a config's parts forward across that change (re-export every config in the root).” |  |

## L113: Status (2026-12-25) — coho in the Nazko; a timeout on the weekly CSV sync (#674)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L113.1 | kept-at | research/species_presence.md | “a group comes in on surveys in two or more years, or on one survey confirmed by a photo, a genetic or an eDNA sample, and a group already in stays” |  |
| L113.1 | kept-at | inst/extdata/vocabulary.csv | “As acc-v10, but default's species presence table marks coho (CO) present in NAZR (link#669)” |  |
| L113.1 | story | planning/archive/2026-12-issue-674-coho-nazko-sync-timeout/README.md | “`acc-v11` replaces `acc-v10` for the seven `” |  |
| L113.1 | stale | .github/workflows/sync-bcfishpass-csvs.yml | “runs-on: ubuntu-24.04 timeout-minutes: 60” | the weekly sync's job bound is 60 minutes now, not 20 |
| L113.2 | owed | done | Fill `next` for acc-v11 at the release. | vocabulary.csv: acc-v11 introduced 0.116.0 |
| L113.2 | owed | for knowledge | Name release 0.116.0 on the knowledge repository's coho issue that waited for it. | that issue is closed and its work moved into the retune umbrella; not read whether the release is named |
| L113.2 | owed | done | Start the weekly CSV sync once by hand from main after the merge. | the sync has been rewritten and released since (NEWS 0.126.0) |
| L113.2 | owed | #502 | Run the pre-run gate, then re-model the default family at acc-v11 (default_minimal before default_parent, streams_parent rebuilt). | already in body, #490's list included; the published `default` holds coho in NAZR since the 2026-12-30 run |

## L119: Status (2026-12-24) — a roll-up table beside the tiles: `lnk_scenario_rollup()` (#656)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L119.1 | kept-at | RUNBOOK.md | “`lnk_scenario_rollup()` writes one CSV over every config in the root, `rollup/v1/habitat_km.csv`: km of spawning and rearing per config, group and” |  |
| L119.1 | kept-at | RUNBOOK.md | “**Any export into the root drops it,** entry and file, whichever config it names, because the table covers them all: run `--rollup` again before a” |  |
| L119.1 | story | planning/archive/2026-12-issue-711-outlet-drop-rule-both-models/findings.md | “#631 publishes the roll-up table beside the tiles.” |  |
| L119.2 | owed | done | Tell the Wedzin Kwa web map the table's key and columns. | its open issue names rollup/v1/habitat_km.csv and the contract file (read 2026-12-30) |
| L119.2 | owed | #577 | Build the province's roll-up table into the published root from the 2026-12-30 export (link 0.127.0, whose parts carry mapping_code_barrier), before `default`'s bundle changes. | add: #577 covers the tiles only; the export it waited for exists, and no roll-up table is known to be published there |
| L119.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L119.2 | owed | done | Drop the zz638_* schemas. | dropped by the owner (2026-12-30) |
| L119.2 | owed | machine note | One machine's scratch. |  |
| L119.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L119.4 | kept-at | RUNBOOK.md | “The atlas itself has no polygon for 12 keys (19 lines, in CHWK, OKAN, REVL and SHUL, 2026-12-24)” |  |
| L119.5 | kept-at | R/lnk_scenario_rollup.R | “`bundles[].files` lists files only for the hash equal to the bundle's at the last export, so an older build's copy, still in the root, is not there.” |  |
| L119.6 | kept-at | RUNBOOK.md | “The republish commands `study_area_finish.sh` prints do not pass it, so over a published root that has one, that PUBLISH is refused and names the” |  |

## L130: Status (2026-12-20) — kokanee's lake-adjacent spawning step: the cost was the plan, the fix is in fresh (#644)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L130.1 | kept-at | RUNBOOK.md | “at fresh v0.60.1 PostgreSQL estimated its upstream set at one row and re-ran the inlined cluster aggregate and lake test once per row: 21 to 146 min” |  |
| L130.1 | kept-at | RUNBOOK.md | “The pre-run gate picks groups for a change to the step by `lake_vertices` (§8d).” |  |
| L130.1 | story | NEWS.md | “Whole builds at the fix: BABL 6.99 min against 135.94 at v0.60.1, KOTL 6.05 against 27.07, and the 11 other groups that run lost 2.76 to 8.77 min.” |  |
| L130.2 | owed | #510 | Install fresh at link's pin in each host's shared library, then re-prep. | already in body, at 0.62.0, which overtook 0.61.3 |
| L130.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L130.2 | owed | done | Drop the zz644* schemas. | dropped by the owner (2026-12-30) |
| L130.2 | owed | machine note | One machine's scratch. |  |
| L130.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L130.4 | log | data-raw/logs/kokanee_connect_636/README.md | “Run one at a time into temp tables, the parts take seconds. With `valid_clusters AS MATERIALIZED` the statement takes seconds and keeps the same” |  |
| L130.5 | log | data-raw/logs/kokanee_connect_636/README.md | “each species' rows are kept at the step's entry (`streams_habitat_pre_cwb_<sp>`), each statement is timed” |  |

## L140: Status (2026-12-19) — a crossing-rule scenario, `default_tuned_xing`, and the barrier token in the export and tiles (#638)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L140.1 | kept-at | RUNBOOK.md | “for an assessed PSCIS crossing an outlet drop of 0.5 m or more is a barrier and a smaller one (0 included) is not, whatever the province's result” |  |
| L140.1 | kept-at | RUNBOOK.md | “It resolves to `default_tuned`'s four tokens.” |  |
| L140.1 | kept-at | RUNBOOK.md | “The export carries the second token of `mapping_code_<sp>` beside it” |  |
| L140.1 | kept-at | R/lnk_tiles_build.R | “link no longer builds version 1, which held no barrier token” |  |
| L140.1 | kept-at | RUNBOOK.md | “the crossing-rule scenario beside `default` and `default_tuned`, with version 2 tiles, is at `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`” |  |
| L140.1 | story | planning/archive/2026-12-issue-638-outlet-drop-scenario/README.md | “Backlog move 44 lands batch 58 (#630).” |  |
| L140.2 | owed | done | Build the roll-up table (#631). | #631 closed 2026-12-24, NEWS 0.115.0 |
| L140.2 | owed | #510 | Install crate 0.26.0 or later on each host that exports. | add: #510 names fresh and not crate; the cloud export of 2026-12-30 already ran at 0.127.0 |
| L140.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L140.2 | owed | done | Tell the Wedzin Kwa web map the new keys and column. | its issue lists the scenario with tiles carrying the mapping-code token as done |
| L140.2 | owed | done | Drop the zz638_* schemas and remove the build worktree. | schemas dropped by the owner; no link-638 worktree in `git worktree list` |
| L140.2 | owed | machine note | One machine's scratch. |  |
| L140.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L140.4 | kept-at | research/barrier_rules.md | “Which crossings count never changes access. A user-definite barrier at a crossing does: of the 87 in the 13 groups built here, all in BULK, 84 sit at” |  |
| L140.5 | kept-at | RUNBOOK.md | “any but `NONE` can leave another barrier unnamed, and `REMEDIATED` is a fixed, passable crossing” |  |
| L140.5 | kept-at | R/lnk_pipeline_mapping_code.R | “Anadromous: REMEDIATED > DAM (any dam) > ASSESSED” |  |
| L140.6 | moved-to | RUNBOOK.md | **A PSCIS crossing on a side channel never becomes a barrier.** |  |
| L140.7 | kept-at | RUNBOOK.md | “the first PUBLISH of v2 over a root with v1 tiles needs `LNK_PUBLISH_REPLACE=1`” |  |

## L152: Status (2026-12-17) — bcfishpass's misc crossings leave the bundles (#617)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L152.1 | kept-at | RUNBOOK.md | “link's bundles do not carry the file, on the owner's decision (2026-12-17), so a mapping code or crossing mark above one can differ from bcfishpass's” |  |
| L152.1 | kept-at | research/bcfp_table_map.md | “275.9 km above the culverts and 289.5 km above the natural obstructions read no human-made barrier in link's 0.78.2 `default` build.” |  |
| L152.1 | story | planning/archive/2026-12-issue-617-misc-crossings-out/README.md | “The path not taken is written in full at `2c34747e`” |  |
| L152.2 | owed | #502 | Run the pre-run gate before the next provincial run, which re-models every group at the new config_hash. | already in body (move 40 is named there) |
| L152.2 | owed | done | Moves 17 and 25 no longer wait on this one. | #617 is ticked; #502's body names it as merged |
| L152.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L152.4 | kept-at | tests/testthat/test-pretest.R | “gone from the bundles; a gate range that spans the deletion lists the path as changed, and an unmapped path refuses the gate” |  |
| L152.5 | story | planning/archive/2026-12-issue-617-misc-crossings-out/README.md | “The path not taken is written in full at `2c34747e` (`planning/active/task_plan.md`), with its ids, rules, tokens and proof groups.” |  |

## L162: Status (2026-12-16) — `default` matches known habitat by `contain_round` (#608)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L162.1 | kept-at | RUNBOOK.md | “`default` and its family set `contain_round` (owner, #603, #608)” |  |
| L162.1 | kept-at | inst/extdata/configs/default/config.yaml | “on BABL it credits 97.73 of the 97.76 km of listed sockeye spawning on BABL's segments, against 96.64 under contain” |  |
| L162.1 | story | NEWS.md | “MORR CO +2.47 and SK +0.47 km; accessible and rearing km do not move.” |  |
| L162.2 | owed | #502 | Run the pre-run gate, then re-model the default family at the new config_hash. | already in body (move 38 is named there) |
| L162.2 | owed | done | Bring BABL's two-hour build under the 30 min statement bound. | #636 closed; fresh v0.61.3 (RUNBOOK section 7, "The lake-adjacent spawning step") |
| L162.2 | owed | done | Rebuild the BULK and MORR trial tiles under `default` with the range rule. | the crossing-rule trials of 2026-12-19 and 2026-12-30 carry `default` built after #608 |
| L162.2 | owed | done | Drop zz608_main and zz608_branch and their worktrees. | schemas dropped by the owner; no link-608 worktree in `git worktree list` |
| L162.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L162.4 | kept-at | RUNBOOK.md | “a child writing `habitat_range_mode: ~` drops the key and goes back to `contain`, where `break_order: ~` is refused.” |  |
| L162.5 | stale | RUNBOOK.md | “NewGraphEnvironment/fresh#382 (PR fresh#383, fresh v0.61.3) computes that CTE once” | the cause was fresh's query plan; BABL builds in 6.99 min at the fix |

## L172: Status (2026-12-14) — `default_minimal_mad`: the minimal network on wet's filled discharge (#601)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L172.1 | kept-at | RUNBOOK.md | “**`default_minimal_mad` is the first shipped bundle three deep** (#598: `extends: default_minimal`, which extends `default`): its own method table,” |  |
| L172.1 | kept-at | RUNBOOK.md | “Set beside `default_minimal` it measures the switch to `mad` on the minimal network; its segments and access equal `default_minimal`'s.” |  |
| L172.1 | story | planning/archive/2026-12-issue-601-minimal-network-wet-fill/README.md | “Backlog move 37 (#601) lands batch 50 (#598)” |  |
| L172.2 | owed | #502 | Run default_minimal_mad province-wide into fresh_default_minimal_mad, or file it as its own issue. | already in body: the plan asks at its gate |
| L172.2 | owed | done | Tell the knowledge repository's flow retune the bundle, schema and run. | its open retune issue names the bundle, the schema and its method table, and waits on the run |
| L172.2 | owed | #687 | Load wet's current build before the run that reads it, or name the load the run read. | already in body |
| L172.2 | owed | done | Drop zz598_minimal and zz598_minimal_mad and the move's worktree. | schemas dropped by the owner; no link-601 worktree in `git worktree list` |
| L172.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L172.4 | kept-at | RUNBOOK.md | “A child of `default_minimal` setting only the two keys would fill nothing: the fill reaches a group only where classification reads discharge, and” |  |
| L172.5 | kept-at | research/minimal_network.md | “4 edge 1250 segments in BULK (0.25 km) and 6 in PARS (0.34 km). fwapg values none of BULK's.” |  |
| L172.6 | kept-at | research/minimal_network.md | “BT, RB, CM, PK and ST spawning and rearing within 0.5 percentage points of #389's change” |  |

## L183: Status (2026-12-14) — change tiles: one config against another; BULK and MORR under `default` and `default_tuned` at the trial prefix (#593)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L183.1 | kept-at | RUNBOOK.md | “per species modelled in its group under both, `<sp>_spawning` and `<sp>_rearing` are 1 (gained under `to`), -1 (lost) or 0” |  |
| L183.1 | kept-at | RUNBOOK.md | “the builder refuses a segment under one config only, segment columns that differ, a species modelled in a group under one config only, access that” |  |
| L183.1 | log | data-raw/logs/tiles_tuned_593/README.md | “71,399 (42,531 + 28,868), none differing in line, measures, order or edge type” |  |
| L183.2 | owed | another repository | A step for a repository that is not public. |  |
| L183.2 | owed | done | Drop zz593_default and zz593_default_tuned and the build and export worktrees. | schemas dropped by the owner; neither worktree in `git worktree list` |
| L183.2 | owed | machine note | One machine's scratch. |  |
| L183.2 | owed | #577 | When the owner ends the tile trials, delete every object version under habitat-trial/, and any map that reads them first moves off. | RUNBOOK section 6d says why each version has to be deleted; no open issue carries the step (#577 is the province's tiles) |
| L183.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L183.4 | kept-at | RUNBOOK.md | “Two builds pass when they share the `cut` and `acc` tokens and were made at one commit from the same inputs for the same groups (the tokens do not” |  |
| L183.5 | log | data-raw/logs/tiles_tuned_593/README.md | “rearing goes down for each of the six species that rear here (CM and PK have none; BT −2,537 km net, ST −1,954, CH −1,180, CO −947, RB −115, SK −35)” |  |
| L183.6 | kept-at | RUNBOOK.md | “--targets=<the closure groups> --root=<a scratch directory>” |  |
| L183.6 | kept-at | data-raw/study_area_run.sh | “closure mode adds the groups one level of the line rule names” |  |
| L183.7 | moved-to | RUNBOOK.md | **Write a run's own logs outside the checkout, or under `data-raw/logs/`.** |  |
| L183.8 | log | data-raw/logs/tiles_tuned_593/README.md | “KISP, KLUM and LSKE hit the 30 min statement bound in fresh's near-river walk (#487's stall shape), LSKE and KLUM while another session's build” |  |

## L196: Status (2026-12-13) — kokanee modelled in `default` again; eleven salmon and steelhead cells from the literature (#553)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L196.1 | kept-at | inst/extdata/vocabulary.csv | “KO is present in 129 groups, where a counting KO record lies in a lake not on DFO's list of known sockeye lakes or above a barrier that blocks O.” |  |
| L196.1 | log | data-raw/logs/presence_check_516/kokanee_rule.R | “KO records only (no SK records above a barrier), introduced k” |  |
| L196.1 | kept-at | research/species_presence.md | “KUSR CH added, McPhail and Carveth's key naming chinook spawning in Bennett Lake's tributaries; ten kept absent, among them the lower Liard chum” |  |
| L196.1 | stale | inst/extdata/vocabulary.csv | “As acc-v10, but default's species presence table marks coho (CO) present in NAZR (link#669)” | only the token: acc-v11 replaced acc-v10 at 0.116.0 |
| L196.2 | owed | done | Fill `next` for acc-v10 at the release. | vocabulary.csv: acc-v10 introduced 0.109.0 |
| L196.2 | owed | #502 | Run the pre-run gate, then re-model the default family with kokanee in it (default_minimal before default_parent). | already in body |
| L196.2 | owed | #490 | Rebuild streams_parent after the default and default_minimal runs. | already in body |
| L196.2 | owed | #725 | Read McPhail (2007) against the eleven provisional presence calls of #590 once the book is held. | research/species_presence.md says it is not held; no open issue carries it |
| L196.2 | owed | for knowledge | Tell the knowledge repository that its kokanee rule is in `default`. | drafted in #553's pull request; no issue found there that says it (searched 2026-12-30) |
| L196.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L196.4 | kept-at | research/kokanee_presence.md | “then applies the rule to the 2026-12-12 measures, which are byte-identical to those of 2026-12-04” |  |
| L196.5 | log | data-raw/logs/kokanee_return_516/README.md | “Each sits on a line whose segments KO's new cuts split, or joins such a line” |  |
| L196.6 | log | data-raw/logs/kokanee_return_516/README.md | “**KUSR keeps its segments:** CH's 0.15 gradient sits where grayling's already cut.” |  |

## L207: Status (2026-12-12) — the load stages crossing overrides only; a temp-table test scoped to its session (#609)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L207.1 | kept-at | R/lnk_crossings_apply_overrides.R | “CSV families that [lnk_pipeline_load()] has already staged as `<schema>.pscis_fixes` + `<schema>.crossing_fixes`.” |  |
| L207.1 | story | NEWS.md | “It now writes `crossing_fixes`, `pscis_fixes` and the field assessments only, and no longer prints `lnk_override()`'s orphan and duplicate report.” |  |
| L207.1 | log | data-raw/logs/crossings_csv_604/README.md | “**165 table comparisons are equal before and after, 0 differ**” |  |
| L207.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body (move 39 is named there) |
| L207.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L207.4 | kept-at | data-raw/exp_gradient_extra_breaks.R | “The crossings step needs <schema>.dams, which prepare writes only when it has a connection to read cabd.dams from.” |  |
| L207.5 | log | data-raw/logs/crossings_csv_604/run.sh | “A working schema is digested or dropped only while its comment names this step's run uid (lnk_pipeline_run() stamps it)” |  |
| L207.5 | kept-at | RUNBOOK.md | “Working schemas are dropped; `lnk_working_schemas()` lists what is left (link#525)” |  |

## L217: Status (2026-12-07) — known habitat reaches fresh's range rule and connectivity step; fresh v0.60.1 (#584)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L217.1 | kept-at | RUNBOOK.md | “The gate holds its own copy of fresh's predicate (`.lnk_range_pred()`, held equal to fresh's `.frs_range_pred()` by a test) and reads the mode from” |  |
| L217.1 | kept-at | RUNBOOK.md | “The `bcfishpass` bundle sets it as bcfishpass's rearing models read `streams_habitat_known` (species BT, CH, CO, ST, WCT; upstream BT;” |  |
| L217.1 | stale | R/lnk_preflight_fresh.R | “Empty since fresh 0.62.0 exported the three link took (#654): link calls fresh's exports alone.” | "three remain" no longer holds, and the pin is v0.62.0 |
| L217.1 | stale | RUNBOOK.md | “`default` and its family set `contain_round` (owner, #603, #608)” | "`default` sets neither" no longer holds for the range rule |
| L217.2 | owed | #510 | Install fresh at link's pin in each host's shared library, then re-prep. | already in body, at 0.62.0 |
| L217.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L217.2 | owed | done | Get the owner's choice of `default`'s range rule. | contain_round, #608 |
| L217.2 | owed | done | Drop the zz584_* schemas and the link-584-* worktrees. | schemas dropped by the owner; none in `git worktree list` |
| L217.2 | owed | machine note | One machine's scratch. |  |
| L217.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L217.4 | log | data-raw/logs/known_habitat_573/README.md | “MORR coho has 11 such segments and does not move” |  |
| L217.4 | kept-at | research/bcfishpass_comparison.md | “was 6.6 km under bcfishpass's in total on 2026-12-07, and 0.8 km under once known spawning reached the connectivity step” |  |
| L217.5 | kept-at | R/lnk_pipeline_connect.R | “[lnk_pipeline_classify()] has already written known spawning into `spawning` by the same range rule, so the trigger adds nothing there.” |  |
| L217.6 | kept-at | RUNBOOK.md | “`linear_feature_id, id_segment, measure, threshold, distance_max` on the near-river table, which holds no `species_code`” |  |
| L217.7 | log | data-raw/logs/known_habitat_573/README.md | “had been active 3.8 h and 0.75 h, CPU-bound with no wait event and no blocker; they were ended” |  |
| L217.8 | stale | RUNBOOK.md | “NewGraphEnvironment/fresh#382 (PR fresh#383, fresh v0.61.3) computes that CTE once” | the 70 min was the same spawning statement (sockeye takes it under bcfishpass; 90.6 min captured on BABL); link pins a fresh with the fix |

## L230: Status (2026-12-06) — `default`'s grayling and chinook values from knowledge's baselines register (#583)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L230.1 | kept-at | tests/testthat/test-lnk_config.R | “GR's six rows and CH's six, each grounded, a placeholder or borrowed there. Moving one of these is a decision recorded in that register first.” |  |
| L230.1 | log | data-raw/logs/grayling_default_580/README.md | “`default`'s GR `rear_gradient_max` 0.0349 → 0.0549 and `spawn_channel_width_min` 4 → 3 (#580), GR `spawn_mad_min` 0.2 kept, CH `rear_mad_min` 0.28 →” |  |
| L230.1 | kept-at | research/habitat_discharge.md | “both from knowledge's baselines register at `cd0208c4`, #583” |  |
| L230.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body (move 33 is named there) |
| L230.2 | owed | #502 | After PARS is re-modelled, renew the README's PARS rollup and the PARS vignette's cache, whose `default` panel prints grayling's old values (0.0349 and 4). | add; #712 rewrites the bull trout parts of both and re-measures PARS, so it may carry this first |
| L230.2 | owed | for knowledge | Tell the knowledge repository that its proposed GR and CH rows are in `default`. | drafted in #583's pull request; no issue found there that says it (searched 2026-12-30) |
| L230.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L230.4 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “asked at the resume, the owner chose **CH `rear_mad_min` 0.28 → 0.5** as #588 proposes; `spawn_mad_min` stays 0.46.” |  |
| L230.5 | kept-at | research/habitat_baselines.md | “Under `cw` only GR moves: rearing +934.5 km over the six groups” |  |
| L230.6 | kept-at | research/habitat_baselines.md | “the 940 km of GR rearing the move adds under `cw` hold 3 grayling locations where 21.8 were expected at the core's rate (0.14), and the 276 km of” |  |
| L230.7 | log | data-raw/logs/grayling_default_580/default_mad_before/config.yaml | “Classified as a bundle variant on the branch's `default` base by data-raw/habitat_variants_build.R. Not a shipped bundle.” |  |
| L230.7 | kept-at | RUNBOOK.md | “A relative `extends:` path resolves against the child bundle, not the working directory.” |  |
| L230.8 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/findings.md | “It reads `default`'s real file; GR now equals the fit, so the cell left the list” |  |

## L243: Status (2026-12-05) — `default_tuned` reads knowledge's thresholds; `default_mad`; the PARS vignette per config (#480, 0.106.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L243.1 | kept-at | inst/extdata/configs/default_tuned/config.yaml | “with every `fitted` rule of knowledge's published table (data/thresholds.csv at tag v0.7.0) filled in by data-raw/thresholds_knowledge_fill.R” |  |
| L243.1 | kept-at | data-raw/habitat_score/README.md | “both scripts refuse a variants row with a `column` (one threshold cell stepped out from the base).” |  |
| L243.1 | kept-at | RUNBOOK.md | “At run open each group's row records `discharge_lines`” |  |
| L243.1 | kept-at | data-raw/barriers_seed.R | “give a persist schema the barrier rows of groups it will not model, from another build of the same network (link#480).” |  |
| L243.1 | kept-at | R/lnk_discharge.R | “as one statement the fill's lateral lookups were planned per updated row” |  |
| L243.1 | story | NEWS.md | “**The PARS vignette builds each config's map from its own segments, and shows bull trout under `default` and `default_tuned`**” |  |
| L243.2 | owed | done | File the knowledge issue drafted in #480's archive, then close #343 and #322 pointing at it. | research/habitat_thresholds.md names two knowledge issues it spawned; #343 and #322 are closed |
| L243.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L243.2 | owed | #502 | Run default_mad province-wide (#389's last box). | already in body (folded in 2026-12-11) |
| L243.2 | owed | unfiled draft | File the issue asking study_area_run.sh to seed a run's line-rule groups from another build itself (--seed-from). | the draft is in planning/archive/2026-12-issue-480-thresholds-from-knowledge/findings.md; no --seed-from in the driver, no open issue names it |
| L243.2 | owed | machine note | One machine's scratch. |  |
| L243.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L243.4 | kept-at | research/habitat_discharge_models.md | “**For the salmon it moves a lot, and the cause is `default`'s MAD values, not the model.** `default`'s CH, CO, PK, SK and ST MAD minima predate #307” |  |
| L243.5 | kept-at | research/habitat_thresholds.md | “Where link's rate disagrees (BT spawning's pair, ST's floor, GR's gradient), the disagreement goes to knowledge with the retuning issues; link moves” |  |
| L243.6 | log | data-raw/logs/default_mad_389/README.md | “As one `UPDATE`, the fill's lateral lookups were planned per updated row and passed the 30 min statement bound in 9 of 19 groups of the” |  |

## L254: Status (2026-12-04) — `default` holds its first own fish record, the Duncan westslope cutthroat (#572)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L254.1 | kept-at | RUNBOOK.md | “`lnk_000001`, the owner's night snorkel sighting of a westslope cutthroat in Little Glacier Creek, DUNC, February 2009 (an estimate, entered as” |  |
| L254.1 | kept-at | RUNBOOK.md | “it counts for WCT and not CT, so DUNC's CT presence cell rests on the copy and the literature.” |  |
| L254.1 | story | planning/archive/2026-12-issue-572-duncan-wct-observation/README.md | “The checksum was rewritten by hand in `config.yaml`, not through `regen_provenance.R`.” |  |
| L254.2 | owed | #502 | Run the pre-run gate, then re-model the default family at the new config_hash. | already in body (move 32 is named there) |
| L254.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L254.4 | kept-at | RUNBOOK.md | “cuts one segment at its measure and changes WCT access (`access_wct`) on the two segments below it (0.780 km) and nothing else” |  |
| L254.5 | log | data-raw/logs/known_habitat_573/compare.R | “two persisted builds of the same groups, table by table, keyed on each segment's line and start measure (never id_segment)” |  |
| L254.5 | moved-to | RUNBOOK.md | **Compare two builds by `blue_line_key` and start measure** |  |
| L254.6 | log | data-raw/logs/observations_link_572/README.md | “its first 749 m is an edge 1450 lake connector in Duncan Lake; the first gradient barriers in the persisted `fresh_default.barriers` (a copy from the” |  |
| L254.7 | kept-at | research/species_presence.md | “so DUNC's WCT cell goes from 9 to 10 counting records (`presence_check_542/cells.csv`)” |  |

## L266: Status (2026-12-04) — habitat tiles published as a trial: BULK and MORR at `s3://fresh-bc/habitat-trial/fwa/v1` (#566)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L266.1 | log | data-raw/logs/tiles_trial_566/README.md | “The owner narrowed #566 to this trial at its plan gate (2026-12-03): two groups, built locally, then published to a prefix outside the published root” |  |
| L266.1 | kept-at | RUNBOOK.md | “BULK and MORR: 2.8 min to build, 20.1 MB, 0.2 min to publish (`data-raw/logs/tiles_trial_566/`).” |  |
| L266.2 | owed | #577 | Publish the province's tiles. | already in body |
| L266.2 | owed | done | Tell the Wedzin Kwa web map the trial's key and how a browser reads it. | its issue records two sections drawn from the trial tiles through an address signed for 7 days |
| L266.2 | owed | #577 | When the owner ends the tile trials, delete every object version under habitat-trial/. | same step as L183.2; RUNBOOK section 6d says how |
| L266.2 | owed | done | Remove the link-566-build worktree. | not in `git worktree list` |
| L266.2 | owed | machine note | One machine's scratch. |  |
| L266.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L266.4 | stale | data-raw/logs/recompute_cost_689/README.md | “live at the read named run `20261230_131328-1dc82bc1`.” | the published root is no longer the 2026-11-14 export |
| L266.4 | kept-at | RUNBOOK.md | “A host whose builds are older than the published root's cannot BUILD `--tiles` into a copy of that root, because the export would put its older” |  |
| L266.4 | moved-to | RUNBOOK.md | `lnk_tiles_build()` called directly can: it tiles whatever parts a catalog lists |  |
| L266.5 | kept-at | RUNBOOK.md | “A tiles entry names every part of its config as its sources, so tiles of a few groups can never sit in the published root.” |  |
| L266.6 | kept-at | R/lnk_scenario_export.R | “A build logged before the digest existed reads "no digest", which is reported, not refused.” |  |
| L266.6 | kept-at | R/lnk_scenario_export.R | “Otherwise the bundle moved since the build, and the manifest says so instead of publishing files the run never saw.” |  |
| L266.7 | kept-at | RUNBOOK.md | “Such a prefix is outside the noncurrent-expiry rule for `habitat/`, so deleting it means deleting every object version.” |  |

## L278: Status (2026-12-03, later) — fresh 0.58.0; `lnk_aggregate()` leaves each crossing's segment to fresh (#571)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L278.1 | kept-at | RUNBOOK.md | “`frs_aggregate()` places each point on one segment itself (fresh 0.57.2), so `lnk_aggregate()` no longer restricts the walk to its own pick” |  |
| L278.1 | kept-at | R/lnk_preflight_fresh.R | “frs_aggregate() places each point on one segment since fresh 0.57.2, with no formal moving, and lnk_aggregate() relies on it (#564)” |  |
| L278.2 | owed | #510 | Install fresh at link's pin in each host's shared library, then re-prep. | already in body, at 0.62.0 |
| L278.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L278.2 | owed | done | Remove the link-564-* worktrees. | none in `git worktree list` |
| L278.2 | owed | machine note | One machine's scratch. |  |
| L278.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L278.4 | log | data-raw/logs/fresh_pin_564/README.md | “**Every per-point row is identical** between arm A” |  |
| L278.4 | log | data-raw/logs/fresh_pin_564/README.md | “So fresh's per-point lateral made arm B no slower than arm C; against arm A the order may account for the gap.” |  |
| L278.5 | log | data-raw/logs/fresh_pin_564/README.md | “Where the lower segment carries another `localcode`, arm C adds what lies above that code instead, so a point can keep its total for a species whose” |  |
| L278.6 | log | data-raw/logs/fresh_pin_564/README.md | “That count is a proxy: a build rebuilds `crossings` from the database primitives” |  |
| L278.7 | story | planning/archive/2026-12-issue-571-fresh-0-58-0-aggregate/review-round3.md | “The proof host's fwapg holds 121 leftover `working_<wsg>` schemas” |  |

## L290: Status (2026-12-03) — link's own fish records and field assessments are bundle files a run reads (#552)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L290.1 | kept-at | RUNBOOK.md | “so the cuts, code 2, the lifts and their evidence read link rows by their `lnk_` keys.” |  |
| L290.1 | kept-at | RUNBOOK.md | “`default` (and its family) ships three rule ids since link#557: `dam_status` (a dam's own status), `status_unassessed`” |  |
| L290.1 | story | NEWS.md | “**No output moves while the tables are empty.**” |  |
| L290.1 | moved-to | RUNBOOK.md | **Link's own records count in the presence check, with blank measures.** |  |
| L290.2 | owed | #502 | Run the pre-run gate, then re-model the default family at the new config_hash. | already in body |
| L290.2 | owed | done | Enter the Duncan cutthroat row once the owner gives its details, then run the presence check again. | #572 closed; observations_link.csv holds lnk_000001 |
| L290.2 | owed | dropped | Enter the first rows of link's own field assessments of crossings (overrides/crossing_assessments_link.csv). | the file still holds its header alone (2026-12-30); #557 is closed and no open issue asks for the rows |
| L290.2 | owed | for knowledge | Tell the knowledge repository that link's field-assessment table exists. | no issue found there that names crossing_assessments_link (searched 2026-12-30) |
| L290.2 | owed | done | Drop the zz552_* schemas and the four link-552-* worktrees. | schemas dropped by the owner; none in `git worktree list` |
| L290.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L290.4 | kept-at | R/lnk_observation_records.R | “A row is placed from its line and measure: the segment whose half-open interval `[downstream, top)` holds the measure, the lower one where two overlap” |  |
| L290.5 | log | data-raw/logs/observations_link_542/README.md | “a barrier below them that provincial records had already lifted for the same seven species, so the stand-ins join its evidence and add no lift.” |  |
| L290.6 | kept-at | RUNBOOK.md | “Two rows joining one crossing are refused, and so is one row joining two: the build can match two PSCIS crossings to one modelled crossing” |  |
| L290.6 | kept-at | RUNBOOK.md | “a dam never joins, so an `is_null` row scoped wider would catch every dam.” |  |
| L290.7 | kept-at | research/barrier_rules.md | “A row changes the barrier set by its own crossing alone, so barrier-below marks, mapping codes and per-crossing totals move only where that crossing” |  |

## L302: Status (2026-12-01) — the vocabulary fill needs git and R and nothing installed (#550)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L302.1 | kept-at | data-raw/vocabulary_version_fill.R | “which this script loads with source() of that one file: base R and utils only, so the release host needs git and R and no installed dependency (no” |  |
| L302.1 | kept-at | tests/testthat/test-lnk_vocabulary.R | “the fill script sources one file and loads no package (#545)” |  |
| L302.2 | owed | done | Merge; let move 23's release fill its `next` row. | vocabulary.csv: acc-v9 introduced 0.100.0 |
| L302.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L302.4 | kept-at | data-raw/vocabulary_version_fill.R | “The work is `.lnk_vocabulary_fill()` (R/lnk_vocabulary.R)” |  |
| L302.5 | story | planning/archive/2026-12-issue-550-vocabulary-fill-sources-one-file/task_plan.md | “`data-raw/vocabulary_version_fill.R` is not in `PRETEST_LINK_PATHS` (`data-raw/pretest.R`), so no map row is needed” |  |

## L312: Status (2026-12-01) — map tiles of the published habitat, one PMTiles file per config (#335)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L312.1 | stale | RUNBOOK.md | “`lnk_tiles_build()` writes one PMTiles file per config at `tiles/v2/config=<config>.pmtiles`” | the key and contract are version 2 since #638; the rest of the mechanics hold |
| L312.1 | kept-at | RUNBOOK.md | “Each line is the segment's FWA feature joined by `linear_feature_id` and cut with `ST_LocateBetween(geom, downstream_route_measure,” |  |
| L312.1 | story | planning/archive/2026-12-issue-335-habitat-tiles/README.md | “one tileset per config with species as columns; per-species flags and access plus six segment columns; tiles only; publish now and ask for a” |  |
| L312.2 | owed | #577 | Publish the province's tiles. | already in body |
| L312.2 | owed | another repository | A step for a repository that is not public. |  |
| L312.2 | owed | #577 | Have the infrastructure repository exclude habitat/fwa/v1/tiles/ from the lifecycle rule before the tiles are published. | already in body, as a condition asked for separately; no issue found there that names it |
| L312.2 | owed | done | Tell the Wedzin Kwa web map the key and contract. | its issue draws link's trial tiles; the contract is version 2 now |
| L312.2 | owed | done | Drop the scratch table zz335.fwa_v1_segment. | dropped by the owner with the zz schemas (2026-12-30) |
| L312.2 | owed | #510 | Install fresh at link's pin in each host's shared library. | already in body, at 0.62.0 |
| L312.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L312.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L312.4 | kept-at | R/lnk_tiles_build.R | “an absolute path would put the builder's machine in a published file and make the same input give different bytes.” |  |
| L312.4 | kept-at | RUNBOOK.md | “**Same input, same bytes.** tippecanoe writes the same file twice from the same input” |  |
| L312.5 | log | data-raw/logs/tiles_335/README.md | “tippecanoe skips a missing input with only a warning.” |  |
| L312.5 | kept-at | R/lnk_tiles_build.R | “system2() hands its arguments to the shell as they are: quote each” |  |
| L312.6 | moved-to | RUNBOOK.md | tippecanoe itself still drops a line too short to draw |  |
| L312.7 | stale | data-raw/logs/recompute_cost_689/README.md | “live at the read named run `20261230_131328-1dc82bc1`.” | the root was exported again since, by links that write access (0.85.0 on), so #577 says the condition is met |
| L312.8 | moved-to | RUNBOOK.md | Both files are made in R's temporary folder first |  |

## L325: Status (2026-12-01) — `default` lifts BT on two salmon records; the province's crossing result stays the one crossing rule (#535)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L325.1 | kept-at | research/barrier_rules.md | “BT rule `salmon`, CH;CM;CO;PK;SK, two records since 1990, 20 m, control applied. Steelhead are left out because a juvenile steelhead is not told from” |  |
| L325.1 | kept-at | inst/extdata/vocabulary.csv | “On the 0.99.0 count it adds lifts at 253 positions that block BT, 102 of which open 1,402 km of BT-present stream line nothing else blocks.” |  |
| L325.1 | kept-at | research/barrier_rules.md | “it adds 73 BT lifts and 1,073.10 km of BT accessible km (the estimate: 1,073.19).” |  |
| L325.1 | kept-at | RUNBOOK.md | “lifts beside each species' own `parameters_fresh` rule (§5, "Several lift rules per species")” |  |
| L325.1 | stale | inst/extdata/vocabulary.csv | “As acc-v9, but kokanee (KO) is modelled again in default (species_modelled.csv)” | only the token: acc-v9 was retired at 0.109.0, and acc-v11 is live |
| L325.1 | story | planning/archive/2026-12-issue-535-crossing-and-lift-rules/README.md | “For #341 the province's PSCIS result turned out to be its own fish passage protocol, so `default` keeps it as its one crossing rule” |  |
| L325.2 | owed | done | Fill `next` for acc-v9 at the release. | vocabulary.csv: acc-v9 introduced 0.100.0 |
| L325.2 | owed | #502 | Run the pre-run gate, then re-model the default family. | already in body |
| L325.2 | owed | #490 | Rebuild streams_parent after the runs. | already in body |
| L325.2 | owed | #502 | Read the bull trout accessible km the salmon lift rule opens province-wide against its estimate of 1,402 km. | add; the published 2026-12-30 export holds the rule already, so it can be read before the local runs |
| L325.2 | owed | done | Drop zz535 and the link-535-* worktrees. | dropped by the owner; none in `git worktree list` |
| L325.2 | owed | machine note | One machine's scratch. |  |
| L325.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “`CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)” |  |
| L325.4 | kept-at | research/barrier_rules.md | “It adds 963 BT lifts, of which 334 sit at a position that blocks BT (gradient 25 % or 30 %, or a falls). The rest are 15 % and 20 % positions, which” |  |
| L325.5 | kept-at | research/barrier_rules.md | “(a summer- or winter-run code names a run, not a stage); province-wide, 1,586 of 17,309 steelhead records are.” |  |
| L325.6 | log | data-raw/logs/lift_rules_520/README.md | “The per-lift columns of `count2_lifts.csv` count (lift, record) pairs.” |  |
| L325.7 | kept-at | research/barrier_rules.md | “recomputing the five scores from the measurements gives the stored final score on all but 2 of the 11,963 assessments carrying every measurement.” |  |
| L325.8 | log | data-raw/logs/lift_rules_520/proof/build.R | “the recompute's post-condition is recognized in its 0.99.0 wording ("FAILED (post-condition)", link#527) as well as the earlier one” |  |

## L338: Status (2026-12-02) — a closure run models the groups one level of the line rule names (#551)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L338.1 | kept-at | RUNBOOK.md | “names, for each closure group, the modelled groups its line rule names that the run leaves out and the schema holds no barrier rows for” |  |
| L338.1 | kept-at | RUNBOOK.md | “a refusal naming a group of the run itself fails it, and one naming only outside groups is recorded as an override” |  |
| L338.1 | kept-at | RUNBOOK.md | “The summary names the groups recomputed unchecked (from `<TS>_recompute.log`), `study_area_verify.sql` adds a NOTE for them, and the compare leaves” |  |
| L338.1 | kept-at | data-raw/habitat_variants_build.R | “over the focal groups only, since variants read only them” |  |
| L338.1 | story | planning/archive/2026-12-issue-551-closure-line-rule/README.md | “lands #546 under the owner's gate answers (1a, one level; 2a, the variants base in warn mode over its focal groups)” |  |
| L338.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body (batch 25 and #510's fourth box) |
| L338.2 | owed | done | Drop `zz551_closure`. | the owner dropped the zz schemas |
| L338.3 | story | planning/archive/2026-12-issue-551-closure-line-rule/README.md | “lands #546 under the owner's gate answers (1a, one level; 2a, the variants base in warn mode over its focal groups)” |  |
| L338.4 | story | data-raw/logs/closure_line_546/README.md | “3 of those touching none of the 124 `working_<wsg>` schemas this database held” |  |
| L338.4 | log | data-raw/logs/closure_line_546/README.md | “so the run shows a check that passes (NECL) and one recorded as an override (BELA)” |  |
| L338.5 | kept-at | data-raw/study_area_finish.sh | “the per-job directory is deleted once the recompute passes, before this report” |  |
| L338.6 | kept-at | R/lnk_stamp.R | “so the run's own outputs are excluded and nothing else is” |  |

## L349: Status (2026-11-30) — a study-area run refuses before spend when it leaves out a group its recompute reads; runs drop their working schemas (#531)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L349.1 | kept-at | RUNBOOK.md | “runs the post-condition's own check, in warn mode, on each run group against the schema as it stands, and keeps what the run cannot supply” |  |
| L349.1 | kept-at | R/lnk_compare_mapping_code.R | “the error is classed `lnk_compare_no_shared_species`” |  |
| L349.1 | kept-at | RUNBOOK.md | “`LNK_KEEP_WORKING=1` (`study_area_run.sh --keep-working`, on both legs and named in the decisions block) keeps it” |  |
| L349.1 | kept-at | RUNBOOK.md | “Applied transitively the line rule reaches 192 to 196 of 241 groups” |  |
| L349.1 | story | NEWS.md | “**`study_area_run.sh` asks this before spend**, in both bucket modes and under `--preflight-only`” |  |
| L349.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L349.2 | owed | done | The scheduled job behind #527 runs a list that holds its line-rule groups. | #527 is closed, and scheduled runs of all 241 groups have exported since (0.107.1, 0.115.3, 0.127.0) |
| L349.2 | owed | machine note | One machine's scratch. |  |
| L349.3 | story | NEWS.md | “**`study_area_run.sh` asks this before spend**, in both bucket modes and under `--preflight-only`” |  |
| L349.4 | kept-at | research/study_area_run.md | “every grayling-only and rainbow-trout-only group under `default` reads 192 or more, most coastal groups none” |  |
| L349.4 | log | data-raw/logs/study_area_531/README.md | “KITL and TSAY are closed under the line rule (each reads only the other)” |  |
| L349.5 | stale | RUNBOOK.md | “downgrades *only* vintage and parity, and only with a written justification” | the driver's vintage gate can be passed with `--preflight-note`, so "no bypass" is wrong; only an unconditional skip does not exist |
| L349.5 | kept-at | RUNBOOK.md | “a different ETag is **stale whatever its age**” |  |
| L349.6 | moved-to | RUNBOOK.md | The check returns `pass` before it reads that reason |  |

## L360: Status (2026-11-29) — vocabulary rows name their release `next`; six presence cells kept; kokanee held (#534)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L360.1 | kept-at | R/lnk_vocabulary.R | “A row added or retired on a branch names the release it ships in as `next`: the merge cuts the version, and the release writes it into every `next`” |  |
| L360.1 | kept-at | research/species_presence.md | “so CRYL, one 1985 lake record, stays absent; UFRT is the lower Liard and TUTR the Yukon, outside the range” |  |
| L360.1 | stale | CLAUDE@base | “`species_modelled.csv` pauses nothing, no tracker row pending” | kokanee came back in #553; no review row is pending |
| L360.2 | owed | #725 | Declare the vocabulary fill in a tracked `.claude/release_hook`, so the release skill runs it instead of the merging session by hand. | the release skill reads that file since its own issue closed, and this repo has none (`git ls-files .claude`) |
| L360.2 | kept-at | data-raw/vocabulary_version_fill.R | “this fill runs at the release, in the release tree, once DESCRIPTION and NEWS.md carry the new version and before the release commit” |  |
| L360.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L360.2 | owed | done | Build a link-owned observations table (#542). | #542 closed, shipped in #552; the Duncan row landed in #572 |
| L360.3 | story | NEWS.md | “The merge cuts the version, so a token added or retired on a branch carries `next` in `introduced` or `retired`” |  |
| L360.4 | kept-at | research/species_presence.md | “the generalized layer reads them exotic over all 35 BC Liard groups, and bcfishpass's copy marks RB present in 15” |  |
| L360.4 | kept-at | research/species_presence.md | “neither range layer is independent of the records” |  |
| L360.5 | kept-at | research/species_presence.md | “McPhail (2007) is not in the library” |  |
| L360.5 | log | data-raw/logs/presence_literature_590/README.md | “Its distribution tables lost their cells in OCR.” |  |
| L360.6 | log | data-raw/logs/presence_literature_590/ranges_eleven.R | “bcdata translates the filter's calls, so its values come from variables.” |  |

## L371: Status (2026-11-29) — fresh 0.57.0: reservoirs in `lake_rearing`; YAML read as UTF-8 (#533)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L371.1 | kept-at | RUNBOOK.md | “(`lake_rearing` gained reservoir lines and nothing else persisted moved, `data-raw/logs/fresh_pin_511/`)” |  |
| L371.1 | kept-at | R/lnk_rollup_wsg.R | “since fresh 0.57.0 its `lake_rearing` bucket reads both too, with the rule's `lake_ha_min` on each (link#511)” |  |
| L371.1 | kept-at | R/utils.R | “Every YAML read in `R/` goes through here; `test-yaml_locale.R` refuses a bare one.” |  |
| L371.1 | stale | RUNBOOK.md | “It was v0.57.0 from the release that closed #511” | the pin has moved on since |
| L371.1 | story | NEWS.md | “told apart by `log.fresh_version` and `fresh_sha`” |  |
| L371.2 | owed | #510 | Install fresh at link's `DESCRIPTION` pin in each host's shared library and re-prep. | already in body (first box; the version named here is superseded) |
| L371.2 | owed | #502 | Run the pre-run gate, then re-model every group at the current fresh. | already in body |
| L371.3 | story | NEWS.md | “told apart by `log.fresh_version` and `fresh_sha`” |  |
| L371.4 | kept-at | R/utils.R | “under `LC_CTYPE=C` a file holding a non-ASCII byte (the bundles' rules and manifests hold em-dashes) reads as NULL or a truncated list, with only a” |  |
| L371.4 | story | planning/archive/2026-11-issue-533-fresh-0-57-0/README.md | “Six bundles failed to load, and `default_rearbreaks` loaded with no species and no error.” |  |
| L371.4 | story | planning/archive/2026-11-issue-533-fresh-0-57-0/task_plan.md | “**`data-raw/` YAML reads stay out of the locale fix.**” |  |
| L371.5 | moved-to | RUNBOOK.md | **Build the rules under a UTF-8 locale.** |  |
| L371.6 | kept-at | R/lnk_discharge.R | “That reset is why this does not call `fresh::frs_col_join()`, which adds a column and updates only the rows it matches” |  |
| L371.7 | log | data-raw/logs/fresh_pin_511/README.md | “the only SK group with a reservoir that large on its stream lines is OKAN (231 ha), left out for its stall history” |  |
| L371.7 | log | data-raw/logs/fresh_pin_511/README.md | “NARC holds the largest reservoir on any FWA stream line in the province (235.6 ha; OKAN's 231.0 is next)” |  |
| L371.7 | log | data-raw/logs/fresh_pin_511/README.md | “because CH has no access on any of its 17 segments (`access_ch = 0`), so the gate settles it FALSE” |  |
| L371.8 | story | planning/archive/2026-11-issue-533-fresh-0-57-0/review-round3.md | “fresh refuses empty keys and reversed or non-finite ranges for every species in a file” |  |
| L371.8 | kept-at | data-raw/pretest/lake_vertices.sql | “200 ha is the floor of sockeye's and kokanee's lake rule in every bundle” |  |

## L384: Status (2026-11-29) — where link placed each PSCIS assessment is persisted (#532, #529)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L384.1 | kept-at | RUNBOOK.md | “copies the group's rows into `<schema>.pscis` (`cols_pscis`; key `stream_crossing_id, watershed_group_code`)” |  |
| L384.1 | kept-at | R/lnk_pipeline_pscis_build.R | “`snap` for a row the pick placed (every column of `pscis_streams_150m`), `xref` for a row Step 5 placed from the xref CSV” |  |
| L384.1 | kept-at | data-raw/study_area_verify.sql | “every PSCIS barrier has a placement row (`id_barrier` is the raw stream_crossing_id), at the barrier's line, blue line and measure, and no assessment” |  |
| L384.1 | story | planning/archive/2026-11-issue-532-pscis-persist/README.md | “no `run_uid`, no geometry, not in the export: the owner's answers at the plan gate, 2026-11-29” |  |
| L384.2 | owed | done | Tag the release 0.96.0, the verify's default `pscis_from`. | NEWS.md holds "link 0.96.0" |
| L384.2 | owed | #502 | Run the pre-run gate, then the provincial run that fills `<schema>.pscis` for every group of the dispatcher's schemas. | already in body for the gate and the runs; the table is not named (add) |
| L384.2 | kept-at | RUNBOOK.md | “consolidate outside a driver run.” |  |
| L384.2 | owed | for knowledge | Tell the PSCIS gradient check that it can read `<schema>.pscis` after the provincial run. | the owner's word; waits on #502 |
| L384.2 | owed | done | Drop `zz529_main` and `zz529_branch`. | the owner dropped the zz schemas |
| L384.2 | owed | machine note | One machine's scratch. |  |
| L384.3 | story | planning/archive/2026-11-issue-532-pscis-persist/README.md | “no `run_uid`, no geometry, not in the export: the owner's answers at the plan gate, 2026-11-29” |  |
| L384.4 | kept-at | RUNBOOK.md | “an xref row places an assessment by its modelled crossing's or line's group (BELA 203322 is placed in ATNA” |  |
| L384.4 | kept-at | RUNBOOK.md | “A CSV row places an assessment only when its modelled crossing or line is in the group being built and exists on the host, and the assessment is in” |  |
| L384.4 | story | planning/archive/2026-11-issue-532-pscis-persist/review-round5.md | “QUES 17103605, 17103760 not in PSCIS” |  |
| L384.5 | kept-at | RUNBOOK.md | “is built from that row, so the two agree on line and measure” |  |
| L384.5 | kept-at | RUNBOOK.md | “for every placed assessment, barrier or not” |  |
| L384.6 | kept-at | R/lnk_pipeline_pscis_build.R | “which leaves both scores NULL (link#529)” |  |
| L384.6 | log | data-raw/logs/pscis_persist_529/README.md | “(`pscis_summary.csv`: ATNA 2 snap / 2 xref, ADMS 69 / 0, BULK 102 / 1,462)” |  |

## L395: Status (2026-11-27) — the mapping code's barrier token is rules; persist and compare families renamed (#477, 0.95.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L395.1 | kept-at | RUNBOOK.md | “**The barrier token is rules, not code (link#197).**” |  |
| L395.1 | kept-at | RUNBOOK.md | “read it through `cfg` (#512); a bundle with no `residence` column, or a call with no `cfg`, keeps the sets coded before” |  |
| L395.1 | kept-at | R/lnk_pipeline_run.R | “drop the `<schema>` working schema at the end, and on an error after the schema is set up too (link#159)” |  |
| L395.1 | kept-at | RUNBOOK.md | “adds a missing species' `streams_access` / `streams_mapping_code` columns” |  |
| L395.1 | story | planning/archive/2026-11-issue-477-mapping-codes-persist-api/README.md | “`lnk_compare_wsg()` → `lnk_compare_run()` with no shims and the v0.41.0 aliases removed” |  |
| L395.1 | story | NEWS.md | “No persisted mapping code moves: eight groups' codes rebuilt before and after digest identical” |  |
| L395.2 | owed | #502 | Run the pre-run gate, then the re-model that settles the moved `config_hash`. | already in body |
| L395.2 | kept-at | RUNBOOK.md | “Run it once at a quiet time before a run that adds a species: the add takes an ACCESS EXCLUSIVE lock.” |  |
| L395.2 | owed | done | Hosts and jobs calling the old function names move to the new ones. | the scheduled runs have exported at 0.107.1, 0.115.3 and 0.127.0, all after the renames |
| L395.3 | story | planning/archive/2026-11-issue-477-mapping-codes-persist-api/README.md | “`lnk_compare_wsg()` → `lnk_compare_run()` with no shims and the v0.41.0 aliases removed” |  |
| L395.4 | story | planning/archive/2026-11-issue-477-mapping-codes-persist-api/README.md | “The shipped rules equal the 0.94.0 chains on all 32 alias combinations and on a 3^6 raw-column grid” |  |
| L395.4 | kept-at | RUNBOOK.md | “The shipped rules reproduce the 0.94.0 chains on every alias and raw-column combination (`test-lnk_mapping_code_rules.R`)” |  |
| L395.5 | moved-to | tests/testthat/test-lnk_pipeline_run.R | Not do.call(with_mocked_bindings, list(..., code = f())): building that list |  |
| L395.6 | kept-at | R/lnk_pipeline_run.R | “so an error before it (the vocabulary refusal, the parent judge) drops nothing this call did not build; independent of `log`” |  |
| L395.7 | kept-at | RUNBOOK.md | “models each group in `working_<wsg>` and passes `cleanup_working = FALSE`” |  |

## L407: Status (2026-11-26) — dictionaries render and validate; residence from `dimensions.csv`; fresh syncs the sample; order-1 declined (#476, 0.94.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L407.1 | kept-at | RUNBOOK.md | “`residence`, and `rear_no_fw = yes` for spawn-only (#189) → `.lnk_species_residence()`” |  |
| L407.1 | kept-at | RUNBOOK.md | “nothing a run reads; fresh's weekly `sync-link-rules` workflow opens one `rules-sync` PR when link main's differs from fresh's copy” |  |
| L407.1 | kept-at | research/habitat_rearing_rules.md | “Every order-1 band is underpowered, so **`default` declines the exception** (owner, 2026-11-23; the `bcfishpass` bundle keeps it)” |  |
| L407.1 | story | planning/archive/2026-11-issue-476-rules-builder-dimensions/README.md | “The config column dictionaries render as `inst/extdata/configs/README.md` and `lnk_rules_build(strict =)` checks columns against them (#75).” |  |
| L407.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L407.2 | owed | done | Allow GitHub Actions to create pull requests in fresh, and merge fresh#332. | the repo setting reads can_approve_pull_request_reviews true; fresh PR 332 merged 2026-12-01 |
| L407.2 | owed | done | fresh releases the synced sample. | fresh PR 348 merged, and fresh has released past it |
| L407.2 | owed | machine note | One machine's scratch. |  |
| L407.3 | story | planning/archive/2026-11-issue-476-rules-builder-dimensions/README.md | “The config column dictionaries render as `inst/extdata/configs/README.md` and `lnk_rules_build(strict =)` checks columns against them (#75).” |  |
| L407.4 | kept-at | data-raw/habitat_variants_build.R | “a group with no row reads as a build that walked no pair” |  |
| L407.4 | story | data-raw/logs/order1_327/README.md | “**The first score refused every variant** (`score.log` holds the second)” |  |
| L407.5 | kept-at | research/habitat_rearing_rules.md | “it is small: at most 0.6 % of a species' rearing in any group” |  |
| L407.5 | kept-at | research/habitat_rearing_rules.md | “It adds nothing in FINA or PCEA, where #324 found bcfishpass's exception moved BT on the `bcfishpass` config” |  |
| L407.6 | kept-at | research/habitat_rearing_rules.md | “the 2021b memo has no stored file” |  |
| L407.7 | story | data-raw/logs/order1_327/README.md | “KLUM took 363 min and FRCN 200 (`build.log`). Not investigated here; the stall pattern of #487.” |  |
| L407.8 | kept-at | data-raw/build_rules.R | “Commit a rules.yaml only where its body moved: the `# Generated:` date changes on every run.” |  |

## L420: Status (2026-11-24, later) — one holder per barrier position; several lift rules per species; barrier rules as config (#479, 0.93.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L420.1 | kept-at | RUNBOOK.md | “**One holder per position, and controls by position (link#386).**” |  |
| L420.1 | kept-at | RUNBOOK.md | “writes an override or evidence row only beside a natural barrier the group holds within 1 m” |  |
| L420.1 | kept-at | research/barrier_rules.md | “reads each species' `parameters_fresh.csv` row as rule `own` and a bundle's `parameters_barrier_lifts.csv` as further rules” |  |
| L420.1 | kept-at | RUNBOOK.md | “every rule a crossing matches, sorted in `C` order and joined with `;`, NULL when none (`.lnk_barrier_rules_apply()`, `R/lnk_barrier_rules.R`)” |  |
| L420.1 | stale | tests/testthat/test-lnk_vocabulary.R | “cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-parent-2"” | the acc tokens named have moved from acc-v8 to acc-v11; the cut tokens and grad-parent-2 still stand |
| L420.1 | story | NEWS.md | “`default_minimal` to `cut-min-2 acc-v8`, `bcfishpass` to `cut-full-ssf-all-4 acc-bcfp-6`” |  |
| L420.2 | owed | #502 | Run the pre-run gate and re-model every group at the moved tokens. | already in body |
| L420.2 | owed | #510 | Run `lnk_persist_init()` once per host on each persist schema at a quiet time, which also migrates the evidence table's key, before any consolidate into it. | already in body for the call; its box names only the near-river rewrite (add the evidence key) |
| L420.2 | owed | #377 | Move the recompute scheduler from the line rule to the owner rule once every group of the schema is built at 0.93.0 or later. | add; RUNBOOK §8d and research/barrier_rules.md say it waits for the provincial run |
| L420.2 | owed | done | File the issue that replaces #201 and #83. | #678, filed 2026-12-25, in move 25 (#537) |
| L420.2 | owed | done | Narrow #341's body to what stays open. | #341 closed 2026-12-01 by move 23 |
| L420.2 | owed | done | Adopt or reject the second BT lift rule (#520). | adopted in move 23 (#535), `parameters_barrier_lifts.csv` |
| L420.2 | owed | machine note | One machine's scratch. |  |
| L420.3 | story | NEWS.md | “`default_minimal` to `cut-min-2 acc-v8`, `bcfishpass` to `cut-full-ssf-all-4 acc-bcfp-6`” |  |
| L420.4 | kept-at | research/barrier_rules.md | “259 lines touch more than one group, and every gradient position on them was held by every built group scanning them: 1,224 positions” |  |
| L420.4 | kept-at | research/barrier_rules.md | “No two copies differed in subtype or species list. One position was missing from its owner” |  |
| L420.5 | kept-at | research/barrier_rules.md | “no natural barrier sits within 1 m of any, because fresh's `falls.csv` already leaves those falls out” |  |
| L420.6 | kept-at | research/barrier_rules.md | “no segment, access or habitat value moved, no lift lost” |  |
| L420.6 | log | data-raw/logs/barrier_copies_386/README.md | “under both bundles every persisted model table (15 under `bcfishpass`, 18 under `default`) digests equal in all 11 groups” |  |
| L420.7 | kept-at | tests/testthat/test-lnk_log.R | “no column a log snapshot table is built from is a reserved word (#341, DB)” |  |
| L420.8 | moved-to | RUNBOOK.md | **A scratch copy of `barriers` needs the persisted table's indexes** |  |
| L420.9 | log | data-raw/logs/barrier_copies_386/README.md | “so its recompute's downstream post-condition fails after the recompute commits” |  |
| L420.9 | log | data-raw/logs/minimal_breaks_415/README.md | “That check runs after the work commits, and a scratch schema holds no groups below the ones built.” |  |
| L420.10 | kept-at | research/barrier_rules.md | “BULK's PSCIS crossings go from barrier to not on 779 of 1,564” |  |
| L420.10 | log | data-raw/logs/barrier_rules_341/README.md | “the province's result reads more than outlet drop and slope” |  |

## L435: Status (2026-11-24) — crossings snap by one rule; habitat upstream of each crossing over the network (#478, 0.92.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L435.1 | kept-at | RUNBOOK.md | “so placeholder (`999.*`) streams are never candidates” |  |
| L435.1 | kept-at | RUNBOOK.md | “first a candidate whose snapped point is not its segment's upstream end, then the higher raw segment start, then the lower `linear_feature_id`” |  |
| L435.1 | kept-at | R/lnk_aggregate.R | “so a segment counts when it starts at or above the crossing (within 1 m) on the crossing's own stream, or lies on a stream that joins above it” |  |
| L435.1 | story | NEWS.md | “retire for `cut-full-top-4` and `cut-full-ssf-all-3` (same specs; the specs cannot see the snap rule)” |  |
| L435.2 | owed | #502 | Run the pre-run gate and re-model every persisted group of `fresh_default` and `fresh` at the moved tokens. | already in body for `default`; the `fresh` schema (the `bcfishpass` config) is not named there (add) |
| L435.2 | owed | done | Re-model the groups holding a moved crossing under `default`. | overtaken: every group has been modelled under `default` with this rule by the published cloud runs since 0.107.1; the before-and-after compare was never made (research/crossing_snap.md still says owed) |
| L435.2 | owed | #510 | Run `query_habitat_thresholds_mad.R`'s two reruns with exact sums (#356) once a host's `fresh_default` has `streams_near_river.linear_feature_id`. | add; its second box is what adds the column |
| L435.2 | owed | for fwapg | Apply the measure fixes of fwapg#41 to a shared database, so the head-measure live tests stop skipping. | nothing to do in link: `test-lnk_fwapg_gate.R` runs them once the functions are there |
| L435.2 | owed | done | #341 reads the per-crossing table. | #341 closed by the owner's choice of the province's result |
| L435.3 | story | NEWS.md | “retire for `cut-full-top-4` and `cut-full-ssf-all-3` (same specs; the specs cannot see the snap rule)” |  |
| L435.4 | kept-at | research/crossing_snap.md | “17,657 segments (7,892 km) of the lower Fraser counted as upstream of it” |  |
| L435.4 | kept-at | RUNBOOK.md | “Across two streams fwapg's "higher measure" means nothing” |  |
| L435.5 | kept-at | R/lnk_aggregate.R | “stream are each upstream of the other under that test, so the higher measure (then the higher id) is taken as the upstream one” |  |
| L435.6 | stale | RUNBOOK.md | “`frs_aggregate()` places each point on one segment itself (fresh 0.57.2), so `lnk_aggregate()` no longer restricts the walk to its own pick” | says itself that it is superseded (#564) |
| L435.6 | kept-at | R/lnk_aggregate.R | “Since fresh 0.57.2 frs_aggregate() places each point on one segment itself, by this same rule (#564)” |  |
| L435.7 | kept-at | research/crossing_snap.md | “PSCIS 63445's fifth candidate is an exact tie between two streams at 91.7 m; the old order took the lower id, fresh's takes the higher start, so the” |  |
| L435.8 | kept-at | RUNBOOK.md | “does NOT cancel its Postgres query — the backend orphans.” |  |
| L435.8 | moved-to | RUNBOOK.md | **Build one group once at a time on one database.** |  |

## L447: Status (2026-11-23) — rainbow trout back in `default`; steelhead records count as RB; the presence review's last rows outside KO (#501, 0.91.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L447.1 | kept-at | RUNBOOK.md | “A steelhead record (`ST`, `SST`, `WST`) counts as rainbow trout where RB is marked present; a rainbow trout record never counts as steelhead” |  |
| L447.1 | stale | CLAUDE@base | “KO in 129 groups, `species_modelled.csv` pauses nothing, no tracker row pending” | kokanee came back in #553, so it is no longer paused and its 138 rows are decided |
| L447.1 | stale | tests/testthat/test-lnk_vocabulary.R | “c(cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-parent-2", flow = "q-fwapg")” | the tokens named have been replaced |
| L447.1 | story | planning/archive/2026-11-issue-501-rainbow-trout-presence-review/README.md | “BT added in nine groups, DV back in VICT, RB removed in LPRO and UPET, four cells kept absent, six native-range cells sent to #515.” |  |
| L447.2 | owed | #502 | Re-model `default` and `default_minimal` province-wide after the pre-run gate, then rebuild `streams_parent`. | already in body |
| L447.2 | owed | #490 | Name the current tokens in #490's steps (`cut-full-top-5 acc-v11`, `cut-min-2`, `grad-parent-2`). | add: its body stops at `cut-full-top-4 acc-v7` |
| L447.2 | owed | for knowledge | Say on knowledge#148 that rainbow trout is modelled again and that steelhead records count for it. | drafted in the release's PR body; knowledge#148 is still open, not checked whether the note was posted |
| L447.2 | owed | machine note | One machine's scratch. |  |
| L447.3 | story | planning/archive/2026-11-issue-501-rainbow-trout-presence-review/README.md | “BT added in nine groups, DV back in VICT, RB removed in LPRO and UPET, four cells kept absent, six native-range cells sent to #515.” |  |
| L447.4 | kept-at | RUNBOOK.md | “Readers key on the record and the species it reads as” |  |
| L447.5 | kept-at | RUNBOOK.md | “a steelhead record takes RB's date floor (none), so undated and pre-1990 ones cut and set RB's code 2; a lift still needs a dated record (§5)” |  |
| L447.6 | log | data-raw/logs/rb_return_501/README.md | “LKEL 9 → 14, 6 of them resting on steelhead records” |  |
| L447.6 | log | data-raw/logs/kokanee_return_516/README.md | “a paused species' lifts are still built (RUNBOOK §7, "Pausing a species")” |  |
| L447.7 | log | data-raw/logs/rb_st_497/README.md | “"Reachable" is geometry only: it ignores dams and whether steelhead live in the drainage” |  |
| L447.8 | kept-at | RUNBOOK.md | “a group with CT or DV marked and no RB cell breaks its streams at RB's barriers (`ct_dv_rb`), while the record rule reads the cell as written” |  |
| L447.8 | kept-at | research/species_presence.md | “LPRO's DV cell still makes RB present there for breaks through the `ct_dv_rb` presence group.” |  |
| L447.9 | kept-at | RUNBOOK.md | “Under `default` there are none since RB is modelled again (#501)” |  |

## L460: Status (2026-11-23) — fresh 0.56.0; fresh's four internals pinned by ordered signature (#507, 0.90.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L460.1 | stale | RUNBOOK.md | “is empty, and its guards stay” | since fresh 0.62.0 (#654) link calls only fresh's exports; the four internals are no longer reached, and the pin is past 0.56.0 |
| L460.1 | kept-at | RUNBOOK.md | “finds every `getFromNamespace()` call on fresh in link's namespace and requires the set to equal the list” |  |
| L460.1 | story | NEWS.md | “**link pins fresh 0.56.0, and its pre-flight pins the four fresh internals it calls by their ordered arguments**” |  |
| L460.2 | owed | #510 | Install fresh at link's pin on each host and re-prep. | already in body, at the current pin |
| L460.2 | owed | #502 | Run the full pre-run gate at main before the next provincial run. | already in body |
| L460.2 | owed | done | Give fresh#329 link's ordered list of internals. | fresh#329 closed 2026-12-04, and link reaches no internal now |
| L460.2 | owed | done | Move the pin to fresh 0.57.0. | move 21 (#533), and later pins since |
| L460.3 | story | NEWS.md | “**link pins fresh 0.56.0, and its pre-flight pins the four fresh internals it calls by their ordered arguments**” |  |
| L460.4 | stale | RUNBOOK.md | “**link calls fresh's exports alone (link#654).**” | the four internals are not called any more |
| L460.5 | story | planning/archive/2026-11-issue-507-fresh-internals-pinned/findings.md | “A mocked namespace cannot stand in for fresh inside `lnk_preflight_fresh()`” |  |
| L460.6 | kept-at | R/lnk_preflight_fresh.R | “The `:::` head is built with call(), since a literal one reads to R CMD check as a `:::` call on utils.” |  |
| L460.7 | kept-at | R/lnk_preflight_fresh.R | “reaches an internal, fresh:::.frs_rule_to_sql, off the run path and outside the namespace walk below” |  |

## L472: Status (2026-11-23) — drivers need an explicit config; a standalone run is labelled; the legacy `wsgs_*` path is retired (#475, 0.89.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L472.1 | kept-at | RUNBOOK.md | “Every driver also refuses to run without an explicit config, and the three that write persist tables” |  |
| L472.1 | kept-at | RUNBOOK.md | “Its `run_uid` stays NULL: that column means one dispatch across hosts, and PUBLISH keeps refusing a build without one unless `LNK_PUBLISH_ALLOW`” |  |
| L472.1 | kept-at | tests/testthat/test-driver_config.R | “the source-tests job in .github/workflows/R-CMD-check.yaml does so in CI” |  |
| L472.1 | story | planning/archive/2026-11-issue-475-drivers-config-label-legacy/README.md | “Backlog move 7 landed as 0.89.0: every `data-raw/` driver refuses to run without an explicit config (#278)” |  |
| L472.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L472.2 | owed | done | Hosts and jobs calling a retired script move to `study_area_run.sh --config=`. | the scheduled runs exported at 0.107.1 and later, where the retired scripts do not exist |
| L472.3 | story | planning/archive/2026-11-issue-475-drivers-config-label-legacy/README.md | “Backlog move 7 landed as 0.89.0: every `data-raw/` driver refuses to run without an explicit config (#278)” |  |
| L472.4 | kept-at | tests/testthat/test-driver_config.R | “Mutate only the shell drivers that way: a mutant R driver that accepts a config connects to the local fwapg and models for real.” |  |
| L472.5 | kept-at | data-raw/state_clean.sh | “(bash >= 5: it uses associative arrays)” |  |
| L472.6 | kept-at | data-raw/README.md | “keep their names because research files, archive records, `R/`, tests and the weekly workflow cite them by path” |  |

## L483: Status (2026-11-23) — `cabd.dams` loads in one layout on every host; PUBLISH runs on a pool (#499, 0.88.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L483.1 | kept-at | RUNBOOK.md | “the API goes into `cabd.dams_load`, and `cabd.dams` is rebuilt from it as `ogc_fid, geom`” |  |
| L483.1 | kept-at | RUNBOOK.md | “goes on one PSOCK pool of `LNK_PUBLISH_JOBS` processes (default 8, 1 to 64;” |  |
| L483.1 | story | NEWS.md | “an unchanged per-group part's version comes from one `list-object-versions` per per-group directory; every result is checked before the manifest goes” |  |
| L483.2 | owed | #510 | The steps below. | heading only; each step has its own row (L483.3 to L483.7) |
| L483.3 | owed | #510 | Run `snapshot_bcfp.sh --force` on every host before the next multi-host run. | already in body |
| L483.3 | kept-at | RUNBOOK.md | “A host loaded before 0.88.0 holds whichever layout its first load gave it until its next `snapshot_bcfp.sh --force`.” |  |
| L483.4 | owed | another repository | A step for a repository that is not public. |  |
| L483.5 | owed | #510 | Record a real PUBLISH's minutes on a cloud host against #488's 53.5. | already in body; three publishes have happened since, so read the time from the latest one's log |
| L483.6 | owed | another repository | A step for a repository that is not public. |  |
| L483.7 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L483.7 | story | planning/archive/2026-11-issue-499-primitive-tables-publish-pool/review-round3.md | “the pre-run gate is not voided: `DESCRIPTION` and `R/lnk_publish.R` map `none`” |  |
| L483.8 | story | NEWS.md | “an unchanged per-group part's version comes from one `list-object-versions` per per-group directory; every result is checked before the manifest goes” |  |
| L483.9 | kept-at | RUNBOOK.md | “lays its table out `geom` last; every later load puts it second, with or without `OGR_TRUNCATE`” |  |
| L483.9 | kept-at | tests/testthat/test-snapshot_bcfp_lib.R | “In a database GDAL has loaded into before, its own layout is geom second, so the old call passes this test too” |  |
| L483.10 | kept-at | RUNBOOK.md | “ogr2ogr's own drop under `-overwrite` takes a view over the table with it silently, and a plain `DROP` fails the snapshot instead” |  |
| L483.11 | log | data-raw/logs/publish_parallel_488/README.md | “here a call is about 0.55 s, 60 % of it start-up” |  |
| L483.11 | log | data-raw/logs/publish_parallel_488/README.md | “the pool makes a full publish **8.9 times faster**.” |  |
| L483.12 | kept-at | R/lnk_publish.R | “Uses base R only, because a PSOCK worker is a fresh R session with no link loaded: `.lnk_publish_run()` sends it with a global environment.” |  |
| L483.13 | kept-at | tests/testthat/fixtures/publish_488/aws | “concurrent puts update one file: held under a lock” |  |

## L501: Status (2026-11-23) — fresh 0.55.1; the near-river table keeps fresh's key; one connection resolver (#481, 0.87.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L501.1 | kept-at | RUNBOOK.md | “adds it to a table made before it and fills it from `<schema>.streams` on the segment key, in one transaction, once” |  |
| L501.1 | kept-at | RUNBOOK.md | “refuses a table without the column or with a NULL in a scored group” |  |
| L501.1 | kept-at | R/lnk_db_conn.R | “The two groups of variables are never mixed.” |  |
| L501.1 | story | planning/archive/2026-11-issue-481-fresh-pin/progress.md | “36 table-group digests identical over the old columns, tokens unchanged” |  |
| L501.2 | owed | #510 | Install fresh at link's pin on each host, run `lnk_persist_init()` once on the three persist schemas at a quiet time, and rebuild the variants bases with `--step=base`. | already in body (three boxes) |
| L501.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L501.2 | owed | unfiled draft | File on fresh that its deprecation message fires with every argument given. | link works around it (`lnk_db_conn()` unsets the variables for such a call); no fresh issue found by search |
| L501.3 | story | planning/archive/2026-11-issue-481-fresh-pin/progress.md | “36 table-group digests identical over the old columns, tokens unchanged” |  |
| L501.4 | log | data-raw/logs/fresh_pin_481/README.md | “.Renviron` sets it and wins; the first attempt at the proof read nothing for that reason” |  |
| L501.4 | kept-at | RUNBOOK.md | “.Renviron` after the” |  |
| L501.5 | story | data-raw/logs/fresh_pin_481/README.md | “19 fresh files, `frs_db_conn.R` new among them now that `lnk_db_conn()` delegates to it (#288)” |  |
| L501.6 | kept-at | RUNBOOK.md | “**`public.wsg_outlet` is gone as a concept** (#227).” |  |
| L501.6 | kept-at | tests/testthat/test-lnk_wsg_resolve.R | “on one that holds what closure mode reads: the whse_basemapping.fwa_downstream() routine frs_wsg_drainage() calls” |  |
| L501.7 | moved-to | RUNBOOK.md | **Compare two fresh versions from scratch libraries, never by reinstalling the shared one.** |  |

## L513: Status (2026-11-18) — default's presence table is bcfishpass's copy plus an overlay; link's own exclusions; presence groups in the bundle (#472, 0.86.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L513.1 | kept-at | RUNBOOK.md | “`default`'s presence table became the copy at link#431: its 122 departures (the #402 review's decisions, LARL GR) and the `ko` column are overlay rows” |  |
| L513.1 | kept-at | inst/extdata/configs/default/config.yaml | “records bcfishpass's copy above does not list, same columns; .lnk_observation_exclusion_keys() reads both (#436)” |  |
| L513.1 | kept-at | inst/extdata/configs/default/README.md | “where one member is present in a group, `lnk_presence()` makes every member present, which decides only where streams break” |  |
| L513.1 | stale | CLAUDE@base | “`acc-v11` (`next`) replaces `acc-v10` for the seven `default`-family bundles” | the tokens named have moved; the exclusions and groups have not |
| L513.2 | owed | #502 | Run the pre-run gate, and re-model GUIC and the groups reading its records with the rest. | already in body for the gate and the full re-model |
| L513.2 | owed | done | Decide #402's pending rows. | #402 closed; no tracker row is pending |
| L513.2 | owed | unfiled draft | Offer the three excluded records to bcfishpass. | NewGraphEnvironment/bcfishpass#18, open; posting is the owner's word |
| L513.2 | owed | #487 | File the fix for the near-river stall once its plan is seen. | already in body ("the next step is `auto_explain`") |
| L513.3 | story | planning/archive/2026-11-issue-472-presence-overlay/README.md | “One release, 0.86.0, covering #431, #436 and #292, with #402's decisions written as overlay rows.” |  |
| L513.4 | log | data-raw/logs/presence_overlay_431/README.md | “presence tables digest identical before and after in their key and species columns” |  |
| L513.5 | kept-at | R/lnk_presence.R | “lnk_presence() takes, in file order (the order reaches the acc spec)” |  |
| L513.6 | kept-at | RUNBOOK.md | “so if upstream later flips such a cell the sync reports only the `acc` review: read the tracker for link's decision before taking it” |  |
| L513.7 | kept-at | R/lnk_pipeline_prepare.R | “Bound as text because the copy's empty columns read as logical.” |  |
| L513.8 | moved-to | data-raw/README.md | after editing one data file, write that file's checksum by hand |  |

## L526: Status (2026-11-16) — one rule for which fish records count; each lift published with its records (#470, 0.84.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L526.1 | kept-at | RUNBOOK.md | “One rule decides which bcfishobs records a build reads, as which species, wherever records are read” |  |
| L526.1 | kept-at | RUNBOOK.md | “and alias codes that are no species column, at the `province` scope” |  |
| L526.1 | kept-at | inst/extdata/configs/default/config.yaml | “lift_floor — each species' lift floor (parameters_fresh.csv observation_date_min)” |  |
| L526.1 | kept-at | RUNBOOK.md | “The pipeline persists it as `<persist>.barrier_override_evidence`, per group like `barrier_overrides`” |  |
| L526.1 | stale | CLAUDE@base | “Tokens: `default`, `default_tuned`, `default_parent` `cut-full-top-5 acc-v8`” | the tokens named here were replaced, then again |
| L526.1 | story | planning/archive/2026-11-issue-470-record-rule-lift-evidence/README.md | “#236 is narrowed to multi-rule lifts and left open.” |  |
| L526.2 | owed | #502 | Run the pre-run gate and re-model every group of `fresh_default` and `fresh`. | already in body for `default`; `fresh` (the `bcfishpass` config) is not named there (add) |
| L526.2 | owed | #725 | Decide whether the habitat export should carry `barrier_override_evidence`, and add it or drop the idea. | never done: `.lnk_export_group_tables()` holds `barriers` and `barrier_overrides` only, #473 closed without it, and knowledge#178 closed on other work; no open issue names it |
| L526.2 | owed | #418 | Run cases 6j to 6l of `study_area_verify_negative.sh` end to end against a provincial run. | already in body ("is right on every case it can run") |
| L526.2 | owed | done | Fix the stale test of the habitat gate's remote leg (#493). | #493 closed |
| L526.3 | story | planning/archive/2026-11-issue-470-record-rule-lift-evidence/README.md | “#236 is narrowed to multi-rule lifts and left open.” |  |
| L526.4 | kept-at | RUNBOOK.md | “so its `species_code_remap` of the cutthroat aliases renames only records already coded `CT`” |  |
| L526.5 | kept-at | RUNBOOK.md | “a DV record in a pooled upper-Skeena group counts as BT for every barrier and segment downstream of it, in the lower Skeena too” |  |
| L526.6 | moved-to | research/observation_breaks.md | they share CT's top on a line, and so its cut |  |
| L526.7 | log | data-raw/logs/record_rule_470/README.md | “LSKE 61 → 0, KLUM 123 → 4, SQAM 160 → 13, HOMA 57 → 5” |  |
| L526.7 | story | NEWS.md | “"recorded upstream" km fall (LSKE 1,172 km across six species, KLUM 424, HOMA 366)” |  |
| L526.8 | log | data-raw/logs/record_rule_470/README.md | “The change is parity with bcfishpass's SQL; it moves no lift there.” |  |
| L526.8 | kept-at | research/species_presence.md | “added lifts only where at least two records stand above a barrier” |  |
| L526.9 | kept-at | RUNBOOK.md | “Each species' (barrier, record) pairs are built once, in a temp table the lift and its evidence both read” |  |
| L526.9 | kept-at | R/lnk_barrier_overrides.R | “natural_barriers can hold one position twice” |  |
| L526.10 | kept-at | RUNBOOK.md | “`observation_date` is a `date`, so the two read the same records” |  |
| L526.10 | kept-at | RUNBOOK.md | “a species with no floor counts every record, undated included (`default`'s WCT floor is empty since #470 for that reason; its lift still drops” |  |
| L526.11 | kept-at | RUNBOOK.md | “(`DVxBT` 6, `" RB"` 1 on 2026-11-16), count as nothing” |  |

## L542: Status (2026-11-17) — the export carries the access code from crate's contract; PUBLISH takes only nameable builds; the downstream check refuses an unloaded group (#473, 0.85.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L542.1 | story | planning/archive/2026-11-issue-473-backlog-move-5/README.md | “Backlog move 5 (#473) landed as release 0.85.0, with one phase per batch.” |  |
| L542.2 | kept-at | RUNBOOK.md | “0 blocked below, 1 accessible, 2 accessible with a fish record of the species upstream, -9 not present” |  |
| L542.3 | stale | RUNBOOK.md | “asking for 0.26.0 when the export or a reader runs, not through its `Imports:` floor” | the crate version asked for is 0.26.0 now, not 0.19.0 |
| L542.3 | kept-at | RUNBOOK.md | “**The column contract lives in crate (#333)** as `nge/habitat/fwa/v1/segment`” |  |
| L542.4 | kept-at | RUNBOOK.md | “refuses a tree with a build that has no `run_uid`, a dirty link or fresh tree (or one whose state was not recorded), or no thresholds logged at its” |  |
| L542.4 | kept-at | RUNBOOK.md | “**Each run logs a digest of its persisted streams** (`log.streams_md5`, `.lnk_streams_md5()`, written when the run finishes)” |  |
| L542.5 | kept-at | RUNBOOK.md | “**A downstream group with no FWA streams refuses (link#464).**” |  |
| L542.5 | kept-at | RUNBOOK.md | “guard snaps only the dams within 65 m of the downstream groups' `fwa_watershed_groups_poly` rows” |  |
| L542.6 | story | planning/archive/2026-11-issue-473-backlog-move-5/progress.md | “246-group sweep identical before/after on” |  |
| L542.7 | kept-at | RUNBOOK.md | “so the answer is unchanged (246 groups, both a populated and an empty persist schema, identical before and after)” |  |
| L542.8 | story | planning/archive/2026-11-issue-473-backlog-move-5/README.md | “A six-group database built with the cloud sessions' own loader” |  |
| L542.9 | kept-at | RUNBOOK.md | “HARR's 273 s becomes 8 s with no index” |  |
| L542.10 | story | planning/archive/2026-11-issue-473-backlog-move-5/progress.md | “ADMS `access` equals `streams_access` for BT, CO and CH (0 differ)” |  |
| L542.11 | kept-at | RUNBOOK.md | “loads an older tree's parts with `access` NULL and adds the column to a table loaded before it” |  |
| L542.11 | story | planning/archive/2026-11-issue-473-backlog-move-5/README.md | “A published 2026-11-14 part (CO, Skeena, 338,708 rows) loads with `access` NULL.” |  |
| L542.12 | kept-at | RUNBOOK.md | “**What the guard costs (link#461).**” |  |
| L542.13 | owed | done | The steps below. | heading only; each step has its own row (L542.14 to L542.19) |
| L542.14 | owed | done | Merge and tag crate 0.19.0 before the release. | link asks for crate 0.26.0 now (RUNBOOK §6d) |
| L542.14 | kept-at | RUNBOOK.md | “so modelling on a host with an older crate is not stopped” |  |
| L542.15 | owed | done | PUBLISH an export that carries `access` and version ids. | published 2026-12-09, 2026-12-25 and 2026-12-30 (link 0.127.0) |
| L542.16 | owed | done | Publish builds that carry `streams_md5`. | the scheduled runs since 0.107.1 log it; the dispatcher's own schemas wait on #502 |
| L542.17 | owed | another repository | A step for a repository that is not public. |  |
| L542.17 | kept-at | RUNBOOK.md | “such a reader falls back to the current object, and the md5 check then refuses it once a republish has changed it” |  |
| L542.18 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L542.19 | kept-at | RUNBOOK.md | “print the check's seconds, so a slow run names its slow step” |  |
| L542.20 | story | planning/archive/2026-11-issue-473-backlog-move-5/README.md | “Backlog move 5 (#473) landed as release 0.85.0, with one phase per batch.” |  |
| L542.21 | kept-at | RUNBOOK.md | “What reproduces it is the 65 m nearest-stream snap of all 2,593 CABD dams with no usable GiST index on `fwa_stream_networks_sp.geom`” |  |
| L542.21 | story | planning/archive/2026-11-issue-473-backlog-move-5/README.md | “fwapg's `schema.sql` creates the index, so a missing index is shown to produce the cost but not shown to be what happened there” |  |
| L542.22 | story | planning/archive/2026-11-issue-473-backlog-move-5/README.md | “One dam whose cross-referenced blue line is not loaded walks the whole table in nearest-first order: 20 s on 4.9 M rows.” |  |
| L542.23 | kept-at | R/lnk_wsg_downstream_check.R | “a group's streams lie inside its polygon, so only dams within 65 m of those polygons can matter” |  |
| L542.23 | kept-at | RUNBOOK.md | “polygon is absent it snaps every dam, as before” |  |
| L542.24 | kept-at | RUNBOOK.md | “The closure over-approximates where groups split a main stem (NECR's holds both TWAC and NARC), so the refusal can ask for a group the path only” |  |
| L542.25 | kept-at | R/lnk_db_load.R | “v1 grows only by adding columns (link#423)” |  |
| L542.25 | kept-at | R/lnk_scenario_export.R | “cannot sit beside new parts under a manifest naming the new” |  |
| L542.26 | kept-at | RUNBOOK.md | “The manifest cannot name its own version: pin it with `aws s3api list-object-versions” |  |
| L542.27 | kept-at | R/lnk_log.R | “Each row is hashed as text with its doubles as IEEE 754 bytes (`float8send()`, hex) and its geometry as hex EWKB” |  |
| L542.27 | kept-at | RUNBOOK.md | “so neither `extra_float_digits` nor the row order moves it and a consolidate's text `COPY` keeps it” |  |

## L576: Status (2026-11-15) — a stalled statement leaves samples (#487, 0.83.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L576.1 | kept-at | RUNBOOK.md | “once the backend has been `active` on one statement for more than N minutes, each check writes one line per backend” |  |
| L576.1 | kept-at | data-raw/study_area_run.sh | “minutes one modelling statement may run before a second connection starts recording, every 60 s” |  |
| L576.1 | kept-at | RUNBOOK.md | “splits them into `$LOG_DIR/<ts>_stall_<WSG>.tsv`” |  |
| L576.1 | story | data-raw/logs/stall_sample_487/README.md | “done in 0.6 min; the pipe closed 1.2 s after the R process exited” |  |
| L576.2 | owed | done | Read the next real stall into #487. | read on 2026-11-18 and four times since, in #487's body |
| L576.2 | owed | #487 | File the fix where the stall's cause lives. | already in body (its next step is the plan, by `auto_explain`) |
| L576.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L576.2 | owed | #418 | Run the sampler on a remote leg once (a worker or a cloud host). | add; `data-raw/logs/stall_sample_487/README.md` lists it as not covered. The cloud runs since may have done it; not checked |
| L576.3 | story | data-raw/logs/stall_sample_487/README.md | “done in 0.6 min; the pipe closed 1.2 s after the R process exited” |  |
| L576.4 | kept-at | tests/testthat/test-lnk_stall.R | “A session in another process, so this one can watch it: RPostgres blocks in dbSendQuery until the statement returns.” |  |
| L576.5 | kept-at | RUNBOOK.md | “the sampler holds the ssh channel's stdout, and sshd keeps the session (so the leg's accounting, consolidate and burn) open until it exits” |  |
| L576.5 | kept-at | RUNBOOK.md | “gives the parent no pid to kill, so a sampler hung outside those calls would hold the leg” |  |
| L576.6 | kept-at | data-raw/wsg_stall_sample.R | “it inherits PGAPPNAME, which the pre-run gate uses to leave a pick's sessions out of its load count and to end them” |  |
| L576.7 | kept-at | R/lnk_stall.R | “Host logs are grepped unanchored for `[wsg_run_one] <WSG> done` and `__LNK_LEG_END__`” |  |
| L576.8 | kept-at | RUNBOOK.md | “sees heavyweight locks only: an LWLock, buffer-pin or I/O wait shows in `wait_event` with no blocker row” |  |
| L576.9 | moved-to | RUNBOOK.md | A new `data-raw/` script a run executes also goes into `PRETEST_LINK_PATHS` |  |

## L590: Status (2026-11-13) — a run stamps what it read, the gate finds its own history, primitive loads retry and record (#474, 0.82.0)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L590.1 | kept-at | RUNBOOK.md | “a different ETag is **stale whatever its age**” |  |
| L590.1 | kept-at | RUNBOOK.md | “requires one version id per object-store primitive (observations, modelled crossings) and one content md5 per API primitive (CABD, PSCIS)” |  |
| L590.1 | kept-at | RUNBOOK.md | “`model_version` is a code identity” |  |
| L590.1 | story | planning/archive/2026-11-issue-474-backlog-move-6-stamps-and-primitives/README.md | “with minutes from a committed `data-raw/logs/build_minutes.csv` (#450)” |  |
| L590.2 | owed | #502 | Run the pre-run gate, re-snapshot every host, and append the run to `data-raw/logs/build_minutes.csv`. | already in body (the re-snapshot through #510) |
| L590.2 | kept-at | data-raw/study_area_run.sh | “cloud host(s) load primitives at prep; the real launch needs” |  |
| L590.2 | owed | #270 | Run `data-raw/fwapg_load_capture.sh` at the next FWA reload. | #270 is open for it (already in body as the proposal) |
| L590.2 | owed | another repository | A step for a repository that is not public. |  |
| L590.3 | story | planning/archive/2026-11-issue-474-backlog-move-6-stamps-and-primitives/README.md | “with minutes from a committed `data-raw/logs/build_minutes.csv` (#450)” |  |
| L590.4 | kept-at | data-raw/snapshot_bcfp_lib.sh | “DataBC's GeoServer pages only with a sort ("Cannot do natural order without a primary key")” |  |
| L590.4 | log | data-raw/logs/snapshot_fallbacks_459/README.md | “**`objectid` is renumbered when DataBC republishes,** not per request” |  |
| L590.5 | kept-at | data-raw/snapshot_bcfp_lib.sh | “A host that fell back therefore reads as holding different content, and the pre-flight's compare_inputs refuses the run until it reloads: the safe” |  |
| L590.6 | log | data-raw/logs/snapshot_fallbacks_459/README.md | “has two columns named `observation_key`: an int64 GDAL row index (0, 1, 2, ...) and the string key” |  |
| L590.6 | kept-at | data-raw/snapshot_bcfp_lib.sh | “GDAL writes a double to Postgres at 15 significant digits” |  |
| L590.7 | kept-at | R/lnk_log.R | “because RPostgres sets this session's own zone to UTC” |  |
| L590.7 | kept-at | data-raw/pretest.R | “a bigint count arrives as integer64, whose arithmetic without bit64 attached orders on the raw bits” |  |
| L590.8 | kept-at | RUNBOOK.md | “Nothing clears `log` or `log_recompute`: a schema modelled by several dispatches holds every dispatch's rows” |  |
| L590.9 | kept-at | RUNBOOK.md | “and the old version-only guard would have skipped” |  |

## L604: Status (2026-11-13) — a build can classify on each full segment's minimal parent's gradient (#463)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L604.1 | kept-at | RUNBOOK.md | “between break and classify, sets each working segment's `gradient` to its parent's `gradient_minimal`” |  |
| L604.1 | stale | tests/testthat/test-lnk_vocabulary.R | “c(cut = "cut-full-top-5", acc = "acc-v11", grad = "grad-parent-2", flow = "q-fwapg")” | `default_parent`'s tokens now, in place of `cut-full-top acc-v5 grad-parent q-fwapg` |
| L604.1 | kept-at | research/minimal_network.md | “on four groups only habitat moves, and rearing rises much as it does on the minimal network itself” |  |
| L604.1 | log | data-raw/logs/grad_parent_463/README.md | “Rearing rises (CH +3.9 %, ST +3.3 %, CO +1.5 %, BT +1.1 % over the four groups) and spawning barely moves (at most ±0.33 %). The near-river transfer” |  |
| L604.1 | kept-at | research/output_vocabulary.md | “`grad-fwa` (#460) reads the gradient of the Freshwater Atlas segment a segment lies on” |  |
| L604.2 | owed | #490 | Build `default_parent` province-wide on the dispatcher, after new `default` and `default_minimal` provincial builds at one `acc`. | already in body |
| L604.2 | owed | done | Make a bundle that carries the tuned thresholds on the parent's gradient. | `default_tuned_parent` (#540), then `default_tuned_review` (#700) |
| L604.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L604.3 | story | planning/archive/2026-11-issue-469-parent-gradient/README.md | “#462's near-river transfer cost was measured, not carried.” |  |
| L604.4 | kept-at | R/lnk_gradient_parent.R | “the group's newest build in each of `schema_full` and `schema_minimal` is closed, built from a clean tree” |  |
| L604.4 | kept-at | R/lnk_gradient_parent.R | “`downstream_route_measure` and `upstream_route_measure` each within 1 mm” |  |
| L604.4 | kept-at | RUNBOOK.md | “The git half of the pair's guard (no modelling-path change between the two builds' `link_sha`) stays with that builder, which judges it.” |  |
| L604.5 | kept-at | RUNBOOK.md | “**The persisted `gradient` in a grad-parent schema is the parent's,**” |  |
| L604.6 | kept-at | RUNBOOK.md | “**`config_hash` covers `default_parent`'s file and `default`'s, not `default_minimal`'s.**” |  |
| L604.7 | kept-at | research/minimal_network.md | “BULK CH rearing goes from 2,101 to 2,208 km, against 2,205 on the minimal network (above)” |  |
| L604.8 | kept-at | RUNBOOK.md | “**The near-river distance stays the segment's own.**” |  |
| L604.8 | kept-at | research/minimal_network.md | “the two distances differ on 94, by up to 542 m, and none crosses 1,000 m” |  |
| L604.9 | kept-at | R/lnk_log.R | “The stream network is one object per group; this run reads its own.” |  |
| L604.9 | moved-to | RUNBOOK.md | **Join it to `log_input`'s artifact columns on the table and the object's URL.** |  |
| L604.9 | log | data-raw/logs/grad_parent_463/README.md | “carry none on either side, so they are not compared” |  |

## L618: Status (2026-11-12) — a one-group run reads its downstream groups' barriers from the export (#465)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L618.1 | kept-at | R/lnk_downstream.R | “which groups' rows a target's walk can read (the export's line-rule dependency map) and the parts that hold them” |  |
| L618.1 | kept-at | RUNBOOK.md | “reads the downstream groups' persisted rows from the habitat export” |  |
| L618.1 | story | NEWS.md | “Modelled after loading its 11 dependencies from the export, BULL equals the provincial build row for row in `streams`, `streams_access` and” |  |
| L618.2 | owed | done | PUBLISH an export with the group parts, the dependency map and the input identities. | published 2026-11-14 at 0.82.0 and since |
| L618.2 | owed | #510 | Run `snapshot_bcfp.sh --force` on every host, so builds carry CABD's and PSCIS's content md5. | already in body |
| L618.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L618.2 | owed | #491 | Prove a one-group build in a database holding only some groups' FWA. | add; RUNBOOK §6d says it "is not yet tested", and #491 names the case only as related |
| L618.2 | owed | #491 | Load an export's input snapshots into the primitive tables. | already in body |
| L618.2 | owed | done | Have the downstream check refuse a group with no FWA streams (#464). | #464 closed, in 0.85.0; the line rule joined the check in 0.93.0 |
| L618.3 | story | NEWS.md | “Modelled after loading its 11 dependencies from the export, BULL equals the provincial build row for row in `streams`, `streams_access` and” |  |
| L618.4 | kept-at | RUNBOOK.md | “only when it holds no such rows, since those rows, not `streams`, are what a walk reads” |  |
| L618.5 | kept-at | RUNBOOK.md | “every one of 7,749,648 barrier and 44,069 override rows sits on a line its own group touches in FWA, so the rule covers every row a walk can read” |  |
| L618.5 | kept-at | data-raw/recompute_deps.R | “so its own segments can drain through groups its outlet never reaches” |  |
| L618.6 | kept-at | RUNBOOK.md | “duckdb 1.5.6 fixed it (`duckdb/duckdb-r#2819`); text stays, because it is right on every version” |  |
| L618.7 | moved-to | RUNBOOK.md | join `barrier_overrides` to `barriers` by line and a 1 m window |  |
| L618.8 | stale | RUNBOOK.md | “writes an override or evidence row only beside a natural barrier the group holds within 1 m” | says itself that it is superseded, since 0.93.0 |
| L618.9 | kept-at | RUNBOOK.md | “only for a build whose logged `artifact_content_md5` is what the exporting database holds now, because the builds ran on several hosts with loads of” |  |
| L618.9 | story | planning/archive/2026-11-issue-465-downstream-barriers-export/review-plan.md | “observations and modelled crossings carry 1 version id and 1 ETag across all 241” |  |

## L632: Status (2026-11-03, last of the day) — each full segment reads its minimal parent: `fresh_default.streams_parent` (#444)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L632.1 | kept-at | RUNBOOK.md | “runs it over every group both schemas hold, after judging the pair once” |  |
| L632.1 | kept-at | research/minimal_network.md | “joined all 241 groups on” |  |
| L632.1 | stale | RUNBOOK.md | “(`grad-parent-2`, `default_parent`, `default_tuned_parent` and `default_tuned_review`, below; `grad-parent` until 0.93.0)” | builds write the token since 0.81.0, under a new name since 0.93.0 |
| L632.1 | story | planning/archive/2026-11-issue-444-parent-attributes/progress.md | “5,546,370 rows = `fresh_default.streams`, 96 segments straddle (max 1.000 m)” |  |
| L632.2 | owed | done | knowledge#120 reruns on the table. | knowledge#120 closed; #490's body says it promoted the minimal network's tuning run on 2026-11-13 |
| L632.2 | kept-at | RUNBOOK.md | “**After any `default` or `default_minimal` re-model, rebuild it:**” |  |
| L632.2 | owed | #502 | Run the pre-run gate before the next provincial run. | already in body |
| L632.3 | story | planning/archive/2026-11-issue-444-parent-attributes/progress.md | “5,546,370 rows = `fresh_default.streams`, 96 segments straddle (max 1.000 m)” |  |
| L632.4 | kept-at | RUNBOOK.md | “`lnk_persist_init()` does not create it, consolidate does not copy it, `host_drop_partials` and the verifier do not read it, and the export does not” |  |
| L632.4 | kept-at | R/lnk_streams_parent.R | “(the full segment's length) are what tell a stale row” |  |
| L632.4 | kept-at | R/lnk_streams_parent.R | “consolidate copies the persist tables it knows, and a table every host created would be one it does not” |  |
| L632.5 | kept-at | data-raw/streams_parent_build.R | “The code a run loads and judges with must be HEAD's, for --verify too: its verdict is what a rebuild acts on.” |  |
| L632.5 | kept-at | RUNBOOK.md | “`--out` has no default and refuses a directory that already holds the files its mode writes” |  |
| L632.5 | story | planning/archive/2026-11-issue-444-parent-attributes/progress.md | “R4 (one inside R3's fix): `data/`, `src/` missing from the path list” |  |
| L632.6 | kept-at | tests/testthat/test-lnk_streams_parent.R | “Postgres truncates an unquoted name at 63 bytes, so these would be one too.” |  |
| L632.7 | moved-to | RUNBOOK.md | A renamed file is listed under its new path alone |  |

## L644: Status (2026-11-03, later) — `fresh_default` is one provincial build of all 241 groups at 0.78.2 (#454)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L644.1 | kept-at | research/study_area_run.md | “each cloud host burned as its leg ended” |  |
| L644.1 | kept-at | research/study_area_run.md | “241 groups at link 0.78.2 on fresh 0.52.0, tokens `cut-full-top acc-v5 grad-seg q-fwapg`, packed by group on the 0.68.0 history's minutes” |  |
| L644.1 | story | planning/archive/2026-11-issue-454-default-provincial-run/README.md | “(the 242 seeded history rows stay in `log`, token columns NULL)” |  |
| L644.1 | story | planning/archive/2026-11-issue-454-default-provincial-run/README.md | “It pays, for `default`, every re-model owed since” |  |
| L644.2 | owed | done | Build #444's parent table (`streams_parent`) over the 2026-11-02 and 2026-11-03 builds. | issue #444 closed; `data-raw/logs/streams_parent_444/README.md` "The pair passed" |
| L644.2 | stale | research/minimal_network.md | “differ on the modelling paths only in `DESCRIPTION`, so they pass the pair guard” | "its guard refuses this pair" no longer holds: the guard shipped judging the paths, not raw sha equality (RUNBOOK 6b) |
| L644.2 | owed | #377 | Run the host-speed calibrator on a third provincial run, the last of the three #163 asks for. | already in body (item #259 / #163: "#163's three-run convergence follows"); `data-raw/logs/host_speeds.tsv` still reads n_runs 2 |
| L644.2 | owed | #377 | Re-fit the packing (`data-raw/logs/packing_259/fit.R`) on a provincial run's minutes taken since #326. | add; `research/study_area_run.md` "Owed" says the next provincial run does it |
| L644.2 | owed | #377 | Re-run #261's `predictors.R` and `correlations.R` (`data-raw/logs/recompute_cost_261/`) on a provincial run since #326. | add; that folder's README lists it under Owed |
| L644.2 | owed | done | Record the 2026-11-03 run's measured lines on #369, #371, #374, #375 and #376 and settle whether they close. | all five issues are closed |
| L644.2 | owed | #502 | Re-model every group of the `fresh` (`bcfishpass`) schema in a provincial `bcfishpass` run with a pre-run gate of its own (#326, #399, #401, #429). | add: #502's body lists `default`, `default_minimal`, `default_parent` and `default_mad` runs and no `bcfishpass` run |
| L644.2 | owed | machine note | One machine's scratch. |  |
| L644.4 | stale | RUNBOOK.md | “it has no build of its own here and no ancestor with builds here (a parentless bundle on a new database, or `default` today)” | since #450 (0.82.0) a bundle with no history is picked on every input, so its schema's `log` need not be seeded |
| L644.4 | kept-at | data-raw/pretest.R | “A bundle with no parent has nothing to borrow and keeps its own history, whole or not.” |  |
| L644.5 | kept-at | research/study_area_run.md | “the damped update moved the speeds to 1.310, 1.181 and 0.910 (worker, dispatcher, cloud)” |  |
| L644.5 | story | planning/archive/2026-11-issue-454-default-provincial-run/README.md | “still ended their modelling 57 and 69 min before the last cloud leg” |  |
| L644.6 | kept-at | data-raw/study_area_legs.sh | “Consolidates run one at a time, in the main shell, in the order the legs end.” |  |
| L644.6 | story | planning/archive/2026-11-issue-454-default-provincial-run/README.md | “job1 waited 10.0 min after its leg while the driver finished job3” |  |
| L644.7 | kept-at | research/study_area_run.md | “QUES took 27.0 min on a cloud host, under the 30-minute bound.” |  |
| L644.7 | story | planning/archive/2026-11-issue-454-default-provincial-run/README.md | “QUES 15.5 min against its 0.68.0 9.3 (bound 28.0)” |  |
| L644.8 | story | planning/archive/2026-11-issue-454-default-provincial-run/README.md | “The launcher `exec`s the driver, so its exit status was read from its own summary, not from an exit line.” |  |
| L644.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |

## L657: Status (2026-11-03, earlier) — `fresh_default_minimal` is one provincial build of all 241 groups (#441)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L657.1 | kept-at | research/study_area_run.md | “verifiers, audit (2,191 of 2,191 pairs) pass” |  |
| L657.1 | kept-at | research/study_area_run.md | “241 groups at link 0.78.1 on fresh 0.52.0, tokens `cut-min acc-v5 grad-seg q-fwapg`” |  |
| L657.1 | story | planning/archive/2026-11-issue-441-minimal-provincial-run/progress.md | “`check.sh` all PASS (verify at 241, negative cases, audit 2,191 of 2,191 pairs” |  |
| L657.2 | owed | done | The knowledge repository reads the minimal build and tunes on it (its issue 120). | #490's body: that issue "promoted the minimal network's tuning run on 2026-11-13" |
| L657.2 | owed | #418 | Write the gated rehearsal script. | already in body ("stays open for the gated script") |
| L657.2 | owed | #377 | Run the host-speed calibrator on the second and third provincial runs. | second done (`data-raw/logs/host_speeds_history.tsv`, 20261103 rows); third already in body, as L644.2 |
| L657.2 | owed | done | Decide whether the 2026-11 runs' numbers close #369, #371, #374, #375 and #376. | all five closed |
| L657.2 | owed | #377 | Re-fit `packing_259/fit.R` and re-run #261's `predictors.R` and `correlations.R` on minutes since #326. | add; same step as L644.2 |
| L657.2 | owed | done | Make the bcfishpass reference pin read only a ledger row whose views were loaded (#446). | issue closed; `R/lnk_log.R` "One selection rule (link#266, link#446)" |
| L657.2 | owed | done | Rebuild `fresh_default` for the re-models owed by #326, #396, #399, #401, #402, #429 and #432. | done 2026-11-03 at 0.78.2 (L644); later releases' re-models are #502 |
| L657.2 | owed | #502 | Rebuild the `fresh` (`bcfishpass`) schema province-wide. | add; same step as L644.2 |
| L657.4 | kept-at | RUNBOOK.md | “The path can change between runs, so check `tailscale ping <worker>` just before launch, and pack less onto a relayed worker or put it first to” |  |
| L657.5 | kept-at | research/study_area_run.md | “at equal speeds the cloud hosts set the end, and the first calibrator update moved the speeds to 1.18, 1.11 and 0.95” |  |
| L657.6 | log | data-raw/logs/provincial_246/verify_extra.sql | “row_count is the table-wide reltuples estimate, logged per group, and nothing holds it still between two groups” |  |
| L657.6 | story | planning/archive/2026-11-issue-441-minimal-provincial-run/findings.md | “`reltuples` estimates (`R/lnk_log.R`, `row_count_estimated`); whether the hosts hold the same F” |  |
| L657.7 | log | data-raw/logs/consolidate_on_finish_369/README.md | “**The launcher's stdout is outside the driver's redaction**, which covers `<TS>_*` only.” |  |
| L657.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |

## L669: Status (2026-11-02, before launch) — #441's run is ready to launch; its five PRs are merged (0.78.1)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L669.1 | story | planning/archive/2026-11-issue-441-minimal-provincial-run/README.md | “#443 pinned fresh 0.52.0 and let the pre-run gate borrow a parent config's history (0.78.0). #445 proved #415's minimal network is the full one with” |  |
| L669.2 | owed | done | The steps before the 2026-11-02 launch, listed one by one below. | the run launched and finished (run `20261102_203300-60ab009d`) |
| L669.3 | owed | done | Cut a run branch from `main` for the minimal run. | the run was made |
| L669.3 | kept-at | RUNBOOK.md | “and every file changed between the SHA it modelled and HEAD maps to `none`. A version bump or a CITATION commit therefore keeps the record; an edit” |  |
| L669.4 | stale | NEWS.md | “It was the commit of a local bcfishobs checkout, which no run reads, and a dirty checkout refused the launch. The driver no longer reads one” | since 0.82.0 (#451) no bcfishobs checkout can fail the pre-flight, so `BCFISHOBS_DIR` is not needed |
| L669.5 | owed | done | HEAD the two object-store files against `data-raw/logs/hosts_ready_439/load_stamps.csv` just before the 2026-11-02 launch. | the run was made |
| L669.5 | stale | RUNBOOK.md | “An ETag is a byte identity, so a re-upload of identical content reads as changed: the gate fails toward an unneeded reload, never toward a stale one.” | since #273 (0.82.0) the vintage gate HEADs the live ETags itself |
| L669.6 | stale | RUNBOOK.md | “Taking the newest row of any kind pinned #440's parity run at `-51-g3bd2824` while” | fixed in 0.82.0: only a row whose views were loaded answers |
| L669.8 | kept-at | data-raw/worker_prep.sh | “The configured URL, not `git remote get-url`: that applies the host's url.<base>.insteadOf rules” |  |
| L669.8 | story | data-raw/logs/rehearsal_418/README.md | “`worker_prep.sh` compared `git remote get-url origin` with the run's https origin” |  |
| L669.9 | kept-at | RUNBOOK.md | “picked on every input: SETN, BULK, QUES, LFRA, TOAD, HARR, UPCE, OKAN, TAKL, HORS and SAJR, the same 11 the #454 gate picked” |  |
| L669.10 | kept-at | research/minimal_network.md | “A longer segment's averaged gradient passing that bridge more often is the likely reason, not measured here” |  |
| L669.7 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |

## L684: Status (2026-11-02, later) — the pre-run gate can borrow a parent config's history; fresh 0.52.0 pinned (#442, #441's first PR)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L684.1 | kept-at | RUNBOOK.md | “or the one `--history-schema` / `--history-config` name” |  |
| L684.1 | kept-at | RUNBOOK.md | “name a fuller history with the flags (`data-raw/pretest_history_load.sh` copies a host's log into a schema of its own), or launch on `--pretest-note`” |  |
| L684.2 | owed | done | Finish #441's remaining phases. | #441's run was made on 2026-11-02 and archived |
| L684.4 | stale | CLAUDE@base | “rebuilt `default` into `fresh_default` on” | the other machine has held all 241 groups since 2026-11-03, and `data-raw/logs/build_minutes.csv` now gives any host the minutes |
| L684.4 | kept-at | RUNBOOK.md | “The record is in the repo, not in a database, so a new host or a brand-new database has it.” |  |
| L684.4 | story | planning/archive/2026-11-issue-441-minimal-provincial-run/findings.md | “69 changed files, none unmapped, across link `1d00c04c` to HEAD and fresh 0.42.0 to 0.52.0” |  |
| L684.5 | kept-at | RUNBOOK.md | “A history no range can cover, a build with no `link_sha` or from a dirty or unknown tree, is refused under `--pick-only` too.” |  |
| L684.6 | kept-at | R/lnk_stamp.R | “A package installed from a source checkout (`pak::local_install`, `R CMD INSTALL`) gets `RemoteType: local` and no `RemoteSha`” |  |
| L684.7 | story | data-raw/study_area_run.sh | “cypher_up's own comment puts a snapshot spin at 3-5 min.” |  |
| L684.7 | story | planning/archive/2026-11-issue-454-default-provincial-run/progress.md | “each cloud host burned as its consolidate ended (0.5 min each)” |  |
| L684.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |

## L696: Status (2026-11-02) — a minimal network is defined and named; nothing is modelled on it yet (#415, first PR)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L696.1 | kept-at | inst/extdata/configs/default_minimal/README.md | “Replaces `default`'s list: no observation, habitat end point or crossing cuts” |  |
| L696.1 | stale | inst/extdata/vocabulary.csv | “As cut-min, under one holder per barrier position (link#386)” | the token is now `cut-min-2` (0.93.0), and `acc` has moved to `acc-v11`; |
| L696.1 | kept-at | RUNBOOK.md | “Its `break_order` replaces the parent's list, because `pipeline:` merges one key at a time; `break_order: ~` is refused at manifest load.” |  |
| L696.2 | owed | done | Run the proof (BULK, SETN, MORK, COTR), then the parent attributes (#444), the pre-run gate on `fresh_default_minimal` and the minimal provincial run. | `research/minimal_network.md`; #444 closed; the run is L657 |
| L696.4 | kept-at | inst/extdata/configs/default_minimal/README.md | “a barrier lifted for a species is no longer that species' cut, though another species' barrier or a falls may still cut there, and positions above it” |  |
| L696.4 | kept-at | research/minimal_network.md | “Where a tuning holds records out, as knowledge#131's leave-one-out does, a held-out BT record can still move a cut below it.” |  |
| L696.4 | story | planning/archive/2026-11-issue-415-minimal-network/review-round3.md | “reduced after; falls unreduced source” |  |
| L696.5 | kept-at | research/minimal_network.md | “It keeps a flag only where a segment lies wholly inside a range, and no cut falls at a range's end. Under-applied km, of the km the ranges cover:” |  |
| L696.6 | kept-at | research/minimal_network.md | “A longer segment's averaged gradient passing that bridge more often is the likely reason” |  |
| L696.7 | log | data-raw/logs/minimal_breaks_415/README.md | “So a minimal cut can be absent from the full network, and a full segment can straddle it by up to 1 m.” |  |
| L696.7 | kept-at | research/minimal_network.md | “The 96 straddling segments are cuts the full build skipped because they lay within 1 m of an existing end.” |  |
| L696.8 | kept-at | research/output_vocabulary.md | “`grad-parent` (#444) reads the gradient of the `cut-min` segment a full segment lies in; `default_parent` builds it (#463)” |  |
| L696.8 | story | planning/archive/2026-11-issue-444-parent-attributes/findings.md | “because knowledge archives a setup by link's four tokens and two readings on one build would collide” |  |
| L696.9 | kept-at | inst/extdata/configs/default_minimal/config.yaml | “replaces default's list wholesale (`pipeline:` merges one key at a time, never inside a key)” |  |
| L696.10 | log | data-raw/logs/minimal_breaks_415/README.md | “A crossing that no longer counts on a segment can expose a dam or remediation below it, so these can gain km as well” |  |
| L696.10 | kept-at | inst/extdata/configs/default_minimal/README.md | “`dam_dnstr_ind` and `remediated_dnstr_ind` read the next feature downstream, which that can change, so they can move either way.” |  |
| L696.11 | kept-at | inst/extdata/configs/default_minimal/config.yaml | “Their tables are still built, and nothing but the cuts reads them.” |  |
| L696.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |

## L711: Status (2026-11-02) — `default` pauses KO and RB; a paused species adds no breaks (#432, #433)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L711.1 | kept-at | RUNBOOK.md | “`lnk_config()` leaves the `f` species out of `cfg$species` and lists them in `cfg$species_paused`; a bundle without the file models every rules” |  |
| L711.1 | stale | RUNBOOK.md | “`default` pauses nothing since #516 (`acc-v10`).” | RB came back at #501 and KO at #516 |
| L711.1 | kept-at | RUNBOOK.md | “with no habitat: other groups' recompute reads its barrier rows (LEUT and LNRS are each read by 19 groups)” |  |
| L711.1 | kept-at | RUNBOOK.md | “`study_area_verify.sql` fails a run that leaves such rows for one of its groups.” |  |
| L711.2 | owed | done | Re-model every `default` group with KO and RB paused. | the 2026-11-03 build (L644) carried `acc-v5`; both species are modelled again since |
| L711.2 | owed | done | Decide #402's KO and RB tracker rows once the species are sourced. | `wsg_species_presence_review.csv` holds no pending row (249 add, 96 keep, 12 remove) |
| L711.4 | kept-at | research/species_paused.md | “33 of KOTL's 1,473 fish records of modelled species sit on a segment that changed, with a median gradient shift of 0.012” |  |
| L711.4 | kept-at | RUNBOOK.md | “**It adds no gradient breaks (#433, "off means off").**” |  |
| L711.5 | kept-at | RUNBOOK.md | “That is what lets a consolidate clear them: its per-group replace runs only over tables both sides hold.” |  |
| L711.6 | kept-at | RUNBOOK.md | “CHUK's only cell is DV, so the filter has always dropped it.” |  |
| L711.6 | story | planning/archive/2026-11-issue-432-pause-species/README.md | “(234 if the resolver had not counted paused species; CHUK has only DV and was never in it)” |  |
| L711.7 | kept-at | scripts/update_hosts.sh | “own Remotes: and would reinstall fresh at main's pin over the one just installed (0.52.0 back to 0.48.0 on” |  |
| L711.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |

## L723: Status (2026-11-01) — `default`'s presence table carries the first, provisional #402 review

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L723.1 | kept-at | research/species_presence.md | “a salmon or steelhead record does not count when the nearest natural barrier below it that blocks it is a mapped falls or a hand-entered barrier with” |  |
| L723.1 | kept-at | research/species_presence.md | “they are the evidence that could test the 15 and 20 % access gradients” |  |
| L723.1 | story | NEWS.md | “`acc-v4` replaces `acc-v3` for `default` and `default_tuned`, and their `config_hash` moves. The 80 edited groups” |  |
| L723.1 | stale | CLAUDE@base | “its 122 departures (#402's 110 added and 10 removed cells, UTRE CH and LARL GR kept absent)” | the cells are now overlay rows on the copy, and later reviews (#501, #516, #590, #669) added to them |
| L723.2 | owed | done | Decide the 154 tracker rows left pending. | the tracker holds no pending row; #402, #432, #515 and #590 are closed |
| L723.2 | owed | done | Read the literature for Okanagan and Similkameen steelhead, the Yukon cells, TURN ST, CLRH CT and DUNC CT. | #515 and #590 closed (`data-raw/logs/presence_literature_590/README.md`) |
| L723.2 | owed | #725 | Read McPhail (2007) against the presence calls settled without it (eleven #590 cells, all provisional) and correct any it contradicts. | add; `data-raw/logs/presence_literature_590/README.md`: "Every call is provisional until McPhail (2007) is read"; only closed issues name the book |
| L723.2 | owed | done | Exclude three misplaced records (KOTL ST, MESI SK, GUIC CH) through a link-owned exclusions file. | #436 closed; `overrides/observation_exclusions_link.csv` |
| L723.2 | owed | done | Re-model the 80 edited groups and those reading their records. | the 2026-11-03 build |
| L723.2 | owed | done | The agreed order: pause KO and RB, the minimal bundle and proof, the gate, the minimal run. | #432, #415 and #441 all landed (L657 to L711) |
| L723.4 | kept-at | research/species_presence.md | “1,400 m was chosen from where the known errors sit, not from biology.” |  |
| L723.4 | kept-at | research/species_presence.md | “Applying the rule to every barrier would have caught 36 of the 37, by assuming the gradients were right.” |  |
| L723.4 | kept-at | research/species_presence.md | “a five-record bar was picked by eye and dropped” |  |
| L723.5 | moved-to | research/species_presence.md | The last year of many cells is one survey's: 1995 |  |
| L723.6 | kept-at | inst/extdata/configs/dictionary_wsg_species_presence_review.csv | “pending (not reviewed), keep (the cell stays as it is), add (mark the species present), or remove (unmark it)” |  |
| L723.6 | kept-at | research/species_presence.md | “The check refreshes a pending row's story, never touches a decided one, and keeps and reports a row it no longer flags.” |  |
| L723.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |

## L734: Status (2026-10-31, latest) — every bcfishpass copy is synced, and link's changes to one are an overlay (#429)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L734.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L734.1 | kept-at | RUNBOOK.md | “is a **copy**: bcfishpass's file byte for byte, as of the commit in `upstream_sha`. Link never edits a copy. Where link departs from it, the change” |  |
| L734.1 | kept-at | RUNBOOK.md | “writes a drifted copy only into the bundle that declares it. A fetch that fails stops the run.” |  |
| L734.1 | stale | RUNBOOK.md | “`default`'s presence table became the copy at link#431” | when this was written only the `bcfishpass` bundle's presence table was a copy |
| L734.1 | story | NEWS.md | “CH present in UTRE and ST present in QUES in the `bcfishpass` bundle, so `acc-bcfp-4` replaces” |  |
| L734.2 | owed | #502 | Re-model UTRE and QUES (with the rest) in the `fresh` (`bcfishpass`) schema, with chinook and steelhead present there. | add; #502's body lists no `bcfishpass` run; same step as L644.2 |
| L734.2 | owed | done | Run the pre-run gate again after 0.74.0. | later gates passed (2026-11-02, 2026-11-03); the next is #502's own |
| L734.2 | owed | done | Make `default`'s presence table the copy plus an overlay (#431). | issue closed; 0.86.0 |
| L734.2 | owed | unfiled draft | Tell bcfishpass that the Keogh `cabd_id` it lists matches no dam in CABD. | drafted in `planning/archive/2026-10-issue-429-csv-sync-copies-overlays/findings.md`, "NOT posted; for the operator's word" |
| L734.4 | moved-to | RUNBOOK.md | **A dam correction whose `cabd_id` is not in `cabd.dams` does nothing, and nothing says so.** |  |
| L734.4 | moved-to | RUNBOOK.md | **A dam correction whose `cabd_id` is not in `cabd.dams` does nothing, and nothing says so.** |  |
| L734.5 | kept-at | RUNBOOK.md | “A `column` the copy lacks is added, empty elsewhere, before the first column that sorts after it” |  |
| L734.6 | kept-at | RUNBOOK.md | “it writes the changes into a temporary copy of the bundle, loaded by path, and compares the four output token specs” |  |
| L734.6 | kept-at | R/lnk_csv_sync.R | “loaded by path (never by name, which would read the installed package)” |  |
| L734.7 | story | planning/archive/2026-11-issue-472-presence-overlay/README.md | “earlier builds read as another bundle in `recompute_readers_check.R` and the export until re-modelled” |  |
| L734.7 | kept-at | RUNBOOK.md | “The overlay enters `config_hash` and the export with the copy.” |  |
| L734.8 | story | planning/archive/2026-10-issue-429-csv-sync-copies-overlays/task_plan.md | “The dead `user_modelled_crossing_fixes_20240825.csv` was deleted from `bcfishpass` and `default`” |  |

## L747: Status (2026-10-31, later still) — each fish record is measured before it counts toward presence (#402, part 2)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L747.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L747.1 | kept-at | RUNBOOK.md | “Before a record counts, it is measured, not judged (operator, 2026-10-31)” |  |
| L747.1 | kept-at | research/species_presence.md | “319 of the 351 rows; the other 32 are the 24 present cells with no counting record and 8 BT cells resting on pooled DV” |  |
| L747.2 | owed | done | Hold the decision session on the record rules and the 351 rows, and apply it. | `research/species_presence.md`, "The decisions in force"; 0.75.0 |
| L747.2 | owed | #725 | Read McPhail (2007) against the presence calls settled without it. | add; same step as L723.2 |
| L747.2 | owed | #725 | Decide whether a native-or-introduced table per species by major drainage, and the "Provincial Fish Ranges - Watersheds" custom download, are still wanted; neither was built or read. | add, with the McPhail step; `research/species_presence.md` "Range sources" says both are not done |
| L747.4 | kept-at | research/species_presence.md | “36 sit above a blocking natural barrier with at most 2 records of their class above it; 21 sit above 1,400 m, 10 of them not caught by the barrier; 6” |  |
| L747.4 | kept-at | research/species_presence.md | “The other 21 have no geometric tell” |  |
| L747.5 | kept-at | research/species_presence.md | “Comparing the record's code with the matched stream's repeats bcfishobs's own matching (A, C and D are matched by that code).” |  |
| L747.5 | story | planning/archive/2026-10-issue-402-presence-screen/review-plan.md | “A4: name screen is noise (lake vs rive” |  |
| L747.6 | kept-at | research/species_presence.md | “Bonnington Falls is not a falls row, and barriers outside BC (Kootenai Falls, Grand Coulee) are absent” |  |
| L747.6 | kept-at | RUNBOOK.md | “`barrier_overrides` counts only records of species a group marks present, so it cannot judge an absent cell” |  |
| L747.7 | kept-at | RUNBOOK.md | “FWA lake polygons carry no local code, so a lake is placed upstream of a barrier by the stream segments through it.” |  |
| L747.8 | kept-at | RUNBOOK.md | “`fwa_downstream(a, b)` is true when b is downstream of a: the record goes first.” |  |
| L747.9 | kept-at | research/species_presence.md | “375,962 records sit on 179,815 species-locations (cutthroat aliases folded), so a record count overstates the evidence” |  |
| L747.9 | kept-at | R/lnk_presence_measures.R | “A waterbody is a lake's or wetland's own `waterbody_identifier`, otherwise the blue line the record is matched to: bcfishobs gives stream records a” |  |
| L747.9 | story | NEWS.md | “117 of the 327 cells not marked present but recorded rest on a single waterbody” |  |

## L761: Status (2026-10-31, later) — the presence table is checked against the fish records (#402)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L761.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L761.1 | kept-at | RUNBOOK.md | “at least one record since 1950, releases tagged as bcfishpass tags them and `observation_exclusions.csv` out, the tracker's alias codes read as their” |  |
| L761.1 | kept-at | research/species_presence.md | “The first answer was five records, revised before any code: a single fish caught above where the species had been recorded is real evidence, often” |  |
| L761.1 | kept-at | data-raw/wsg_species_presence_check.R | “Never writes wsg_species_presence.csv; with --seed-tracker it merges the flags into” |  |
| L761.2 | owed | done | Decide the 351 tracker rows and carry the decisions out. | no pending row is left; the cells are overlay rows (0.75.0, 0.86.0, 0.91.0 and later) |
| L761.2 | kept-at | RUNBOOK.md | “A changed cell moves the `acc` token (§6b).” |  |
| L761.4 | kept-at | RUNBOOK.md | “The tracker is **not** declared under `files:`: a declared file enters `config_hash`, so after a review edit link reads every earlier build as” |  |
| L761.5 | kept-at | RUNBOOK.md | “So an unmarked cell silently discards that species' records for breaks, code 2 and every group's lifts.” |  |
| L761.5 | story | NEWS.md | “114 of the 327 absent cells are promoted and still unmodelled.” |  |
| L761.6 | kept-at | R/lnk_presence_check.R | “The resolver answers only for species a group marks present, so it is asked of a copy of the table with every species present” |  |
| L761.7 | stale | RUNBOOK.md | “Since link#470 the alias codes `default`'s tracker lists count as their species in the pipeline and the check alike” | the exact-code filter was replaced by the record rule in 0.84.0 |
| L761.7 | kept-at | research/species_presence.md | “first run the pipeline dropped them because its filter matched codes exactly” |  |
| L761.8 | stale | inst/extdata/configs/dictionary_parameters_fresh.csv | “5 in bcfishpass (its thresholds), 2 in default since link#427, so every lift rests on at least two records” | the 5-record half is superseded; the 2-record rule is the live one |
| L761.8 | kept-at | research/species_presence.md | “so a single salmon above a falls makes the segment read "observed upstream" (code 2) and does not lift the falls” |  |
| L761.8 | kept-at | research/species_presence.md | “The `bcfishpass` bundle keeps bcfishpass's 5 with its strict date test (`observation_date_min` 1990-01-02)” |  |
| L761.9 | kept-at | R/lnk_pipeline_prepare.R | “One rule for the pipeline's observation tables, the validator and the presence check (`.lnk_presence_check()`), so they cannot count different” |  |
| L761.9 | story | planning/archive/2026-10-issue-402-presence-check/findings.md | “produces SQL identical to the pre-refactor function” |  |

## L775: Status (2026-10-31) — code 2 counts every group's fish records (#401)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L775.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L775.1 | kept-at | RUNBOOK.md | “a record of the species in any group is upstream” |  |
| L775.1 | kept-at | RUNBOOK.md | “Breaks still read the group's own records: a record in another group cannot cut this group's segments.” |  |
| L775.1 | kept-at | RUNBOOK.md | “our fork's draft for upstream is NewGraphEnvironment/bcfishpass#16” |  |
| L775.1 | story | NEWS.md | “`acc-bcfp-3` (`bcfishpass`)” |  |
| L775.2 | owed | done | Re-model `fresh_default` with code 2 counting every group's records. | the 2026-11-03 build at 0.78.2 |
| L775.2 | owed | #502 | Re-model the `fresh` (`bcfishpass`) schema with it. | add; same step as L644.2 |
| L775.2 | owed | done | Put fresh 0.48.0 on every host. | overtaken: `DESCRIPTION` pins 0.62.0, whose host step is in #510 |
| L775.2 | owed | done | Carry the access code in the export (#403's column). | #423 closed; 0.85.0 |
| L775.2 | kept-at | RUNBOOK.md | “The recompute (`lnk_access()`) passes no observations and keeps a prior 2” |  |
| L775.4 | kept-at | RUNBOOK.md | “25.98 km under `default` (LNTH BT 12.25 km, 3.6 % of its observed km, the most) and 0.05 km under `bcfishpass`” |  |
| L775.4 | story | planning/archive/2026-10-issue-401-obs-province/README.md | “`pre_post_diff.R` recomputes code 2 independently of fresh with bcfishpass's join and stopped on two hand edits.” |  |
| L775.5 | kept-at | research/known_suspected_km.md | “0.00 km for BULK BT, CH, CO, PK and SK, PARS BT and UPCE BT, whose −0.05 km before #401 was two pieces” |  |
| L775.6 | kept-at | RUNBOOK.md | “The distinct walk over every group's records costs less than the array walk over the group's own did (LFRA 65 to 37 s, BULK 21 to 8 s, SETN 47 to 45 s” |  |
| L775.6 | log | data-raw/logs/obs_province_401/README.md | “Per-species existence walks were built first and dropped for this” |  |
| L775.6 | kept-at | RUNBOOK.md | “a Fraser main-stem segment in LFRA has about 79,000 above it (126,371 raw bcfishobs records under wscode `100`” |  |
| L775.7 | kept-at | R/lnk_preflight_fresh.R | “A new value of an existing argument is invisible to this check, so only the Imports floor guards it.” |  |
| L775.8 | stale | R/lnk_vocabulary.R | “A row added or retired on a branch names the release it ships in as `next`: the merge cuts the version” | since #523 the pull request bumps no version |
| L775.9 | story | planning/archive/2026-10-issue-401-obs-province/review-round4.md | “A temp view depending on a table blocks that table's `DROP`” |  |

## L789: Status (2026-10-30, latest) — a fish record at a segment's start is not upstream of it (#399)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L789.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L789.1 | kept-at | R/lnk_pipeline_access.R | “its same-line measure test counts a record only at `m >= start + 1`, so a record at a segment's start is not upstream of it.” |  |
| L789.1 | kept-at | RUNBOOK.md | “Clauses 2 and 3 can keep 2 above it. So can a top within 1 m of an FWA line end, which does not cut.” |  |
| L789.1 | story | NEWS.md | “with the same specs: the outputs changed, the specs did not” |  |
| L789.2 | owed | done | Re-model `fresh_default` under #399's reading. | the 2026-11-03 build |
| L789.2 | owed | #502 | Re-model the `fresh` (`bcfishpass`) schema under it. | add; same step as L644.2 |
| L789.4 | kept-at | RUNBOOK.md | “only that code moved: 346.6 and 93.6 km of 2 to 1, at most 5.4 % of a species' observed km, every piece at a record” |  |
| L789.5 | kept-at | research/known_suspected_km.md | “link minus bcfishpass is 0.00 km for BULK BT, CH, CO, PK and SK and for PARS BT, from 1.91 to 29.70 km before” |  |
| L789.6 | kept-at | RUNBOOK.md | “That is bcfishpass's reading: its walk calls `FWA_Upstream(…, False, 1)`” |  |
| L789.7 | log | data-raw/logs/record_at_start_399/README.md | “a gate whose probe always fails reads every minute as busy” |  |

## L801: Status (2026-10-30, later) — the group rollup splits accessible km by whether the species is recorded upstream (#403)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L801.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L801.1 | kept-at | RUNBOOK.md | “The default `accessible_observed_km` (`access = 2`) and `accessible_unobserved_km` (`access = 1`) sum over the rows `accessible_km` sums” |  |
| L801.2 | owed | done | Add the split to the export once #401 landed. | #423 closed; the export carries `access` since 0.85.0 |
| L801.2 | stale | research/known_suspected_km.md | “The tables above therefore hold after #401 to within those km.” | the numbers are no longer only a baseline before #399 and #401 |
| L801.4 | stale | research/known_suspected_km.md | “**Against bcfishpass the observed km now agree.**” | the 1.9 to 29.7 km gap closed with #399 |
| L801.5 | kept-at | research/known_suspected_km.md | “bcfishpass coded steelhead's code 2 from sockeye records” |  |
| L801.6 | kept-at | research/known_suspected_km.md | “That is habitat confirmed by the classification, modelled or not, against model-only habitat.” |  |
| L801.6 | kept-at | research/known_suspected_km.md | “link matches the classification at gate time and persists no flag (`R/lnk_habitat_gate.R`), so this needs that flag first” |  |

## L812: Status (2026-10-30) — a partial run recomputes or names the groups outside it that read it (#274)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L812.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L812.1 | kept-at | RUNBOOK.md | “After coverage, `run_finish` calls `recompute_readers` (`data-raw/study_area_recompute.sh`), which runs `data-raw/recompute_readers_check.R`” |  |
| L812.1 | kept-at | RUNBOOK.md | “the pool, the early scheduler's final set and the judge all read the union; the compare does not (`CMP_WSGS`)” |  |
| L812.1 | kept-at | RUNBOOK.md | “**Not the exit status.** Named readers are a WARN in the summary” |  |
| L812.2 | owed | #502 | After the provincial runs, run one partial run at the same commit, see it recompute its outside readers, and commit its `<TS>_outside_readers.tsv`. | add; partial runs since have only named readers as refused (`data-raw/logs/study_area_run/20261228_161529_outside_readers.tsv`, 20 rows, all `refused`), so readers have been recomputed only in the scratch test of `data-raw/logs/partial_readers_274/live/` |
| L812.4 | kept-at | research/study_area_run.md | “a six-group North Thompson run has 65 readers (every Fraser group reads LFRA), the 34-group field scope 78, DUNC alone 1” |  |
| L812.5 | stale | RUNBOOK.md | “Every local schema was built before `R/` last changed (`fresh_default` at 0.78.2), so every reader there is refused.” | same outcome, newer build: the 0.68.0 build is gone |
| L812.6 | kept-at | RUNBOOK.md | “`link_dirty` and `fresh_dirty` FALSE; a `link_sha` git resolves, with no difference to the working tree in” |  |
| L812.6 | kept-at | RUNBOOK.md | “Anything unknown refuses: a recompute that reads wrongly cannot be undone.” |  |
| L812.7 | kept-at | RUNBOOK.md | “A recompute writes its own group's access, habitat and mapping codes, never barrier rows, so a reader's readers read nothing that moved.” |  |
| L812.8 | log | data-raw/logs/partial_readers_274/README.md | “The line rule errs wide by design: ADMS reads BBAR under it, but BBAR's 23 rows on the Fraser (`100`) all lie upstream of ADMS.” |  |
| L812.8 | log | data-raw/logs/partial_readers_274/README.md | “For nine pairs that row is the only link: the owner rule has no pair and the line rule does” |  |
| L812.9 | kept-at | R/lnk_fanout_judge.R | “job(s) reported but were not asked for” |  |
| L812.9 | kept-at | RUNBOOK.md | “A reader whose recompute fails does fail the run, as any recompute failure does.” |  |
| L812.10 | kept-at | research/bcfishpass_parity.md | “--pretest-note records into it, so it must exist” |  |

## L827: Status (2026-10-29, late night) — every build is named in an output vocabulary (#414)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L827.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L827.1 | kept-at | RUNBOOK.md | “`lnk_vocabulary_resolve(cfg)` derives them, and every `lnk_pipeline_run()` writes them to its `log` row (`token_cut`, `token_acc`, `token_grad`,” |  |
| L827.1 | kept-at | RUNBOOK.md | “or `default_extrabreaks` and `default_rearbreaks`, which have no rows. The error prints the spec. `study_area_run.sh`'s local pre-flight asks the” |  |
| L827.1 | stale | tests/testthat/test-lnk_log.R | “c("'cut-full-top-5'", "'acc-v11'", "'grad-seg'", "'q-wet-fill'")” | the tokens listed (`cut-full-top acc-v2`, `cut-full-ssf-all acc-bcfp-2`) are retired; the live ones are in `inst/extdata/vocabulary.csv` |
| L827.2 | owed | done | Gate and run a provincial build that carries the tokens, for the tuning archive to read. | the 2026-11-02 and 2026-11-03 runs; `research/study_area_run.md` |
| L827.2 | kept-at | RUNBOOK.md | “Builds logged before link 0.70.0 have NULL tokens.” |  |
| L827.2 | owed | unfiled draft | Record each threshold variant's output tokens in the variants harness's `built.csv`. | `planning/archive/2026-10-issue-414-output-vocabulary/README.md`: "A follow-up issue, drafted and not filed" |
| L827.2 | owed | done | Add the minimal network's cut token (#415). | `cut-min` at 0.77.0, `cut-min-2` since 0.93.0 |
| L827.4 | kept-at | RUNBOOK.md | “Since #326, gradient positions cut a stream only where a modelled species' access changes, so the access rules move segments as much as the break” |  |
| L827.5 | kept-at | R/lnk_vocabulary.R | “Values are never folded (no trimming, no "t" = "TRUE"): readers of these tables test values exactly” |  |
| L827.5 | story | planning/archive/2026-10-issue-414-output-vocabulary/README.md | “Round 3 verified a 17-step enumeration of every step from what the pipeline reads” |  |
| L827.6 | kept-at | RUNBOOK.md | “Data vintage: observation records, the bcfishpass correction CSVs, `observation_exclusions.csv`” |  |
| L827.6 | stale | RUNBOOK.md | “the cut spec carries a digest of the record rule, §7” | "species pooling is validator-only" ended with #470 (0.84.0) |
| L827.6 | kept-at | RUNBOOK.md | “which of the definite-barrier, control and habitat-classification files the bundle declares” |  |
| L827.7 | kept-at | .github/workflows/R-CMD-check.yaml | “R CMD check tests the built package, which holds no R/ source, no data-raw/ and no git history” |  |
| L827.7 | kept-at | RUNBOOK.md | “**The recompute is not checked.** `wsg_recompute_one.R` rewrites `streams_access` from the config at the commit it runs” |  |
| L827.8 | kept-at | RUNBOOK.md | “Retire and re-add the affected tokens in the same PR: the retired row and its successor then share a spec” |  |

## L840: Status (2026-10-29, night) — the recompute walks each barrier set once and builds arrays only where it reads them (#394)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L840.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L840.1 | kept-at | RUNBOOK.md | “**Existence (`result = "exists"`)** for everything else: the per-species views and `pscis`, which are read only as `id %in% result$id`.” |  |
| L840.1 | stale | RUNBOOK.md | “**Distinct species (`result = "distinct"`)** for the upstream observation walk (§2c)” | the observation walk no longer keeps arrays (0.73.0), and the pin is fresh 0.62.0 |
| L840.1 | kept-at | RUNBOOK.md | “With one walk per distinct set it took 4.0, 9.3, 35.3 and 136.5 s. Every output digest was identical.” |  |
| L840.2 | kept-at | RUNBOOK.md | “a cloud host installs fresh at prep from the `Remotes:` pin, and a persistent worker gets it when the run is launched with `--auto-install`” |  |
| L840.2 | owed | done | Launch the next provincial run with `--auto-install`, run the gate and fill #377's runs row with its recompute minutes. | the 2026-11-02 and 2026-11-03 runs (126.8 and 156.2 min summed, `research/study_area_run.md`) |
| L840.4 | log | data-raw/logs/recompute_access_394/README.md | “CHWK 25×, LFRA 13×, SALR 7×. SETN gains 2.2×, because its cost is the output.” |  |
| L840.5 | kept-at | research/recompute_cost.md | “walks repeating an earlier walk's segments were 58 % of walk seconds in CHWK, LFRA and SETN, and none in SALR” |  |
| L840.5 | kept-at | RUNBOOK.md | “every column the walk reads, as record text in `C` order. Tables with equal keys share one walk. The key assumes nothing the walks read changes” |  |
| L840.5 | log | data-raw/logs/recompute_access_394/README.md | “because `concat_ws()` skips a NULL (153 `fresh_default.barriers` rows have no `localcode_ltree`)” |  |
| L840.6 | log | data-raw/logs/recompute_access_394/README.md | “In SETN the `pscis` walk (3,016 rows) went from 0.2 to 3.3 s” |  |
| L840.7 | moved-to | RUNBOOK.md | `lnk_access()` drops and rebuilds `zz_lnk_streams_<wsg>` in the persist schema |  |
| L840.7 | owed | #411 | Drop `lnk_access()`'s own scoped streams table, which fresh's walk now builds for itself. | already in body |
| L840.8 | moved-to | RUNBOOK.md | **Compare two fresh versions from scratch libraries, never by reinstalling the shared one.** |  |

## L853: Status (2026-10-29, late) — fresh v0.46.0: the recompute's downstream walks read only the features on the group's lines or downstream codes (#409)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L853.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L853.1 | kept-at | research/recompute_cost.md | “serially, four times each (each version's fastest run, 2026-10-29)” |  |
| L853.1 | story | planning/archive/2026-10-issue-409-fresh-v046-walk-prefilter/README.md | “CHWK 686 → 75 s, LSKE 580 → 178, LKEL 111 → 46, SALR 42 → 23 (77 % less over the four)” |  |
| L853.2 | owed | done | Re-prep the hosts, run the gate at the new pin and read the provincial recompute's minutes. | the 2026-11 runs; later pins' host steps are #510 |
| L853.4 | log | data-raw/logs/prefilter_409/README.md | “under 0.46.0 they are 41 % (SALR) to 83 % (SETN) of these runs, against 66 to 96 % under 0.44.0” |  |
| L853.4 | log | data-raw/logs/prefilter_409/README.md | “**The natural walks, summed per group, gain 4.7× to 17×** (SETN 2.2×; per walk 1.6× to 18.5×” |  |
| L853.5 | kept-at | research/recompute_cost.md | “each PSCIS and dam walk cost 1.0 to 1.3 s more in SALR, LKEL and CHWK, and 3.5 to 3.9 s in SETN” |  |
| L853.6 | kept-at | research/recompute_cost.md | “No two human-made barriers shared a position on the 2026-10-23 build (502,233 rows), so `dam_dnstr_ind` could not move.” |  |
| L853.6 | stale | CLAUDE@base | “since #479 (0.93.0) one group holds each gradient position” | the co-located copies in the natural views are gone from builds since 0.93.0 |
| L853.7 | moved-to | RUNBOOK.md | **Compare two fresh versions from scratch libraries, never by reinstalling the shared one.** |  |
| L853.7 | moved-to | RUNBOOK.md | **Compare two fresh versions from scratch libraries, never by reinstalling the shared one.** |  |
| L853.8 | log | data-raw/logs/prefilter_409/rerun_all.sh | “a session that runs walks back to back leaves gaps of seconds, and a run started in one was refused at its own lock check” |  |
| L853.9 | owed | #411 | Drop `lnk_access()`'s scoped streams table. | already in body, with its 2.7 to 7.7 s |

## L867: Status (2026-10-29) — a scoped pre-run gate before every provincial run (#372)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L867.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L867.1 | kept-at | RUNBOOK.md | “A rule's cost is driven by an input the test groups did not carry, so the gate models the groups at the extreme of each input that the changed code” |  |
| L867.1 | kept-at | RUNBOOK.md | “**A changed file the map does not name refuses the gate (exit 2):** add a row naming what drives its cost.” |  |
| L867.1 | kept-at | RUNBOOK.md | “`--pretest-note="<why>"` runs without a record, prints an `OVERRIDE:` line, and writes an `override` row with the note and the run_uid” |  |
| L867.2 | owed | done | Check or re-run the gate before the next provincial run. | gates passed for the 2026-11-02 and 2026-11-03 runs; the next is in #502's body |
| L867.4 | kept-at | research/study_area_run.md | “QUES is first of 246 groups (63.3 km), TAKL second (32.3).” |  |
| L867.4 | kept-at | data-raw/pretest/near_river_conn.sql | “where conn_max is the longest connector run (FWA edge types 1400, 1450) per waterbody on main flow plus the longest on a side line” |  |
| L867.4 | kept-at | research/study_area_run.md | “No input picks KTSU (119th of 143 or lower everywhere); OKAN is first on dams.” |  |
| L867.5 | kept-at | RUNBOOK.md | “the gate's own scripts and map (`PRETEST_RULES`) have not changed since, and every file changed between the SHA it modelled and HEAD maps to `none`” |  |
| L867.6 | kept-at | data-raw/pretest.R | “read from its parsed body and formals (not from deparsed text, which wraps lines)” |  |
| L867.6 | stale | CLAUDE@base | “**fresh's reach from `wsg_run_one.R` is 19 files at v0.55.1**” | the counts (40 of link's, 18 of fresh's) moved; `data-raw/pretest_reach_fresh.R <fresh dir>` prints today's |
| L867.7 | kept-at | RUNBOOK.md | “refuses to start beside any other active client session unless `--allow-busy` (written to the record's notes)” |  |
| L867.7 | log | data-raw/logs/pretest_372/README.md | “Every group passed, at 36 to 75 % of its” |  |
| L867.8 | story | planning/archive/2026-10-issue-372-pretest-gate/README.md | “filtered a missing stand-in out instead of refusing. Twice the defect was inside the previous round's fix.” |  |
| L867.9 | kept-at | RUNBOOK.md | “Access cost across groups: the scratch `barriers` hold only the picks, where a run's hold every group's.” |  |

## L881: Status (2026-10-28, night) — a variant's groups run in parallel (#406)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L881.2 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L881.1 | log | data-raw/logs/variants_parallel_406/README.md | “`--jobs=4` is the width to use for a tuning ladder on” |  |
| L881.1 | kept-at | data-raw/habitat_variants_build.R | “Variants still run one after another (the base pass licenses the others), and only this process writes built.csv and variant_timing.csv” |  |
| L881.3 | log | data-raw/logs/variants_parallel_406/README.md | “their summed minutes grow 30 to 41 % at four jobs and 48 to 89 % at eight, against one (`steps.csv`). Persist does not grow” |  |
| L881.4 | kept-at | data-raw/habitat_variants_build.R | “First dispatch to last return: the number a width is judged on (#406).” |  |
| L881.4 | log | data-raw/logs/variants_parallel_406/analyze.R | “so contention shows as a step whose summed minutes grow with width” |  |
| L881.5 | kept-at | data-raw/habitat_variants_build.R | “kill the R pids and pg_terminate_backend() the backends the log names” |  |
| L881.6 | kept-at | data-raw/habitat_variants_build.R | “A variant with no groups here takes the serial branch: clusterApplyLB() returns NULL, not an empty list, for no tasks.” |  |
| L881.7 | log | data-raw/logs/variants_parallel_406/README.md | “They come from the data directory's Docker Desktop bind mount, and Postgres completes the drop.” |  |

## L892: Status (2026-10-28, late) — where a threshold variant's pass spends its time (#404)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L892.2 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L892.1 | log | data-raw/logs/variant_cost_404/README.md | “(5.6 min over the nine), and the two verification steps are 0.4 % of it.**” |  |
| L892.1 | log | data-raw/logs/variant_cost_404/README.md | “costs 6.8 min over the nine groups (0.3 to 1.5 per group): classify 48.5 %, connect 51.0 %” |  |
| L892.3 | log | data-raw/logs/variant_cost_404/README.md | “the base's cost is in what a variant does not re-run (prepare, breaks, barriers, persisting every species)” |  |
| L892.4 | log | data-raw/logs/variant_cost_404/README.md | “classify and connect rise about linearly with segment count in both passes, with the all-species pass about twice the one-species pass per segment” |  |
| L892.5 | log | data-raw/logs/variant_cost_404/README.md | “The REVL pre-flight and the full pass produced the same habitat digests” |  |
| L892.6 | kept-at | data-raw/habitat_variants_build.R | “A name list went stale when #364 added a column (link#404)” |  |
| L892.7 | story | data-raw/logs/variant_cost_404/README.md | “variant on the same nine groups took 9.8 min (0.5 REVL to 2.4 PARS) against 5.6 here, and the `default` pass 12.0 against 6.8” |  |
| L892.8 | log | data-raw/logs/variant_cost_404/README.md | “at loads of 6.3 and 4.4, so the group, not the load, accounts for it” |  |
| L892.9 | story | data-raw/logs/variant_cost_404/README.md | “fresh 0.44.0 installed on 2026-10-28 19:03 UTC from the `v0.44.0` tag” |  |
| L892.10 | owed | done | Run a variant's groups in parallel (#406). | shipped as `--jobs` (L881) |
| L892.10 | owed | for fresh | fresh's own record of the pipeline's province-wide cost, describing the same classify and connect calls (its issue 275). | that issue is open; the per-group minutes were posted on it |

## L906: Status (2026-10-28) — `default` breaks streams at each species' top observation per line (#396)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L906.3 | story | planning/archive/2026-10-issue-404-variant-cost/task_plan.md | “`CLAUDE.md` Status entry (facts not worth re-deriving)” |  |
| L906.1 | kept-at | RUNBOOK.md | “on each `blue_line_key`, each species' farthest-upstream observation” |  |
| L906.1 | kept-at | research/observation_breaks.md | “the reduced breaks buy accuracy, not speed” |  |
| L906.2 | owed | done | Re-segment every `default` group with the reduced breaks. | the 2026-11-03 build; `research/observation_breaks.md` "Owed" still lists it (#723) |
| L906.2 | owed | done | Settle known against suspected fish: #398 to #403. | all closed |
| L906.4 | kept-at | research/observation_breaks.md | “A species' own top break then never changed its own code: the segment starting at the top still read 2” |  |
| L906.5 | kept-at | RUNBOOK.md | “It was near-exact, not exact, and dropped: the tops stay, because putting each species' boundary at its highest record (#399) needs exactly them” |  |
| L906.6 | stale | RUNBOOK.md | “Before #401 both bundles read the group's own records only (`<schema>.observations`)” | code 2 reads every group's records since 0.73.0 |
| L906.7 | kept-at | RUNBOOK.md | “A record on the segment's own line at least 1 m above its start. This is the only clause #399 changed; `TRUE` read `start − 1`.” |  |
| L906.8 | kept-at | RUNBOOK.md | “**The access changes follow from one fact: a segment's codes depend only on where it starts.**” |  |
| L906.8 | kept-at | research/observation_breaks.md | “That rule held on every piece in all five groups (`n_violation` 0).” |  |
| L906.9 | kept-at | RUNBOOK.md | “once the observation goes, that break cuts at its own position, up to about 2 m higher” |  |
| L906.10 | kept-at | research/bcfp_segmentation_parity.md | “The `bcfishpass` builds of BULK and PARS were unchanged by it: the same segment counts, the same census of break classes, and every parity value” |  |
| L906.11 | kept-at | RUNBOOK.md | “attaches an observation to the segment starting within 1 m of it, else the one holding it, so it scores the same records whatever breaks a bundle” |  |
| L906.12 | kept-at | research/observation_breaks.md | “The BULK BEFORE build's first attempt stalled for 45 min in fresh's near-river walk and was cancelled” |  |
| L906.12 | owed | #487 | Add this stall (BULK, 2026-10-28, 44.6 min, no other query active) to the list of stalls. | add: the body's table starts at 2026-10-23 and lacks it |
| L906.12 | kept-at | research/observation_breaks.md | “so the first BEFORE's 6.67 min did not reproduce; what slowed it is not known” |  |
| L906.13 | kept-at | research/habitat_validation.md | “from the `knowledge` repo's FISS snapshots (COTR, LNTH, PINE, UNTH and UPCE)” |  |

## L924: Status (2026-10-27, night) — hosts are packed on measured minutes, and host speeds are learned from each run's legs (#259, folding in #163)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L924.1 | kept-at | RUNBOOK.md | “scored out of sample on 2026-10-23, they set each leg's share of the mean leg within 3.6 points, segments 28.9” |  |
| L924.1 | kept-at | RUNBOOK.md | “The learned state, `data-raw/logs/host_speeds.tsv` (`--speeds-state=`; empty for none).” |  |
| L924.1 | kept-at | RUNBOOK.md | “It rewrites `host_speeds.tsv` and appends to `host_speeds_history.tsv`” |  |
| L924.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L924.3 | kept-at | RUNBOOK.md | “the same groups on the same class took 13 to 16 % longer, summed per class, on 2026-10-23 than on 2026-10-17, and without the division that drift” |  |
| L924.4 | kept-at | RUNBOOK.md | “A host packed on minutes it measured itself predicts its own leg whatever its speed. Only groups that move host between runs carry evidence.” |  |
| L924.4 | kept-at | RUNBOOK.md | “shows per-group means running away from the true ratio while whole legs converge” |  |
| L924.5 | kept-at | RUNBOOK.md | “A plan weighted in segments: a run must pack on `--minutes-schema` to be calibrated.” |  |
| L924.5 | kept-at | RUNBOOK.md | “So a leg holding one is left out, unless the leg is that host itself” |  |
| L924.6 | kept-at | RUNBOOK.md | “at this damping only the upper bound can bind” |  |
| L924.7 | kept-at | RUNBOOK.md | “so the packer and the calibrator refuse anything with `@`, `:`, `/`, a dot or an address shape” |  |
| L924.7 | kept-at | RUNBOOK.md | “decides only which groups a host got, never what is learned” |  |
| L924.7 | kept-at | RUNBOOK.md | “**Role keys are never learned.** A leg whose name is `dispatcher`, `workerN` or `jobN` counts toward `run_ratio`” |  |
| L924.8 | owed | done | Pack the next provincial run on measured minutes, with host names, the two exclusions and a kept plan, and run the calibrator. | `data-raw/logs/host_speeds_history.tsv` holds updates from both 2026-11 runs (20261102_203300, 20261103_163715) |
| L924.8 | owed | #377 | Re-run `data-raw/logs/packing_259/fit.R` on minutes measured since #326 cut the segments. | add: #377's body names the packing and calibrating, not `fit.R`; `research/study_area_run.md` ("How hosts are packed") already says it is owed |
| L924.8 | owed | #377 | Check #163's acceptance after a third calibrated run: the learned speeds converge over three runs. | already in body ("#163's three-run convergence follows"); two of the three runs are in the history file |

## L936: Status (2026-10-27, late) — a group's recompute cost is the walk's province-wide probe (#261)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L936.1 | log | data-raw/logs/recompute_cost_261/README.md | “#261's hypothesis is refuted, and the cost is not CHWK's alone: every group pays the province-wide probe.” |  |
| L936.1 | log | data-raw/logs/recompute_cost_261/README.md | “1.8 against 10.3 µs per feature” |  |
| L936.1 | log | data-raw/logs/recompute_cost_261/README.md | “predicted walk seconds (sample walk × view size)” |  |
| L936.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L936.3 | log | data-raw/logs/recompute_cost_261/README.md | “unchanged (4 tables)” |  |
| L936.4 | log | data-raw/logs/recompute_cost_261/README.md | “All 32 walks return the same features per segment.” |  |
| L936.4 | log | data-raw/logs/recompute_cost_261/README.md | “as `IN (SELECT …)`: SALR's CH walk took 6.1 s, against 2.9 s for `= ANY (ARRAY(…))`” |  |
| L936.4 | story | planning/archive/2026-10-issue-261-recompute-cost/README.md | “per group 3.6× (SPAT) to 24.6× (CHWK) faster, SETN 1.2×” |  |
| L936.5 | log | data-raw/logs/recompute_cost_261/README.md | “SETN is output-bound: its prefiltered CH walk keeps 140,159 features” |  |
| L936.5 | stale | RUNBOOK.md | “The join still enumerates every pair, so an output-bound group gains little (SETN 1.2×).” | the existence test was measured since (#394): it does not remove the pairs |
| L936.6 | stale | data-raw/logs/prefilter_409/README.md | “array's `ORDER BY` now ends on the feature id” | the tie ended with fresh 0.45.0 |
| L936.7 | log | data-raw/logs/recompute_cost_261/README.md | “CHWK and LFRA hold coastal codes as well as the Fraser main stem” |  |
| L936.8 | owed | #377 | Decide whether to re-run `predictors.R` and `correlations.R` on a build made since #326, or drop it: the walk they explain was replaced in fresh 0.45.0 and 0.47.0. | add: not in #377's body; the step stands in `data-raw/logs/recompute_cost_261/README.md` ("Owed"); its fresh#272 half was answered by #409 and #394 |

## L948: Status (2026-10-27) — streams break only where a present species' access changes (#326)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L948.1 | kept-at | research/bcfp_segmentation_parity.md | “keeps the downstream-most position per flow path, per species, never on the union” |  |
| L948.1 | kept-at | research/bcfp_segmentation_parity.md | “**The `bcfishpass` config takes bcfishpass's order-1 width exception, with fresh's width and gradient tests” |  |
| L948.1 | kept-at | RUNBOOK.md | “**No staged gradient or subsurface row is lost to its point.**” |  |
| L948.2 | owed | done | Re-model all 241 groups of `fresh_default` on the present-species breaks. | `research/study_area_run.md` records the 2026-11-03 build at 0.78.2; published again at 0.127.0 on 2026-12-30 |
| L948.2 | owed | #502 | Re-model the `bcfishpass` schema `fresh` province-wide, so all its groups are on one segmentation. | add: #502's body names `fresh_default`, `fresh_default_minimal`, `fresh_default_parent` and `fresh_default_mad`, not `fresh` |
| L948.2 | stale | NEWS.md | “**The PARS vignette builds each config's map from its own segments” | the vignette no longer joins the two configs on `id_segment` (#390 closed); the general caution stays in research/bcfp_segmentation_parity.md ("a join of the two configs on `id_segment` is invalid") |
| L948.3 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L948.4 | kept-at | research/bcfp_segmentation_parity.md | “**The 454 link-only breaks have named sources:**” |  |
| L948.5 | kept-at | research/bcfp_segmentation_parity.md | “PARS's 8.1 km are order-1 lines the direct-child test in `frs_order_child()` leaves out” |  |
| L948.5 | kept-at | research/bcfp_segmentation_parity.md | “so a bundle minimum 0.005 above bcfishpass's would reproduce `>` with no fresh change” |  |
| L948.6 | kept-at | RUNBOOK.md | “returns no row for a measure in the few-millimetre gap where an FWA segment's upstream measure misses the next segment's start” |  |
| L948.7 | kept-at | research/bcfp_segmentation_parity.md | “Each barrier is 1.07 to 1.43 m from its nearest break.” |  |
| L948.8 | kept-at | research/bcfp_segmentation_parity.md | “Two residuals were named at #326 and measured at 0 on 2026-10-27” |  |
| L948.9 | kept-at | research/bcfp_segmentation_parity.md | “would turn away at most 2.7 km per species per group (BULK CH). In LFRA and KOTR it would turn away 0 km.” |  |
| L948.10 | log | data-raw/logs/segmentation_326/README.md | “The recompute's access, gate and mapping-code work commits before that check runs” |  |
| L948.11 | kept-at | RUNBOOK.md | “can lift a segment (0 → 1), and the gate cannot give its habitat back: only a re-model of the group does” |  |
| L948.11 | log | data-raw/logs/segmentation_326/README.md | “ELKR's habitat stayed low because the habitat gate is one-way, so round 2 re-models ELKR.” |  |

## L964: Status (2026-10-26, late) — each group is recomputed while the legs run, once what it reads has landed (#374)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L964.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L964.1 | kept-at | RUNBOOK.md | “starts each group's `wsg_recompute_one.R` as soon as the group, and every group it reads, has **landed** on the dispatcher. `--recompute-at-end`” |  |
| L964.1 | kept-at | RUNBOOK.md | “(FWA only, about 80 s, in the background through spin and prep; no leg is dispatched without it)” |  |
| L964.1 | kept-at | RUNBOOK.md | “A start or landing it cannot prove (exit 2) fails the run too, never passes” |  |
| L964.1 | log | data-raw/logs/recompute_early_374/README.md | “A, B and A2 match row for row in all 13 output tables” |  |
| L964.3 | kept-at | RUNBOOK.md | “A watershed group is not one drainage, so the outlet closure (`frs_wsg_drainage()`) misses readers in 150 of 241 groups” |  |
| L964.3 | kept-at | research/study_area_run.md | “median 9 readers per group, complete by construction” |  |
| L964.3 | stale | RUNBOOK.md | “From 0.93.0 each gradient position is persisted once, by its owner” | the co-held copies ended with #479 |
| L964.4 | kept-at | RUNBOOK.md | “FWA's unassigned `999…` codes are left out on both sides.” |  |
| L964.5 | kept-at | RUNBOOK.md | “A full-width recompute roughly doubles the dispatcher's modelling time, and full width is still best” |  |
| L964.6 | kept-at | RUNBOOK.md | “replaces `streams_habitat_long_vw` only when its definition changed, for the same reason” |  |
| L964.7 | log | data-raw/logs/recompute_early_374/README.md | “the closure differs on 2 segments in each, the ones #361 traced to groups outside it” |  |
| L964.8 | kept-at | RUNBOOK.md | “So `LNK_LOG=0` (which skips `log_recompute`) is refused in early mode.” |  |
| L964.9 | kept-at | RUNBOOK.md | “it looks for the final set every second, not every poll” |  |
| L964.10 | kept-at | RUNBOOK.md | “the `wsg` of each row of `<TS>_recompute_deps.tsv` whose `dep` is a kept group, which is wider than "upstream of it"” |  |
| L964.11 | owed | done | Measure a provincial run's recompute tail and critical path with the early recompute. | #374 closed; `research/study_area_run.md` has 39.7 min (2026-11-03) and 29.4 min (2026-11-02) after the last leg; #377's runs rows are filled |
| L964.11 | owed | done | Ask whether copies of one barrier held by several groups should be made to agree. | answered by #386/#479 (0.93.0): RUNBOOK §5, "One holder per position" |
| L964.11 | owed | #377 | Move the early scheduler from the line rule to the narrower owner rule once a provincial run has rebuilt every group at 0.93.0 or later in the schema it serves. | add: not in #377's body; RUNBOOK "One holder per position, and the owner rule" states the condition |

## L979: Status (2026-10-26) — the recompute's per-job `load_all()` measured and kept (#260)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L979.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L979.1 | log | data-raw/logs/loadall_260/README.md | “So the in-run bound on the prologue is **4.7 min, 4.3 % of the span**” |  |
| L979.1 | kept-at | data-raw/wsg_recompute_one.R | “The prologue above (R startup, load, connect, config, overrides) is outside” |  |
| L979.3 | log | data-raw/logs/loadall_260/README.md | “whose `date_start` is written after the prologue, so its summed work leaves every prologue out” |  |
| L979.4 | log | data-raw/logs/loadall_260/README.md | “no `_phases.tsv` exists for that run (phases began with #375). `log_recompute` gives 110.3 min.” |  |

## L987: Status (2026-10-24, late night) — persistent workers beside the dispatcher and the cloud hosts (#376)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L987.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L987.1 | kept-at | RUNBOOK.md | “A third kind of host: a machine that already exists and stays up, reached over ssh, which the driver neither spins nor burns.” |  |
| L987.1 | kept-at | RUNBOOK.md | “So no exit status the driver acts on is read from `ssh`.” |  |
| L987.3 | kept-at | RUNBOOK.md | “loaded its partial file, and with the bucket's rows still rising, consolidate deleted the source” |  |
| L987.4 | kept-at | RUNBOOK.md | “.Renviron` after the environment, so a line there beats anything the driver exports” |  |
| L987.5 | kept-at | data-raw/study_area_hosts.sh | “workspace; HOST_SSH is the ssh target, cypher@<ip> for a cloud host)” |  |
| L987.6 | owed | #707 | Make `test-study_area_legs.R` take its order from the stubs, not from how long they sleep, since it fails on a busy machine. | already in body |
| L987.7 | log | data-raw/logs/worker_376/README.md | “both legs model, the worker is accounted, consolidated and released (burn row skipped)” |  |
| L987.8 | kept-at | RUNBOOK.md | “A login shell, because a non-interactive ssh command on macOS gets PATH `/usr/local/bin:/usr/bin:/bin`, without `psql`, `ogr2ogr` or `bcdata`.” |  |
| L987.9 | log | data-raw/logs/worker_376/README.md | “KHTZ and MAHD were cancelled after 30 min in `frs_near_river_walk`, a statement that took under 2 min per group in Run A” |  |
| L987.10 | owed | done | Run a provincial run with a persistent worker, compare its longest leg with the packing estimate and learn the worker's speed. | #376 closed; both 2026-11 runs used a worker (`research/study_area_run.md`), speeds in `data-raw/logs/host_speeds_history.tsv` |
| L987.10 | owed | #418 | Measure whether a dropped ssh session, rather than a killed loop, ends a worker's modelling loop. | add: not in #418's body; until then a worker with no end marker is held as unsettled, so the unknown is safe |

## L1001: Status (2026-10-24, night) — each cloud host is consolidated and burned when its own leg ends (#369)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1001.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1001.1 | kept-at | RUNBOOK.md | “takes the legs in the order they end, and for each cypher accounts it, consolidates that one source, releases it and burns it while the other legs” |  |
| L1001.1 | kept-at | RUNBOOK.md | “**The backup is taken once, before any leg writes.**” |  |
| L1001.1 | kept-at | research/study_area_run.md | “The driver needs bash 5.1 or later (it waits on legs with `wait -n -p`)” |  |
| L1001.3 | log | data-raw/logs/consolidate_on_finish_369/README.md | “Each cypher was consolidated within seconds of its leg ending (0.5 min for one group, 0.9 min for five) and burned about half a minute later.” |  |
| L1001.4 | kept-at | RUNBOOK.md | “lock their table before finding the work done (both block behind a `COPY`'s ROW EXCLUSIVE; the `ALTER` also behind `pg_dump`'s ACCESS SHARE)” |  |
| L1001.5 | kept-at | RUNBOOK.md | “returns an already-returned job again, so each pid leaves the pending list once returned” |  |
| L1001.6 | story | data-raw/logs/consolidate_on_finish_369/README.md | “`.lnk_read_git_head()` read a worktree's branch ref beside its private `HEAD` instead of in the common dir or `packed-refs`.” |  |
| L1001.7 | log | data-raw/logs/consolidate_on_finish_369/README.md | “**The launcher's stdout is outside the driver's redaction**, which covers `<TS>_*` only.” |  |
| L1001.7 | moved-to | RUNBOOK.md | `run.log` |  |
| L1001.8 | kept-at | research/study_area_run.md | “**Another session's load on the database stalls single groups**, so a run, and the pre-run gate whose bound is a time, wants a quiet database.” |  |
| L1001.9 | owed | done | Measure consolidate-on-finish on a provincial run. | #369 closed; `research/study_area_run.md` and #377's runs rows for 2026-11-02 and 2026-11-03 |

## L1014: Status (2026-10-24, late) — a run records each phase's start and end per host (#375)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1014.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1014.1 | kept-at | RUNBOOK.md | “Now the driver writes one row per phase per host as the phase ends (`data-raw/study_area_phases.sh`)” |  |
| L1014.1 | kept-at | RUNBOOK.md | “**`--recompute-only` writes its own `<its TS>_phases.tsv`**” |  |
| L1014.3 | kept-at | data-raw/study_area_run.sh | “left of the `\|\|` that catches its status, the leg runs with errexit off, so a failed cd would otherwise model every group from the wrong directory” |  |
| L1014.4 | kept-at | RUNBOOK.md | “**Rows overlap, so never sum them.**” |  |
| L1014.5 | kept-at | data-raw/study_area_legs.sh | “burn_cyphers returns its caller's status, not its own (link#375): the row reads what it left.” |  |
| L1014.6 | owed | done | Commit a provincial run's `phases.tsv` and fill #377's runs row. | `data-raw/logs/study_area_run/20261102_203300_phases.tsv` and `20261103_163715_phases.tsv` are tracked; #375 closed |

## L1024: Status (2026-10-24) — a runaway modelling statement fails its own group (#371)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1024.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1024.1 | kept-at | RUNBOOK.md | “`--statement-timeout=<minutes>`, default 30, 1 to 1440, with no unbounded mode” |  |
| L1024.1 | kept-at | RUNBOOK.md | “**The recompute is not given it.** `wsg_recompute_one.R` keeps its own” |  |
| L1024.3 | kept-at | R/utils.R | “generics hold the SQL as `statement` (link's [.lnk_db_execute()] as `sql`), so walking `frames` innermost-first finds it” |  |
| L1024.4 | kept-at | RUNBOOK.md | “(from `pg_settings`, in ms; `SHOW` reads 60min as `1h`)” |  |
| L1024.5 | kept-at | data-raw/study_area_finish.sh | “a log cut mid-glyph by a dropped session holds bytes macOS sed refuses in a UTF-8 locale. Never fatal, under the driver's set -e” |  |
| L1024.6 | owed | done | Complete a full run at the default statement bound with no group timing out. | #371 closed; the 2026-11-02 and 2026-11-03 runs finished all 241 groups, the longest at 27.0 min under the bound (`research/study_area_run.md`) |
| L1024.7 | kept-at | RUNBOOK.md | “so a speed change is measured off a file, run after run (#377)” |  |

## L1035: Status (2026-10-23, late) — `fresh_default` rebuilt at 0.68.0; a drainage component can be split across hosts (#361)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1035.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1035.1 | kept-at | research/study_area_run.md | “241 groups at link 0.68.0 on fresh 0.42.0 with `--refresh-primitives`; the 2026-10-17 build was kept as the control.” |  |
| L1035.1 | kept-at | RUNBOOK.md | “`study_area_buckets.R --atom=group` packs single modelable groups” |  |
| L1035.3 | kept-at | research/study_area_run.md | “387 of 442 per-group per-table digests identical to the run's own build” |  |
| L1035.3 | kept-at | RUNBOOK.md | “a build is byte-identical on one host and differs by up to 3.7e-9 m across architectures” |  |
| L1035.4 | kept-at | research/study_area_run.md | “the two atoms tie at four hosts (270 minutes each) and group atoms pay from five (216 against 231” |  |
| L1035.5 | kept-at | research/study_area_run.md | “Cloud legs 247, 260 and 257 min against about 218 planned; consolidate 42 min; recompute 110 min at `-j8`” |  |
| L1035.6 | kept-at | research/study_area_run.md | “re-run on the run's own working tables the same walk takes 59 s and 3 s with the same plan” |  |
| L1035.6 | owed | done | Bound each modelling statement, and gate a run on the groups its changes stress. | shipped as #371 (0.68.2) and #372 (0.69.5) |
| L1035.7 | kept-at | data-raw/study_area_verify.sql | “A failed attempt keeps its row open on purpose (.lnk_log_run_fail(): date_end” |  |
| L1035.8 | owed | done | Consolidate each cloud host when its leg finishes, then burn it. | #369 closed (0.68.4); RUNBOOK, "Each cloud host is consolidated when its own leg ends" |
| L1035.9 | kept-at | data-raw/habitat_validate.R | “Writes to data-raw/logs/habitat_validate_283/ (or --out):” |  |
| L1035.9 | stale | R/lnk_habitat_validate.R | “.streams_near_river has no linear_feature_id: run” | the validator refuses the local `fresh_default` (0.78.2) again since 0.87.0 |
| L1035.10 | kept-at | research/study_area_run.md | “Leave the repository alone while it runs: an edit mid-run stamps part of it `link_dirty`.” |  |
| L1035.10 | moved-to | research/study_area_run.md | git worktree |  |
| L1035.11 | kept-at | data-raw/study_area_finish.sh | “A subset leaves the groups upstream of a re-modelled one on access computed before its barriers changed.” |  |

## L1050: Status (2026-10-23) — builds reproducible; `default` sees the dams outside BC (#367)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1050.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1050.1 | story | planning/archive/2026-10-issue-367-provincial-prep/README.md | “released as link 0.68.0” |  |
| L1050.1 | kept-at | RUNBOOK.md | “bcfishpass then keeps only the nearest instream one per PSCIS per blue line, before the pick; link had skipped that step” |  |
| L1050.1 | kept-at | RUNBOOK.md | “which gives each placeholder whose `barrier_ind` is true code 1, so it becomes an anthropogenic barrier” |  |
| L1050.3 | log | data-raw/logs/provincial_prep_367/README.md | “the pick built twice at main and twice at the branch: 464 differing picks at main, 0 at the branch” |  |
| L1050.3 | kept-at | RUNBOOK.md | “never `row_number() OVER ()`, so two builds from the same inputs give every barrier the same id” |  |
| L1050.4 | log | data-raw/logs/provincial_prep_367/pick_repeat.md | “so the pick covers every PSCIS crossing that matches a stream: 17,377” |  |
| L1050.4 | owed | done | Re-score bcfishpass parity after the provincial run at 0.68.0. | `data-raw/logs/parity_0.68.0/`, 48/50 (`research/bcfishpass_parity.md`, "What moves a score": the pick moved no pair by 0.1 km) |
| L1050.5 | kept-at | RUNBOOK.md | “That is an upstream regression: from July 2023 they had their own `BARRIER` crossings insert, which stopped matching in v0.7.7” |  |
| L1050.6 | moved-to | research/bcfp_table_map.md | cabd_passability_status_updates.csv |  |
| L1050.7 | kept-at | RUNBOOK.md | “Like every dam they never block access; they move the `DAM` token above them (LARL, KETL, SKGT: 19,065 segments, all `NONE` to `DAM`” |  |
| L1050.8 | stale | research/study_area_run.md | “241 groups at link 0.78.2 on fresh 0.52.0, tokens `cut-full-top acc-v5 grad-seg q-fwapg`” | `fresh_default` was rebuilt after 0.68.0, so the guard no longer fails there |
| L1050.8 | kept-at | RUNBOOK.md | “fails the guard until KETL, LARL and SKGT are persisted at link 0.68.0 or later” |  |
| L1050.9 | story | planning/archive/2026-10-issue-367-provincial-prep/findings.md | “At most 156 km province-wide would become BT rearing. They stay out of this run; the measurement is recorded on #316.” |  |
| L1050.9 | moved-to | research/habitat_rearing_rules.md | 1200 and 1400 |  |

## L1063: Status (2026-10-21) — through-wetland lines rear through the stream door; the near-river pair is a threshold (#364)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1063.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1063.1 | kept-at | RUNBOOK.md | “`default` uses it for every `rear_wetland = yes` species” |  |
| L1063.1 | kept-at | research/habitat_rearing_rules.md | “`rear_near_river = wetland_flow` (the pair applies to the 1050 / 1150 rule only)” |  |
| L1063.3 | kept-at | RUNBOOK.md | “the operator's call on 2026-10-21, after `both` added 275.6 km of CH rearing on five held-out groups where CH are found at 5 % of the core rate” |  |
| L1063.4 | log | data-raw/logs/wetland_door_364/README.md | “The door keeps 83 to 95 % of CH's through-wetland rearing in four groups and 58 % on SQAM.” |  |
| L1063.5 | kept-at | RUNBOOK.md | “So a schema built before #364 cannot be validated under a bundle with a pair until it is re-modelled.” |  |
| L1063.5 | kept-at | R/lnk_habitat_validate.R | “.streams_near_river has no linear_feature_id: run” |  |
| L1063.5 | owed | #510 | Run `lnk_persist_init()` once on each persist schema so `streams_near_river` gains `linear_feature_id`. | already in body |
| L1063.6 | story | NEWS.md | “rears a stretch that runs through a wetland only where it would rear as a stream” |  |
| L1063.6 | kept-at | RUNBOOK.md | “**A fresh bump reaches every host only through that assertion.**” |  |
| L1063.6 | moved-to | RUNBOOK.md | **Release fresh before the PR that pins it.** |  |
| L1063.7 | kept-at | data-raw/habitat_variants_build.R | “planned on stale statistics (the planner sees about one row for the group) one count ran for over 10 min where it takes 0.2 s” |  |
| L1063.8 | kept-at | research/habitat_rearing_rules.md | “3 m³/s converts to **15 m**, the narrowest well-populated width bin whose median fwapg discharge reaches it” |  |

## L1075: Status (2026-10-20) — habitat flags settled on `streams_access`; lifts counted province-wide (#349)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1075.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1075.1 | kept-at | RUNBOOK.md | “**The gate, `lnk_habitat_gate()`**: where `access_<sp>` = 0, the five flags go FALSE on the **persist** per-species tables” |  |
| L1075.1 | kept-at | RUNBOOK.md | “Since #349 `.lnk_pipeline_prep_observations()` also builds `<schema>.observations_province`” |  |
| L1075.3 | kept-at | research/access_columns.md | “link writes every break at `round(drm)`” |  |
| L1075.4 | kept-at | research/access_columns.md | “**`fresh_default` is settled but old.**” |  |
| L1075.4 | kept-at | research/access_columns.md | “**Re-model first, then gate:**” |  |
| L1075.5 | kept-at | RUNBOOK.md | “On a dispatch the model leg does not gate.” |  |
| L1075.6 | stale | research/access_columns.md | “Since #479 (link 0.93.0) one group holds each gradient position, the owner of its segment where that group would hold it; a build from before it” | the block says so itself |
| L1075.7 | stale | research/access_columns.md | “It has marked KO in 129 groups since #516, PCEA, FINA and FINL among them and CARP not, and 172 records count there now.” | KO presence and the lift threshold (2 since #427) moved |
| L1075.8 | kept-at | research/access_columns.md | “After the recompute, **forward disagreement is 0 for every species**; the reverse is 1–7 segments per species.” |  |
| L1075.9 | kept-at | RUNBOOK.md | “fresh closed the tolerance as not planned (NewGraphEnvironment/fresh#258, 2026-12-03)” |  |
| L1075.10 | stale | research/bcfishpass_parity.md | “The table is the score at 0.78.0; the tree has moved since (0.95.1), so a re-score is owed before the table is read as today's” | scored again since, still 48/50; the 0.66.6 moves are kept in "What moves a score" |
| L1075.10 | kept-at | research/bcfishpass_parity.md | “cannot be scored: bcfishpass models neither TURN nor UKEC” |  |
| L1075.10 | owed | done | Run the province-wide `default` run after the parity re-score, recomputing at `--recompute-jobs=8`. | #361's run 20261023_074321-24d85e8c and two since (`research/study_area_run.md`) |
| L1075.11 | kept-at | research/bcfishpass_parity.md | “so the previous build's schema is kept until the next re-score (`fresh_parity441` here)” |  |
| L1075.11 | log | data-raw/logs/parity_0.78.0/moves.R | “unique within a persist schema, and must have the same length (within 1 mm).” |  |
| L1075.12 | kept-at | data-raw/study_area_verify.sql | “`-v schema=` defaults to `fresh`.” |  |
| L1075.12 | kept-at | research/study_area_run.md | “The driver needs bash 5.1 or later (it waits on legs with `wait -n -p`)” |  |

## L1091: Status (2026-10-17) — `fresh_default` is one provenanced `default` build of all 241 groups (#246)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1091.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1091.1 | kept-at | research/study_area_run.md | “241 groups at link `ee21eb13` into `fresh_default`: recompute 154 min at `-j4`” |  |
| L1091.3 | kept-at | research/study_area_run.md | “The run carries three link SHAs (`ee21eb13`; two groups failed on bugs fixed in `a17e9177` and were re-run under the same run_uid; UPET again at” |  |
| L1091.4 | kept-at | RUNBOOK.md | “hid 18 finished groups, consolidated only what it counted, and would have burned the hosts holding the rest” |  |
| L1091.5 | kept-at | RUNBOOK.md | “One failed group then left every other group's access computed against an incomplete barrier set, with no recompute rows at all.” |  |
| L1091.6 | kept-at | RUNBOOK.md | “**A consolidate that refuses one source does not stop the run** (link#358).” |  |
| L1091.6 | owed | done | Exercise the driver's carry-on path after a refused consolidate on a real cloud host. | Run B of `data-raw/logs/consolidate_on_finish_369/README.md`: a refused host kept and listed, the other group recomputed |
| L1091.7 | kept-at | research/study_area_run.md | “recompute 154 min at `-j4` (median 2.0 min per group, 597 summed)” |  |
| L1091.8 | kept-at | R/lnk_pipeline_access.R | “A species known present with no barrier in the AOI has none downstream (FALSE), so the mapping code keeps it: as NA it emitted "" for every UPET RB” |  |
| L1091.9 | stale | research/study_area_run.md | “`fresh_default` 19 GB, 5.55 M segments (the 0.68.0 build 11.39 M)” | the size fell with #326; the 31 GB figure stays in the 2026-10-17 subsection |
| L1091.9 | story | planning/archive/2026-10-issue-246-provenanced-province-wide-default-run/README.md | “a first figure of 48 GB double-counted indexes” |  |
| L1091.10 | story | data-raw/logs/consolidate_history_354/README.md | “The persist rows of those old builds are not restored (operator, 2026-10-17: no floodplains item needs them).” |  |
| L1091.10 | kept-at | RUNBOOK.md | “consolidate replaces their rows on the dispatcher by primary key (one key is one build) and never deletes them there by group” |  |

## L1105: Status (2026-10-16) — `default_tuned` reads wet's discharge; BT's MAD minima 0.043 / 0.043 (#331)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1105.6 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1105.1 | kept-at | RUNBOOK.md | “**Where discharge is read from is a bundle setting, `discharge_source`** (#331).” |  |
| L1105.2 | stale | research/habitat_discharge.md | “**0.35** (knowledge, fitted)” | since #480 `default_tuned` takes BT's minima from knowledge (rearing 0.35) or `default` (spawning 0.041); 0.043 is in the table's retired column |
| L1105.2 | kept-at | research/habitat_discharge.md | “BT spawning: the held-out core holds 3 spawning-staged locations, so every step is underpowered” |  |
| L1105.3 | kept-at | research/habitat_discharge_models.md | “What only `cw` keeps is used at under a fifth of the size-matched core rate; what only `mad` keeps is used above it for rearing (1.64)” |  |
| L1105.4 | kept-at | research/habitat_discharge.md | “**Nothing moves while every group is on `cw`**: on NATR one prepare under `default_tuned` re-joined from each source changed `mad_m3s` on 189,092 of” |  |
| L1105.5 | stale | research/habitat_discharge.md | “handed to knowledge with #480” | #343 is closed; the fwapg-fitted values are retired |
| L1105.7 | kept-at | research/habitat_discharge.md | “The 1,178 are in nine Skeena groups fwapg carries no discharge for” |  |
| L1105.7 | kept-at | research/habitat_discharge.md | “No held-out group is in the Skeena.” |  |
| L1105.8 | kept-at | research/habitat_scoring.md | “The `found` floor can confirm a loosening but hardly ever reject one: a band fish avoid produces few locations, so it reads "underpowered", not” |  |
| L1105.8 | kept-at | data-raw/habitat_variants_score.R | “floor_of_record <- opt("floor", "found")” |  |
| L1105.9 | kept-at | data-raw/discharge_wet_load.R | “host holding every month and source (103 M rows) it leaves only the pick” |  |
| L1105.10 | story | planning/archive/2026-10-issue-331-discharge-from-wet/README.md | “Build B's first run died on a full DB volume (62 stale schemas dropped, 40 GB freed)” |  |
| L1105.11 | stale | tests/testthat/test-lnk_pipeline_prepare.R | “Pinned dam ids, re-pinned 2026-10-22 against docker fwapg with cabd.dams” | the test pins the 7 dams now (#345, closed) |

## L1120: Status (2026-10-14, late) — README and descriptions rewritten against the code (#338)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1120.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1120.1 | story | planning/archive/2026-10-issue-338-readme-habitat-connectivity/README.md | “This is the first application of the README convention drafted in the internal conventions repo.” |  |
| L1120.1 | story | planning/archive/2026-10-issue-338-readme-habitat-connectivity/README.md | “CITATION.cff credits New Graph Environment Ltd. for Zenodo, and an invalid ORCID was replaced.” |  |
| L1120.3 | kept-at | RUNBOOK.md | “so dams are excluded from access and (correctly) annotate token2 only” |  |
| L1120.4 | kept-at | RUNBOOK.md | “Token format: `{ACCESS\|SPAWN\|REAR\|""};{NONE\|DAM\|MODELLED\|ASSESSED\|REMEDIATED}[;INTERMITTENT]`” |  |
| L1120.5 | kept-at | research/habitat_rearing_rules.md | “CO none (removed with #310)” |  |
| L1120.6 | kept-at | RUNBOOK.md | “`default_extrabreaks` and `default_rearbreaks` hold older copies of their own and are not synced.” |  |
| L1120.7 | kept-at | RUNBOOK.md | “link's bundles do not carry the file, on the owner's decision (2026-12-17)” |  |
| L1120.8 | story | planning/archive/2026-10-issue-338-readme-habitat-connectivity/README.md | “Code-check, run once over the branch, took 4 reviewer rounds” |  |

## L1132: Status (2026-10-14) — habitat exported per config as Parquet + manifest; nothing published yet (#308)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1132.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1132.1 | kept-at | RUNBOOK.md | “`lnk_scenario_export()` → `manifest.json` → `lnk_catalog()` → `lnk_db_load()`, on the pattern wet set for discharge” |  |
| L1132.1 | owed | done | Publish the habitat export to its bucket prefix. | published on 2026-11-14 (0.82.0), 2026-12-09, 2026-12-25 and 2026-12-30 (0.127.0) |
| L1132.3 | stale | research/access_columns.md | “A barrier 0–5 mm *above* the start: link's `fwa_downstream(…, tolerance = 1)` treats it as downstream through the barrier's ltree” | the gate settles the flags since #349; the DUNC reading is corrected there |
| L1132.4 | kept-at | RUNBOOK.md | “Builds before #282 logged none, so their spawning/rearing ratios are NA and `thresholds_logged` says so” |  |
| L1132.5 | kept-at | RUNBOOK.md | “is unique within a persist schema across groups (measured 2026-10-14: 0 duplicates in 1.83 M `fresh_default` and 3.80 M `fresh` segments)” |  |
| L1132.6 | kept-at | RUNBOOK.md | “Provenance is keyed per finished build, never per dispatch: a dispatch's set of rows grows as its other groups close and depends on which schemas an” |  |
| L1132.7 | kept-at | RUNBOOK.md | “**An export replaces each config it names, wholesale**, so it stops when that would drop a config's group:species pair the root holds” |  |
| L1132.8 | kept-at | RUNBOOK.md | “A provenance file that exists must hold the same *record*, not the same bytes: Parquet's footer names the duckdb version” |  |
| L1132.8 | story | planning/archive/2026-10-issue-308-habitat-export/README.md | “a rebuild two hours and five commits later gave **byte-identical** parts” |  |
| L1132.9 | owed | done | Follow-ups to the export: discharge from wet, the review file, crate registration, the publish gates and versions, and map tiles. | #331, #332, #333, #334 and #335 are closed |
| L1132.9 | owed | #577 | Publish map tiles for the whole province. | already in body |

## L1145: Status (2026-10-13) — source-artifact identity recorded; the vintage gate reads load stamps (#265, #247)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1145.9 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1145.1 | kept-at | RUNBOOK.md | “holds, per host and primitive artifact, the object store's version id, ETag and `Last-Modified`” |  |
| L1145.2 | kept-at | RUNBOOK.md | “The bucket is versioned but cannot be listed (`?versions` is AccessDenied), so an id not recorded at load time is gone for good.” |  |
| L1145.3 | kept-at | RUNBOOK.md | “and `recorded_by` says how strong the record is” |  |
| L1145.4 | kept-at | RUNBOOK.md | “written by `snapshot_bcfp.sh`, which HEADs each object and then reads **that version** (`?versionId=`)” |  |
| L1145.5 | kept-at | RUNBOOK.md | “It says "current at the first probe", never "what was loaded".” |  |
| L1145.5 | owed | #270 | Capture an FWA reload with `data-raw/fwapg_load_capture.sh`, so its tables get loader rows. | #270 is open for it; RUNBOOK §6b: "Not yet run against a real load"; body describes the capture, not the wrapper's first use (add) |
| L1145.6 | kept-at | RUNBOOK.md | “A table with no stamp **fails** as `unstamped`, even when its statistics say it is fresh.” |  |
| L1145.6 | owed | done | Re-snapshot the dispatcher so its primitives carry load stamps. | the 2026-10-23 run used `--refresh-primitives`; both standing machines' stamps are in `data-raw/logs/hosts_ready_439/load_stamps.csv` |
| L1145.7 | kept-at | RUNBOOK.md | “**Its own schema, `provenance`, because it describes the database, not a run.**” |  |
| L1145.8 | kept-at | RUNBOOK.md | “**Source-artifact identity (link#265).**” |  |
| L1145.10 | kept-at | R/lnk_artifact.R | “one NA or unparseable element makes it return NA for EVERY element” |  |
| L1145.11 | kept-at | data-raw/artifact_record.R | “not expand a URI given as dbname, so it is parsed here” |  |
| L1145.12 | kept-at | research/upstream_input_provenance.md | “sends `?versionId=` on the HEAD and every range GET (`CPL_CURL_VERBOSE=YES`). A bad id is a 404” |  |
| L1145.13 | kept-at | RUNBOOK.md | “**`fwapg_sha` is not FWA provenance.** It is the HEAD of the fwapg checkout **when the model runs**” |  |

## L1162: Status (2026-10-12) — DUNC built into `fresh_default`; that schema is mixed-vintage (#328)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1162.2 | story | planning/archive/2026-12-issue-583-grayling-chinook-default-thresholds/task_plan.md | “(date, what landed, owed, facts not worth re-deriving)” |  |
| L1162.1 | stale | research/study_area_run.md | “241 groups at link `ee21eb13` into `fresh_default`” | the mixed-vintage schema was replaced on 2026-10-17 |
| L1162.1 | story | data-raw/logs/dunc_default_328/README.md | “The operator chose this on 2026-10-12, over matching the August build or rebuilding all four” |  |
| L1162.3 | stale | research/access_columns.md | “`fresh_default` is settled but old” | one build of 241 groups since 2026-10-17 |
| L1162.3 | kept-at | RUNBOOK.md | “**A build is the rows of one `run_uid`, never the whole table (link#458).**” |  |
| L1162.4 | kept-at | RUNBOOK.md | “To tell whether two runs read the same FWA data, compare `log_input`'s row counts and sizes, and `artifact_version_id` / `artifact_etag` beside them” |  |
| L1162.5 | kept-at | RUNBOOK.md | “because `default` resolves to the schema `fresh`” |  |
| L1162.5 | kept-at | RUNBOOK.md | “A NULL `run_uid` (a direct `wsg_run_one.R` run, which carries a label instead) is kept under” |  |
| L1162.6 | kept-at | research/access_columns.md | “**`fresh`'s 205 unknown groups** have no run log, and none of their 15.4 million habitat rows has a `streams_access` row, so nothing can be checked” |  |

## L1172: Status (2026-10-11) — BT habitat disagrees with bcfishpass segment by segment because of where streams break (#324)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1172.1 | kept-at | research/bcfp_segmentation_parity.md | “PCEA BT rearing read +1.87 % against bcfishpass after the lake-connection-line split” |  |
| L1172.2 | stale | research/bcfp_segmentation_parity.md | “keeps the downstream-most position per flow path, per species, never on the union” | overtaken by #326: link breaks only for present species, at the reduced post-lift set |
| L1172.2 | kept-at | research/bcfp_segmentation_parity.md | “bcfishpass builds its 15 % (CH, CM, CO, PK, SK) and 20 % (ST, WCT) barriers only in groups where those species are present” |  |
| L1172.3 | kept-at | research/bcfp_segmentation_parity.md | “Where link split one bcfishpass segment, its pieces sat either side of the average” |  |
| L1172.3 | stale | research/bcfp_segmentation_parity.md | “The segmentation movement of 71–85 km per BT-only group is gone.” | present-tense claim about link's finer segments ended with #326 |
| L1172.4 | kept-at | research/bcfp_segmentation_parity.md | “From `data-raw/logs/rearing_diff_324/<wsg>_bt_mechanism_net.csv`, scope `rearing`. Segmentation is rear gradient plus connectivity” |  |
| L1172.5 | kept-at | research/bcfp_segmentation_parity.md | “so a segment at exactly the minimum spawns in link and not in bcfishpass (BT at 2.0 m: PCEA 1.78, FINA 4.58, PARS 5.49 km link-only)” |  |
| L1172.6 | kept-at | research/bcfp_segmentation_parity.md | “It was −8.37 km on PCEA's connection lines (offset by +0.17 km of link-only rearing;” |  |
| L1172.6 | stale | RUNBOOK.md | “the `bcfishpass` bundle sets `rear_stream_order_bypass = yes` for BT, CH, CO, ST and WCT since #326” | the bundle no longer sets `no`, and frs_order_child() now takes channel_width_max and gradient_max |
| L1172.7 | kept-at | research/bcfp_segmentation_parity.md | “cuts both networks into their measure-interval overlaps per `blue_line_key`, carries each side's attributes onto every piece, and stops unless the” |  |
| L1172.8 | owed | done | Break only where a present species' access changes in both configs, and decide the order-1 exception and a strict spawning test for the bcfishpass config. | #326 closed; research/bcfp_segmentation_parity.md, "Decisions in force": exception taken, `>` declined 2026-10-27 |
| L1172.9 | owed | done | Explain or remove the 1.8 km PCEA access residual. | the gate (#349) settles persisted flags on streams_access; after #326 PCEA rearing differs by 0.1 / 1.2 km; research/bcfp_segmentation_parity.md records it as "Cause not established" |
| L1172.10 | owed | done | Decide whether default rears order-1 lines off large rivers on a measured width. | #327 closed: declined by the owner 2026-11-23, research/habitat_rearing_rules.md, "Order-1 streams off large rivers on a measured width" |
| L1172.11 | kept-at | research/bcfp_segmentation_parity.md | “Only an overlap join, which reconciles both networks, sees segment-level disagreement.” |  |
| L1172.12 | kept-at | research/bcfp_segmentation_parity.md | “Pieces under 1 cm are dropped: within each side a segment's upstream measure can overshoot the next segment's start by up to 3.93 mm (inherited from” |  |
| L1172.12 | stale | research/bcfp_segmentation_parity.md | “PCEA 106,079 → 39,566, FINA 70,329 → 30,136” | the 2.8 times ratio is from before #326; link now holds about as many segments as bcfishpass under the bcfishpass config |
| L1172.13 | stale | research/bcfp_segmentation_parity.md | “A break set is built for each species in `cfg$species` that `lnk_presence()` finds present in the group” | since #326 CH and ST build no break set in a group where they are absent |
| L1172.14 | kept-at | research/bcfp_segmentation_parity.md | “Its BT, CH, CO, ST and WCT rearing admits an order-1 line with parent order ≥ 5 whose channel width is below the minimum” |  |
| L1172.15 | kept-at | research/bcfp_segmentation_parity.md | “The five scripts differ, and each difference changes where streams break” |  |
| L1172.16 | kept-at | research/bcfp_segmentation_parity.md | “Each bcfishpass segment joins only the link piece starting at the same measure, and link's extra pieces drop out.” |  |

## L1192: Status (2026-10-09) — `rearing_km` means one thing in link's WSG rollups (#319)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1192.1 | kept-at | RUNBOOK.md | “`rearing_km` leaves them out and its default `rearing_lake_connection_km` carries them (0 where there are none)” |  |
| L1192.2 | kept-at | RUNBOOK.md | “`rearing_km` means one thing in link's WSG rollups (#319).” |  |
| L1192.3 | kept-at | RUNBOOK.md | “That reaches the validator's cost, and `data-raw/parity_crosssection.R` / `wsg_vignette_data.R` apply the same predicate” |  |
| L1192.4 | kept-at | RUNBOOK.md | “to `fresh.streams_vw_bcfp`, which carries `edge_type` and `waterbody_key`” |  |
| L1192.5 | kept-at | RUNBOOK.md | “About half of in-lake fish records (bcfishobs A / B) sit on a 1450 line, because a lake fish is matched to the nearest line” |  |
| L1192.6 | kept-at | research/habitat_rearing_km.md | “The older one-off script with its own SQL (`data-raw/exp_gradient_extra_breaks.R`) still sums the flag.” |  |
| L1192.7 | kept-at | research/habitat_rearing_km.md | “(bcfishpass config, BT rearing km, link / bcfp, `parity_crosssection_{before,after}.txt`)” |  |
| L1192.8 | kept-at | research/habitat_rearing_km.md | “25 of 25 pairs pass both times; accessible and spawning do not move.” |  |
| L1192.9 | kept-at | research/habitat_rearing_km.md | “#284's `habitat_change.csv` reproduces 36 of 36 under the new default” |  |
| L1192.10 | kept-at | research/habitat_validation.md | “so `default` carried about 911 km *more* BT rearing and the 1,592 km gap was those lines” |  |
| L1192.11 | kept-at | research/README.md | “habitat_rearing_km.md” |  |
| L1192.12 | kept-at | research/habitat_rearing_km.md | “The earlier scores keep their numbers for the species they scored.” |  |
| L1192.13 | kept-at | data-raw/habitat_score/README.md | “Per-threshold ladders are retired.” |  |
| L1192.13 | log | data-raw/logs/lake_connection_319/README.md | “cannot run at any HEAD after #307: the variant bundles `extends: default` by name, `default`'s thresholds have changed, and the script stops” |  |
| L1192.14 | kept-at | research/habitat_rearing_km.md | “SK and KO do (KO KOTL about 310 km), so a re-score would move the in-sample KO cost rows; no verdict reads them.” |  |
| L1192.15 | moved-to | RUNBOOK.md | **A query that hangs on one group whose rows were just written is usually stale planner statistics, not the SQL.** |  |
| L1192.15 | kept-at | RUNBOOK.md | “**Always terminate the server-side backend**” |  |

## L1211: Status (2026-10-08) — lake connection lines kept out of rearing km (#317)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1211.1 | kept-at | RUNBOOK.md | “them as `rearing_lake_connection` (km), out of `rearing` and `rearing_lake` km, on the link side and the bcfishpass side alike” |  |
| L1211.2 | kept-at | research/habitat_rearing_km.md | “lake km are flow lines. Connection lines stay in the flag and the rollups report them apart.” |  |
| L1211.3 | kept-at | RUNBOOK.md | “so a lake's line km grow with its tributary count. Adams Lake holds 148.8 km of 1450 against 62.8 km of 1200.” |  |
| L1211.4 | kept-at | RUNBOOK.md | “The L rule still admits 1450, so `cluster_rearing` still joins inlet rearing to the lake. Nothing re-classifies.” |  |
| L1211.5 | kept-at | RUNBOOK.md | “which is lake-polygon lines on 1450, NULL-safe” |  |
| L1211.6 | stale | RUNBOOK.md | “`rearing_km` means one thing in link's WSG rollups (#319).” | the default changed the next day |
| L1211.7 | kept-at | research/habitat_rearing_km.md | “(ADMS, NATR, #310 run B; km)” |  |
| L1211.8 | kept-at | research/habitat_rearing_km.md | “**ADMS CH and CO stay above bcfishpass**” |  |
| L1211.9 | kept-at | research/habitat_rearing_km.md | “On the bcfishpass config SK rearing reads 0.0 % against the reference in BULK, CHWK, NASR, NECR, QUES and THOM” |  |
| L1211.10 | kept-at | RUNBOOK.md | “KO 62 % on NATR. For SK the drop is the same on the bcfishpass side; KO has no bcfishpass reference.” |  |
| L1211.11 | kept-at | research/habitat_rearing_km.md | “The FWA connectors among them (1450, "Construction line, connection") join each tributary mouth to the lake's main-flow line (1200).” |  |
| L1211.12 | kept-at | research/habitat_rearing_km.md | “The rule applies on both sides: bcfishpass counts connection lines too” |  |
| L1211.13 | kept-at | research/habitat_rearing_km.md | “which has no CH or CO lake rearing there; what remains is lake flow lines” |  |
| L1211.14 | kept-at | data-raw/compare_rollups.R | “rearing_lake km and reports them as rearing_lake_connection. A” |  |

## L1229: Status (2026-10-07, late) — `default`'s lake and wetland rearing connected to spawning; lake centrelines rear (#310)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1229.1 | kept-at | RUNBOOK.md | “`default` uses 10 km for every lake/wetland rearer except SK and KO.” |  |
| L1229.2 | kept-at | RUNBOOK.md | “Lake and wetland rearing connected to spawning; lake centrelines in `rearing` (link#310).” |  |
| L1229.3 | kept-at | RUNBOOK.md | “put `requires_connected: spawning` + `connected_distance_max` on the species' **first** rear L / W rule” |  |
| L1229.4 | kept-at | research/habitat_rearing_km.md | “the additive L rule admits lake and reservoir lines (`1000/1100/1200/1250/1300/1350/1400/1450/1475`) with `thresholds: false`” |  |
| L1229.5 | kept-at | research/habitat_rearing_km.md | “SK and KO are unchanged: a rearing test anchored on spawning would be circular for them, and the builder refuses it.” |  |
| L1229.6 | kept-at | R/lnk_rules_build.R | “is retired (#310): connect lake / wetland rearing to” |  |
| L1229.7 | kept-at | RUNBOOK.md | “**Rollups split `rearing` km by the polygon each line sits in, not by edge type.**” |  |
| L1229.8 | log | data-raw/logs/lake_connected_310/README.md | “were re-classified twice (classify + connect) on the **same segmentation**” |  |
| L1229.9 | kept-at | research/habitat_rearing_km.md | “+237 to +255 km per species on ADMS (SK and KO 0) and +408 to +525 km on NATR” |  |
| L1229.10 | kept-at | research/habitat_rearing_km.md | “Hectares and centreline km follow different tests.” |  |
| L1229.11 | stale | research/habitat_rearing_km.md | “Connection lines stay in the flag and the rollups report them apart.” | #317 closed it 2026-10-08; ADMS CH is +38.9 % since |
| L1229.12 | kept-at | RUNBOOK.md | “So a lake's hectares and its km follow different tests.” |  |
| L1229.13 | kept-at | RUNBOOK.md | “since fresh 0.57.0 so does its `lake_rearing` bucket, with the rule's `lake_ha_min` on each (link#511)” |  |
| L1229.14 | kept-at | RUNBOOK.md | “`fwa_waterbodies`, which has no row for ~23,000 km of lake/wetland/reservoir lines” |  |
| L1229.15 | kept-at | research/habitat_rearing_km.md | “CT and DV carry the values but are inert (no thresholds row, so no rules)” |  |
| L1229.16 | kept-at | RUNBOOK.md | “**The spawning anchor is fresh's first rear L or W rule** (`fresh::frs_habitat_connect()`). In the additive branch W comes before L.” |  |

## L1249: Status (2026-10-07) — fresh v0.39.0 pinned; a wetland floor bounds both wetland rear rules (#311)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1249.1 | kept-at | RUNBOOK.md | “fresh compiles a W rule's `wetland_ha_min` into the main rear predicate” |  |
| L1249.1 | stale | RUNBOOK.md | “**The pin is fresh v0.62.0** since the link release that closed #657” | the v0.39.0 pin |
| L1249.2 | stale | research/habitat_rearing_rules.md | “Every wetland-rearing species in `default` is on the stream door, so in `default` the floor bounds only the W polygon rule over mainlines 1000 / 1100” | #364 moved the 1050 / 1150 lines to the stream door, which has no floor |
| L1249.2 | kept-at | research/habitat_rearing_rules.md | “Mainlines (1000 / 1100) in sub-floor wetlands still rear through the stream rule, which has no waterbody test” |  |
| L1249.3 | kept-at | RUNBOOK.md | “fresh takes the **first** W rule in `rear:` as the `wetland_rearing` bucket rule and as the `requires_connected` anchor” |  |
| L1249.4 | kept-at | R/lnk_rules_build.R | “would stop meaning "no W rule"” |  |
| L1249.5 | kept-at | RUNBOOK.md | “A species with no floor keeps the unfloored carve-out in its old place, so the `bcfishpass` rules are byte-identical.” |  |
| L1249.6 | log | data-raw/logs/wetland_floor_311/README.md | “then re-classified three ways on the **same segmentation**” |  |
| L1249.7 | kept-at | research/habitat_rearing_rules.md | “fresh gives as an upper bound: 26.6 here, about 26.4 there” |  |
| L1249.8 | kept-at | research/habitat_rearing_rules.md | “Across the four groups the floor removed 198.8 km (2,078 segment-species) of rearing” |  |
| L1249.9 | kept-at | research/habitat_rearing_rules.md | “3 of 2,265 species-locations on rearing are lost.” |  |
| L1249.10 | kept-at | research/habitat_rearing_rules.md | “The measurements below were taken on the earlier, floored wetland-flow rule.” |  |
| L1249.11 | owed | done | Re-prep the cloud hosts for the fresh 0.39.0 pin before the next dispatch. | many dispatches and pins since; a cloud host installs fresh at prep from the pin (RUNBOOK §8d) and lnk_preflight_fresh() refuses an older one |
| L1249.12 | kept-at | research/habitat_rearing_rules.md | “The floor's value (1 ha) was not calibrated” |  |
| L1249.13 | moved-to | RUNBOOK.md | **Compare two fresh versions from scratch libraries, never by reinstalling the shared one.** |  |
| L1249.14 | kept-at | R/lnk_habitat_validate.R | “Character vector of `match_type` classes (first letter) to keep” |  |
| L1249.15 | kept-at | research/habitat_rearing_rules.md | “The wetland-flow rule is written as edge codes in both `edge_types` modes since #364” |  |
| L1249.15 | stale | RUNBOOK.md | “The rule is emitted as `edge_types_explicit: [1050, 1150]` in both edge modes, because fresh's `wetland` category is 1700 shorelines.” | the mode no longer changes what the rule matches |

## L1268: Status (2026-10-06, night) — fresh v0.37.0: area-only, spawning-connected buckets (fresh#240)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1268.1 | kept-at | RUNBOOK.md | “A polygon keeps `lake_rearing` / `wetland_rearing` when same-species spawning lies on it” |  |
| L1268.2 | kept-at | research/habitat_rearing_rules.md | “The buckets roughly double (NATR BT lake 310 → 521 km, wetland 684 → 1,287 km).” |  |
| L1268.3 | kept-at | RUNBOOK.md | “it refuses the keys on any other rule (`.frs_validate_rear_connected()`)” |  |
| L1268.4 | stale | RUNBOOK.md | “`rear_lake_connected_distance_max` / `rear_wetland_connected_distance_max` (m) put `requires_connected: spawning`” | fixed in #310, as the block says |
| L1268.5 | owed | done | Connect default's lake and wetland rearing to spawning, and stamp only the first rear L / W rule. | #310 closed, NEWS 0.61.0 |
| L1268.6 | story | planning/archive/2026-10-issue-310-lake-wetland-connected/findings.md | “Operator, 2026-10-06 on #307's PR; revised 2026-10-07.” |  |
| L1268.7 | kept-at | research/default_vs_bcfishpass.md | “CO uses small lakes and ponds to overwinter, so it has no floor.” |  |
| L1268.7 | story | planning/archive/2026-10-issue-310-lake-wetland-connected/findings.md | “This corrects this issue's first draft, which read the operator's” |  |
| L1268.8 | kept-at | research/habitat_rearing_km.md | “so they count in `rearing`” |  |
| L1268.9 | kept-at | RUNBOOK.md | “`lake_rearing` / `wetland_rearing` are hectares of the same water; never add a km to a ha.” |  |
| L1268.10 | kept-at | R/lnk_rollup_wsg.R | “Reservoirs count as lakes.” |  |
| L1268.11 | kept-at | research/habitat_rearing_km.md | “SK and KO have none (their spawning is anchored to their lake rearing)” |  |
| L1268.12 | kept-at | RUNBOOK.md | “That is the only rule fresh reads for the bucket” |  |
| L1268.13 | stale | data-raw/logs/prefilter_409/README.md | “group-matched connectivity passes” | fresh#242 closed: since fresh 0.46.0 the connectivity passes match on the group as well |
| L1268.14 | story | NEWS.md | “Lake and wetland buckets are sized by polygon area alone” |  |

## L1286: Status (2026-10-06, late) — `default`'s MAD ranges from its own width minima (#307)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1286.1 | kept-at | research/habitat_discharge.md | “The conversion makes the two models test the same biological stream size two ways” |  |
| L1286.2 | kept-at | research/habitat_discharge.md | “Each width minimum maps to the median `mad_m3s` on `fresh_default` stream segments” |  |
| L1286.3 | kept-at | research/habitat_discharge.md | “0.20 (converted from the earlier 4 m width; kept as a placeholder at 3 m, #583)” |  |
| L1286.4 | kept-at | RUNBOOK.md | “(#307: spawning 2 m → 0.041, rearing 1.5 m → 0.021 m³/s” |  |
| L1286.5 | kept-at | research/habitat_discharge.md | “KO rearing is lake-only, so KO has a spawning range only.” |  |
| L1286.6 | kept-at | research/habitat_discharge.md | “it reproduces #302's ad hoc query exactly: n 36,601 / 24,509 / 5,977 at 1.5 / 2 / 4 m” |  |
| L1286.7 | kept-at | research/habitat_discharge.md | “`mad` and `cw` agree to about 5 % after connect” |  |
| L1286.7 | stale | research/habitat_discharge.md | “`default_tuned` carried link's observed ranges until #480 and reads knowledge's fitted ones now” | default_tuned no longer keeps the observed ranges |
| L1286.8 | kept-at | research/habitat_discharge.md | “`habitat_thresholds_307/README.md`, link at the time” |  |
| L1286.9 | kept-at | research/habitat_discharge.md | “The conversion is a width equivalence, not a habitat-use estimate, and unscored.” |  |
| L1286.10 | kept-at | research/habitat_discharge.md | “(NATR BT lake 521 → 304 km, wetland 1,287 → 710 km) because fresh gated them on a rear range” |  |
| L1286.10 | stale | RUNBOOK.md | “Since #310 `default`'s buckets keep only polygons connected to same-species spawning, except SK's and KO's” | "the buckets still ignore spawning connectivity" ended with #310 |
| L1286.11 | stale | data-raw/habitat_score/README.md | “The ladder inputs (`variants.csv` and `wsg_roles.csv` for #284, `variants_302.csv` and `wsg_roles_302.csv`” | ladders retired with #480, inputs in git history; build one from a commit before #480 |
| L1286.12 | kept-at | data-raw/build_rules.R | “Commit a rules.yaml only where its body moved: the `# Generated:` date changes on every run.” |  |
| L1286.13 | log | data-raw/logs/habitat_thresholds_307/README.md | “NATR is one of only two groups holding all four species (BT, GR, KO and RB).” |  |

## L1319: Status (2026-10-06) — discharge filled on river-polygon main stems (#305)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1319.1 | kept-at | research/habitat_discharge_models.md | “every verdict that read "`cw` closer" or "`cw`-only habitat" now reads "`cw`-only not habitat" or "differ only on little-used water"” |  |
| L1319.2 | stale | research/habitat_discharge_models.md | “set in `default_tuned` and, since #480, `default_mad`, and since #598 `default_minimal_mad`” | no longer default_tuned only; the edge 1250 rule itself still holds and follows in the same paragraph |
| L1319.3 | kept-at | RUNBOOK.md | “the nearest valued line upstream on its `blue_line_key` (a lower bound)” |  |
| L1319.4 | kept-at | RUNBOOK.md | “else the nearest valued line downstream on it;” |  |
| L1319.5 | kept-at | RUNBOOK.md | “else the largest value on any line upstream of it, which reaches a river with no value anywhere (the Beatton).” |  |
| L1319.6 | kept-at | RUNBOOK.md | “**Where it runs.** Only in groups the table covers” |  |
| L1319.7 | kept-at | research/habitat_discharge_models.md | “The same comparison on #300's segmentation” |  |
| L1319.8 | kept-at | research/habitat_discharge_models.md | “BT rearing's `cw`-only band keeps 52 of its 246 locations” |  |
| L1319.9 | kept-at | research/habitat_discharge_models.md | “BT rearing 13,526 → 9,205 km (−32.0 %)” |  |
| L1319.10 | kept-at | research/habitat_discharge_models.md | “**#300's `cw`-favouring verdicts were the discharge gap.**” |  |
| L1319.11 | kept-at | RUNBOOK.md | “What is left is mostly 1,862 km of NULL-valued rows in 12 northern groups whose tributaries are NULL too.” |  |
| L1319.12 | kept-at | research/habitat_discharge_models.md | “The fill is a bundle knob, `pipeline: discharge_fill`” |  |
| L1319.13 | kept-at | research/habitat_discharge_models.md | “Two gates decide where it runs” |  |
| L1319.14 | kept-at | research/habitat_discharge_models.md | “edge 1250 is 28,122 km, of which 6,243 km (22 %) has no value (the "most" holds only province-wide)” |  |
| L1319.15 | kept-at | research/habitat_discharge_models.md | “330 km is the Beatton in UBTN, with no row anywhere along its line” |  |
| L1319.16 | kept-at | research/habitat_discharge_models.md | “The receiving river is never used (the Beatton would take the Peace).” |  |
| L1319.17 | kept-at | RUNBOOK.md | “until fresh 0.57.0 it also typed a subquery's columns `text` (#305, #511)” |  |
| L1319.18 | kept-at | RUNBOOK.md | “**Recorded state.** The applied state is logged per WSG (`<schema>.log.discharge_fill`).” |  |
| L1319.19 | kept-at | RUNBOOK.md | “The validator refuses a WSG logged with another state than its `cfg` applies” |  |
| L1319.20 | kept-at | data-raw/habitat_score/README.md | “The score takes each variant's fill from `built.csv`, not from its bundle, and stops when a variant's rows disagree.” |  |
| L1319.21 | kept-at | research/habitat_discharge_models.md | “a `built.csv` row from before the fill has none and reads as raw” |  |
| L1319.22 | kept-at | research/habitat_discharge_models.md | “masking one valued line says little (its neighbour shares its fundamental watershed;” |  |

## L1360: Status (2026-10-03) — `cw` against `mad`, scored on observations (#300)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1360.1 | kept-at | research/habitat_discharge_models.md | “`mad` drops river-polygon main stems because they carry no discharge, and those are the most-used reaches” |  |
| L1360.2 | kept-at | research/habitat_discharge_models.md | “13,526 → 8,703 km (−35.7 %)” |  |
| L1360.3 | kept-at | research/habitat_discharge_models.md | “**The `cw`-only band is two kinds of water, and one carries the verdict**” |  |
| L1360.4 | kept-at | research/habitat_discharge_models.md | “It holds 204 of the band's 246 locations, at 40 per 100 km against the core's 15.” |  |
| L1360.5 | kept-at | research/habitat_discharge_models.md | “`cw`-only rearing is used at 0.22 of the size-matched core (42 found, 192 expected)” |  |
| L1360.6 | stale | research/habitat_discharge_models.md | “**#300's `cw`-favouring verdicts were the discharge gap.**” | re-scored with the fill (#305) and on wet (#331): `mad` is the closer model for BT; the 2026-10-03 table is kept above it |
| L1360.7 | owed | done | Fill discharge on river-polygon main stems before any group moves to mad. | #305 closed, NEWS 0.58.0; default_tuned, default_mad and default_minimal_mad put every group on mad with the fill |
| L1360.8 | kept-at | research/habitat_discharge_models.md | “The comparison asks, in `default_tuned` at its landed ranges, whether the habitat each model keeps and the other drops is where fish are.” |  |
| L1360.9 | kept-at | data-raw/habitat_score/README.md | “A row with an empty `column` that is not the base changes the habitat model and nothing else.” |  |
| L1360.10 | kept-at | data-raw/habitat_score/README.md | “**Model-only variants** (#300): the base with some groups on `mad`.” |  |
| L1360.11 | kept-at | data-raw/habitat_score/README.md | “both scripts take that bundle as `--base`, stopping when the two disagree” |  |
| L1360.12 | kept-at | data-raw/habitat_score/README.md | “It must be on `mad`, step from the base, name its species” |  |
| L1360.13 | kept-at | data-raw/habitat_score/README.md | “(1, 2, 3, 4+, merged upward while a class's core holds fewer than 10 locations)” |  |
| L1360.14 | kept-at | data-raw/habitat_score/README.md | “`habitat_variants_build.R --step=bundles` writes the variant bundles to `--out` and stops, touching no schema.” |  |
| L1360.14 | stale | data-raw/habitat_score/README.md | “both scripts refuse a variants row with a `column` (one threshold cell stepped out from the base)” | #302's ladder bundles cannot be regenerated at HEAD at all since #480 |
| L1360.15 | story | NEWS.md | “Re-scoring #284 and #302 reproduces their outputs.” |  |
| L1360.16 | kept-at | research/habitat_discharge_models.md | “GR has almost no small-water core (30 km and no locations in orders 1–3), so every class merged and its 0.49 rests on no size control” |  |

## L1391: Status (2026-10-02, late) — MAD ranges for BT, GR, KO and RB in `default_tuned` (#302)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1391.1 | stale | research/habitat_discharge.md | “link's observed minima below (#302, #331) are retired” | since #480 default_tuned reads knowledge's published table and puts every group on `mad` |
| L1391.2 | kept-at | research/habitat_discharge_scoring.md | “By the rule fixed before the run, BT, GR and RB rearing and BT and GR spawning stay at P10” |  |
| L1391.3 | kept-at | research/habitat_discharge_scoring.md | “at P10 a `mad` group keeps at least a third less BT rearing and at least four-fifths less GR rearing than `cw`” |  |
| L1391.4 | kept-at | research/habitat_discharge_scoring.md | “**What the anchor costs.**” |  |
| L1391.5 | stale | data-raw/habitat_score/README.md | “Per-threshold ladders are retired.” | the ladder walk is no longer reachable; `--floor`, `model`, `set` and `--working-prefix` remain and are documented in the README and the scripts' headers |
| L1391.6 | kept-at | research/habitat_discharge_scoring.md | “(taken from fresh's compiled SQL, not `rules.yaml`)” |  |
| L1391.6 | owed | done | File a fresh issue on lake rules including reservoirs while the bucket does not. | fresh#250, closed by fresh 0.57.0, which link took in #511 |
| L1391.7 | kept-at | research/habitat_discharge_scoring.md | “since the score labels each segment by the first step whose flags differ” |  |

## L1417: Status (2026-10-02) — the validator scores each group on its own model (#299)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1417.1 | kept-at | RUNBOOK.md | “A `mad` group's predicates and size relaxation read `mad_m3s`, joined from the discharge table on `linear_feature_id`” |  |
| L1417.2 | kept-at | RUNBOOK.md | “To score a run made with a swapped method table, swap it on the same `cfg` object” |  |
| L1417.2 | stale | RUNBOOK.md | “fresh 0.62.0 exports the three functions link used to take with `getFromNamespace()`” | the internal `.frs_habitat_models()` through `.lnk_wsg_model()` is now fresh's export |
| L1417.3 | kept-at | R/lnk_habitat_validate.R | “The `width` labels below mean that size on either model; `model` and `mad_m3s` split them” |  |
| L1417.4 | kept-at | research/habitat_validation.md | “**Size model per group:** each group is re-tested on the model the bundle's `parameters_habitat_method.csv` gives it” |  |
| L1417.5 | kept-at | research/habitat_validation.md | “The validator uses the method table of the `cfg` it is given” |  |
| L1417.6 | moved-to | research/habitat_validation.md | so the error reads as extra `post_predicate` misses |  |
| L1417.7 | moved-to | research/habitat_validation.md | `no_mad_threshold` is a floor and not a count |  |

## L1436: Status (2026-10-01) — per-WSG `cw`/`mad` habitat model threaded (#286)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1436.1 | kept-at | RUNBOOK.md | “`lnk_pipeline_classify()` passes it to `fresh::frs_habitat_classify(params_method =)`” |  |
| L1436.2 | stale | RUNBOOK.md | “`default_tuned`, `default_mad` and `default_minimal_mad` put every group on `mad` (#480, #598)” | not all bundles are `cw` now; default's own table still is, and RUNBOOK §7 still says "Every shipped bundle is all `cw`" (see notes5.md) |
| L1436.2 | kept-at | RUNBOOK.md | “Moving a group is a reviewed row edit, which moves `config_hash`.” |  |
| L1436.3 | kept-at | RUNBOOK.md | “every group, survives breaking, and is **never persisted** (`cols_streams` does not carry it)” |  |
| L1436.4 | stale | RUNBOOK.md | “**The pin is fresh v0.62.0** since the link release that closed #657” |  |
| L1436.4 | owed | done | Re-prep the cloud hosts for the fresh 0.35.0 floor before the next dispatch. | later pins and several dispatches since; prep installs fresh from the pin and the preflight refuses an older one |
| L1436.5 | kept-at | RUNBOOK.md | “(ADMS and BULK `streams_habitat` digests identical against main on fresh 0.33.0 and 0.36.2,” |  |
| L1436.6 | kept-at | RUNBOOK.md | “A group the table does not list is `cw`.” |  |
| L1436.7 | kept-at | RUNBOOK.md | “`sync_bcfishpass_csvs.R` syncs any entry with that exact source and auto-merges it unless an output token moves” |  |
| L1436.8 | kept-at | RUNBOOK.md | “A segment with NULL `mad_m3s` fails every mad test, so a `mad` group without coverage loses all of its stream habitat with no error. BULK has none in” |  |
| L1436.9 | stale | RUNBOOK.md | “(`lnk_db_conn()` with no arguments reads `PG*`, else `PG_*_SHARE`, as `fresh::frs_db_conn()` does (#288)” | the two resolve alike since link 0.87.0 |
| L1436.10 | kept-at | RUNBOOK.md | “**`lnk_habitat_validate()` scores each group on its own model** (#299), from the `cfg` it is handed” |  |

## L1461: Status (2026-09-29) — #284 step 5: BT `rear_gradient_max` 0.1349 scored and held

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1461.1 | kept-at | research/habitat_scoring.md | “Every threshold variant is scored on the **same segmentation**.” |  |
| L1461.2 | kept-at | research/habitat_validation.md | “prepares each group once under `default` and re-classifies it per threshold variant into `score284_<variant>`” |  |
| L1461.3 | kept-at | research/habitat_validation.md | “locations per km on the segments the step moves against the core every step agrees on” |  |
| L1461.4 | kept-at | data-raw/habitat_score/README.md | “Everything species-specific is here, and neither script names a species.” |  |
| L1461.5 | kept-at | research/habitat_scoring.md | “The walk** goes outward from `default` and stops at the first step not taken.” |  |
| L1461.6 | kept-at | research/habitat_scoring.md | “As first planned the rule could not have decided five of the six steps, so the held-out BT set was widened” |  |
| L1461.7 | kept-at | research/habitat_scoring.md | “**19,133 → 20,237 km, +1,105 km (+5.8 %)** across the 12 groups” |  |
| L1461.8 | kept-at | research/habitat_scoring.md | “Core rearing thins from 24.6 to 19.3 to 10.2 per 100 km across the low, mid and high thirds” |  |
| L1461.9 | kept-at | research/habitat_scoring.md | “The `found` floor can confirm a loosening but hardly ever reject one” |  |
| L1461.10 | kept-at | data-raw/habitat_variants_build.R | “reused only when it was built from this commit with a clean tree” |  |
| L1461.11 | kept-at | research/habitat_scoring.md | “loosening removed 1.1 km of rearing (BULK, KOTL, LILL; 0.07 km held out) while adding 1,365 km, when a newly admitted segment merges clusters” |  |

## L1493: Status (2026-09-26, late) — observation validation (#283)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1493.1 | kept-at | research/habitat_validation.md | “prepares each group once under `default` and re-classifies it per threshold variant into `score284_<variant>`” |  |
| L1493.2 | kept-at | research/habitat_validation.md | “It also reads `<schema>.log` and stops on a group built by another config” |  |
| L1493.3 | kept-at | RUNBOOK.md | “**`id_segment IN (…)` is cartesian against the persist schema** (link#203).” |  |
| L1493.4 | kept-at | R/lnk_habitat_validate.R | “`pipeline.schema` is not a reliable guide to which schema it built” |  |
| L1493.5 | kept-at | research/habitat_scoring.md | “Use the any-stage capture and `share_spawning_outside_uhc`.” |  |
| L1493.6 | kept-at | research/habitat_validation.md | “BT `rear_gradient_max` 0.1349 is the snapped P95 of these same BT+DV locations” |  |
| L1493.7 | kept-at | research/habitat_validation.md | “counting them was 63 % of BT absences in the first draft” |  |
| L1493.7 | kept-at | data-raw/habitat_validate.R | “toupper(NULL) is character(0), so test length, not NULL.” |  |

## L1517: Status (2026-09-25) — per-bundle habitat thresholds (#282); #284 parked

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1517.1 | kept-at | RUNBOOK.md | “**bcfishpass's copy is frozen.** It is fresh's file byte-for-byte” |  |
| L1517.1 | stale | RUNBOOK.md | “`default_tuned`'s values come from knowledge's published table through `data-raw/thresholds_knowledge_fill.R` since #480” | #284's calibrated values are retired |
| L1517.2 | kept-at | RUNBOOK.md | “Before #282 no shipped bundle extended anything, and all three of those were broken.” |  |
| L1517.3 | stale | RUNBOOK.md | “so two builds from the same inputs give every barrier the same id (link#367; verified on ADMS and ELKR)” | the block already says it is superseded |

## L1542: Status (2026-09-26, late) — observation pooling is data (#290); #284 step 5 unparked

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1542.1 | kept-at | research/species_pooling.md | “So the rule is data, one dated and sourced row per decision, and the state of knowledge accrues as rows.” |  |
| L1542.2 | kept-at | research/species_pooling.md | “`scope_level` (`province`, `region`, `subregion`, `wsg`)” |  |
| L1542.3 | kept-at | research/species_pooling.md | “The region is the first segment of each group's **outlet** `wscode_ltree`” |  |
| L1542.4 | kept-at | research/species_pooling.md | “`species_obs` (the evidence: a species, a group from `species_groups.csv`” |  |
| L1542.5 | kept-at | R/lnk_species_pooling.R | “The tool knows nothing about any particular species” |  |
| L1542.6 | kept-at | research/species_pooling.md | “the Skeena pooled only above Hazelton (BULK, MORR, KISP, BABL, BABR, SUST, MSKE, USKE)” |  |
| L1542.7 | kept-at | research/species_pooling.md | “Skeena DV is **not** a legacy name. It is still 86 % or more of char records in every decade” |  |
| L1542.8 | kept-at | research/species_pooling.md | “(the row pools only records dated in or before that year; an undated record does not qualify; empty in every row today)” |  |
| L1542.9 | kept-at | research/species_pooling.md | “Each scenario is a scratch tracker run through the threshold producer (`scenarios.csv`, `data-raw/species_pooling_evidence.R`)” |  |
| L1542.10 | kept-at | R/lnk_species_pooling.R | “pooling Dolly Varden records into bull trout, or all salmon together, is a row in the tracker” |  |
| L1542.11 | stale | research/species_pooling.md | “(retired with #480: `default_tuned` reads knowledge's 0.1049)” | 0.1349 is in no bundle |
| L1542.12 | kept-at | research/species_pooling.md | “Under the adopted split the P95 is 0.1309, only **0.0009** above the 0.13 line where the result drops to 0.1249” |  |
| L1542.13 | kept-at | research/species_pooling.md | “S3 no Skeena and interior rows limited to records before 1995 (`obs_year_max` 1994)” |  |
| L1542.14 | owed | done | Score both 0.1249 and 0.1349 in #284 step 5. | research/habitat_scoring.md: both steps to 0.1349 taken; #284 closed |
| L1542.15 | kept-at | research/species_pooling.md | “Before the tracker every one of those 33 pooled, because the rule was "wherever BT is present".” |  |
| L1542.16 | kept-at | research/species_pooling.md | “The adopted split keeps the 1,077 above Hazelton and drops the 852 below.” |  |
| L1542.17 | kept-at | research/species_pooling.md | “the 4 Skeena groups below Hazelton (KLUM, LKEL, LSKE, ZYMO) and the 29 in unlisted regions” |  |
| L1542.18 | kept-at | R/lnk_species_pooling.R | “optional; without a tracker nothing is pooled” |  |
| L1542.18 | kept-at | research/habitat_validation.md | “The driver resolves it once, from the first bundle that declares a tracker” |  |
| L1542.19 | kept-at | data-raw/query_habitat_thresholds_obs.R | “Keyed by WSG code (never by row position): cfg's WSGs, looked up in each.” |  |
| L1542.20 | stale | data-raw/logs/habitat_thresholds_284/README.md | “two reruns on an unchanged database give byte-identical files (measured in #478)” | the sum is `::numeric` since #356; #293 closed into it |
| L1542.21 | kept-at | tests/testthat/test-dictionaries.R | “Hand-maintained file:line refs drift whenever the code above them moves” |  |

## L1567: Status (2026-09-26) — v0.51.1: first calibrated threshold in `default_tuned` (#284; step 5 open)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1567.1 | stale | research/habitat_thresholds.md | “link keeps no calibration of its own” | the staging table and its one moved cell were retired by #480; the values were scored in #284 step 5 before that |
| L1567.2 | kept-at | research/habitat_thresholds.md | “bcfishobs gives BT **no life stage or activity at all**” |  |
| L1567.3 | log | data-raw/logs/habitat_thresholds_284/README.md | “**`BT_any_dv` is the primary BT evidence**: BT and DV records pooled where `default`'s `species_pooling.csv` pools them” |  |
| L1567.4 | kept-at | research/habitat_thresholds.md | “the segment *starting* at the point (the upstream one) is used” |  |
| L1567.4 | stale | R/lnk_habitat_validate.R | “only each species' top observation on a line breaks it” | "observations are the break points" holds only for `observation_breaks: all` (the bcfishpass bundle) since #396 |
| L1567.5 | kept-at | research/habitat_thresholds.md | “a rearing cluster is kept if spawning lies anywhere **upstream** of it, with no gradient test” |  |
| L1567.6 | kept-at | research/habitat_thresholds.md | “River-polygon segments with NULL width fail the rule's `channel_width [0, 9999]` (a `BETWEEN`), so they drop out of spawning and rearing.” |  |
| L1567.6 | owed | unfiled draft | File the issue on river-polygon segments with no channel width failing the rule meant to skip the width test. | planning/archive/2026-09-issue-284-ch-bt-habitat-thresholds/draft_issue_riverpoly_null_width.md; no matching link or fresh issue found; the fix is fresh's; in a `mad` group the rule's width bypass is ignored, so this is for `cw` groups |
| L1567.7 | log | data-raw/logs/habitat_thresholds_284/README.md | “Only aggregates are committed here. Site rows are written only when `LNK_FISS_SITES_OUT` names a path.” |  |
| L1567.8 | kept-at | research/habitat_thresholds.md | “(LSKE, KLUM, LKEL, ZYMO) carry 565 of the 1,745 CH locations” |  |

## L1593: Status (2026-09-01) — v0.49.0: provenance gaps closed before the 217-WSG run (#262, #257)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1593.1 | story | NEWS.md | “**Two of the four reported gaps were wired and unfed, and a third named the wrong source.**” |  |
| L1593.2 | kept-at | RUNBOOK.md | “**one per dispatch** — every host, every WSG of one run share it” |  |
| L1593.2 | kept-at | RUNBOOK.md | “**the values that ship** — and until #262 recorded nothing” |  |
| L1593.2 | kept-at | RUNBOOK.md | “**`bcfp_model_run_id` stays NULL on the tunnel-free path and that is correct.**” |  |
| L1593.3 | kept-at | data-raw/wsg_recompute_one.R | “It looks correct because it IS correct inside a function.” |  |
| L1593.3 | kept-at | R/lnk_stamp.R | “system2() shell-quotes the command and pastes the arguments on raw, so the parentheses in `:(top,exclude)` are parsed by the shell” |  |
| L1593.3 | kept-at | RUNBOOK.md | “does not interpolate its variables inside a dollar-quoted string.” |  |
| L1593.3 | kept-at | RUNBOOK.md | “An export in the dispatcher's environment does not cross ssh, so setting only the local one lands the id on the dispatcher's WSGs and NULL on every” |  |
| L1593.4 | story | NEWS.md | “That one was caught by running it; it is invisible by reading.” |  |
| L1593.5 | kept-at | RUNBOOK.md | “`expected_n` is supplied from **outside** on purpose.” |  |

## L1635: Status (2026-08-31, late) — first provenanced multi-host run; scope decided; public-repo hygiene

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1635.1 | story | NEWS.md | “It keyed on a 6-hour window and a hardcoded 34-WSG `VALUES` list” |  |
| L1635.2 | stale | research/study_area_run.md | “Modelling on 2026-10-17 was 873 host-minutes (longest group SETN 16.5)” | planning reads the provincial runs' minutes now |
| L1635.3 | kept-at | research/study_area_run.md | “**Recompute** every run group on the dispatcher with `wsg_recompute_one.R`” |  |
| L1635.4 | kept-at | research/study_area_run.md | “Downstream-first bucketing reduces the divergence but cannot remove it: FINA read 75.5 % and PARA 68.6 % per host on 2026-05-25” |  |
| L1635.4 | owed | done | Decide which groups a partial run must recompute (#274). | #274 closed; the answer was wider, not narrower: groups outside the run that read it are recomputed or named (RUNBOOK §8d) |
| L1635.5 | stale | research/study_area_scope_and_funders.md | “**BC has 246 watershed groups; 241 are modelable under the `default` config**” | the scope decision stands (all modelable groups), the count is 241, not 217 |
| L1635.6 | kept-at | research/study_area_run.md | “Launch a long run detached (`nohup … & disown`): one started inside a tool-managed background process was killed at 33 minutes.” |  |
| L1635.6 | stale | R/lnk_preflight_stamp.R | “`RemoteSha 7f12d99115b7…`, byte-identical to the value its cyphers” | fresh_sha is read on every host since 0.50.0 (#264); the block says so itself |
| L1635.7 | kept-at | data-raw/study_area_run.sh | “Host addresses must not reach a public repo.” |  |
| L1635.7 | owed | done | Make link_dirty mean something again (#257). | closed in 0.49.0 |

## L1692: Status (2026-08-31) — v0.47.2 shipped (#246 Phases 1-2; orchestration proven on a real cypher)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1692.1 | kept-at | data-raw/cypher_prep.sh | “The fix is a declaration fix, not an install line.” |  |
| L1692.1 | kept-at | R/lnk_preflight_fresh.R | “Symbols are checked rather than a version string because a version is a proxy that fails in both directions” |  |
| L1692.2 | story | research/run_record_2026_08_31_cypher_pilots.md | “Four droplet spins, ~$1.00 total.” |  |
| L1692.2 | stale | research/study_area_run.md | “the learned speeds below replaced that” | the 2.23 times rate drives nothing now |
| L1692.3 | kept-at | research/study_area_run.md | “**A wipe is not required for a rebuild:** `lnk_persist_write` replaces per group.” |  |
| L1692.4 | kept-at | research/study_area_scope_and_funders.md | “**Peace is FWCP. Fraser and Skeena are HCTF** (Habitat Conservation Trust” |  |
| L1692.5 | kept-at | research/study_area_scope_and_funders.md | “**FIELD scope** — the WSGs a GIS/Mergin project's AOI covers, i.e. where crews collected data.” |  |
| L1692.6 | stale | research/study_area_scope_and_funders.md | “which counted 217 on 2026-08-31; the difference from 241 is not traced here” | the 1.76 times ratio is kept there as read on 2026-08-31 |
| L1692.7 | stale | research/recompute_cost.md | “summed 839 minutes before them. The six since summed 127 to 220” | the estimates are replaced by measured provincial runs, and #250 made the recompute parallel in 0.48.0 |
| L1692.8 | owed | done | Finish #246 phases 3 to 5 and #247. | both closed; the vintage gate reads load stamps since #265 |

## L1737: Status (2026-08-06) — v0.45.1 shipped (WSG drainage closure rebuilt; #227 re-scoped)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1737.1 | kept-at | RUNBOOK.md | “**`public.wsg_outlet` is gone as a concept** (#227).” |  |
| L1737.2 | kept-at | data-raw/pretest/obs_upstream.sql | “the group's highest stream order, then its shallowest code, then its lowest measure” |  |
| L1737.2 | kept-at | research/study_area_scope_and_funders.md | “A single ltree cannot order two groups on one stem, and the shallowest code appearing anywhere in a group can come from a polygon sliver” |  |
| L1737.3 | kept-at | RUNBOOK.md | “This is why `c("PARS","BULK")` dropped from 15 WSGs to 9 when #238 adopted fresh 0.33.0.” |  |
| L1737.3 | stale | RUNBOOK.md | “(`lnk_db_conn()` with no arguments reads `PG*`, else `PG_*_SHARE`, as `fresh::frs_db_conn()` does (#288)” | #222 is closed too |
| L1737.3 | moved-to | RUNBOOK.md | are NULL for all 246 groups. |  |
| L1737.3 | owed | done | Build the single-group downstream guard (#227). | lnk_wsg_downstream_check(), 0.46.0 |

## L1745: Status (2026-08-28) — v0.46.0 shipped (#227 downstream-state guard)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1745.1 | kept-at | RUNBOOK.md | “**The predicate is PATH, not membership.**” |  |
| L1745.2 | kept-at | RUNBOOK.md | “`.lnk_pipeline_prep_dams`, all mirrored by the guard” |  |
| L1745.2 | kept-at | RUNBOOK.md | “bare `TRUE` is rejected. The note lands in `<persist>.log.notes` beside `wsg_upstream`” |  |
| L1745.2 | kept-at | RUNBOOK.md | “That is a deferral, not a hole: `wsg_recompute_one.R` re-runs the guard in `error` mode after consolidate” |  |
| L1745.2 | story | NEWS.md | “Also fixes a defect shipped in 0.45.0: `.lnk_log_create_tables()` built the run-log tables but never the schema” |  |
| L1745.2 | owed | done | Let cabd_additions dams become barriers (#244). | closed; `pipeline: cabd_additions_barriers`, on in `default` since 0.68.0 |

## L1751: Status (2026-07-11) — #231 closed misdirected; #232 opened (crossings parity)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1751.1 | kept-at | R/lnk_pipeline_crossings.R | “`.lnk_crossings_union()` — UNION ALL of PSCIS + CABD + modelled sources into `<schema>.crossings`” |  |
| L1751.1 | stale | CLAUDE@base | “`lnk_pipeline_load()` writes `crossing_fixes`, `pscis_fixes` and the field assessments, and no `<schema>.crossings`” | the unused read of crossings.csv left with #604 |
| L1751.1 | kept-at | RUNBOOK.md | “**Redo the snapshot weekly.**” |  |
| L1751.1 | owed | done | Confirm link's crossings match bcfishpass's (#232). | research/bcfishpass_parity.md, "Crossings, and habitat upstream of each crossing" |
| L1751.1 | owed | another repository | A step for a repository that is not public. |  |

## L1755: Status (2026-07-31) — v0.44.3 shipped (#233 config dictionaries + ownership boundary)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1755.1 | kept-at | RUNBOOK.md | “**Do not re-derive this.** `parameters_fresh.csv` is co-owned, and the split is settled” |  |
| L1755.2 | kept-at | RUNBOOK.md | “`rear_gradient_min` is carried in the schema but **read by no code in either package**” |  |
| L1755.2 | kept-at | tests/testthat/test-dictionaries.R | “so the dictionary is checked against the union, not against any single bundle” |  |
| L1755.2 | owed | #224 | Find why bcfishpass flags reservoir-inflow sub-basins as having no dam downstream. | open, already in body; #225 and #227 are closed |

## L1761: Status (2026-07-04) — v0.44.1 shipped (#226 vignette accessible_km)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1761.1 | stale | data-raw/wsg_vignette_data.R | “Each config keeps its own segments (link#390): the two schemas break streams at different places once their configs differ” | the guard against a mixed build went with the join it protected |
| L1761.1 | kept-at | research/bcfp_segmentation_parity.md | “a join of the two configs on `id_segment` is invalid unless both sides are checked to come from the same segmentation” |  |
| L1761.1 | story | NEWS.md | “link models 6,822.5 km of accessible bull-trout habitat against bcfishpass's 6,822.9 km” |  |

## L1765: Status (2026-07-03) — v0.44.0 shipped (#221 + #223 accessible_km)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1765.1 | stale | research/bcfp_segmentation_parity.md | “reduction dropped: every position breaks” | that table row is #223's, history: since #326 streams break only at each present species' first barriers after lifts, and segments fell 2.1 to 2.7 times |
| L1765.1 | kept-at | research/bcfp_view_column_coding.md | “`spawning_<sp>`, `rearing_<sp>` and `access_<sp>` are integer codes, not booleans.” |  |
| L1765.1 | kept-at | research/bcfishpass_parity.md | “Accessible km sits within 0.11 % on all 17 pairs.” |  |
| L1765.1 | owed | done | Rename gradient_barriers_minimal (#225), show accessible km in the vignette (#226), build the downstream guard (#227). | all closed; #224 is routed from L1755.2 |
| L1765.2 | story | NEWS.md | “Tunnel-free per-segment `mapping_code` parity for the 3 FWCP study areas” |  |

## L1771: Status (2026-05-25) — ACTIVE HANDOFF (#175 study-area mapping_code parity)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1771.1 | story | research/provincial_parity_2026_05_25.md | “-dispatch, per-segment `mapping_code` parity across the 3 FWCP study areas” |  |
| L1771.2 | kept-at | research/study_area_run.md | “A host holds only its own bucket's barriers while it models, so its access is computed against an incomplete set.” |  |
| L1771.2 | stale | RUNBOOK.md | “Since 0.93.0, then, the closure decides whether the recompute's post-condition passes; before it, it was only a speed knob.” | bucketing alone; the recompute is still the guarantee |
| L1771.2 | owed | done | Build the cheap access recompute (#205), heal the persist tables' shape (#204), and run once by the driver alone. | both closed; driver runs since 2026-05-28 |
| L1771.2 | owed | dropped | Record UNRS in the list of known differences from bcfishpass, or drop the step. | the step is unticked in planning/archive/2026-05-issue-175-study-area-parity/task_plan.md; SETN has entries in research/bcfp_divergence_taxonomy.yml, UNRS has none; its bull trout mapping code matched 61.8 % then and about 91 % in the 2026-11 `default` runs, on another pattern; too small and old to need an issue unless the owner wants it |

## L1777: Status (2026-05-19)

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1777.1 | story | NEWS.md | “Mapping_code tunnel decouple + portable `lnk_mapping_code()` build” |  |
| L1777.2 | story | NEWS.md | “Persist `streams_access` + `streams_mapping_code` + long-form habitat view.” |  |
| L1777.3 | story | NEWS.md | “Lifts two scattered `data-raw/` scripts (linear rollup parity + per-segment mapping_code parity) into one package-level `lnk_compare_wsg()`” |  |
| L1777.4 | story | NEWS.md | “Decouple bcfp comparison from the modelling pipeline.” |  |
| L1777.5 | story | NEWS.md | “Provincial-run autonomy CLI + 8 operational-script renames to noun_verb convention.” |  |
| L1777.6 | story | NEWS.md | “passthrough for #178 Tier 1/2 cypher integration tests” |  |
| L1777.7 | story | NEWS.md | “Additive multi-host runs + two coupled fixes to `schema_consolidate.R`.” |  |
| L1777.8 | story | NEWS.md | “Fail loud on transient cypher prep failures.” |  |
| L1777.9 | story | NEWS.md | “Major architectural shift in how access semantics flow through the parity diff.” |  |
| L1777.10 | owed | done | Finish #175, #176, #177, #183 and #189. | all closed: 0.95.0 (names, persist family), 0.94.0 (residence), 0.47.0 (host parity) |

## L1: link

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1.1 | here | CLAUDE.md | “Experimental package — breaking all the time and loving the learning curve.” |  |
| L1.2 | here | CLAUDE.md | “It is the durable mental model of the barrier → access → mapping_code machinery” |  |
| L1.3 | here | CLAUDE.md | “What is known about the methods, with its provenance, is in” |  |

## L9: Repository Context

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L9.1 | here | CLAUDE.md | “**Repository:** NewGraphEnvironment/link · **Language:** R · **Prefix:** `lnk_`” |  |

## L1793: Architecture

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1793.1 | here | CLAUDE.md | “DB primitives (crossings) ─┤→ link (interpret, rule) → break sources → fresh (segment, classify)” |  |
| L1793.2 | kept-at | R/lnk_match.R | “Link crossing records from different sources using network position” |  |

## L1803: Data Sources

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1803.1 | here | CLAUDE.md | “built per group by `lnk_pipeline_crossings()` from the database primitives: PSCIS, CABD dams, modelled stream crossings” |  |
| L1803.2 | kept-at | RUNBOOK.md | “### Copies and overlays: the bcfishpass files a bundle carries (link#429)” |  |

## L1821: Database Connection

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1821.1 | here | CLAUDE.md | “explicit arguments, then the standard `PG*` variables, then `PG_*_SHARE` only when no `PG*` is set, never mixed.” |  |
| L1821.2 | kept-at | R/lnk_db_conn.R | “Parameters resolve in this order, as [fresh::frs_db_conn()] resolves them:” |  |
| L1821.3 | here | CLAUDE.md | “`docker start fresh-db` for a container that exists and has stopped.” |  |
| L1821.4 | here | CLAUDE.md | “`id_segment` repeats across groups, so a join on it alone multiplies rows (#203).” |  |

## L1833: bcfishpass reference rebuild cadence

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1833.1 | here | CLAUDE.md | “**rebuilds weekly, Tuesday evening Vancouver time**” |  |
| L1833.2 | here | CLAUDE.md | “FROM bcfishpass.log ORDER BY model_run_id DESC LIMIT 5;” |  |
| L1833.3 | here | CLAUDE.md | “the SHA is the `smnorris/bcfishpass` commit the rebuild used.” |  |
| L1833.4 | here | CLAUDE.md | “`data-raw/sync_bcfishpass_csvs.R` keeps the copies current, weekly” |  |
| L1833.5 | here | CLAUDE.md | “When a body gives upstream behaviour (bcfishpass SQL, a fresh primitive, fwapg) as its reason” |  |
| L1833.6 | here | CLAUDE.md | “for bcfishpass `model_version`'s, with `model_run_id` and the date beside it.” |  |
| L1833.7 | here | CLAUDE.md | “write the version it was read at, as `<owner>/<repo>@<tag-or-sha>`” |  |
| L1833.8 | here | CLAUDE.md | “write the version it was read at, as `<owner>/<repo>@<tag-or-sha>`” |  |
| L1833.9 | here | CLAUDE.md | “months later the body describes code that is gone” |  |
| L1833.10 | here | CLAUDE.md | “A `@<sha>` reference notifies nobody, unlike `<owner>/<repo>#<n>`” |  |

## L1860: Exported Functions

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1860.1 | kept-at | R/lnk_db_conn.R | “Connect to FWA PostgreSQL database” |  |
| L1860.2 | kept-at | R/lnk_config.R | “Load a Pipeline Config Bundle (Manifest)” |  |
| L1860.3 | kept-at | R/lnk_load_overrides.R | “Materialize the Tabular Data Files Declared in a Config Bundle” |  |
| L1860.4 | kept-at | R/lnk_load.R | “Read one or more correction CSVs, validate their structure, and write” |  |
| L1860.5 | kept-at | R/lnk_override.R | “Check referential integrity (orphans, duplicates) then update matching” |  |
| L1860.6 | kept-at | R/lnk_match.R | “Bidirectional 1:1 dedup ensures each record matches at most once on” |  |
| L1860.7 | kept-at | RUNBOOK.md | “**Which crossings are human-made barriers is a rules table (link#341).**” |  |
| L1860.8 | kept-at | R/lnk_rules_build.R | “Transforms a species habitat dimensions CSV into the rules YAML format” |  |
| L1860.9 | kept-at | RUNBOOK.md | “### Observation lifts count province-wide (link#349)” |  |
| L1860.10 | kept-at | R/lnk_persist_init.R | “Single source of truth referenced by both `lnk_persist_init()` (DDL)” |  |
| L1860.11 | kept-at | R/lnk_persist_write.R | “Persist per-WSG output into the province-wide habitat tables” |  |
| L1860.12 | kept-at | R/lnk_load_overrides.R | “Walks `cfg$files` and returns a named list of tibbles, one per” |  |
| L1860.13 | kept-at | R/lnk_pipeline_run.R | “Modelling-only umbrella: chains the `lnk_pipeline_*` phases and the” |  |
| L1860.14 | kept-at | R/lnk_pipeline_setup.R | “Creates the per-run working schema and ensures the `fresh` output” |  |
| L1860.15 | kept-at | R/lnk_pipeline_load.R | “Stage Crossing-Level Overrides” |  |
| L1860.16 | kept-at | R/lnk_pipeline_prepare.R | “Prepare the Network and Barrier Inputs for a Pipeline Run” |  |
| L1860.17 | kept-at | R/lnk_pipeline_break.R | “The break-source order matters. bcfishpass processes:” |  |
| L1860.18 | kept-at | R/lnk_pipeline_classify.R | “Classify Stream Segments into Habitat per Species” |  |
| L1860.19 | kept-at | R/lnk_pipeline_connect.R | “Apply Rearing-Spawning and Waterbody Connectivity” |  |
| L1860.20 | kept-at | R/lnk_pipeline_species.R | “Resolve the Species Set for an AOI” |  |
| L1860.21 | kept-at | R/lnk_compare_rollup.R | “Compare one watershed group's persisted state against a reference” |  |
| L1860.22 | kept-at | R/lnk_compare_run.R | “The compare family's umbrella” |  |
| L1860.23 | kept-at | R/lnk_mapping_code.R | “Build per-segment per-species mapping_code tokens from schema tables” |  |
| L1860.24 | kept-at | R/lnk_parity_annotate.R | “Annotate a parity rollup against the bcfp divergence taxonomy” |  |
| L1860.25 | kept-at | R/lnk_aggregate.R | “Habitat upstream of each crossing, per species” |  |

## L1907: Integration with fresh

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1907.1 | kept-at | R/lnk_aggregate.R | “Habitat upstream of each crossing, per species” |  |
| L1907.2 | here | CLAUDE.md | “per-crossing and per-group rollups, access, mapping codes ← link” |  |

## L1921: fresh Break Source Label Convention

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1921.1 | here | CLAUDE.md | “Break labels, `label_block`, `gate` and runs on any area of interest are fresh's” |  |
| L1921.2 | kept-at | R/lnk_pipeline_classify.R | “label_block = "blocked",” |  |
| L1921.3 | here | CLAUDE.md | “Break labels, `label_block`, `gate` and runs on any area of interest are fresh's” |  |
| L1921.4 | here | CLAUDE.md | “Break labels, `label_block`, `gate` and runs on any area of interest are fresh's” |  |
| L1921.5 | here | CLAUDE.md | “Break labels, `label_block`, `gate` and runs on any area of interest are fresh's” |  |
| L1921.6 | here | CLAUDE.md | “Break labels, `label_block`, `gate` and runs on any area of interest are fresh's” |  |
| L1921.7 | here | CLAUDE.md | “Break labels, `label_block`, `gate` and runs on any area of interest are fresh's” |  |

## L1967: Pipeline for any watershed group

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1967.1 | here | CLAUDE.md | “`lnk_pipeline_run()` runs one watershed group end to end (`RUNBOOK.md` §1)” |  |
| L1967.2 | kept-at | RUNBOOK.md | “setup → load → prepare → crossings → break → classify → connect” |  |
| L1967.3 | kept-at | RUNBOOK.md | “setup → load → prepare → crossings → break → classify → connect” |  |
| L1967.4 | kept-at | RUNBOOK.md | “setup → load → prepare → crossings → break → classify → connect” |  |
| L1967.5 | kept-at | RUNBOOK.md | “setup → load → prepare → crossings → break → classify → connect” |  |
| L1967.6 | kept-at | R/lnk_pipeline_run.R | “Run the link pipeline end-to-end for one watershed group” |  |
| L1967.7 | here | CLAUDE.md | “a loop over groups runs the province (`data-raw/study_area_run.sh`, §8d)” |  |

## L1980: Open Issues

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1980.1 | owed | done | #20 is closed | read 2026-12-30 |
| L1980.2 | owed | done | #21 is closed | read 2026-12-30 |
| L1980.3 | owed | done | #52 is closed | read 2026-12-30 |
| L1980.4 | owed | done | #75 is closed | read 2026-12-30 |

## L1987: Recently closed

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1987.1 | stale | NEWS.md | “**The README, DESCRIPTION, CITATION.cff and package help describe link as a tool for developing” | rewritten again by #338 |
| L1987.2 | here | CLAUDE.md | “a hand-kept index breaks CI when an export is not added to it (v0.18.1's build).” |  |
| L1987.3 | story | NEWS.md | “Adds attribution for redistributed upstream data and refreshes the package Title + Description” |  |
| L1987.4 | kept-at | .github/workflows/sync-bcfishpass-csvs.yml | “Auto-PR opens AND auto-merges.” |  |
| L1987.5 | story | NEWS.md | “Decompose the config bundle into a manifest layer and a data-ingest layer” |  |
| L1987.6 | owed | done | #1 is closed | closed as superseded |

## L1996: Older closed

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L1996.1 | story | NEWS.md | “proof artifact + emit-semantics fix.” |  |
| L1996.2 | story | NEWS.md | “Ship the `Modelling spawning and rearing habitat using bcfishpass defaults` vignette” |  |
| L1996.3 | kept-at | research/habitat_rearing_rules.md | “when its channel width is below the rearing minimum, for BT, CH, CO, ST and WCT” |  |
| L1996.4 | story | NEWS.md | “Pipeline phase helpers extract the bcfishpass comparison orchestration into composable building blocks.” |  |
| L1996.5 | story | NEWS.md | “Pipeline phase helpers extract the bcfishpass comparison orchestration into composable building blocks.” |  |
| L1996.6 | story | NEWS.md | “Honour `user_barriers_definite_control.csv` at the observation-override step.” |  |
| L1996.7 | story | planning/archive/2026-04-23-manifest-driven-probes/README.md | “No version bump — pure refactor, no behavior change.” |  |
| L1996.8 | story | NEWS.md | “`user_barriers_definite` no longer eligible for observation-based override” |  |

## L2007: Correctness bar: exact reproduction

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2007.1 | here | CLAUDE.md | “The same database state and the same bundle give the same output every time on one machine” |  |
| L2007.2 | here | CLAUDE.md | “a reproducible run that departs from it is acceptable, and a run that does not reproduce is not.” |  |
| L2007.3 | here | CLAUDE.md | “When an input changes the output rightly changes, and the run log says which input moved” |  |

## L2015: Config change workflow

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2015.1 | here | CLAUDE.md | “When changing a bundle's `dimensions.csv`, or any file `lnk_rules_build()` reads:” |  |
| L2015.2 | here | CLAUDE.md | “the diff matches the intent (`spawn_lake = no` for SK removes the `waterbody_type: L` rule under `SK.spawn`)” |  |
| L2015.3 | here | CLAUDE.md | “a small change usually lands within about 20 % of its values, more than 50 % is a flag” |  |
| L2015.4 | here | CLAUDE.md | “one query on the persisted habitat, grouped by `edge_type`, shows the direction in seconds.” |  |
| L2015.5 | here | CLAUDE.md | “fresh's weekly `sync-link-rules` workflow opens a PR there when it differs.” |  |

## L2024: SRED

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2024.1 | stale | CLAUDE.md | “Public-repo text describes the package, and points nowhere private” | the line named a private repository |

## L2028: Working Conventions

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2028.0 | stale | CLAUDE.md | “This file holds only the rules for working here.” | the two lines saying the rules came from machine notes |

## L2033: A test that reads the source tree runs in `source-tests`, not in `R CMD check`

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2033.0 | here | CLAUDE.md | “### A test that reads the source tree runs in `source-tests`, not in `R CMD check`” |  |

## L2041: Surface design decisions before writing code

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2041.0 | here | CLAUDE.md | “### Surface design decisions before writing code” |  |

## L2049: Read the issue before re-deriving its design

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2049.0 | here | CLAUDE.md | “### Read the issue before re-deriving its design” |  |

## L2057: Detective work before scoping a "gap"

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2057.0 | here | CLAUDE.md | “### Detective work before scoping a "gap"” |  |

## L2065: Build abstract systems, not point solutions

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2065.0 | here | CLAUDE.md | “### Build abstract systems, not point solutions” |  |

## L2073: Never file an issue or PR without body review

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2073.0 | here | CLAUDE.md | “### Never file an issue or PR without body review” |  |

## L2081: PWF checkboxes are an integrity contract

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2081.0 | here | CLAUDE.md | “### PWF checkboxes are an integrity contract” |  |

## L2089: Fail loud; the release bar is the full sweep

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2089.0 | here | CLAUDE.md | “### Fail loud; the release bar is the full sweep” |  |

## L2097: Stamp the environment in every verification log

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2097.0 | here | CLAUDE.md | “### Stamp the environment in every verification log” |  |

## L2105: How to talk about bcfishpass

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2105.0 | here | CLAUDE.md | “### How to talk about bcfishpass” |  |

## L2115: Never write into smnorris/* without explicit approval

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2115.0 | here | CLAUDE.md | “### Never write into smnorris/* without explicit approval” |  |

## L2123: Sibling-repo work: branch and PR, no comms thread

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2123.0 | here | CLAUDE.md | “### Sibling-repo work: branch and PR, no comms thread” |  |

## L2129: No issue references in vignettes

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2129.0 | here | CLAUDE.md | “### No issue references in vignettes” |  |

## L2137: No manual reference index in _pkgdown.yml

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2137.0 | here | CLAUDE.md | “### No manual reference index in `_pkgdown.yml`” |  |

## L2145: fresh tests itself against link's compare script

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2145.0 | here | CLAUDE.md | “### fresh tests itself against link” |  |

## L2151: Infrastructure identity stays out of this repo

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2151.0 | here | CLAUDE.md | “### Infrastructure identity stays out of this repo” |  |

## L2177: State the run decisions before launching, never inherit a driver default

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2177.0 | here | CLAUDE.md | “### State the run decisions before launching, never inherit a driver default” |  |

## L2204: A vocabulary row names its release `next`; the release fills it

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2204.0 | here | CLAUDE.md | “### A vocabulary row names its release `next`; the release fills it” |  |

## L2212: A bcfishpass file is a verbatim copy; link's changes are an overlay

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2212.0 | here | CLAUDE.md | “### A bcfishpass file is a verbatim copy; link's changes are an overlay” |  |

## L2220: Groom inputs before the engine; never add a switch inside it

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2220.0 | here | CLAUDE.md | “### Groom inputs before the engine; never add a switch inside it” |  |

## L2228: Add one input at a time, against a baseline

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2228.0 | here | CLAUDE.md | “### Add one input at a time, against a baseline” |  |

## L2236: Naming: predicates read as a state, parameters noun first, names in full

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2236.0 | here | CLAUDE.md | “### Naming: predicates read as a state, parameters noun first, names in full” |  |

## L2243: `RUNBOOK.md` ships with the package, so editing it is a release

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2243.0 | here | CLAUDE.md | “### `RUNBOOK.md` ships with the package, so editing it is a release” |  |

## L2247: Make a reviewer's copy with `git worktree`, never `cp -r`

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2247.0 | here | CLAUDE.md | “### Make a reviewer's copy with `git worktree`, never `cp -r`” |  |

## L2255: Never `pip install` into a shared Python

| fact | what | where | words or step | note |
|---|---|---|---|---|
| L2255.0 | here | CLAUDE.md | “### Never `pip install` into a shared Python” |  |

## Added on main while this branch was open: Status (2026-12-30) — bull trout rearing to 13.49 % in `default` (#712, #697)

At `3cff0d01`, line 20 of `CLAUDE.md`. Fact 3 is the line "Facts not worth re-deriving".

| fact | what | where | words or step | note |
|---|---|---|---|---|
| M53.1 | kept-at | research/habitat_baselines.md | “`default` draws bull trout (BT) rearing in streams up to 13.49 % steep” |  |
| M53.1 | kept-at | research/habitat_baselines.md | “At the core's overall rate 80 were expected (0.47, under the bar)” |  |
| M53.2 | owed | #502 | The pre-run gate and the re-model that carries the value. |  |
| M53.2 | owed | #502 | The published maps, the review set and its tiles after `default` is exported again (added). |  |
| M53.2 | owed | #502 | What the value moves under `mad` (added). |  |
| M53.2 | owed | for knowledge | `default` holds 0.1349 where its register proposes 0.15; on the owner's word. |  |
| M53.2 | owed | machine note | One machine's scratch. |  |
| M53.3 | story | planning/archive/2026-12-issue-712-bull-trout-rearing-gradient/README.md | “What was learned: a loosened rearing gradient adds more than its own band” |  |
| M53.4 | kept-at | data-raw/wsg_vignette_data.R | “The variants build of link#480 (data-raw/logs/default_tuned_480/), where both” |  |
| M53.4 | log | data-raw/logs/bull_trout_default_697/README.md | “harness first re-classified `default` there and got #480's digest” |  |
| M53.5 | kept-at | research/habitat_baselines.md | “184.4 km is gentler stream that the change joins to spawning” |  |
