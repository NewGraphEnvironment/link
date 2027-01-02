# Task: Backlog move 17: Province-wide builds at the new tokens (#502)

**If we do it:** `fresh_default`, `fresh_default_minimal` and a new `fresh_default_parent` are provincial builds at the current tokens, every re-model owed since 0.82.0 is paid, and the knowledge repository can grade on the parent-gradient build. **If we never do:** the persisted schemas stay at `acc-v5` while the bundle is at `acc-v11`, the parent-gradient guard refuses every group, and the tuned definitions are drawn on a few groups only.

Members: #490, #510, #687. The operator's word for the runs was given on 2026-12-30.

## Decided at the gate

The owner's answers, 2027-01-01 (#502, "Answered at the plan gate"), (a) to each:

1. The province runs on this Mac plus three rented cloud machines. The November builds here are renamed and kept. The rented machines are deleted as each finishes its share; nothing else is.
2. `default_minimal_mad` runs too, last. The five groups held now are renamed and kept.
3. `bcfishpass` is not rebuilt into `fresh`, and #502 says so.
4. The river flow is reloaded after the first three runs. The old flow is renamed and kept whole.
5. The new `default` build, alone, is published once its checks pass.

From #502's "Settled before the runs" (2026-12-31), which hold over the lines below where they differ:

