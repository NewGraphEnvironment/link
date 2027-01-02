# Findings — Backlog move 17: Province-wide builds at the new tokens (#502)

## Measured while planning (2026-12-30, evening, Vancouver time)

- **Builds on the dispatcher:** `fresh_default` 241 groups at 0.78.2 and `fresh_default_minimal` 241 at 0.78.1, both `acc-v5`; `fresh_default_parent` 4 at 0.81.0; `fresh_default_mad` 19 at 0.105.0, all from a dirty tree; `fresh_default_minimal_mad` 5 at 0.118.0 and 0.120.0. `fresh` holds 217 groups, 12 of them logged at 0.68.6.
- **`streams_near_river.linear_feature_id`** is missing from `fresh`, `fresh_default`, `fresh_default_minimal` and `fresh_default_parent`, present in the others.
- **Gate picks, `--pick-only`:** `default`, `default_minimal`, `default_minimal_mad` and `bcfishpass` pick 13 groups each with no unmapped file. `default_mad` is refused: its own builds are from a dirty tree. The 13 last took about 65 minutes together under `default`.
- **Flow:** the dispatcher holds wet's 2026-10-24 build, whole (29 GB). The published one is 2026-12-27 (wet 79ce4296). The second Mac already holds that one.
- **The second Mac:** its own 241-group copies of the November runs under the same schema names, primitives loaded 2026-11-13, fresh 0.67.0, 161 GB free, load above 130.
- **Packages on the dispatcher:** fresh 0.68.0 (pin 0.62.0), crate 0.26.0 (pin 0.28.0), wet 0.17.3 (pin 0.4.7). fresh's `R/` changed in 13 files between the pin and 0.68.0. wet 0.4.7's loader makes a new table from the columns the parts hold, so a cloud machine takes the new column.
- **November's legs:** 745 host-minutes over five hosts for `default`. At the learned speeds that is about 640 minutes on the dispatcher alone, and about 200 a host over the dispatcher and three cloud machines. Kokanee was not modelled then, so the gates give the first current minutes.
- **#717** was answered (c) and had not merged; #722 (which carries #720) and PR 727 (#713) were open.

## Issue context

**If we do it:** `fresh_default`, `fresh_default_minimal` and a new `fresh_default_parent` are provincial builds at the current tokens, every re-model owed since 0.82.0 is paid, and knowledge can grade on the parent-gradient build. **If we never do:** the persisted schemas stay at `acc-v5` while the bundle is at `acc-v6` or later, the parent-gradient guard refuses every group, and the tuned definitions are drawn on four proof groups only.

Move 17 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). The operator gave the word for the runs on 2026-12-30, to start once move 53 has merged. Every move named below but move 53 had merged by 2026-12-26, and PR #663 (the dams numbered by `cabd_id`) merged on 2026-12-24 as link v0.114.2. #631 (its row in `data-raw/pretest_inputs.csv`) and #654 (its fresh pin) each void the pre-run gate's record, so each merges before this move's gate or after its runs (both merged on 2026-12-24). Then run `/planning-init <this issue>`: one PR recording the runs. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 17, and leaves it out of the backlog file.

**Waits on:** moves 3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27, 30, 31, 32, 33, 34, 39, 40, 45, 51 and 53, ticked in `planning/backlog.md` first.

## Batch 25: Province-wide builds at the new tokens

**Why here:** the parent-gradient build needs `default` and `default_minimal` at one `acc`

**Touches:** `research/study_area_run.md`, `data-raw/logs/study_area_run/`, `data-raw/logs/host_speeds.tsv`, `data-raw/logs/build_minutes.csv`, `data-raw/logs/host_speeds_history.tsv`, `data-raw/logs/pretest/`, a new `data-raw/logs/hosts_ready_510/`, a new `data-raw/logs/default_run_502/`, a new `data-raw/logs/streams_parent_502/`, a new `data-raw/logs/wet_reload_687/`, `research/habitat_discharge.md`, `research/minimal_network.md`, `CLAUDE.md`