- **fresh v0.68.1 and crate v0.29.0** are what every library the runs use installs (#730, link 0.129.3; no output moved), not v0.62.0 and v0.28.0.
- The renamed November builds are deleted once the new builds pass their checks **and** the knowledge repository no longer reads them. The PR says when both hold.
- The `score712*` schemas are dropped. `score480_default_bt1349` stays until Phase 6 has renewed the PARS data, then it goes.
- Several groups built at once on this database stalled in the near-river walk (#487), so the dispatcher builds one group at a time.

Mechanism, decided in the plan (2026-12-30):

- **#717 merged first** (link 0.129.0), so the builds carry cutthroat's open flow limit.
- **Order: minimal, `default`, parent, then the flow runs.** A run with cloud machines must reload the primitives first. The parent build needs `default`'s exact segments, and crossings cut them, so nothing may reload between `default` and the parent build. Minimal is cut by no crossing, so it goes before. The parent run takes no `--refresh-primitives`.
- **Minimal and `default` launch from one commit, on the same side of the weekly bcfishpass rebuild (Tuesday evening).** The two bucket objects are compared before the second launch; if the observations moved, minimal is run again, since they decide lifts and so access.
- **The builds now in place are renamed, not overwritten:** the knowledge repository's published work reads the November minimal and full builds. The renamed `fresh_default` keeps its `streams_parent`, whose rows name the minimal schema by its old name.
- **The gate's history is seeded** from the renamed logs into the new `fresh_default` and `fresh_default_minimal`, as move #454 did. `fresh_default_mad`'s 19 December builds are from a dirty tree and the gate refuses them (tried 2026-12-30); renaming that schema clears it.
- **The parent, `default_mad` and `default_minimal_mad` gates name their range by hand** (`--since`, the November build's commit). After the `default` run the nearest history is the same commit, so the gate would find nothing changed and model nothing, though the parent and flow code has never run province-wide.
- **fresh is at the pin, v0.68.1** (superseded 2026-12-31: this said v0.62.0). The dispatcher's shared library holds 0.68.0, which link now refuses and other work uses, so every step runs with `R_LIBS` naming a library of its own.
- **#687's count is measured two ways** (Phase 4), because the new builds differ from December's by link changes as well as flow.
- **The partial run goes into `fresh_default_mad`,** after that run's checks. In `fresh_default` it would put one group's parents out of date.
- **#510 may stay open.** Its boxes for the second Mac are done only under decision 1 (b) or at a quiet time there (it was at a load above 130 on 2026-12-30). The PR closes #490 and #687, and #510 only if every box is ticked.
- **Review, folded:** the packer is given all 246 groups, since without them it packs a built-in list of 96. The gate runs again with no `--since` before any group is modelled a second time, since committed logs put the first build after the commit the gate modelled. The five-group flow comparison is two like builds either side of the reload. The two flow schemas are renamed only when their own run is next.
- **Move 11's `acc` row,** a gate question in #502, is settled: it merged at 0.93.0.
- **No tiles and no roll-up table:** those are #577's.
- `/code-check` runs once over the branch: launchers, one comparison script and records.

## While a run is going, and between runs

- Nothing in this worktree changes while a run is going, this file included: each group stamps the commit and whether the tree is clean, and the parent table refuses a schema with two commits or a dirty row. Boxes are ticked and logs committed between runs, and not at all between the minimal launch and the end of `default`.
- A group modelled again after a failure runs from a checkout at the run's own commit.

## Phase 1: Ready to run (no spend)

- [x] Before building: the backlog's members re-check for batch 25, as /planning-init step 4 gives it
- [x] The owner's answers are recorded here and in #502; the phases they drop are struck out
- [x] Decision 1 is answered yes. If not, stop here: nothing below is started
- [x] #717 has merged. If not, stop here. #720's line in `R/lnk_log.R` (#722) has merged, or is held until the last run ends, said on #722 (0.129.0 and 0.129.2)
- [x] `git merge origin/main`, then not again until the last run's checks pass: a gate record speaks for one state of the code (merged at `e5df5d25`, link 0.129.3)
- [x] A library with fresh v0.68.1 and crate v0.29.0, each commit checked against its tag; `R_LIBS` set in every launcher and gate
- [x] No other session is modelling on the database, and at least 150 GB is free (291 GB on 2026-12-30; the new builds and the second flow table need about 130). Read again before each launch; under 100 GB, stop (333 GB free, 2027-01-01)
- [x] Say on the knowledge repository's side which schemas are about to be renamed, and wait for any run there that reads them (its issue on the pick report; nothing was connected)
- [x] Rename `fresh_default`, `fresh_default_minimal` and `fresh_default_parent` to `<name>_<date of its last build>`. Auto mode has refused this before: if it does, give the owner the one command (`rename_seed.sql`: `_20261103`, `_20261102`, `_20261113`)
- [x] Seed `log` in the new `fresh_default` and `fresh_default_minimal` from the renamed ones; 241 groups' newest builds in each
- [x] #510: `lnk_persist_init()` on `fresh` (the renamed schemas are records and are left alone), after a list of what holds a lock on it (`hosts_ready_510/persist_init_fresh.log`)
- [x] #510: the variants bases. `score480_*` and `score712*` already have the current near-river layout; tick it with that evidence, or name the one that has not (all four `score480_*` bases carry `linear_feature_id`; `score712*` is already dropped)
- [x] `data-raw/snapshot_bcfp.sh --with-bcfp-views --force` on the dispatcher; load stamps to `data-raw/logs/hosts_ready_510/`
- [x] Every launcher written and committed before the first gate (`data-raw/logs/default_run_502/launch_<config>.sh`), on `default_run_454/launch.sh`'s pattern (one `launch.sh <config>` and one `gate.sh <config>` in place of a file per bundle; the two flow runs are packed just before they start)

## Phase 2: The minimal and `default` runs

- [x] Before building: the backlog's members re-check for batch 25, as /planning-init step 4 gives it
- [x] `lnk_vocabulary_resolve()` for every bundle to be run, saved. Expected before #717: `cut-min-2` and `cut-full-top-5`, both `acc-v11 grad-seg q-fwapg` (`tokens_expected.csv`: as expected, all `acc-v11`)
- [x] Pre-run gates for `default_minimal`, then `default`. 13 picks each (QUES, BULK, SETN, TOAD, LFRA, TAKL, HARR, OKAN, CLRH, UPCE, UNRS, HORS, SAJR), about an hour each on a quiet database (both pass, 13 of 13, at `2b93094c`)
- [x] Pack with `study_area_buckets.R --atom=group --focal=<all 246 groups> --minutes-schema=fresh_default --host-names=<...> --plan-out=<...>`. The printed lists total 241 before anything is launched. No `--minutes-exclude`: KTSU's and OKAN's November minutes are normal; the run decisions written to `progress.md`, one line each
- [x] `--preflight-only` for both, then launch `default_minimal` detached: `--buckets-exact --refresh-primitives --recompute-jobs=8 --statement-timeout=30 --auto-install`
- [x] Its checks (below), then the same for `default`, from the same commit. If the observations moved in between: the gate again with no `--since`, then minimal again
- [x] A group that fails is modelled again under the same run_uid, then `--recompute-only`. A host the driver keeps holds the only copy of its groups: it is never deleted before they are copied
- [x] `host_speeds_calibrate.R` and `build_minutes_append.R` after each cloud run

**Checks for every run:** `rehearsal_418/check.sh` at 241 groups; `provincial_246/verify_extra.sql`; the tokens, one clean link commit and one fresh commit on every row of the run; no host kept and no cloud machine left. A run on the dispatcher alone writes no `<TS>_consolidate_state.tsv`, so there `check.sh` fails its audit line: read the audit from `<TS>_recompute_audit.log`; `<schema>.pscis` filled (#529); `run.log` redacted before it is committed.

## Phase 3: The parent table and the parent build (#490)

**Was held, now lifted (the owner, 2027-01-01, #502's body, "Settled before the runs"):** fresh#435 was measured (2.9 km of access wrong in `default_minimal`, 2.5 km in `default`) and the owner has seen it. Phases 3 to 5 go on in this order; the fixes of fresh#435, fresh#439 and fresh#440 wait for the next province-wide rebuild, so the runs stay on fresh 0.68.1. `default` is published as it stands, with link 0.130.0 or later, so that the export carries `barrier_override_evidence`. This branch takes main in only after the parent build, which has to be on `default`'s own code; before the first run that rents machines it must (#731: the token check).

- [x] Before building: the backlog's members re-check for batch 25, as /planning-init step 4 gives it
- [x] `streams_parent_build.R` on the new pair, then `--verify`, into `data-raw/logs/streams_parent_502/`: 241 groups, none stale
- [x] `streams_parent_502/proof.R` has never been run: try it on the dated November schemas (4 groups) before it is relied on
- [x] The parent gate, `--since` the November commit
- [x] `default_parent` into `fresh_default_parent`, on the dispatcher alone, one hand-made list of the 241 groups in the packer's downstream-first order, with no reload of the primitives. About 11 hours by November's minutes
- [x] The checks, and against `default`: segments and access identical, every habitat difference on a changed slope or in a cluster holding one (`tuned_parent_540/proof.R` is the pattern). `token_grad` is `grad-parent-2` on all 241

## Phase 4: The new river flow (#687), as decision 4 is answered

**The owner, 2027-01-02 (#502's body):** no further province-wide run of this move starts until #745 (a stuck group is built once more) has merged. fresh#444's fix for the stall is not waited for. This phase has no province-wide run, so it goes on meanwhile, in the database's order given on #502: #745's proof, the export of `default`, fresh#444, fresh#436, then this phase.

- [x] Before building: the backlog's members re-check for batch 25, as /planning-init step 4 gives it
- [ ] Before the reload: `default_mad` on BULK, MORR, ELKR, PARS and LNIC into `zz502_mad_flow_old`, by `wsg_run_one.R` per group with the gate's environment (`LNK_LOAD=loadall LNK_GUARD_DOWNSTREAM=warn LNK_HABITAT_GATE=0`, `LNK_SCHEMA`, a run label)
- [ ] Read the table's comment. It named the 2026-10-24 load, whole (29 GB), on 2026-12-30. `wet::wet_catalog()` reads the manifest before anything is touched
- [ ] With nothing reading it, rename the table to `fwa_v1_segment_monthly_20261024`, and its key and indexes, whose names the new table would take. Never drop it
- [ ] `wet::wet_db_load(conn, wet::wet_catalog())`, every month and source, not `discharge_wet_load.R`, which would keep the annual pick alone. `lnk_preflight_discharge()` passes; the comment names no subset. If the load fails, it leaves no table: rename the old one, its key and its two indexes back
- [ ] The same five groups again into `zz502_mad_flow_new`, same commit, no primitives reload in between
- [ ] The count, in `data-raw/logs/wet_reload_687/`: (1) province-wide, how many segments cross a flow limit of `default`'s thresholds, per species and stage, old annual pick against new after the fill, split into the 20,497 segments of this change and the rest; (2) on the five groups, how many segments change habitat class between the two scratch builds, whose segments and access must be equal

## Phase 5: The runs on the new flow

- [ ] Before building: the backlog's members re-check for batch 25, as /planning-init step 4 gives it
- [ ] `default_mad`: rename its December schema just before its gate, so that nothing is moved for a run that does not happen; gate with `--since` the November commit, pack, launch with cloud machines, checks. A cloud machine loads the flow at prep and stops if it is not the dispatcher's
- [ ] Decision 2 (a): `default_minimal_mad`, the same way, its rename included. (b): its own issue, naming move 17
- [ ] Decision 3 (b) only: `bcfishpass` into `fresh`, with its gate. 205 groups have no recorded minutes, so its picks are bounded at 3 hours and it packs on `default`'s
- [ ] One partial run at the same commit, a group with few readers (DUNC, whose one reader was KOTL), into `fresh_default_mad` after its checks. The gate runs again first with no `--since`; it should model nothing and record a pass. No primitives reload. `<TS>_outside_readers.tsv` is committed and names KOTL with class `recompute`

## Phase 6: What the runs are read for

- [ ] Bull trout accessible km the salmon lift rule opens, against its estimate of 1,402 km, into `research/barrier_rules.md`
- [ ] What bull trout's 13.49 % moves under `mad`, into `research/habitat_baselines.md`: `default_mad`'s rearing between the old and new limits, read as a band, with what connectivity adds named as not separated
- [ ] #510's two re-runs of `query_habitat_thresholds_mad.R` with exact sums (#356)
- [ ] PARS: `wsg_vignette_data.R`, committing `pars.gpkg` (it holds the grayling layer) and `pars_overlap.rds`, and restoring the other four: `pars_tuned.*` as #712 made them, and the two comparisons with bcfishpass, whose `fresh` side is not rebuilt (committed too under decision 3 b); the README's PARS km. The article builds
- [x] Decision 5 (a): export and publish `default`, its minutes recorded for #510
- [ ] #259's re-fit of the packing on the new minutes

## Phase 7: Records

- [ ] `research/study_area_run.md`: a row per run and what was learned, older subsections cut to keep it under 3,000 words (2,863 now); `research/minimal_network.md` (2,873 now) and `research/habitat_discharge.md`
- [ ] `RUNBOOK.md` section 8d and the run record take what `findings.md`, "From the first two runs", holds
- [ ] A README in each new evidence folder; RUNBOOK statements that name the November builds as current; `CLAUDE.md` only where its rules after #713 ask for it
- [ ] An issue for building the tuned bundles again, naming move 17: #717 moves their `config_hash` and they read the old flow; the review builds follow it
- [ ] #502, #490, #510 and #687, and the last box of #389 (closed), edited to what was done; `git merge origin/main`; the test suite

## Owed at the end (reported, done after merge)

- [ ] Tell the knowledge repository the five schemas, run ids, tokens, the flow load, and the renamed schemas it was reading
- [ ] The renamed November schemas cannot go before the leftover `working_*` schemas of 53 groups, whose views read them
- [ ] Ask the owner before dropping the renamed schemas, the old flow table, the scratch schemas and the library
- [ ] #510's boxes for the second Mac, at a quiet time there, if they were not done here

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: each run by the checks under Phase 2, read from the database and not from an exit code; the parent build by its comparison with `default`; the reload by the table's comment, its row counts against the manifest, and the five-group comparison. The PR states `Bump: patch` if the article's data or the README changed, else `Bump: none`.