#510 (the host steps owed after 0.87.0 and 0.88.0: fresh in each host's library, `lnk_persist_init()` per
schema at a quiet time, `snapshot_bcfp.sh --force` per host, the variants bases, the next PUBLISH's minutes)
comes first; then #490 (a provincial `default` run and a provincial `default_minimal` run at one `acc`, one link commit and
one fresh, `streams_parent` rebuilt, then a province-wide `default_parent` build into
`fresh_default_parent`), and, folded in by the owner on 2026-12-11, the province-wide `default_mad` run
(`study_area_run.sh --config=default_mad`), #389's last box (its other boxes landed in PR #586). Every re-model owed since 0.82.0 rides the `default` run; the pre-run gate runs on
each bundle first, and every host's primitives are re-snapshotted. Gate: the run
decisions stated per run (the operator's word was given on 2026-12-30, in #502's Decisions); whether move 11's `acc` row goes in first. It waits on moves 31 and 34 (the fresh pin the
builds run at; the fresh pin move 34's gate picks; v0.60.0 and later refuse duplicate keys, and its known-spawning choice can move output), move 32 (the Duncan row, which moves the `default` family's `config_hash`; owner, #570) and move 33 (grayling's thresholds, which move it again), move 39 (it changes `R/lnk_pipeline_load.R`, on the gate's `crossings` input, so the gate runs once after it), and move 40 (the misc crossings in the union or out of the bundles: either changes what the runs build; owner, #612, 2026-12-13). Move 38 (`default`'s range rule, which moves the family's `config_hash`) lands before it too: move 40 waits on moves 37 and 38, so the runs wait on them through it. Move 45 (the kokanee spawning step, which stopped 13 groups of the 2026-12-16 run) lands before it too.
PR #663 (#661, the dams numbered by `cabd_id`) merges before it too: without it a run on more than one host can stop at the host pre-flight, and #510's `snapshot_bcfp.sh --force` on each host comes after its release, since the dams' digest changes once at the first load with it.
Move 51 (coho in the Nazko, #669, which moves the `acc` token of `default` and the bundles that extend it) lands before it too, so the builds carry it and are not owed again (merged 2026-12-25, PR #679).
Move 53 (bull trout's rearing gradient in `default`, #697) lands before it too: it moves the `default` family's
`config_hash` and what `default` draws, and the knowledge repository's next retune starts from the new value only on a
build that holds it.
#717, on the publish track, asks whether westslope cutthroat's upper flow limit stays. If its answer opens the limit in
`default` too, it moves the `default` family's `config_hash` and what `default_mad` draws, so it merges before this
move's pre-run gate, or these builds are owed again. If #717 is still open when this move is planned, get its answer
before the gate runs.
Batch 75's line in `R/lnk_log.R` (the flow manifest's new address, #720) merges before that gate or after the runs: the
gate watches the file.
Move 52 merges before this move's pre-run gate or after its runs, if batch 69 edits `R/lnk_discharge.R`, which the gate watches (merged 2026-12-26, PR #685).
#687 (reload wet's published flow) is a host step of this move: the `default_mad` run reads wet, so the reload comes
before that bundle's pre-run gate, or before any build of a bundle that reads wet that starts sooner. It may also be done
alone, ahead of the move. The plan settles how; what it has to know:
(1) The comment on `discharge.fwa_v1_segment_monthly` names the load. Read it on each host first: other repositories
reload this table too, and hosts can hold different loads.
(2) The builds of December 2026 in `fresh_default_mad`, `fresh_default_minimal_mad`, `fresh_default_tuned`,
`fresh_default_tuned_parent` and `fresh_default_tuned_review` read the load built on 2026-10-24. On the host that holds
that load whole, it is kept (owner, 2026-12-28, in #687's body): rename the table aside as
`fwa_v1_segment_monthly_20261024` rather than drop it, and delete it only on the owner's word. #687's count reads the old
flow there. On another host whose comment names that load, copy its annual pick (`scenario = 'historical' and month = 0
and pick`, about 4.5 M rows) to a side table of another name before the drop: the published parts have been replaced
since, more than once.
(3) Confirm that `wet::wet_catalog()` reads the manifest, then rename or drop the table by hand at a time nothing reads
it: a load that fails after that leaves no table under the name the builds read. `data-raw/discharge_wet_load.R` alone does not reload (it exits where any load is
present, and under `--force` wet's loader refuses the old table for its missing `area_source` column).
(4) **Load back what the host held.** A comment that ends in `; subset` and a filter means a part, and the script restores
the annual pick; without it the table holds every month and source, which other work reads, and only
`wet::wet_db_load(conn, wet::wet_catalog())` restores it.
The dispatcher goes first, then each persistent worker by hand, since a worker's prep only checks that its load is the
dispatcher's. A cloud host loads at its prep, and stops if the published build is not the dispatcher's.
After the reload, export no build that read the old load: an export takes the flow from the table as it is now, so new
flow would sit beside old habitat flags (the manifest's `wet_load.matches` then reads false).
#687's second ask, how many segments change habitat class, is the plan's to define. The bundles carry upper flow limits and
near-river minimums as well as floors, and more than this one change lies between the 2026-10-24 load and the new one
(wet's NEWS lists them).
The plan also asks at its gate whether the province-wide `default_minimal_mad` run rides these runs: owed since #601 on the
operator's word, it reads wet too, and the knowledge repository's next flow retune waits on it. If it does not, the plan
files it as its own issue.
After the reload the knowledge repository's review grades cannot be made again on that database until its next
promotion (#687's body), so a new round of the habitat review map comes before the reload or after that promotion.
knowledge waits on it: its publish umbrella,
an issue of the knowledge repository, which took in an issue of the knowledge repository on 2026-11-29.
Members: #490, #510, #687.

| issue | title |
|---|---|
| #490 | Province-wide default_parent build (grad-parent on every group) |
| #510 | Host steps owed after 0.87.0 and 0.88.0 |
| #687 | Reload wet's published flow before the next build that reads it |

## Decisions

- **2026-12-30:** the operator's word for the provincial runs is given, to follow move 53 (#712, bull trout's rearing gradient in `default`). Once move 53 is ticked this move is free to start. The run decisions named above are still asked at its plan gate.

## Also owed here

Moved from the old status sections of `CLAUDE.md` on 2026-12-30 (#695).

- [ ] Decide whether a province-wide `bcfishpass` build into `fresh`, with a pre-run gate of its own, rides these runs. It is owed since #326, #399, #401 and #429: that schema's groups are on different segmentations, and Upper Trembleur and Quesnel lack the chinook and steelhead that the copy now marks present. If nobody wants it, say so here instead.
- [ ] After the runs, one partial run at the same commit that recomputes its outside readers, with its `<TS>_outside_readers.tsv` committed. Every partial run so far only named them as refused.
- [ ] The runs fill `<schema>.pscis` for every group (#529). The knowledge repository's crossing gradient check waits for that table.
- [ ] Read the bull trout accessible km that the salmon lift rule opens province-wide against its estimate of 1,402 km (`research/barrier_rules.md`). The export published on 2026-12-30 holds the rule already, so this can be read sooner.
- [ ] After PARS is re-modelled, renew the README's PARS rollup and the PARS vignette's data. Both print Arctic grayling's values from before #583. #712 rewrites the bull trout parts of both and may carry this first.
- [ ] Move 53 has merged (#712, link 0.128.0): `default` now draws bull trout rearing to 13.49 %. The published maps, the habitat review set and its tiles stay at 10.49 % until `default` is exported again after these runs.
- [ ] Read what that value moves under `mad` from the `default_mad` run, and record it in `research/habitat_baselines.md`, which says it is not measured.

## From the first two runs (2027-01-01), for Phase 7's records

- **`--recompute-only` writes no `<TS>_recompute_launched.tsv`.** So after a run finished that way, `check.sh`'s audit reads the first pass's launch times and fails on the groups that pass could not do. The order that counts is in `<schema>.log_recompute`: every group's newest `date_start` after the run's last `log.date_end` (`checks/run_default_minimal/recompute_order.log`).
- **The driver redacts its own logs, not the launcher's.** `run_<config>.log`, the shell redirect of the driver's output, still held each cloud machine's address after both runs; it is masked by hand before it is committed. The `up_` and `burn_` logs also name the folder of the repo that rents the machines: mask that too, and push with the branch-push helper, whose scan finds it.
- **One group that stalls costs its neighbours too.** While LNTH held no rows, the six groups upstream of it were refused a recompute, so the whole run needed a second recompute (14 min) besides LNTH (4.4 min).
- **Cloud legs ran 1.55 to 1.9 times their packed minutes** in both runs (274 to 319 against 176; 326 to 360 against 190); the dispatcher's 1.2 times in `default`. The speeds are updated from it, so the next pack gives the dispatcher more.
- **The dispatcher's first half hour in the minimal run was up to four times slower than in the gate** (LFRA 15.5 min, CHWK 12.5), then near plan after LNTH's cancel. Cause not known: it was short of memory in both periods.
- **A run's groups cannot be moved between hosts while it goes.** The local leg's list is held in memory, and `--run-uid=` is refused outside `--recompute-only`. By hand: stop the local leg, hold the cloud machines, build the groups with `wsg_run_one.R` under the run's id. Not tried. For `RUNBOOK.md` section 8d.
- **A library built by `R CMD INSTALL` records no commit.** `remotes::install_github('<repo>@<tag>', lib =, dependencies = FALSE, upgrade = 'never', force = TRUE)` installs one package alone with its commit recorded. For `RUNBOOK.md` section 8d.
- link places barriers with `fwa_locatealong()` (`R/lnk_barriers_unify.R`) and falls back to the nearest segment, so the corrected database functions, due after the last run, could move some barrier points. How many is not measured.

## From the parent build (2027-01-02), for Phase 7's records

- **After a run with a failed group, rebuild and recompute before committing anything.** A commit in between moves HEAD, and the run's rows would then name two link commits. For `RUNBOOK.md` section 8d.
- **A run on one machine cannot pass `check.sh` whole.** The audit reads a file only the copy step writes, and two negative cases count as failures when one machine built every group.
- **The dispatcher alone took 14.3 h against about 11 by November's minutes,** groups in downstream-first order.
- **"could not truncate file … Input/output error" in a run's log is harmless where the file it names is gone afterwards.** It comes on dropping a temporary or scratch table. Seen in three runs; check the server's log and the file before dismissing one.
- **fresh#444 names the likely cause of the stall:** another transaction writing while a group's indexes are built, the driver's own early recompute included. Its fix is built and waits on its proof.
- `gate.sh` and `launch.sh` need bash 5.1 or later; under the system's 3.2 the gate refuses.

## Before the flow reload (2027-01-02, read from wet's repository and manifest, not from the database)

- **The published flow is now a full refit, not only the correction #687 describes.** It was built on 2027-01-01 (wet 0.18.1's code, `e482b727`; wet 0.19.0 in its news): the balance is fitted again on the newest federal flow record, twelve gauges have another area and seven another segment. So old against new holds the correction, the refit and everything between 2026-10-24 and now. The count splits by `area_source`, which marks the corrected segments, and by nothing else.
- **Load with wet 0.17.3, the installed one.** The cloud hosts install link's pin, v0.4.7, and a cloud host stops unless its load's label is the dispatcher's. The label holds the manifest's address, and wet 0.20.0 reads from a new one. Both 0.4.7 and 0.17.3 give `... from https://fresh-bc.s3.us-west-2.amazonaws.com/discharge/fwa/v1/manifest.json (built 2027-01-01T14:28:32Z, wet e482b727)` today.
- **A new wet publish between this load and a cloud host's prep stops that run,** since the host can then only load the newer build. Read the manifest's `built` just before each launch.
- The 43 monthly parts (1.16 GB) are in the cache, md5s right.
