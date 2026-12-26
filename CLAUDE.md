# link

Experimental package — breaking all the time and loving the learning curve. Stream-network habitat-classification tooling layered over `fresh`. Under active development; APIs and outputs change without notice.

> **Read [`RUNBOOK.md`](RUNBOOK.md) first.** It is the durable mental model of the barrier → access → mapping_code machinery (what feeds what, where each rule lives, the gotchas). This `CLAUDE.md` carries conventions + status; the RUNBOOK carries the *mechanics*. Don't re-derive the system from source each session — read the runbook, and update it in-commit when the mechanics change.

The settled findings behind the methods (what is known, with provenance and the files that index it) are in [`research/README.md`](research/README.md); cite an individual research file only where a rule depends on it.

## Repository Context

**Repository:** NewGraphEnvironment/link
**Primary Language:** R
**Prefix:** `lnk_`
**Branch:** `main` (current version: `DESCRIPTION` / [`NEWS.md`](NEWS.md))

## Status (2026-11-09) — the open issues are batched into moves: `planning/backlog.md` (#468)

**Take the next move from `planning/backlog.md`** (`bash <soul>/skills/_shared/backlog_moves.sh next planning/backlog.md`; `/compact-prep` names it): 13 moves, umbrellas #469–#481, each planned with one `/planning-init <umbrella>` and landed in one PR, ticked by `/gh-pr-merge`. Moves 12 and 13 wait on knowledge#139's flow-method decision and fresh 0.54.0. A link issue knowledge waits on says so in its batch section. A new issue joins the open move whose batches touch its files; run `/backlog-sweep` again when one fits none. Record: `planning/archive/2026-11-issue-468-backlog-pass/`.

## Status (2026-12-26) — knowledge's tuned thresholds on the parent gradient, `default_tuned_parent`, for four groups (#540)

**`default_tuned_parent` (`extends: default_tuned`, schema `fresh_default_tuned_parent`) reads each full segment's `default_minimal_mad` parent's gradient,** under `cut-full-top-5 acc-v11 grad-parent-2 q-wet-fill`; no vocabulary row is added and no other bundle's `config_hash` moves. Built for MORR, BULK, PINE and SETN (run `20261226_011920-2e8703f0`) and published beside `default` at `s3://fresh-bc/habitat/fwa/v1`. Segments and access equal `default_tuned`'s; over the four together rearing rises by up to 2.7 % (CO), in one group by more (BULK SK, 40 to 47 km). Mechanics: RUNBOOK §6b, §8c. Write-up: `research/minimal_network.md`. Evidence: `data-raw/logs/tuned_parent_540/`.

**Owed:** tell the knowledge repository the config, schema, run id, address and limits (the evidence README); the export's inline discharge join (an issue drafted, on the owner's word); the pre-run gate before the next provincial run (`inst/extdata/` changed); drop the build worktree, its R library, the export root, `zz540_minimal` and the three persist schemas once knowledge has graded, on the owner's word.

**Facts not worth re-deriving:**
- **The near-river pairs are what still departs from the tuning network:** read on the parent's distance, `default_tuned`'s four pairs would let in up to 175 km of ST rearing and 106 of CH rearing on these groups; #462's 0 km was `default`'s one pair.
- **An export of a bundle that fills discharge can stall on its plan:** `ANALYZE` the persist schema and set `PGOPTIONS='-c random_page_cost=4'` first (2 s a query, one per species and group, against over 31 min). `default` does not fill, so it is not affected. An autoanalyzed table can miss the last group a run wrote.
- **An export clears `version_id` on every part and the dependency map, and PUBLISH writes it again,** and PUBLISH re-uploads every config's segment parts, so compare parts on `md5` and the dependency map on its pairs (an export writes that file again).
- **`default` in the live root was exported 2026-12-25 by link 0.115.3** (241 groups, `acc-v10`); the statements below that name a 2026-11-14 export describe an earlier one.
- **If the export's columns change, the scheduled publish of `default` stops** until this config is exported again or removed.

## Status (2026-12-25) — coho in the Nazko; a timeout on the weekly CSV sync (#674)

**Backlog move 51 (#674) lands batches 67 and 68: #669 and #668.** `default` marks coho (CO) present in NAZR, by the owner's upper Fraser coho rule (2026-12-24, the knowledge repository's `research/coho_upper_fraser.md`): a group comes in on surveys in two or more years, or on one confirmed survey, and a group already in stays. `acc-v11` (`next`) replaces `acc-v10` for the seven `default`-family bundles and `config_hash` moves for them; no other cell, token or bundle moves. The presence check flags the cell `present_unsupported`, since it does not read DFO's counts, and its tracker row is decided `add`. The weekly CSV sync's job has `timeout-minutes: 20`. Write-up: `research/species_presence.md`. Evidence: `data-raw/logs/presence_check_669/`.

**Owed:** the merging session fills `next` at the release, names that release on the knowledge repository's waiting issue and starts the sync once by hand from `main`; the pre-run gate before the next provincial run (`inst/extdata/` changed), whose re-model moves every `default`-family group to `acc-v11` and first models coho in NAZR (`default_minimal` before `default_parent`, then `streams_parent` rebuilt).

## Status (2026-12-24) — a roll-up table beside the tiles: `lnk_scenario_rollup()` (#656)

**Backlog move 48 (#656) lands batch 63: #631.** One CSV over every config in an export root, `rollup/v1/habitat_km.csv`: spawning and rearing km per config, group and species, by access code, barrier token and waterbody, with each build's `barrier_scenario`. Summed in duckdb from the md5-checked parts; the database supplies only which water a line lies in. BUILD `--rollup` (after an export, or alone on a built root); any export drops it; PUBLISH treats it as change tiles. On the crossing-rule trial (`default`, `default_tuned`, `default_tuned_xing`; BULK, MORR) its 1,078 rows equal `lnk_rollup_wsg()` in every cell, and its tokens equal #630's measurement. Published there at `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`. Mechanics: RUNBOOK §6d, "The roll-up table". Evidence: `data-raw/logs/tiles_rollup_631/`.

**Owed:** tell the Wedzin Kwa webmap the key and columns; the province's published root gets a table once the next provincial run is exported, before its bundle changes (its parts predate `mapping_code_barrier`, and an export ships no copy of a bundle that has moved since the build); the pre-run gate before the next provincial run (`pretest_inputs.csv` changed); drop the `zz638_*` schemas and the trial root, on the owner's word.

**Facts not worth re-deriving:**
- **The Freshwater Atlas has no polygon for 12 waterbody keys** (19 lines in CHWK, OKAN, REVL, SHUL), so "a line's key matches no polygon" is not "the polygons are not loaded"; every rollup counts them as `stream`.
- **`bundles[].files` in a manifest lists files only for the hash equal to the bundle's at the last export;** an older build's copy is found in `files[]` by `config/sha256-<hash>/`.
- **`study_area_finish.sh`'s printed republish commands do not pass `--rollup`,** so over a root that has a table their PUBLISH is refused until it is written.

## Status (2026-12-20) — kokanee's lake-adjacent spawning step: the cost was the plan, the fix is in fresh (#644)

**Backlog move 45 (#644), batch 60: #636 and #616.** fresh's lake-adjacent spawning statement (`.frs_connected_waterbody()`, which KO takes under `default`) ran 21 to 146 min in KOTL, SHUL and BABL at fresh v0.60.1, where its parts take seconds. PostgreSQL estimated its upstream set at one row and ran the inlined `valid_clusters` again for every row of `clustered`. NewGraphEnvironment/fresh#382 (PR fresh#383, released as fresh v0.61.3, which link pins) writes `valid_clusters AS MATERIALIZED`: link's connect phase drops from 27 to 148 min to 0.2 to 2.8 min in the five cases measured, with identical habitat. Whole `default` builds at the fix: BABL 6.99 min against 135.94 at v0.60.1, KOTL 6.05 against 27.07, every persisted table equal; the 11 other groups the 2026-12-16 run lost build in 2.76 to 8.77 min. The pre-run gate gains `lake_vertices`. Mechanics: RUNBOOK §7 ("The lake-adjacent spawning step"), §8d. Evidence: `data-raw/logs/kokanee_connect_636/`.

**Owed:** fresh 0.61.3 into each host's shared library and a re-prep (`load_all()` refuses 0.61.2); the pre-run gate before the next provincial run (the new input voids every record); drop `zz644*`, `.rlib-644-*` and the `fresh-644*` worktrees on m4, on the owner's word.

**Facts not worth re-deriving:**
- **Time a slow statement's parts into temp tables before rewriting it:** here every part took seconds, and the hours were the plan (`plans/`).
- **A trace on fresh's internals captures a step's statement and its input at entry** (`capture_entry.R`), so a statement can be re-run on its own snapshot without a 2 h build; `trace_profile.R` times the connected-waterbody step and each statement inside it during a whole `wsg_run_one.R` build.

## Status (2026-12-19) — a crossing-rule scenario, `default_tuned_xing`, and the barrier token in the export and tiles (#638)

**Backlog move 44 (#638) lands batch 58: #630.** `default_tuned_xing` (`extends: default_tuned`, schema `fresh_default_tuned_xing`) makes an assessed PSCIS crossing a barrier at an outlet drop of 0.5 m or more and passable below it; our own assessments, a reviewer's correction (new rule source `status_correction`) and a remediated crossing stand over the drop (owner, plan gate). It resolves to `default_tuned`'s four tokens; no other bundle's token or `config_hash` moves. The export carries `mapping_code_barrier`, the mapping code's second token (crate 0.26.0, now the floor for the export), and `lnk_tiles_build()` writes contract version 2 with `<sp>_mapping_code_barrier`. On BULK and MORR 870 of 1,145 PSCIS barriers leave, none joins, and nothing but the marks and that token moves. Published with `default` and `default_tuned` at `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`. Mechanics: RUNBOOK §2a, §6d, §7. Write-up: `research/barrier_rules.md`. Evidence: `data-raw/logs/crossing_rule_630/`.

**Owed:** batch 59's roll-up table (#631, its own PR, planned in its body); crate 0.26.0 on each host that exports; the pre-run gate before the next provincial run (`R/`, `inst/extdata/` changed); tell the Wedzin Kwa webmap the new keys and column; drop the `zz638_*` schemas, the build worktree and the trial root, on the owner's word.

**Facts not worth re-deriving:**
- **"A crossing never blocks access" is false; "which crossings count as barriers never changes access" is true:** some user-definite barriers sit at a PSCIS crossing's exact measure.
- **`REMEDIATED` names a fixed, passable crossing, not a barrier,** and no token is simply the next barrier down: `ASSESSED` says an assessed crossing counts somewhere below, `DAM` is the next barrier for resident species and any dam below for anadromous ones, so every token but `NONE` can leave another barrier unsaid.
- **A PSCIS crossing on a side channel is in `crossings` and never in the persisted `barriers`** (`blue_line_key = watershed_key` in `lnk_barriers_unify()`), so a count from a working schema can exceed the persisted one (BULK 1,053 against 1,051).
- **Publishing over a root that holds version 1 tiles needs `LNK_PUBLISH_REPLACE=1` and deletes them.**

## Status (2026-12-17) — bcfishpass's misc crossings leave the bundles (#617)

**Backlog move 40 (#617) lands batch 54: #611, by its option 2 (owner, plan gate 2026-12-17, decision 1 b).** `overrides/user_crossings_misc.csv` (42 rows in 14 groups; 26 in 11 in `default_extrabreaks` and `default_rearbreaks`' older copy) is out of the four bundles that declared it, and so out of the five that extend `default`; its rows reached no output. Main against the branch: tokens, specs and every other loaded file equal in all nine bundles, USKE's 129 crossings equal under `default` and `bcfishpass`; only `config_hash` moves, in all nine. link stays short of those crossings against bcfishpass. Mechanics: RUNBOOK §2a. Evidence: `data-raw/logs/crossings_misc_611/`.

**Owed:** the pre-run gate before the next provincial run (`inst/extdata/` changed), which re-models every group at the new `config_hash`; moves 17 and 25 no longer wait on this one.

**Facts not worth re-deriving:**
- **A file deleted from a bundle keeps its row in `data-raw/pretest_inputs.csv`:** the gate diffs a range of commits, the deletion is a changed file in it, and an unmapped one refuses the gate.
- **A plan that adds these crossings is already written:** `git show 2c34747e:planning/active/task_plan.md` (ids, placement, rules, tokens, proof groups), with the sizes of each option, which run up to 17 km short (corrected figures: `data-raw/logs/crossings_misc_611/misc_reach.txt`).

## Status (2026-12-16) — `default` matches known habitat by `contain_round` (#608)

**Backlog move 38 (#608) lands batch 51: #603.** `default` sets `pipeline: habitat_range_mode: contain_round` (bcfishpass's join; owner, plan gate 2026-12-16, decision 1 a), inherited by the five bundles that extend it; `default_extrabreaks` and `default_rearbreaks` keep `contain` (decision 2 a). Measured on BABL and MORR at main and this branch: only spawning (and the mapping codes that follow it) moves, on the segments matching a known range on metre-rounded measures and not exactly (BABL PK +1.08, SK +1.09 km; MORR CO +2.47, SK +0.47 km), equal to #584's arm; BABL sockeye credited 97.73 of 97.76 km. No token moves; `config_hash` moves for the `default` family. Mechanics: RUNBOOK §3, §7. Evidence: `data-raw/logs/known_habitat_603/`.

**Owed:** the pre-run gate before the next provincial run (`inst/extdata/` changed); move 17's runs re-model the `default` family at the new `config_hash`; BABL's two-hour build (below) before a provincial run at the 30 min statement bound (an issue drafted in the PR body, on the owner's word); the trial tiles for BULK and MORR under `default` (#593) predate the rule, rebuilt only on the owner's word; drop `zz608_main`, `zz608_branch` and the `link-608-main` / `link-608-branch` worktrees on m4, on the owner's word.

**Facts not worth re-deriving:**
- **A child writing `habitat_range_mode: ~` goes back to `contain`,** not to its parent's rule: the shallow merge of pipeline keys drops the key, where `break_order: ~` is refused.
- *Superseded 2026-12-20 (#644): the cause was fresh's query plan for the step; BABL builds in 6.99 min at the fix (fresh#382). What this said then:* **BABL under `default` takes about two hours at 0.111.0** (123.9 and 121.8 min in `stamps.csv`, main and branch; 5.7 to 6.9 in #584's builds, before kokanee returned with #553): fresh's kokanee connected-waterbody spawning step (`pg_temp.frs_qual_spawn_ko`, `.frs_connected_waterbody()`) ran 30 min at the provincial bound and was cancelled (the only active session in the fwapg database in the samples kept, its last 10 min). The step was not timed on its own; MORR, with no kokanee, takes 4.7 min.

## Status (2026-12-14) — `default_minimal_mad`: the minimal network on wet's filled discharge (#601)

**Backlog move 37 (#601) lands batch 50: #598.** `default_minimal_mad` (`extends: default_minimal`, the first shipped bundle three deep) carries `default_mad`'s method table (a byte copy, every group on `mad`), `discharge_source: wet`, `discharge_fill: true` and schema `fresh_default_minimal_mad` (owner, plan gate 2026-12-14: decision 1 b, `default_mad`'s table; decision 2 a, a new child). It resolves `cut-min-2 acc-v10 grad-seg q-wet-fill` from existing rows; no other bundle's token or `config_hash` moves. Mechanics: RUNBOOK §6b, §7. Write-up: `research/minimal_network.md`. Evidence: `data-raw/logs/minimal_wet_598/`.

**Owed:** a provincial run into `fresh_default_minimal_mad` on the operator's word, after move 38 and alongside move 17's `default_minimal` and `default_mad` runs, its gate borrowing `default_minimal`'s history, every host with wet's table; tell the knowledge repository's flow retune the bundle, schema and run (drafted in the PR body, on the owner's word); repeat or name the run's wet load once wet's blended build is uploaded; drop `zz598_minimal`, `zz598_minimal_mad` and this move's worktree on m4.

**Facts not worth re-deriving:**
- **The fill reaches a group only where its classification reads discharge,** so a `default_minimal` child setting only the two discharge keys on `default`'s all-`cw` table would build, log and export wet unfilled under the same `q-wet-fill` token.
- **In BULK and PARS the fill values only 10 edge 1250 segments (0.6 km):** wet values nearly every main stem there; fwapg values none of BULK's.
- **In BULK and PARS, on the minimal network the switch to `mad` moves BT, RB, CM, PK and ST as it did on the full network** (within 0.5 percentage points of #389's change, whose builds predate #553, `acc-v10` and fresh 0.60.1), CO rearing and SK by more (SK rearing −8.9 % against −25.5 %); segments and accessible km do not move.

## Status (2026-12-14) — change tiles: one config against another; BULK and MORR under `default` and `default_tuned` at the trial prefix (#593)

**`lnk_tiles_diff_build(from, to)` writes `tiles/diff/v1/<to>~<from>.pmtiles`, layer `habitat_change`: per segment and species, `<sp>_spawning` and `<sp>_rearing` as +1 (`to` has it, `from` does not), -1 or 0, with `n_gained` and `n_lost`; every segment is a feature.** Contract `inst/extdata/tiles_habitat_diff_v1.yaml` (fingerprint pinned, the refusal causes included); the manifest lists entries under `tiles_diff[]`; `habitat_publish.R` BUILD `--tiles-diff=<to>~<from>`, PUBLISH puts, versions and reads them back. It refuses rather than guess: a segment in one config only, segment columns that differ, a species modelled in a group under one config only, access absent on both sides or differing. Mechanics: RUNBOOK §6d, "Change tiles: one config against another". Published on the owner's word (plan gate, 2026-12-06) to `s3://fresh-bc/habitat-trial/fwa/v1`: `default` (rebuilt at 0.107.1, replacing #566's tiles), `default_tuned`, and their change tiles; 71,399 segments, 13,715 changed; read back with 0 differences. Evidence: `data-raw/logs/tiles_tuned_593/`.

**Owed:** tell the Wedzin Kwa webmap (the infrastructure repository) the three keys and layers; drop the `zz593_default` and `zz593_default_tuned` schemas, the build and export worktrees and the scratch roots on the host that built them, on the owner's word; delete every object version under `habitat-trial/` when the trial ends.

**Facts not worth re-deriving:**
- **Two configs sharing `cut` and `acc` tokens cut a group into the same segments when built at one commit from the same inputs for the same groups:** BULK 42,531 and MORR 28,868 segments in both builds here, none differing in line, measures, order or edge type.
- **`default_tuned` takes rearing away on BULK and MORR:** BT −2,537 km net, ST −1,954, CH −1,180, CO −947; spawning down for CH, CO, PK, RB, SK and ST, up for BT (+183) and CM (+157). The model moves with the thresholds (`mad` over wet's discharge), so a change is the config as a whole. Neither group models grayling.
- **A closure run (`--focal`) models the whole closure whatever the schema holds,** so `barriers_seed.R`'s `--targets` are the closure groups, not the focal ones; with only the focal ones, the run still adds the line-rule groups the closure reads.
- **A driver's log written into the build worktree's root stamps every row `link_dirty`** (`lnk_stamp()` counts any path but `data-raw/logs`), and PUBLISH then refuses the build. Write run logs outside the tree.
- **KISP, KLUM and LSKE hit the 30 min statement bound in fresh's near-river walk** (#487's stall shape), LSKE and KLUM while another session's build loaded the database. Re-run, they took 4.8 to 7.2 min.

## Status (2026-12-13) — kokanee modelled in `default` again; eleven salmon and steelhead cells from the literature (#553)

**Backlog move 29 (#553) lands batches 38 and 49: #516 and #590.** `default`'s KO column is sourced by the knowledge repository's kokanee rule (owner, plan gate 2026-12-12): present where a counting `KO` record lies in a lake not on DFO's known sockeye lake list, or above an O. nerka barrier with a lake above it; `KO` records only, introduced kokanee counted. 126 groups added, KOTL, NATR, PARS kept, CARP removed, eleven with records kept absent: KO in 129 groups, `species_modelled.csv` pauses nothing, no tracker row pending. #590: KUSR CH added (McPhail and Carveth's *Field Key*: chinook spawn in Bennett Lake's tributaries), ten kept absent, the lower Liard chum on the owner's word. `acc-v10` (`next`) for the five `default`-family bundles, `acc-v9` retired (`next`); checksums by hand. Mechanics: RUNBOOK §7 ("The record rule", "Pausing a species"). Write-up: `research/kokanee_presence.md`. Evidence: `data-raw/logs/presence_check_516/`, `data-raw/logs/presence_literature_590/`, `data-raw/logs/kokanee_return_516/`.

**Owed:** the merging session fills `next` at the release; the pre-run gate before the next provincial run (`inst/extdata/` changed), whose re-model moves every `default`-family group to `acc-v10` (`default_minimal` before `default_parent`), then `streams_parent` rebuilt; McPhail (2007) read against the eleven #590 calls (all provisional); tell the knowledge repository its kokanee rule is in `default` (drafted in the PR body, on the owner's word).

**Facts not worth re-deriving:**
- **The 2026-12-12 measures are byte-identical to 2026-12-04's** (`presence_check_542/`), and `kokanee_rule.R` reproduces every count knowledge published from the 0.89.0 measures it read, so no call moved.
- **KO moves other species' rearing only where its cuts split a line:** KOTL BT 5.0 km and WCT 1.4 km on identical segments, each on or joining a split line; KOTL's build took about 25 min against 5 on main, cause not measured.
- **KUSR holds grayling, so it was in the run before its chinook cell;** CH's 0.15 gradient sits where GR's already cut.

## Status (2026-12-12) — the load stages crossing overrides only; a temp-table test scoped to its session (#609)

**Backlog move 39 (#609) lands batches 52 and 53: #604 and #605.** `lnk_pipeline_load()` writes `crossing_fixes`, `pscis_fixes` and the field assessments, and no `<schema>.crossings`: it had read fresh's `crossings.csv` into a table the crossings step dropped. From then `user_crossings_misc` reached no table; it has since left the bundles (#611). No output moves (165 table comparisons equal: 163 digests, and `pscis_fixes` absent on both sides for USKE under each bundle; `data-raw/logs/crossings_csv_604/`), and no token does: no vocabulary row or spec input changed.

**Owed:** the pre-run gate before the next provincial run (`R/` and `data-raw/pretest_inputs.csv` changed; move 17 waits on it).

**Facts not worth re-deriving:**
- **A script that runs load, prepare and break needs `lnk_pipeline_crossings()` before the break,** and that step needs `<schema>.dams`, which prepare writes only with `conn_tunnel` set (`conn_tunnel = conn` reads the local `cabd.dams`).
- **Scratch builds beside another session share `working_<wsg>`.** Read whose it is from the schema's comment (`lnk_pipeline_run()` stamps the run uid) before digesting or dropping one.

## Status (2026-12-07) — known habitat reaches fresh's range rule and connectivity step; fresh v0.60.1 (#584)

**Backlog move 34 (#584) lands batch 44: #573 and #132.** link pins fresh v0.60.1. `pipeline: habitat_range_mode` (`contain` / `contain_round` / `overlap`, `contain` absent) reaches `frs_habitat_overlay()`, `lnk_habitat_gate()` (its own copy of fresh's predicate, `.lnk_range_pred()`, held equal by a test; the rule arrives as `attr(, "range_mode")` on what `.lnk_habitat_gate_overlay()` returns) and the connectivity join. `pipeline: known_spawning_connect` (`species:`, `upstream:`) hands known spawning to `fresh::frs_habitat_connect()`, which `lnk_pipeline_connect()` now calls in every bundle (`.frs_run_connectivity` left the pinned internals: three remain). The `bcfishpass` bundle sets `contain_round` and the trigger (BT, CH, CO, ST, WCT; upstream BT); `default` sets neither (owner, plan gate). No token moves; `config_hash` moves for `bcfishpass`. Mechanics: RUNBOOK §3, §7, §8d. Evidence: `data-raw/logs/known_habitat_573/`.

**Owed:** fresh 0.60.1 into each host's shared library and a re-prep; the pre-run gate before the next provincial run (move 17 waits on it); the owner's choice of `default`'s range rule (done 2026-12-16: `contain_round`, #608); drop the `zz584_*` schemas, `.rlib-584-v0601` and the `link-584-*` / `fresh-584-v0601` worktrees on the host that built them.

**Facts not worth re-deriving:**
- **Under `bcfishpass` every change is the trigger;** `contain_round` adds nothing in ADMS, BULK, BABL, ELKR, MORR (the overlay is off there, so the rule reaches only the trigger's join: BULK and ELKR rebuilt on exact containment equal the after-build; in BABL and in MORR's chinook and steelhead no listed segment matches under rounding alone; MORR coho has 11 such segments and does not move). Rearing only: BABL CH +15.5, ST +18.0 km. MORR ST is 0.8 km under bcfishpass's, from 6.6; the April "~50 km" gap had already closed.
- **The trigger is a no-op under a bundle that applies the overlay** (`default`): measured identical in MORR and BABL.
- **fresh 0.60.0's near-river key is `(linear_feature_id, id_segment, measure, threshold, distance_max)`, no `species_code`;** `streams_habitat`'s is `(linear_feature_id, id_segment, species_code)`. link writes each once per build with `overwrite` TRUE (and drops the near-river table before classify), so neither raises.
- **Two `default` builds' near-river walks, running at once, were 3.8 h and 0.75 h in when ended** (CPU-bound, no waits, no blocker); the builds left ran one at a time in 4.7 to 5.9 min. MORR's `default_before` had taken 255.3 min beside the other stream, its log not kept. Not explained; #487 records the same shape.
- **BABL under `bcfishpass` takes about 70 min** in every build here, against 5.7 to 6.9 under `default`.

## Status (2026-12-06) — `default`'s grayling and chinook values from knowledge's baselines register (#583)

**Backlog move 33 (#583) lands batch 43: #580 and #588.** From knowledge's `inst/method/baselines.csv` at `cd0208c4`, on the owner's answers at the plan gate: `default`'s GR `rear_gradient_max` 0.0349 → 0.0549 and `spawn_channel_width_min` 4 → 3, CH `rear_mad_min` 0.28 → 0.5; GR `spawn_mad_min` 0.2 kept as a placeholder. `default_tuned` re-filled (`thresholds_knowledge_fill.R`): only GR's spawning width moves there. Checksums by hand. No output token moves; `config_hash` moves for `default`, `default_minimal`, `default_parent`, `default_mad`, `default_tuned`. A test pins both rows to the register. Write-up: `research/habitat_baselines.md` (new; `habitat_thresholds.md` sits at the research check's 3,000-word limit). Evidence: `data-raw/logs/grayling_default_580/` (#588's too: one build paid for both).

**Owed:** the pre-run gate before the next provincial run (`inst/extdata/` changed); the README's PARS rollup and the PARS vignette's cache (its `default` panel prints GR 0.0349 and 4) after move 17 re-models PARS; tell the knowledge repository its proposed GR and CH rows are in `default` (drafted in the PR body, on the owner's word).

**Facts not worth re-deriving:**
- **The owner's gate answer for #588 read "spawning MAD floor"; #588 moves rearing.** Asked at the resume, the owner chose rearing 0.28 → 0.5, spawning 0.46 kept.
- **Under `cw` only GR moves; under `mad` GR and CH rearing move, GR spawning does not** (PARS and TESR's Yukon closure, one base, `default_before` / `default_mad_before` carrying main's thresholds as bundle variants). Outside its band, every changed GR stream segment passes both values' size and gradient tests, GR lake lines rear through the lake rule (no size or gradient test), and the CH segments lie in wetland polygons with flow below both minima (`ch_other_waterbody.csv`), so each moved through connectivity, not a moved cell.
- **In sample, the GR habitat the move adds is little used:** 940 km of rearing hold 3 grayling locations where 21.8 were expected (size-adjusted 0.14), 276 km of spawning 1 where 22.6 (0.04), as #480's 0 of 48 in PARS; the owner adopted knowledge's catch-rate reading over it.
- **A scratch bundle in the evidence dir, `extends:` a shipped one by relative path, is a valid bundle variant** for `habitat_variants_build.R`; a variant of `default_mad` gives the `mad` side its own before.
- **`test-thresholds_knowledge_fill.R` reads `default`'s real file as its base,** so a cell `default` comes to share with knowledge's fit leaves its changed-cell list.

## Status (2026-12-05) — `default_tuned` reads knowledge's thresholds; `default_mad`; the PARS vignette per config (#480, 0.106.0)

**Backlog move 12 (#480) lands batches 17, 18 and 19 as one release: #346, #387, #390, #342; #389 stays open for its province-wide run.** `default_tuned` takes its thresholds from knowledge's published `data/thresholds.csv` at tag `v0.7.0` (md5-pinned, `data-raw/thresholds_knowledge_fill.R`; BT spawning gradient keeps 0.0549), puts every group on `mad` over wet's discharge with the fill, and carries its own `dimensions.csv` so CH rearing's near-river pair applies as published. link's per-threshold ladders retire: `habitat_variants_build.R` / `_score.R` refuse a ladder row and score bundle variants. Each run logs `discharge_lines` and `discharge_lines_no_flow`, and `lnk_preflight_discharge(aoi =)` reports them (#387). `default_mad` is `default` with every group on `mad`. The PARS vignette builds each config's map from its own segments (#390) and shows bull trout under `default` and `default_tuned` (#342). `data-raw/barriers_seed.R` loads a closure run's line-rule groups from another bundle's build (RUNBOOK §8c). `.lnk_discharge_join()` materializes the fill before its `UPDATE`. No vocabulary row: both bundles resolve to `cut-full-top-5 acc-v9 grad-seg q-wet-fill`; `config_hash` moves for `default_tuned`. Write-ups: `research/habitat_thresholds.md`, `research/habitat_discharge_models.md`. Evidence: `data-raw/logs/default_tuned_480/`, `data-raw/logs/default_mad_389/`. Record: `planning/archive/2026-12-issue-480-thresholds-from-knowledge/`.

**Owed:** the knowledge issue drafted in the archive's `findings.md` (on the owner's word), then #343 and #322 marked done pointing at it; the pre-run gate before the next provincial run (`R/`, `inst/extdata/` changed); the province-wide `default_mad` run (#389, the operator's word); the seed issue drafted in `findings.md`; drop the move's scratch schemas and worktrees, named in the archive's `progress.md`.

**Facts not worth re-deriving:**
- **The switch to `mad` moves BT, GR and RB by little and the salmon by a lot,** because `default`'s salmon MAD minima were never converted from width (five closures of 19 groups: CH spawning −22.1 %, PK −42.6 %, CM +8.4 %, BT and RB within 2.1 %; accessible km identical in all three bundles).
- **link's use rate disagrees with three of knowledge's v0.7.0 picks** (BT spawning's near-river pair, ST's rearing floor, GR's rearing gradient); the numbers are in `research/habitat_thresholds.md`, for knowledge's retuning.
- **`.lnk_discharge_join()`'s fill as one `UPDATE` was planned per row** and passed the 30 min statement bound in 9 of 19 groups; materialized first, LNIC takes 6.4 s with the same values.

## Status (2026-12-04) — `default` holds its first own fish record, the Duncan westslope cutthroat (#572)

**Backlog move 32 (#572) lands #542's first row.** `default`'s `overrides/observations_link.csv` holds `lnk_000001`: the owner's night snorkel sighting of a westslope cutthroat in Little Glacier Creek (observer Allan Irvine, February 2009, an estimate entered as `2009-02-01`), `blue_line_key` 356561251 at 780 m in DUNC, in the lower reach below the line's first gradient barrier (910 m, from `fresh_default`'s persisted barriers, a 2026-11-03 build). Entered as `WCT` (owner, 2026-12-04), so it counts for WCT and not CT: DUNC's CT presence cell rests on the copy and the literature, and the tracker story says so. The checksum in `default`'s `config.yaml` was rewritten by hand (not `regen_provenance.R`, which would move `bcfishpass`). No output token moves; `config_hash` moves for the `default` family. Mechanics: RUNBOOK §7 ("Link's own records"). Evidence: `data-raw/logs/observations_link_572/`, `data-raw/logs/presence_check_542/`.

**Owed:** the pre-run gate before the next provincial run (move 17; `inst/extdata/` changed), which re-models every `default`-family group at the new `config_hash`; nothing else.

**Facts not worth re-deriving:**
- **The row cuts one segment and moves one value on DUNC:** the segment [748.7, 801.0) is cut at 780 m (WCT's observation parameters), and WCT access (`access_wct`) changes on the two segments below it (0.780 km, `moved.txt`). No lift or barrier moves, and on every matched segment no habitat flag or mapping code (the new piece [780, 801) was not compared); a second build of main equals the first in all 19 table digests.
- **Match builds on line and start measure, never on `id_segment` or a loose overlap:** one extra cut renumbers every later `id_segment`, and an overlap join across FWA's millimetre overlaps read BT habitat flips that were not there.
- **Little Glacier Creek has no falls row** (the falls list holds none on the line); "the falls" is its first steep stretch, gradient barriers from 910 m (955 m blocks every species; from `fresh_default`'s persisted barriers, a 2026-11-03 build), and the lake connector (edge 1450, Duncan Lake) takes its first 749 m (`data-raw/logs/observations_link_572/place.txt`).
- **The presence check reads the row:** DUNC's WCT cell goes from 9 to 10 counting records (source "link survey (1)").

## Status (2026-12-04) — habitat tiles published as a trial: BULK and MORR at `s3://fresh-bc/habitat-trial/fwa/v1` (#566)

**#566 was narrowed at its plan gate (owner, 2026-12-03) from the province publish to a trial.** BUILD `--configs=default:fresh_default --wsgs=BULK,MORR --tiles` on m4 into an empty root, from a clean worktree at `9950ec6e` (0.103.0), then PUBLISH with `--target=s3://fresh-bc/habitat-trial/fwa/v1`. No code changed. The trial took 2.8 min to build and 0.2 min to publish: 71,339 segments in 20.1 MB, with `<sp>_access`. Read back at z14 every segment matches the database, and the downloaded file's md5 equals its manifest entry. Mechanics: RUNBOOK §6d, "A trial of a few groups goes to a prefix of its own". Evidence: `data-raw/logs/tiles_trial_566/`.

**Owed:** the province publish (#577); the Wedzin Kwa webmap told the trial's key (a browser reads the private prefix only through a presigned URL, which expires in seven days at most; the bucket's CORS rule already allows GET and HEAD from any origin); deleting every object version under `habitat-trial/` when the owner ends the trial; dropping m4's `link-566-build` worktree and the trial root `~/Projects/data/link_tiles_trial_566`.

**Facts not worth re-deriving:**
- **The published root (exported 2026-11-14 by link 0.82.0) is a scheduled cloud run** (`cyphersched202611141703-…`, 241 groups), newer than m4's `fresh_default` (run `20261103_163715-269b585a`). So the driver's BUILD `--tiles` from m4 into a copy of that root would put older builds in place of newer ones, which the export's regression judgement refuses: BUILD always exports first. `lnk_tiles_build()` itself tiles whatever parts a catalog lists, the published root's included, on any host with the FWA network; the driver has no mode that adds tiles to a root without exporting (the entry goes in through the internal `.lnk_manifest_tiles_set()`).
- **A subset of groups can never be tiled into the published root:** a tiles entry names every part of its config as its sources (`.lnk_manifest_tiles_stale()`).
- **A build logged before `streams_md5` (0.85.0) exports with "no digest"**, which is reported, not refused (`.lnk_export_streams_digest()`). A build whose `config_hash` has moved since ships no `config/` files.
- **Only `habitat/` (and the other named prefixes) have a noncurrent-expiry rule;** `habitat-trial/` has none, so its old versions stay until deleted one by one. `transition-to-standard-ia` covers the whole bucket.

## Status (2026-12-03, later) — fresh 0.58.0; `lnk_aggregate()` leaves each crossing's segment to fresh (#571)

**Backlog move 31 (#571) lands #564.** link pins fresh v0.58.0 (floor and `Remotes:`). fresh 0.57.2's `frs_aggregate()` places each point on one segment by the rule link used (highest start, then lowest id), so `upstream_where` in `R/lnk_aggregate.R` drops `ref.linear_feature_id = p.ref_lfid`; `lnk_agg_pts` keeps its resolution, which the barrier pairs read. The 0.58.0 floor is the guard (the formals check cannot see the change), and the overlap test in `test-lnk_aggregate.R` guards fresh's placement: with the restriction dropped on fresh 0.57.0 it fails (0.100 against 0.050 km). No output token moves. Mechanics: RUNBOOK §8d's pin paragraph. Evidence: `data-raw/logs/fresh_pin_564/`.

**Owed:** fresh 0.58.0 at the tag into each host's shared library and a re-prep (the proof host's held 0.57.1; `load_all()` refuses anything below 0.58.0); the full pre-run gate before the next provincial run (move 17; `R/` and the pin changed); drop the scratch fresh libraries and the `link-564-*` / `fresh-564-*` worktrees on the host that ran the proof, after the merge.

**Facts not worth re-deriving:**
- **Arms A (old code, fresh 0.57.0) and B (this release, fresh 0.58.0) give identical per-point rows** on one build each of ADMS, BBAR, BULK (`default`) and ADMS (`bcfishpass`): 426,821 rows over every crossing plus a synthetic point at every overlap start. Timed once each in the order A, B, C, arm B was no slower than arm C (both warm); against arm A, run first, the order may account for the gap. The pin moves none of 54 persisted table-group digests.
- **Dropping the restriction on an older fresh does not always double:** where the lower segment carries another `localcode`, the walk adds what lies above that code instead (ADMS SK `syn_700262505` kept its total; 823 rows with no habitat above them gained some). Where both share codes it doubles exactly (BBAR's 4 real crossings at an overlap).
- **fresh's `crossings.csv` is not what a build holds** (the load read and discarded it until move 39, #604): `.lnk_crossings_union()` builds `crossings` from the database primitives, so a count of overlap crossings from that CSV is only a proxy (BBAR 5 there, 6 in the build).
- **The fwapg of the host that ran the proof holds 121 leftover `working_<wsg>` schemas from earlier runs** (ELKR, ALBN, COTR, GUIC, UBTN among them), which the move left alone; `lnk_working_schemas()` lists them for the operator.

## Status (2026-12-03) — link's own fish records and field assessments are bundle files a run reads (#552)

**Backlog move 28 (#552) lands #542 and #557, header-only.** `default`'s `overrides/observations_link.csv` (`.lnk_observations_link()`, `.lnk_observation_source()` in `R/lnk_observation_records.R`) is read beside `bcfishobs.observations` as one relation by the observation tables, so a row feeds the breaks, code 2, the lifts and their evidence, and the presence check, as a provincial record does (the presence measures read it too, but its 50k-code, zone and lake measures are NULL: the source's waterbody columns are not filled); a row naming a held provincial key counts nowhere, an unknown one is refused. `default`'s `overrides/crossing_assessments_link.csv` is the barrier-rule source `field_assessment`, staged by `lnk_pipeline_load()`; `default` (and its family) rules crossings by `dam_status`, `status_unassessed` and `field_assessment` in place of `status` (owner, decision 6); `bcfishpass` keeps `status`. No output token moves; with empty tables DUNC, ADMS and BULK digest equal to 0.102.0 under both configs in every persisted table but the log tables (not compared). Mechanics: RUNBOOK §7 ("The record rule", "Copies and overlays"), §2a, §5, §6b. Evidence: `data-raw/logs/observations_link_542/`, `data-raw/logs/field_assessments_557/`.

**Owed:** the pre-run gate before the next provincial run (`R/`, `inst/extdata/`, `pretest_inputs.csv` changed); `config_hash` moves for the `default` family, so earlier builds read as another bundle until re-modelled; the Duncan cutthroat row once the owner gives its date, place, observer and method, then `wsg_species_presence_check.R` again; the first field assessment rows; tell the knowledge repository the table exists; drop the `zz552_*` schemas and the `link-552-main`, `link-552-proof`, `link-552-scratch`, `link-552-rerun` worktrees on the host that ran the proof.

**Facts not worth re-deriving:**
- **A link row is placed by its line and measure, never by its point:** its segment's `linear_feature_id`, `wscode` and `localcode` (half-open `[downstream, upstream)`, the lower segment in an overlap, the top carried to the next segment's start across FWA's millimetre gap), and `ST_Force3DZ` of PostGIS `ST_LocateAlong()` on that segment (clamped to its end in the gap), never fwapg's `FWA_LocateAlong()`, which drops a measure in the gap, because the provincial `geom` is `PointZ` and the presence measures read its Z as elevation.
- **A stand-in record joins the evidence of a barrier already lifted below it** (ADMS GRADIENT-22864 gained 14 evidence rows and no lift; `data-raw/logs/observations_link_542/standin_ADMS.csv`, `standin_trace_ADMS.csv`), so evidence rows are not a count of new lifts.
- **One field row rules one crossing:** a `stream_crossing_id` alone, else the modelled crossing, or the PSCIS crossing the build matched to it (`<schema>.pscis`) where there is one; `.lnk_barrier_rules_apply()` refuses two rows joining one crossing, and one row joining two (the PSCIS build can match two PSCIS crossings to one modelled crossing: 2 such ids in BULK, each an xref row beside a snap, `data-raw/logs/field_assessments_557/shared_modelled_ids.csv`). A `field_assessment` rule scoped to `CABD` or `*` is refused (a dam never joins, so `is_null` would catch every one).
- **A passable assessment moves barrier-below marks and per-crossing totals only where its crossing was the next human-made barrier:** BULK 1800041 sits above PSCIS 57793, so no segment's mark moved, and of the two crossings `aggregate.R` measured only 57793's below-next-barrier totals moved; other crossings on that stretch were not measured.

## Status (2026-12-01) — the vocabulary fill needs git and R and nothing installed (#550)

**Backlog move 26 (#550): #545 lands.** `data-raw/vocabulary_version_fill.R` loads `R/lnk_vocabulary.R` with `source()` in place of `load_all()`, so a release host with a dependency below DESCRIPTION's `Imports:` floors no longer stops the fill after the release has bumped DESCRIPTION and NEWS. No output token moves. `test-lnk_vocabulary.R` runs the script in a throwaway git repository and checks that no namespace outside base R's loaded, and that the script names no `load_all`, `pkgload`, `library(` or `requireNamespace`.

**Owed:** nothing beyond the merge; move 23's release may fill a `next` row once this has merged.

**Facts not worth re-deriving:**
- **The two internals the script reaches, `.lnk_vocabulary_fill()` and `.lnk_vocabulary_read_path()` (and `.lnk_vocabulary_version_ok()` beside them), use base R and `utils` only;** the file's one `digest::` call sits inside another function's body, so `source()` never runs it.
- **The gate does not watch the script:** `data-raw/vocabulary_version_fill.R` is outside `PRETEST_LINK_PATHS`, so no map row is needed.

## Status (2026-12-01) — map tiles of the published habitat, one PMTiles file per config (#335)

**`lnk_tiles_build()` writes `tiles/v1/config=<config>.pmtiles` from a root's published parts (md5-checked into a scratch table it drops), by tippecanoe; the manifest lists each tiles entry with its sources' md5s and build, the export carries forward unnamed configs' tiles and drops named ones', and `habitat_publish.R` BUILD `--tiles` / PUBLISH handle them.** The owner's gate answers (issue body, 2026-12-01): one tileset per config with species as columns, the per-species flags and access plus six segment columns, tiles only (no viewer), publish now and ask for a lifecycle exclusion, tippecanoe (not GDAL). Each segment's line: `.lnk_segment_lines_sql()` (`R/lnk_segment_lines.R`), its FWA feature by `linear_feature_id`, `ST_LocateBetween` between its measures, one 2D part. Contract: `inst/extdata/tiles_habitat_v1.yaml`. Mechanics: RUNBOOK §6d, "The tiles". Evidence: `data-raw/logs/tiles_335/`.

**Owed:** PUBLISH of the tiles (the operator's word: BUILD `--tiles` into a root seeded from the bucket, then PUBLISH); tippecanoe in the cloud image (the infrastructure repository); the lifecycle exclusion for `tiles/` before #548 opens `habitat/`; the Wedzin Kwa map told the key and contract; drop m1's scratch table `zz335.fwa_v1_segment` (20.6 M rows). `fresh` 0.57.0 is still not in m1's shared library (this work ran from a scratch library); `R/` changed, so the pre-run gate before the next provincial run.

**Facts not worth re-deriving:**
- **tippecanoe writes its own command line into the file's metadata** (`generator_options`, and `-o` as the name by default), so the same input gives other bytes under another output path; the builder runs it with relative names and sets `-n` / `-N`. From one input and name it writes the same bytes, with or without `--read-parallel`.
- **tippecanoe skips an input file it cannot open with only a warning** and tiles the rest; the spike's unquoted `-N` became three missing "inputs". `system2()` arguments are pasted to the shell raw: `shQuote()` them.
- **At z14, 60 of 5,457,601 province segments are not in the tiles**, all among the 131 shorter than one tile unit there (about 0.35 m); the largest tile is 304 KB (z6), under tippecanoe's 500 KB limit, so it thinned nothing.
- **The published root (exported 2026-11-14) predates `access`,** so its tiles carry no `<sp>_access` until a PUBLISH of a build that has it.
- **A province tiles build is about 30 min on m1** (load 12.6, GeoJSONSeq 5.0, tippecanoe 12.6) and needs about 7 GB of temp disk.

## Status (2026-12-01) — `default` lifts BT on two salmon records; the province's crossing result stays the one crossing rule (#535)

**Backlog move 23 (#535): #520 and #341 close.** `default`'s new `parameters_barrier_lifts.csv` gives BT a second lift rule, `salmon` (CH, CM, CO, PK, SK; two records since 1990; 20 m; control applied), inherited by `default_tuned`, `default_parent` and `default_minimal`, which move to `acc-v9` (`introduced`/`retired` `next`); `bcfishpass` keeps `acc-bcfp-6`. Steelhead are left out (owner, 2026-12-01): a juvenile steelhead is not told from a rainbow trout in hand. Counted over all 241 groups at 0.99.0 (`data-raw/logs/lift_rules_520/`): the rule adds lifts at 253 BT-blocking positions, 102 of which open 1,402 km of BT-present stream line. Proved on six groups (`proof/`): 73 lifts, 1,073.10 km of BT accessible km against an estimate of 1,073.19. Crossings: no rule file changed; the PSCIS result is the province's protocol (MoE 2011, Table 2; `data-raw/logs/barrier_rules_535/`). Field assessments as a rule source are #557. Mechanics: RUNBOOK §5, "Several lift rules per species". Write-up: `research/barrier_rules.md`.

**Owed:** the merging session fills `next` (`data-raw/vocabulary_version_fill.R`) at the release; the pre-run gate before the next provincial run (`inst/extdata/` changed), whose re-model moves every `default`-family group to `acc-v9`, then `streams_parent` rebuilt; BT accessible km the rule opens read from that run against the estimate; drop `zz535`, `fresh_535_before`, `fresh_535_after`, every `w535*` schema and the `link-535-frozen` / `link-535-after` worktrees after the merge.

**Facts not worth re-deriving:**
- **A lift row is not a change in access.** The candidate (with steelhead) added 963 BT lifts; 334 sit at a BT-blocking position (gradient 25 % or 30 %, or a falls) and 123 open BT-present water. #479's two ADMS lifts were 15 % and 20 % positions.
- **A summer- or winter-run code (SST, WST) names a run, not a life stage:** some such records sit at rearing locations. Of 17,309 steelhead records, 1,586 are adult or spawning by life stage or activity.
- **Per-lift record columns count (lift, record) pairs:** a record above nested lifts counts once per lift (800 pairs, 402 distinct steelhead records under the 123).
- **The stored PSCIS scores read each class bound into the higher class, and full embedment needs both 30 cm and 20 % of the diameter;** the 2011 text puts the middle class's upper bound (3 %, 30 cm, 30 m, 1.3) in the middle class and full embedment at 30 cm or 20 %, and read that way differs from the stored final score on 1,792 of 11,963 complete assessments, where the province's reading differs on 2.
- **`barrier_copies_386/build.R` matches only the pre-0.99.0 wording of the recompute's post-condition;** `lift_rules_520/proof/build.R` matches both.

## Status (2026-12-02) — a closure run models the groups one level of the line rule names (#551)

**Backlog move 27 (#551) lands #546 (option a, one level; owner at the gate).** `study_area_run.sh` in closure mode adds, for each closure group, the modelled groups its line rule names that the run leaves out and the schema holds no barrier rows for (`.lnk_wsg_line_added()`, `study_area_wsgs.R --line-added`), each to the host with the fewest groups among those naming it, listed in `<TS>_line_added.tsv` before spend. Their recomputes take a narrow check (`.lnk_wsg_check_added()`; `LNK_LINE_ADDED`, `LNK_RUN_WSGS`): a refusal naming a run group fails, one naming only outside groups is an override recorded with `date_end` (`.lnk_log_recompute_finish(notes =)`). `lines_check` skips them, the compare leaves them out, the summary and `study_area_verify.sql` name groups recomputed unchecked. The variants base checks in warn mode and adds one level over its focal groups (option 2a), held or not, so its resume test re-models any of them not built at HEAD. No output token moves. Mechanics: RUNBOOK §8c ("Closure mode adds one level of the line rule"). Evidence: `data-raw/logs/closure_line_546/`.

**Owed:** the pre-run gate before the next provincial run (`R/` and the drivers changed); drop `zz551_closure` on m4 after the merge.

**Facts not worth re-deriving:**
- **Only 3 single-group closures add a line-rule group while touching none of m4's 124 `working_*` schemas** (LDEN adds UDEN, NECL adds BELA, TSAY adds KITL; `pick.csv`). BELA's own check reads groups outside the run, so the NECL run shows both a pass (NECL) and an override (BELA) (`log_recompute.tsv`).
- **The finish deletes the per-job recompute directory once the recompute passes, before the summary,** so anything the summary reads from a job's log must read `<TS>_recompute.log`.
- **`lnk_stamp()`'s dirty flag covers every path but `data-raw/logs`,** tests included: an edit anywhere else while a run opens rows stamps them dirty.

## Status (2026-11-30) — a study-area run refuses before spend when it leaves out a group its recompute reads; runs drop their working schemas (#531)

**Backlog move 19 (#531) lands as one release: #527, #522's exact-list half, #525.** `study_area_run.sh` runs the recompute's own downstream check in warn mode on each run group, after the buckets resolve and under `--preflight-only`, keeping what the run cannot supply: unheld line-rule groups, unpersisted dams, groups with no FWA streams (`data-raw/study_area_lines_check.R`, `.lnk_wsg_run_unread()`, `lines_check` in `data-raw/study_area_lines.sh`), and refuses naming them unless `LNK_GUARD_DOWNSTREAM_NOTE` gives a reason. A failed recompute prints `[wsg_recompute_one] <WSG> FAILED (<post-condition|recompute>): <reason>`; the compare skips a group none of whose species the reference models (`lnk_compare_no_shared_species`). `wsg_run_one.R` drops `working_<wsg>` after the run unless `LNK_KEEP_WORKING=1` (`--keep-working`); `lnk_working_schemas()` (new export) lists what is left. Closure mode adding the line-rule groups is #546 (the transitive line rule reaches 192 to 196 of 241 groups). No output token moves. Mechanics: RUNBOOK §8c ("`study_area_run.sh` asks this of the whole run before any spend"), §8d ("Working schemas are dropped"). Evidence: `data-raw/logs/study_area_531/`.

**Owed:** the pre-run gate before the next provincial run (`R/` changed); the scheduled job behind #527 runs a list holding its line-rule groups, into a schema holding them, or with the override; each host lists its leftover schemas with `lnk_working_schemas()` and the operator drops what they decide.

**Facts not worth re-deriving:**
- **Every grayling-only and rainbow-trout-only group under `default` reads 192 or more groups under the line rule applied transitively,** so no small run holding one passes the recompute's post-condition into an empty schema; KITL and TSAY are one of the few small sets closed under it (most coastal groups read none).
- **The vintage gate has no bypass, and a source whose ETag moved is stale at any window:** a proof run on a host loaded weeks ago needs `snapshot_bcfp.sh --with-bcfp-views --force` (with `PG*` set) first.
- **The recompute's downstream check returns `pass` before it reads an override,** so one run under `LNK_GUARD_DOWNSTREAM_NOTE` still shows which groups pass without it (`downstream check pass` against `override`).

## Status (2026-11-29) — vocabulary rows name their release `next`; six presence cells kept; kokanee held (#534)

**Backlog move 22 (#534): #523 and #515 land; #516 left the move.** A row added to `vocabulary.csv` carries `next` in `introduced` (a retirement, in `retired`), the reader refuses anything else there, and the release writes the cut version into every `next` (`data-raw/vocabulary_version_fill.R`; Working Conventions, "A vocabulary row names its release `next`"). The six native-range cells keep the copy's values: RB in CRYL, UFRT, TUTR and ST in TURN absent, CT in CLRH and DUNC present (`research/species_presence.md`, "The decisions in force"). No output token moves. Kokanee waits on a sockeye and kokanee literature review, its questions in #516's body; 138 review rows stay pending.

**Owed:** the fill at each release until `/gh-pr-merge` gains a repo release hook (filed with the release skill); the pre-run gate before the next provincial run (`R/` changed); #542, a link-owned observations table (the Duncan sighting is its first row).

**Facts not worth re-deriving:**
- **The generalized Provincial Fish Ranges layer reads rainbow trout exotic over all 35 BC Liard groups,** upper and lower, while McPhail and Carveth (1993) call the upper Liard native and bcfishpass's copy marks RB present in 15 of them (`data-raw/logs/presence_range_515/`). Neither the layer nor its watersheds version is independent of the records.
- **McPhail (2007) is not in the Zotero library;** McPhail and Carveth's *Field Key* (1993) is, with an OCR'd PDF whose distribution tables lost their cells.
- **bcdata's `filter()` takes its geometry and value lists from variables**, inside `local()`: `!!st_geometry(x)` aborts in dbplyr's partial evaluation.

## Status (2026-11-29) — fresh 0.57.0: reservoirs in `lake_rearing`; YAML read as UTF-8 (#533)

**Backlog move 21 (#533) lands as one release: #511.** link pins fresh v0.57.0 (floor and `Remotes:`). Its lake bucket reads reservoirs too, so `lake_rearing` gains reservoir lines and nothing else persisted moves: NARC and CHWK under `default`, NARC under `bcfishpass`, built before and after, are identical outside `lake_rearing`, with 132 rows FALSE to TRUE on 5 reservoirs (`data-raw/logs/fresh_pin_511/`). No token moves (owner, plan gate): told apart by `log.fresh_version` and `fresh_sha`. Every YAML read in `R/` goes through `.lnk_yaml_read()` (UTF-8, fresh's form); `test-yaml_locale.R` refuses a bare `read_yaml()`. Mechanics: RUNBOOK §7 (reservoirs, discharge columns), §8d (the pin).

**Owed:** *Superseded 2026-12-03 (#564): fresh 0.58.0 is owed instead, and this Mac held 0.57.1 that day.* fresh 0.57.0 at the tag into each host's shared library and a re-prep (this Mac holds fresh main `a6ef2e89`, code-identical to the tag; `load_all()` refuses 0.56.0); the full pre-run gate before the next provincial run (`R/` and the pin changed); that run (move 17) re-models every group at 0.57.0.

**Facts not worth re-deriving:**
- **Under `LC_CTYPE=C`, `yaml::read_yaml()` reads a file holding a non-ASCII byte as NULL or as a list truncated at that byte, with only a warning** (its connection converts to the native encoding; the bundles' `rules.yaml` read NULL, five of seven `config.yaml` read truncated, so an `is.null()` check misses it): six bundles failed to load and `default_rearbreaks` loaded with no species and no error. `yaml::yaml.load(readLines(path, encoding = "UTF-8"))` reads the same bytes whatever the locale. `data-raw/` still reads with `read_yaml()` (`pretest.R`'s `extends:` survives under C).
- **Under C, `yaml::as.yaml()` escapes non-ASCII values as `<U+00E9>`,** so `lnk_rules_build()` run under C would write other bytes for a non-ASCII value. Not changed.
- **`.lnk_discharge_join()` keeps its own `ADD COLUMN`** although fresh 0.57.0's `frs_col_join()` types a subquery's columns from the source: the join resets both columns to NULL for the run's groups before writing, which `frs_col_join()` (matched rows only) does not.
- **SK's reservoir `lake_rearing` is reachable only in OKAN under `default`** (SK's floor is 200 ha; OKAN's reservoir is 231 ha) and was not measured. NARC holds the province's largest reservoir on a stream line (235.6 ha); CH gains nothing there, having no access on it.
- **fresh 0.57.0 refuses empty rule keys and reversed or non-finite ranges for every species in a file,** not only those in its thresholds table; all 28 rules files in the repo load. Its waterbody-connected spawning floor is the first rear L/W rule's own key, which every SK and KO rule sets to 200.

## Status (2026-11-29) — where link placed each PSCIS assessment is persisted (#532, #529)

**Backlog move 20 (#532) lands as one release: #529.** `.lnk_pipeline_pscis_build()` writes `match_source` (`snap` / `xref`) on `<working>.pscis`; `lnk_persist_init()` creates `<schema>.pscis` (`cols_pscis`, key `stream_crossing_id, watershed_group_code`, no `run_uid`, no geometry) and `lnk_persist_write()` replaces a group's rows from the working table. It is a core persist table for consolidate and the partial drop. `study_area_verify.sql -v pscis_from=` (default 0.96.0) checks every PSCIS barrier has a placement row at its line and measure and no assessment sits in two groups. The export does not carry it (owner, 2026-11-29). No other persisted table, token or `config_hash` moves (42 of 42 table-group digests, `data-raw/logs/pscis_persist_529/`). Mechanics: RUNBOOK's PSCIS-pick paragraph, §7 (an old variants base), the consolidate notes in §8d.

**Owed:** the merge tags 0.96.0 (the verify's default `pscis_from`; another version moves the default with it); the pre-run gate before the next provincial run (`R/` and the drivers changed); persisted groups gain `pscis` rows only when re-modelled, so the next provincial run fills every group; `lnk_persist_init()` on any persist schema that takes a consolidate outside a driver run; tell the knowledge repository's PSCIS gradient check it can read the table after that run; drop `zz529_main`, `zz529_branch` and the proof worktrees.

**Facts not worth re-deriving:**
- **An xref placement takes its crossing's or line's group, not its CSV row's:** BELA 203322 is placed in ATNA. A CSV row places nothing when its crossing or line is outside the group or the host, or its assessment is not in the PSCIS source (QUES 17103605 and 17103760 are not in this database's PSCIS), so the table is not one row per CSV entry.
- **A PSCIS barrier is built from its placement row** (`barriers.id_barrier` is the raw `stream_crossing_id`), so the two agree on line and measure by construction; assessments that are not barriers are placement-only.
- **The xref rows leave both scores NULL;** BULK holds 1,462 xref and 102 snap rows, so most of its placement is the CSV's.

## Status (2026-11-27) — the mapping code's barrier token is rules; persist and compare families renamed (#477, 0.95.0)

**Backlog move 9 (#477) lands as one release: #197, #153, #191, #351, #512 (folded in at the gate), #177, #176, #159, #204.** The second token of `mapping_code_<sp>` comes from a bundle's `parameters_mapping_code_rules.csv` (declared in `default` and `bcfishpass`; a package copy otherwise), evaluated by `R/lnk_mapping_code_rules.R` under a five-alias grammar. `lnk_mapping_code()` / `lnk_pipeline_mapping_code()` take `cfg` and read residence from it. Hard renames, no shims: `lnk_pipeline_persist()` → `lnk_persist_write()`, `lnk_compare_wsg()` → `lnk_compare_run()`; the v0.41.0 aliases are gone. `lnk_pipeline_run(cleanup_working = TRUE)` drops its working schema on an error after setup; `lnk_persist_init()` adds a missing species' wide-table columns. No persisted mapping code and no token moves (36 digests over eight groups, `data-raw/logs/mapping_code_rules_477/`). Mechanics: RUNBOOK §4, §6, §7.

**Owed:** the pre-run gate before the next provincial run (`R/`, `inst/extdata/`, `pretest_inputs.csv` changed); #479's re-model settles the moved `config_hash` only if it starts after 0.95.0 merges; `lnk_persist_init()` once per host at a quiet time before a run that adds a species; hosts and jobs calling the old names move to the new ones.

**Facts not worth re-deriving:**
- **Today's chains end on `!any_anth`, which is `TRUE` at that point:** every alias is NA-coerced, so both chains were total; the rules end each residence on `NONE,TRUE`, and a 3^6 raw-column grid over every fallback subset equals the 0.94.0 chains.
- **`do.call(with_mocked_bindings, list(..., code = f()))` evaluates `f()` before the mocks apply;** mock with `do.call(local_mocked_bindings, ...)` and call afterwards.
- **#159's drop has its own `on.exit`:** the log's fail handler exists only under `log = TRUE`, and one registered before setup would drop a schema an earlier refusal never built.
- **`wsg_run_one.R` passes `cleanup_working = FALSE`,** so #159 does not reach a failed provincial group.

## Status (2026-11-26) — dictionaries render and validate; residence from `dimensions.csv`; fresh syncs the sample; order-1 declined (#476, 0.94.0)

**Backlog move 8 (#476) lands as one release.** `configs/README.md` renders every `dictionary_*.csv` (`.lnk_dictionary_readme()`, tested for staleness) and `lnk_rules_build(strict =)` checks columns against it (#75). `default` and `bcfishpass` carry `residence`; spawn-only is `rear_no_fw = yes`; `.lnk_species_residence()` feeds every persisted mapping code through the run's `cfg` (#189; the exported functions are #512, move 9). `build_rules.R` builds the top-level sample from `default` (byte-copied dimensions, `default`'s thresholds), and fresh PR #332's weekly `sync-link-rules` workflow opens a `rules-sync` PR on drift (#129). The order-1 exception is declined in `default` (#327). #212, #316 and #86 closed by decision. No token moves. Mechanics: RUNBOOK §7. Evidence: `data-raw/logs/order1_327/`, `data-raw/logs/residence_189/`.

**Owed:** the pre-run gate runs again before the next provincial run (`R/`, `inst/extdata/` changed). The owner ticks fresh's "Allow GitHub Actions to create and approve pull requests"; fresh#332 merges; fresh releases the synced sample (its fallback becomes `default`'s rules on fresh's thresholds). m1 keeps `score327_*` and `working_score327_*` (9.7 GB, the order-1 scoring) until the merge; drop them after.

**Facts not worth re-deriving:**
- **No variant on `default` could be scored between #364 and this release:** the validator reads a variant schema with no `log` row as having walked no near-river pair, and #364's own commit added that check after its scoring ran. `habitat_variants_build.R`'s `log_variant_pass()` now writes the row.
- **The order-1 exception is small on `default`:** at most 0.6 % of a species' rearing in any scored group, nothing in FINA or PCEA (where #324 found it moved BT on the `bcfishpass` config), 0 fish locations on any added km.
- **Why fwapg models no order-1 width is not documented** in the Thorley & Irvine (2021) appendix in Zotero; the 2021b memo has no stored file; the filter is `stream_order > 1` in fwapg's `channel_width.sql`.
- **The base of a 20-group `default` closure took 691 min on m1 on 2026-11-23**, 563 of them KLUM (363) and FRCN (200); the other 18 groups took 1.7 to 25 min each.
- **A `rules.yaml` regenerated with no body change still moves its checksum** (`# Generated:` date): `build_rules.R` says to commit only a file whose body moved.

## Status (2026-11-24, later) — one holder per barrier position; several lift rules per species; barrier rules as config (#479, 0.93.0)

**Backlog move 11 (#479) lands as one release: #386, #236 and #341; #201 and #83 split out.** Every control row applies by position; a gradient barrier is held only by the group owning its segment (`.lnk_pipeline_prep_locate()`, `.lnk_sql_gradient_held()`), with overrides and evidence beside a barrier the group holds (`.lnk_sql_override_held()`). `.lnk_lift_rules()` reads each species' `parameters_fresh` row plus a bundle's `parameters_barrier_lifts.csv`; evidence names its `lift_rule` (in the key). `parameters_barrier_rules.csv` is evaluated into `crossings.barrier_rule_id` (`.lnk_barrier_rules_apply()`), read by the four barrier sets. `lnk_thresholds()`, `lnk_score()`, `lnk_source()` removed. Tokens: `default`, `default_tuned`, `default_parent` `cut-full-top-5 acc-v8`; `default_minimal` `cut-min-2 acc-v8`; `bcfishpass` `cut-full-ssf-all-4 acc-bcfp-6`; `grad-parent-2`. Mechanics: RUNBOOK §2a, §5 ("Several lift rules", "One holder per position"), §7, §8c, §8d. Write-up: `research/barrier_rules.md`. Evidence: `data-raw/logs/barrier_copies_386/`, `data-raw/logs/lift_rules_236/`, `data-raw/logs/barrier_rules_341/`.

**Owed:** every group re-models at the next provincial run (tokens moved), after the pre-run gate (`R/`, `inst/extdata/`, `pretest_inputs.csv` changed); `lnk_persist_init()` once per host on each persist schema at a quiet time (the evidence key migration takes ACCESS EXCLUSIVE) before any consolidate into it; the scheduler's move to the owner rule once every group is at 0.93.0; the #201 + #83 issue filed from the draft in this move's archived plan once the owner has read it; #341's body narrowed to what stays open; #520 (adopt or reject the second BT lift rule). m1 keeps scratch schemas `fresh_386_{before,after,final}_{default,bcfp}` and working schemas `w386{bd,bb,ad,ab,fd,fb}_*` until the merge; drop them after.

**Facts not worth re-deriving:**
- **Only 259 FWA lines touch more than one group,** and every gradient position on them was held by every built scanner (1,224 positions, up to 13 holders). Copies never differed in subtype or species; the one disagreement was LSAL's Salmon River control (67492, GRADIENT f) defeated by SALR's and TABR's copies.
- **The 7 control rows filed under a non-owner are FALLS f with no natural row within 1 m:** fresh's `falls.csv` already leaves those falls out, so they were inert before and after.
- **On eleven proof groups, both bundles, the only changes were removed copies:** no segment, access or habitat value moved, no lift lost; FINAL digests equal to AFTER-386 in every persisted table.
- **`column` is a Postgres reserved word:** a log snapshot table built from a dictionary row of that name failed `lnk_persist_init()`; a test checks every log column against `pg_get_keywords()`.
- **A scratch copy of `barriers` needs the persisted table's GiST and btree indexes,** or `lnk_access()`'s walk scans it (BULK sat 16 min on one statement).
- **`wsg_recompute_one.R`'s downstream check is a post-condition after the recompute commits:** a proof set leaving a group's downstream groups out fails it by design.
- **Measured against outlet drop above 0.6 m or slope times length above 120,** most PSCIS crossings the province calls barriers are neither (BULK: 779 of 1,564 leave the barrier set in place of the status), so the status reads more than those two measurements.

## Status (2026-11-24) — crossings snap by one rule; habitat upstream of each crossing over the network (#478, 0.92.0)

**Backlog move 10 (#478) lands as one release: #313, #314, #383 (snapping) and #321, #232, #356 (habitat upstream of each crossing).** `lnk_points_snap()` wraps `fresh::frs_point_snap()` (required `id_col`), so no crossing snaps to a `999.*` placeholder; the PSCIS pick and the CABD dam snap give a shared-vertex tie to the segment that **starts** there (not at its own upstream end, then higher start, then lower id): fwapg's rule on one stream, and the stream starting at the vertex across two. `cut-full-top-4` / `cut-full-ssf-all-3` replace `cut-full-top-3` (#501's) and `cut-full-ssf-all-2` (same specs). `lnk_aggregate()` is rebuilt on `fresh::frs_aggregate()` (breaking): per crossing and species over the whole network, bcfishpass's `fwa_upstream(..., true, 1)`, long table to `to`, below-barrier totals. Mechanics: RUNBOOK's PSCIS-pick paragraph, "Snapping and ties". Write-ups: `research/crossing_snap.md`, `research/bcfishpass_parity.md` ("Crossings, and habitat upstream of each crossing"). Evidence: `data-raw/logs/snap_tie_478/`, `data-raw/logs/crossings_upstream_478/`, `data-raw/logs/crossings_parity_232/`.

**Owed:** every persisted group in `fresh_default` and `fresh` re-models at the next provincial run (tokens moved), after the pre-run gate (`R/`, `pretest_inputs.csv` changed); the `default` config's scratch re-model of groups holding a moved crossing (NASR's near-river walk stalled twice beside another session's, #487); #356's MAD-script reruns once a host's `fresh_default` has #481's column; the head-measure live tests run for real once a shared database has fwapg#41's rework; #341 reads the per-crossing table.

**Facts not worth re-deriving:**
- **fwapg's "higher measure" tie rule is wrong across two streams:** it put the Crescent Slough barrier dam (LFRA) at the top end of a Fraser side channel carrying code `100`, so 17,657 segments counted as upstream instead of 16 (`claims.sql`).
- **`fwa_upstream(..., true, 1)` is mutual for two points within 1 m on one stream**, so "immediate barrier upstream" needs a strict order (higher measure, then id).
- **Superseded 2026-12-03 (#564): fresh's `frs_aggregate()` places each point on one segment since 0.57.2, and link no longer restricts it.** What this said then: **FWA segments overlap** (a start before the last segment's end): a point resolved by `m >= ds AND m < us` can match two, which doubled `frs_aggregate()`'s sums (225 modelled crossings province-wide). Resolve once, highest start.
- **The PSCIS pick reads all five candidates, so the snap's own tie order matters only at the five-candidate cutoff** (LILL's one indirect move: a cross-stream tie in PSCIS 63445's fifth candidate, then bcfishpass's duplicate-match step clears all of a PSCIS's modelled matches).
- **Killing an R client leaves its Postgres query running:** two orphaned near-river walks from a killed parallel attempt held the database; `pg_terminate_backend` them. Two builds of different code cannot run at once: they share `working_<wsg>`.
## Status (2026-11-23) — rainbow trout back in `default`; steelhead records count as RB; the presence review's last rows outside KO (#501, 0.91.0)

**Backlog move 16 (#501) lands as one release: #497 and #402 close.** `default`'s `species_pooling.csv` counts `ST`, `SST` and `WST` records as RB where RB is marked present (province rows), and an RB record never as ST; `species_modelled.csv` models RB again (KO stays paused). The second presence review added BT in nine groups and DV in VICT, removed RB in LPRO and UPET, kept four cells absent, and sent six native-range cells to #515; KO's 138 rows wait for kokanee's return, #516. Tokens: `default`, `default_tuned`, `default_parent` `cut-full-top-3 acc-v7`; `default_minimal` `cut-min acc-v7`. Mechanics: RUNBOOK §7, "The record rule" and "Pausing a species". Evidence: `data-raw/logs/rb_st_497/`, `data-raw/logs/presence_check_501/`, `data-raw/logs/rb_return_501/`.

**Owed:** every `default` group re-models at the next provincial run (move 17, #502) to `acc-v7`, then `streams_parent` is rebuilt (`streams_parent_build.R --verify`) and #490's steps name the new tokens. The pre-run gate runs again first (`R/`, `inst/extdata/`, `pretest_inputs.csv` changed). Post the knowledge#148 note (drafted in the PR body). m1 keeps scratch schemas `fresh_rb501_main`, `fresh_rb501_paused`, `fresh_rb501_ship` until the merge; drop them after.

**Facts not worth re-deriving:**
- **An alias may count as two species.** `.lnk_record_aliases()` keeps a row per target, so the presence check and `.lnk_presence_measures()` give such a record a row per species: key on (record, species), never on the record alone. The zones fold an alias into every species it counts as in every group.
- **A steelhead record counted as RB takes RB's date floor (none):** undated and pre-1990 ST records cut and set RB's code 2; the lift's `>= 1900-01-01` still drops undated ones.
- **RB lifts are built even while RB is paused** (every `parameters_fresh` row lifts), so the record rule moved them before the unpause: LKEL 9 → 14, 6 on steelhead records.
- **"Steelhead-reachable" in `rb_st_497` is geometry:** no unlifted natural ST barrier below, read from the 2026-11-03 build's lifts (`acc-v5`); it ignores dams and whether steelhead live in the drainage.
- **With RB modelled, `ct_dv_rb` promotion cuts at RB's barriers in 16 groups whose RB cell is empty** (LPRO joined them when its RB cell was removed); the record rule reads the cell as written, so no RB record there cuts or lifts.
- **No group holds only paused species now;** the seven that did (BRID, GRNL, LEUT, LNRS, MURT, PITR, UISR) all mark RB.
## Status (2026-11-23) — fresh 0.56.0; fresh's four internals pinned by ordered signature (#507, 0.90.0)

**Backlog move 18 (#507) lands as one release: #504 and the fresh pin v0.55.1 → v0.56.0.** `lnk_preflight_fresh()` checks `.frs_run_connectivity`, `.frs_habitat_models`, `.frs_near_river_specs` and `.frs_sql_num` against `.lnk_fresh_required_internal_formals()` (leading formals in order, later ones defaulted; the test compares exactly), and `.lnk_fresh_internal_callsites()` requires every `getFromNamespace()` call on fresh to be one of them. No persisted output or token moves (`data-raw/logs/fresh_pin_507/`). Mechanics: RUNBOOK §8d, "fresh's internals are pinned by ordered signature".

**Owed:** fresh 0.56.0 into each host's shared library and a re-prep (`load_all()` refuses 0.55.1 at the new floor); then the full pre-run gate at main before the next provincial run (its pick at this branch: QUES, BULK, SETN, LFRA, TOAD, OKAN, HARR, TAKL, UPCE, HORS, SAJR); a comment on NewGraphEnvironment/fresh#329 giving link's ordered list. fresh v0.57.0 (reservoirs in `lake_rearing`, stricter rules files) is its own move (owner, 2026-11-23).

**Facts not worth re-deriving:**
- **Three of the four internals are called positionally,** so order is load-bearing; their signatures are identical at fresh v0.55.1, v0.56.0 and v0.57.0.
- **A plain environment cannot stand in for fresh's namespace in `lnk_preflight_fresh()`** (`getNamespaceExports()` refuses it); test the helper on environments and the whole function against the real fresh.
- **`quote(utils:::f)` in R/ reads to R CMD check as a `:::` call;** build the head with `call(":::", ...)`.
- **`data-raw/query_habitat_thresholds_mad.R` reaches a fifth internal (`.frs_rule_to_sql`)**, off the run path and not pinned.

## Status (2026-11-23) — drivers need an explicit config; a standalone run is labelled; the legacy `wsgs_*` path is retired (#475, 0.89.0)

**Backlog move 7 (#475) lands as one release: #278, #281, #181, #166; #179 and #110 close as retired.** Every `data-raw/` driver refuses to run without a config, the three that write persist tables also refuse a non-`bcfishpass` bundle with no `LNK_SCHEMA`, `study_area_run.sh` prints a decisions block before its first write, a standalone `wsg_run_one.R` / `wsg_recompute_one.R` needs `LNK_RUN_LABEL` (its `run_uid` stays NULL, so PUBLISH still refuses it), and `state_clean.sh --tables=` drops named tables locally (or on `--hosts=`). The nine legacy scripts are deleted. Mechanics: RUNBOOK §8d and the single-group path in §8c. Tests: `test-driver_config.R`, `test-state_clean.R` (under `R CMD check` the `data-raw/` scripts are absent and these skip; the `source-tests` job runs them).

**Owed:** the pre-run gate runs before the next provincial run (this voids any record). Hosts and jobs calling a retired script or omitting a config move to `study_area_run.sh --config=`.

**Facts not worth re-deriving:**
- **A mutant R driver that accepts a config models for real** against the local fwapg: the mutation proof for the config refusals runs only on the shell drivers.
- **`state_clean.sh` needs bash 5** (associative arrays); macOS `/bin/bash` 3.2 fails at `declare -A`.
- **Every verb-first script is cited by path** from research, archives, tests or the weekly workflow, so none was renamed.

## Status (2026-11-23) — `cabd.dams` loads in one layout on every host; PUBLISH runs on a pool (#499, 0.88.0)

**Backlog move 14 (#499) lands as one release: #494 and #488; #334's public read stays open (owner, 2026-11-22).** `snapshot_bcfp.sh` loads CABD through `cabd_load()` (`data-raw/snapshot_bcfp_lib.sh`): the API into `cabd.dams_load`, then `cabd.dams` rebuilt as `ogc_fid, geom`, CABD's fields, key and index, in one transaction, with `ogc_fid` numbered by `cabd_id` (#661: the API's order varies), so hosts loaded with one version hold one content md5 while CABD returns the same dams. PUBLISH (`data-raw/habitat_publish.R`, helpers `.lnk_publish_run()` / `.lnk_publish_list()` in `R/lnk_publish.R`) checks from one listing, puts on a PSOCK pool of `LNK_PUBLISH_JOBS` (default 8), takes versions from the put replies and one `list-object-versions` per per-group directory, and checks every result before the manifest. Mechanics: RUNBOOK §6d, "How PUBLISH talks to S3"; §8d, "An API primitive loads in one column layout". Evidence: `data-raw/logs/cabd_shape_494/`, `data-raw/logs/publish_parallel_488/`.

**Owed:**
- Every host re-snapshots (`snapshot_bcfp.sh --force`) before the next multi-host run; a host loaded before 0.88.0 keeps whichever layout its first load gave it.
- The cloud image swap this waited on (the infrastructure repository's own issue): the scheduled runs move to the new image, a provincial run goes out on it, and the old image is deleted once that run publishes.
- The next real PUBLISH (the operator's word) records its minutes against #488's 53.5 on a cloud host.
- #334's public read: the infrastructure change after the budget and anomaly alerts.
- The pre-run gate is not voided by this release alone (`DESCRIPTION` and `R/lnk_publish.R` map `none`; the snapshot and publish scripts are outside `PRETEST_LINK_PATHS`); it still owes its run from earlier releases.

**Facts not worth re-deriving:**
- **#494's cause was not "whether the table existed":** the first ogr2ogr load into a database (the one that creates `ogr_system_tables`) lays a table out `geom` last, every later load `geom` second, `OGR_TRUNCATE` or not. A load after `DROP TABLE` comes out `geom` second, so a scratch database that has had one GDAL load cannot show the defect: use a new database, or a stub that builds a geom-last staging table.
- **ogr2ogr's drop under `-overwrite` takes a dependent view with it silently** (exit 0); `cabd_load()` drops without `CASCADE` first.
- **One `aws` call on m1 is about 0.55 s, 0.33 of it start-up** (#488's 2.4 s was a cloud host). A full publish of the published tree: 36.5 min serially, 4.1 min on the pool, 1.9 min republishing an unchanged tree.
- **The PSOCK worker function must carry no link namespace:** `.lnk_publish_aws()` uses base R only and is sent with a global environment.
- **A stub `aws` written for concurrency needs a lock on any file its calls share** (`flock`): the first stub raced on its versions file and failed one run in two.

## Status (2026-11-23) — fresh 0.55.1; the near-river table keeps fresh's key; one connection resolver (#481, 0.87.0)

**Backlog move 13 (#481) lands as one release: the fresh pin v0.52.0 → v0.55.1, #452, #288 and #222.** `streams_near_river` carries `linear_feature_id` (fresh 0.54.0, fresh#293), which `lnk_persist_init()` adds and fills from `streams` once; the validator passes `near_river_lfid = TRUE` and, when cfg reads a pair, refuses a missing column or NULL. `lnk_db_conn()` delegates to `fresh::frs_db_conn()` (arguments, `PG*`, then `PG_*_SHARE`). The live resolve tests use the gated connection. No output or token moves (36 table-group digests, `data-raw/logs/fresh_pin_481/`). Mechanics: RUNBOOK §7, "Keyed on the parent line too".

**Owed:** fresh 0.55.1 into each host's shared library (m1's holds 0.53.0, installed 2026-11-16) and a re-prep; `lnk_persist_init()` once per host on `fresh_default`, `fresh`, `fresh_default_minimal` at a quiet time (an ACCESS EXCLUSIVE rewrite); the pre-run gate before the next provincial run; the variants bases rebuilt with `--step=base`. A fresh issue (its deprecation message fires with every argument explicit) is drafted, not filed.

**Facts not worth re-deriving:**
- **m1's colima VM can lose its guest network while still "Running"** (2026-11-21 ~20:46 PDT: ssh and 5432 refused, the guest agent still syncing time). `colima stop && colima start` fixes it; `LIMA_HOME=~/.colima/_lima limactl list` sees the VM.
- **On m1 `~/.Renviron` sets `PGHOST`, and wins over an exported one,** so redirect `PG*` from inside R (`Sys.setenv()`) to test a connection path.
- **fresh's reach from `wsg_run_one.R` is 19 files at v0.55.1** (`frs_db_conn.R` joined through `lnk_db_conn()`).
- **`public.wsg_outlet` is retired** (fresh 0.33.0); closure mode reads only `whse_basemapping.fwa_downstream()`. The parked plan's gate on the table would have skipped everywhere.
- **Measure before and after a pin from scratch libraries** (`R CMD INSTALL -l <lib> <tag worktree>`, `R_LIBS=<lib>`, `FRESH_GIT_SHA` for the stamp): the shared library stays put for other sessions.

## Status (2026-11-18) — default's presence table is bcfishpass's copy plus an overlay; link's own exclusions; presence groups in the bundle (#472, 0.86.0)

**Backlog move 4 (#472) lands as one release: #431, #436, #292, and #402's decisions as overlay rows.** `default`'s `overrides/wsg_species_presence.csv` is bcfishpass's file (3bd2824), synced weekly; its 122 departures (#402's 110 added and 10 removed cells, UTRE CH and LARL GR kept absent) and the four `ko` cells are rows of `wsg_species_presence_overlay.csv`, each reason carrying the decision, the review's rule and the story's opening. `overrides/observation_exclusions_link.csv` excludes three records bcfishpass does not list (GUIC CH, MESI SK, KOTL ST), read with the copy by `.lnk_observation_exclusion_keys()`. `presence_groups.csv` holds `lnk_presence()`'s groups in `default` and `bcfishpass`. No token moves (`acc-v6`, `acc-bcfp-5`). Mechanics: RUNBOOK §7, "Copies and overlays"; §5, "The presence table is checked against the records". Evidence: `data-raw/logs/presence_overlay_431/` (its README).

**Owed:** the pre-run gate runs again before the next provincial run (`R/`, `inst/extdata/`, `pretest_inputs.csv` changed). GUIC (CH code 2 → 1 on 52.3 km) and the groups reading its records re-model then, with the rest. #402 stays open: 13 pending rows outside KO and RB, 138 KO rows on #432, 3 RB rows on #497, and four cells the check reads differently since #470 (VICT DV, FINA ST, MFRA BT, UFRT ST; the tracker was not seeded). The three exclusions are drafted as an offer to bcfishpass in NewGraphEnvironment/bcfishpass#18 (`upstream-draft`), not posted. #487's first real stall is recorded (`data-raw/logs/stall_sample_487/`, 2026-11-18) and read into its body: CPU-bound with no waits, begun while another session read the database; its plan is still unseen, so the fix is not filed yet.

**Facts not worth re-deriving:**
- **The acc spec reads the presence species columns only**, so the copy's `notes` (which replaced link's 80 tracker pointers) moves nothing; the loaded species cells digest identical before and after (pinned in `test-lnk_csv_sync.R`).
- **Group order reaches the acc spec**: `.lnk_presence_groups()` keeps file order (`factor(levels = unique())`); a plain `split()` would sort `ct_dv_rb` first and mint a token.
- **A decision that agrees with the copy has no overlay row** (74 keeps, QUES ST), so an upstream flip of such a cell shows only as an `acc` review in the sync: read the tracker before taking it.
- **Exclusion rows are bound as text in the readers' columns** (`.lnk_observation_exclusion_rows()`): a short link table reads empty columns as logical, and the copy starts with a BOM.
- **`regen_provenance.R` rebuilds `rules.yaml` (dating it) every run**, so this release wrote its checksums directly.

## Status (2026-11-16) — one rule for which fish records count; each lift published with its records (#470, 0.84.0)

**Backlog move 2 (#470) lands as one release: the record rule (#400, #398, #425), the lift evidence table (#434), bcfishpass's strict lift date (#426), `default`'s 2-record salmon lifts (#427), and #236 narrowed to multi-rule lifts (left open).** `default`'s `species_pooling.csv` lists the alias codes (`province` scope: `SST`, `WST` → ST; `ADV` → DV; `ABT` → BT; `CCT`, `ACT`, `CT/RB` → CT; `BT/DV`, `DV/BT` → BT only where DV pools into BT; `RB/CT` nothing), `.lnk_observation_species_map()` resolves which codes count as which species per group, and the observation tables carry the model species, so the cuts, code 2 and the lifts read one rule; `default` sets `pipeline: observation_record_date: lift_floor`, and BT's lift lists `BT`. `<persist>.barrier_override_evidence` holds each lift's records with the rule as applied. Tokens: `default` `cut-full-top-2 acc-v6`, `bcfishpass` `cut-full-ssf-all-2 acc-bcfp-5`; the cut spec carries the rule's digest. Mechanics: RUNBOOK §7, "The record rule"; §5. Evidence: `data-raw/logs/record_rule_470/` (its README).

**Owed:** every group re-models at the next provincial run (`fresh_default` and `fresh`), after the pre-run gate runs again (`R/` changed). The export carrying `barrier_override_evidence` for knowledge#178 is move 5 (#473). `study_area_verify_negative.sh` cases 6j to 6l (the evidence check) first run end to end against that run. #493: a stale test of the habitat gate's remote leg fails on `main` (not this release).

**Facts not worth re-deriving:**
- **bcfishpass drops cutthroat alias records:** its filter tests the record's own code against presence codes, so `species_code_remap` renames only `CT` (0 of 2,004 alias keys in its upstream arrays in SQAM, LFRA, VICT). The `bcfishpass` bundle has no tracker, so it counts each species' own code only.
- **A record counts as its own group's presence and pooling say,** so a DV record in pooled upper Skeena lifts BT and makes BT code 2 downstream in LSKE, which is unpooled.
- **Aliases merge into their species' top:** CT's top on a line is the highest of `CT` and `CCT`, so a cut can move, and a barrier break within 1 m of the old cut then applies (one 1 m strip in HOMA).
- **Measured at the record rule alone:** BT lifts LSKE 61 → 0, KLUM 123 → 4, SQAM 160 → 13 (DV unpooled); code 2 falls where pre-1990 salmon records stop counting (LSKE 1,172 km).
- **#426 moves no observation lift** in ten groups holding bcfishpass salmon lifts; it is parity in the SQL. #427 at 2 adds lifts only on two or more records (SQAM +4, ST +24, LSKE +6, HARR +8 per salmon species, habitat lifts counted as a build counts them).
- **The lift builds each species' (barrier, record) pairs once** in a temp table that the lift and the evidence both read; evidence is DISTINCT over barrier, species and key (natural_barriers repeats positions; a fanned-out record has one key).
- **`observation_date` is a `date`,** so `>= 1990-01-02` is exactly bcfishpass's `> 1990-01-01`. An undated record never counts toward a lift (NA floor reads 1900-01-01); under `lift_floor` a species with no floor counts undated records for code 2 and cuts (WCT's floor emptied for that).
- **7 records carry codes nothing reads** (`DVxBT` 6, `" RB"` 1).

## Status (2026-11-17) — the export carries the access code from crate's contract; PUBLISH takes only nameable builds; the downstream check refuses an unloaded group (#473, 0.85.0)

**Backlog move 5 (#473) lands as one release.**
- The habitat export carries `access` (0, 1, 2, -9) added to v1 as an optional column (#423).
- The column contract is crate's `nge/habitat/fwa/v1/segment` (crate 0.19.0), cited at its tag (#333).
- PUBLISH refuses a build with no `run_uid`, a dirty tree or no logged thresholds unless `LNK_PUBLISH_ALLOW` gives a reason, and records each part's S3 `VersionId`. Each run logs `log.streams_md5`, which an export checks (#334).
- `lnk_wsg_downstream_check()` refuses a downstream group with no FWA streams (#464), and snaps only dams within 65 m of the downstream groups' polygons (#461).

Proved on m4:
- a 246-group sweep is identical before and after;
- a six-group database built by the cloud loader (`fwapg473`, dropped after) refuses BULK, ADMS and UFRA;
- with no stream geometry index, the old check takes 273 s on HARR and the new one 8 s;
- an export of ADMS and BULK round-trips, with `access` equal to `streams_access`;
- a published 2026-11-14 part loads with `access` NULL.

Mechanics: RUNBOOK §6d (`access`, contract, gates, digest, versions) and §8c ("A downstream group with no FWA streams refuses", "What the guard costs").

**Owed:**
- crate PR #72 (0.19.0) merges and is tagged `v0.19.0` before this PR merges: link's CI installs crate's main, the export tests read the contract from it, and a manifest cites the tag. Every host that exports or reads the export then needs crate 0.19.0; modelling does not (the floor stays 0.0.2).
- PUBLISH of a new export (the operator's word). Until then the bucket's manifest is 0.82.0's: no `access`, no version ids.
- The next provincial run re-models to `acc-v6`, and is the first whose builds carry `streams_md5`.
- #334's public read (an infrastructure change after budget and anomaly alerts). Its statement, and every scoped reader, needs `s3:GetObjectVersion` beside `s3:GetObject` to read the versions a manifest names; without it link reads the current object and the md5 decides.
- The pre-run gate runs again before the next provincial run (`R/` changed, and the gate's map).
- The cloud sessions' cause of #461's 371 s is not identified. The check's `steps_s` and the drivers' printed seconds name the slow step next time.

**Facts not worth re-deriving:**
- **#461 does not reproduce on m4 with the cloud loader** (rtj `cloud-env/cloud-env_load-fwa-wsg.py`, the same six groups): the check takes 0.18 s. fwapg's `schema.sql` creates `fwa_streamnetworks_geom_idx`. Dropping it reproduces the magnitude: 2,593 lateral KNN snaps, each a sequential scan of 103,217 segments.
- **A dam whose `cabd_blkey_xref` blue line is not loaded** walks the whole stream table in KNN order (20 s on 4.9 M rows). One xref row per bundle (LNIC); the narrowing skips it unless LNIC is downstream.
- **The narrowing is sound because a group's streams lie inside its polygon.** A dam the probe can report snapped within 65 m of a downstream group's stream, so it lies within 65 m of that polygon. Where a downstream group's polygon is absent, the check snaps every dam, as before.
- **The closure over-approximates where groups split a main stem** (NECR's holds both TWAC and NARC), so a refusal can ask for a group the path only touches at a bank.
- **v1 grows only by adding columns.** A tree's columns are its manifest's `datasets[].schema.cols`, and an export refuses to carry a config's parts across a contract change.
- **The manifest cannot name its own version:** pin it with `list-object-versions`.
- **`streams_md5` hashes doubles as `float8send()` hex and geometry as hex EWKB.** So neither `extra_float_digits` nor a text COPY moves it. Nothing rewrites `streams` after a run finishes.

## Status (2026-11-15) — a stalled statement leaves samples (#487, 0.83.0)

**`wsg_run_one.R` starts `data-raw/wsg_stall_sample.R` beside each group. While the group's backend has been on one statement longer than `--stall-sample-after` minutes (both legs as `LNK_STALL_AFTER_MIN`; unset, `wsg_run_one.R` takes 10 or half its bound), every 60 s or more often it writes `[wsg_stall] <WSG>` lines into the group's log: the statement, its parallel workers and each session `pg_blocking_pids()` names, with wait events, the host's load and the active backends. `run_stalls` splits them into `<TS>_stall_<WSG>.tsv`, the summary lists each file, and the INCOMPLETE block prints it under the statement (0.83.0).** Proved on m1 (run `20261115_001427-474338b7`: EUCH stalled, four `PgSleep` rows, file named three ways; a re-model through a pipe released it 1.2 s after its group exited). Mechanics: RUNBOOK §8d, "A stalled statement leaves samples". Evidence: `data-raw/logs/stall_sample_487/`.

**Owed:** the next real stall leaves a `_stall_` file; its reading goes into #487's body and the fix is filed where it lives (#487 stays open). The pre-run gate runs again before the next provincial run (`R/`, `wsg_run_one.R`, `pretest.R`, `pretest_inputs.csv` changed). A remote leg has not run the sampler (m1 and m4 hold different modelled crossings, so a worker run is refused).

**Facts not worth re-deriving:**
- **RPostgres `dbSendQuery()` blocks until the statement returns,** so a test that watches a stalled session runs that session in a background Rscript, found by `application_name`.
- **A process started in the background keeps its parent's stdout reader open:** `sh -c 'sleep 4 & echo $!'` under `system2(stdout = TRUE)` returns after the sleep, and a sampler holds an ssh leg's channel until it exits. It checks its parent every 2 s, and every call inside it is bounded (connect 10 s, statements 10 s); `system2(wait = FALSE)` gives the parent no pid to kill.
- **The sampler sets no `application_name`:** it inherits `PGAPPNAME`, which the pre-run gate reads to leave a pick's sessions out of its load count and to end them.
- **Host logs are grepped unanchored** for `[wsg_run_one] <WSG> done` and `__LNK_LEG_END__` (accounting and leg status), so the sampler rewrites `[wsg_` and `__LNK_` inside a field.
- **`pg_blocking_pids()` sees heavyweight locks only:** an LWLock, buffer-pin or I/O wait shows in `wait_event` with no blocker row.
- **`data-raw/pretest.R` `PRETEST_LINK_PATHS` decides which data-raw files the gate sees;** a map row alone for a new script is dead.

## Status (2026-11-13) — a run stamps what it read, the gate finds its own history, primitive loads retry and record (#474, 0.82.0)

**Backlog move 6 (#474) lands as one release: `bcfishobs_sha` retired for the observations' loaded version (#451); one bcfp pin rule with `log.bcfp_date_completed` (#446, #266); the pre-run gate held to an ancestor found through `extends:`, or to every input, bounded on `data-raw/logs/build_minutes.csv` (#450); `update_hosts.sh` on the DESCRIPTION pin (#269); `snapshot_bcfp.sh` retries, row checks and WFS/pyarrow fallbacks (#484, #459); a skip guard on the build date and a pre-spend cross-host compare (#276); vintage by live ETag (#273); fwapg trace capture (#270).** Proved on m1 by one primitives reload (2026-11-13) and a `--preflight-only` launch. Mechanics: RUNBOOK §6b, §6c, §8d ("The pre-run gate", "Every host holds the same primitives", "The vintage gate"). Evidence: `data-raw/logs/gate_history_450/`, `data-raw/logs/snapshot_fallbacks_459/`.

**Owed:** the pre-run gate runs again before the next provincial run (`R/`, `data-raw/pretest_*`, the driver changed); re-snapshot every host (m1 reloaded 2026-11-13 and now differs from m4 on the modelled crossings); a provincial launch with cloud hosts needs `--refresh-primitives`; `fwapg_load_capture.sh` at the next FWA reload (#270 stays open until then); rotate the worker's GitHub token (#269's residue); append the next provincial run to `build_minutes.csv`.

**Facts not worth re-deriving:**
- **DataBC's GeoServer pages a WFS read only with a sort** (HTTP 400 "Cannot do natural order without a primary key" otherwise), and `objectid` in the PSCIS views is renumbered when DataBC republishes, not per request.
- **A WFS-fallback PSCIS table equals bc2pg's by value but not by content md5:** bc2pg keeps GeoServer's JSON spelling of each decimal (`55483833`, `488073.0`), every field is `xsd:decimal`, and GDAL reads doubles. So a host that fell back is refused by the compare until it reloads.
- **The observations parquet has two `observation_key` columns:** an int64 GDAL row index and the string key (the `gdal:schema` fid). GDAL writes doubles to Postgres at 15 significant digits, so the pyarrow fallback does too.
- **RPostgres sets the session `TimeZone` to UTC;** a timestamp written in the server's zone is read with `pg_settings.reset_val`. A bigint `count()` arrives as `integer64` and orders on raw bits without bit64 (the gate's ancestor pick chose a 2-group schema over 241 until cast).
- **Nothing clears `log` or `log_recompute`;** `fresh_default`'s extra `log` rows were seeded as #454's gate history (#458).
- **On 2026-11-12 upstream held `v0.7.15-51-g3bd2824` rebuilt 2026-11-11 under m1's snapshot of the same version (built 2026-10-28)**, which the old version-only guard would have skipped.

## Status (2026-11-13) — a build can classify on each full segment's minimal parent's gradient (#463)

**`pipeline: gradient: source: parent` sets each working segment's gradient from `<schema_full>.streams_parent` between break and classify, and the new bundle `default_parent` (`extends: default`, schema `fresh_default_parent`) does it under `cut-full-top acc-v5 grad-parent q-fwapg` (0.81.0).** Proved on m4 on BULK, SETN, MORK and COTR beside a `default` control built at the same commit (`6f0eea81`). Segments and access were identical, and every habitat difference sat on a changed-gradient segment or in a cluster holding one. Rearing rose (CH +3.9 %), and spawning stayed within 0.33 %. #462's near-river transfer cost is 0 km. `grad-fwa` names the Freshwater Atlas segment's gradient (#460), and #420 closes with a doc line. Mechanics: RUNBOOK §6b, "Its token, and the build that reads it". Evidence: `data-raw/logs/grad_parent_463/` (its README). Write-up: `research/minimal_network.md`, "Classifying on the parent's gradient".

**Owed:** a province-wide `default_parent` build (#490) waits for the operator's word, and since 0.84.0 for new `default` and `default_minimal` provincial builds: the guard holds both to the bundle's `acc` (`acc-v6`; the current builds are `acc-v5`), and #490's body lists the steps, move 4 first. It runs only on the dispatcher, where `fresh_default`, `fresh_default_minimal` and `streams_parent` live. knowledge#120 can archive `grad-fwa` runs and read a `grad-parent` build, but its pick needs a bundle extending `default_parent` with its own thresholds. The next provincial run's pre-run gate runs again (`R/` changed).

**Facts not worth re-deriving:**
- **Two judgements guard the build:** one before the log row opens (the newest full and minimal builds, the tokens, and `streams_parent`'s run ids, rows and lengths), and one before gradient is set (the newest builds re-read, then a one-to-one map of working segments onto the full schema's by line and measures within 1 mm, never `id_segment`). The git half of the pair's guard stays with `streams_parent_build.R`.
- **A grad-parent schema's persisted `gradient` is the parent's** (what classify read). The segment's own sits at the same position in `schema_full`.
- **`config_hash` does not cover `default_minimal`'s files.** The log row's `notes` name the full and minimal run ids that were read.
- **Rearing on the parent's gradient rises the way it does on the minimal network,** with the full network's segments: BULK CH 2,101 to 2,208 km here, 2,205 in #415's minimal-network proof build.
- **The near-river distance stays the segment's own.** On the four groups it differs from the parent's on 94 of the 1050/1150 segments (all of them, whatever their access), by up to 542 m, and none crosses 1,000 m. Carrying the parent's would be a fresh change (classify taking a prepared near-river table).
- **`fresh-db` did not come back after m4 restarted on 2026-11-13.** Docker Desktop had to be opened by hand, and Postgres replayed about 7.9 GB of WAL (about 6 min, from the container log) before it accepted connections. The builds' rows were intact.
- **`log_input` artifacts join `provenance.source_artifact` on table and object URL.** `fwa_stream_networks_sp` is one object per group, so a join on the table name alone reads every group's stream network as changed (`data-raw/logs/grad_parent_463/after.sh`). `cabd.dams`, PSCIS and `fwa_stream_networks_order_parent` carry no version identity on either side.

## Status (2026-11-12) — a one-group run reads its downstream groups' barriers from the export (#465)

**The habitat export carries each group's persisted `barriers` and `barrier_overrides` (one part per group per config, manifest `group_parts`), the line-rule dependency map (`dependencies`), and per-build input identities; `lnk_downstream_files()` lists a target's dependencies and `lnk_downstream_load()` loads them into a persist schema (0.80.0).** Proved on m1 by a round trip: BULL modelled after loading its 11 dependencies from an export of `fresh_default` equals the SQL-copied control and the provincial build row for row (`streams`, `streams_access`, `streams_mapping_code`). Mechanics: RUNBOOK §6d, "What a one-group run reads from the export". Evidence: `data-raw/logs/downstream_export_465/` (its README).

**Owed:** the first PUBLISH carrying the new datasets (the operator's word). Re-snapshot every host's primitives (`snapshot_bcfp.sh --force`) before the next provincial run, so builds carry CABD's and PSCIS's content md5 and the export can snapshot them; until then every build reads "no content identity at build". The pre-run gate runs again (`R/lnk_log.R`, `R/lnk_artifact.R` changed). Follow-ups: a database holding only some groups' FWA (the round trip ran in a full one), loading the input snapshots into the primitive tables, and #464 reading the line rule.

**Facts not worth re-deriving:**
- **"Held" for the lister means rows in `barriers` or `barrier_overrides`, not `streams`** (`barrier_holders` per config), because that is what a walk reads; on `fresh_default` no group holds those rows without streams.
- **The walk reads `barrier_overrides` from other groups too,** and the outlet closure is too narrow: the line rule (`.lnk_wsg_deps_line()`, `R/lnk_wsg_deps.R`, now shared with `recompute_deps.R`) is complete, and on `fresh_default` every one of 7,749,648 barrier and 44,069 override rows sits on a line its own group touches.
- **Before duckdb 1.5.6, `duckdb::duckdb_register()` read an `integer64` column's bits as a double** on a default connection (`linear_feature_id` 703016261 → 3.5e-315, silently; fixed upstream in 1.5.6, `duckdb/duckdb-r#2819`); `bigint` goes to Parquet as text, which is right on every version.
- **Override positions sit within 1 m of their barrier, not on it,** so join them by line and a 1 m window, never by exact measure (1,681 of 44,069 match exactly).
- **Superseded 2026-12-24 (#658): since #479 (0.93.0) a group writes an override only beside a natural barrier it holds.** What this said then: **A group writes its own copies of overrides along the lines it touches** (BULL: 268), so loading only a dependency's barriers changed nothing for BULL; the export still carries the overrides, because a target need not hold them.
- **CABD and PSCIS have no version handle and the 241 builds ran on five hosts' loads,** so a snapshot is valid only for a build whose loader-recorded content md5 the export database still holds. Observations and modelled crossings carry one version id across all 241 builds.

## Status (2026-11-03, last of the day) — each full segment reads its minimal parent: `fresh_default.streams_parent` (#444)

**`lnk_streams_parent()` writes `<full schema>.streams_parent`, one row per full segment naming the `cut-min` segment it overlaps most (`id_segment_minimal`, `gradient_minimal`, `length_minimal`, `overlap_m`, `straddle_m`, both builds' provenance), and `data-raw/streams_parent_build.R` builds it for every group after judging the pair as the pre-run gate judges a record (0.79.0).** Built on m4 for all 241 groups from `fresh_default` (`4dfbfa49`) on `fresh_default_minimal` (`193cb8aa`): 5,546,370 rows, 96 straddling by at most 1.000 m, and the four proof groups equal #415's prototype. `grad-parent` names the reading; no build writes it. Mechanics: RUNBOOK §6b, "Parent attributes: `streams_parent`". Evidence: `data-raw/logs/streams_parent_444/`; write-up `research/minimal_network.md`.

**Owed:** knowledge#120's rerun on the table (#444's acceptance line 1). After any `default` or `default_minimal` re-model, `streams_parent_build.R --verify --out=<new dir>` and a rebuild (RUNBOOK §8d). The next provincial run's pre-run gate runs again (`vocabulary.csv` moved).

**Facts not worth re-deriving:**
- **Nothing on the modelling path creates, copies or clears `streams_parent`,** so a re-model leaves it stale; `overlap_m + straddle_m` against `streams.length_metre` and the stored run ids are what tell. `lnk_persist_init()` must not create it (consolidate's test fails on a table it does not know).
- **The driver's clean-tree check covers what `load_all()` reads** (`R/`, `data/`, `src/`, `inst/`, `DESCRIPTION`, `NAMESPACE`, untracked and ignored files, test helpers off) and runs before `--verify` too; `--out` has no default and refuses a directory holding its mode's files. Five review rounds each found a stand-in one axis from the last fix (`planning/archive/2026-11-issue-444-parent-attributes/`).
- **Schema names in `lnk_streams_parent()` are lower case and at most 63 bytes,** because the SQL names them unquoted and Postgres folds case and truncates: "x" against "X", or two long names, joined a schema to itself.
- **The gate's `git diff --name-only` lists only a renamed file's new path** under rename detection. Noted in review, not changed (editing `pretest.R` voids gate records).

## Status (2026-11-03, later) — `fresh_default` is one provincial build of all 241 groups at 0.78.2 (#454)

**run_uid `20261103_163715-269b585a` rebuilt `default` into `fresh_default` on m4 (dispatcher), m1 (worker) and three cloud hosts, at link `4dfbfa49` (0.78.2) on fresh 0.52.0, tokens `cut-full-top acc-v5 grad-seg q-fwapg` on all 241 of the run's `log` rows.** `fresh_default.log` also keeps the 242 seeded 0.68.0 history rows the gate read (token columns NULL). It pays every re-model owed since 0.68.0 (#326, #396, #399, #401, #402, #429, #432) for `default`, at the code and primitives load `fresh_default_minimal` was built at, in the same database. Done in 237.2 min; `check.sh` all PASS (both verifiers at `expected_n=241`, the audit 2,191 of 2,191 pairs), no host kept, no droplet left. 5.55 M segments (0.49 of the 0.68.0 build's 11.39 M), 19 GB. Record: `research/study_area_run.md`, "The province-wide `default` run (2026-11-03)"; evidence `data-raw/logs/default_run_454/` and `data-raw/logs/study_area_run/20261103_163715_*`.

**Owed:** #444's parent table (its `link_sha` guard, as worded, refuses this pair: `193cb8aa` against `4dfbfa49`, no change under `R/`, `inst/`, tests or the drivers but `DESCRIPTION`'s version). The calibrator's third run. #259's `fit.R` re-fit and #261's re-run on post-#326 minutes. #369, #371, #374, #375 and #376 carry this run's measured lines and stay open for the operator. The `fresh` (`bcfishpass`) schema was not rebuilt: its owed re-models (#326, #399, #401, #429) wait for a provincial `bcfishpass` run with a gate of its own. m4 keeps `fresh_default_dev_20261103` (the 30 development groups, droppable) and m1 keeps `fresh_default_20261023` (the 0.68.0 build).

**Facts not worth re-deriving:**
- **`default` cannot borrow a gate history,** because `--history-config` must be a config the bundle extends and `default` extends nothing. Seed the schema's `log` from the history (`CREATE TABLE <s>.log (LIKE fresh_default_history.log INCLUDING ALL)` and copy the rows) and run the gate with no history flags.
- **Learned speeds after two runs:** m1 1.310, m4 1.181, cloud 0.910 (`data-raw/logs/host_speeds.tsv`). Packed at the first run's speeds, m4 and m1 still ended 57 and 69 min before the last cloud leg (m4's leg at 0.62 of its projection, m1's at 0.55, the cloud hosts' at 0.80 to 0.90).
- **The cloud hosts are finished one at a time:** job1's leg ended at 19:46 UTC and its consolidate waited 10.0 min while the driver finished job3.
- **QUES took 27.0 min on a cloud host,** against 15.5 in the gate on m4 and 9.3 in its 0.68.0 history; under the 30 min statement bound, and the longest group in both provincial runs.
- **The launcher `exec`s the driver,** so `run.log` carries no exit line: read the status from the driver's own summary.

## Status (2026-11-03, earlier) — `fresh_default_minimal` is one provincial build of all 241 groups (#441)

**run_uid `20261102_203300-60ab009d` built `default_minimal` into `fresh_default_minimal` on m4 (dispatcher), m1 (worker) and three cloud hosts, at link `193cb8aa` (0.78.1) on fresh 0.52.0, tokens `cut-min acc-v5 grad-seg q-fwapg` on every row.** Driver exit 0 in 228.2 min; both verifiers pass at `expected_n=241`, the audit finds 2,191 of 2,191 pairs in order, no host kept, no droplet left. 4.99 M segments, 19 GB. knowledge#120 can read it. Record: `research/study_area_run.md`, "The province-wide `default_minimal` run"; evidence `data-raw/logs/minimal_run_441/` and `data-raw/logs/study_area_run/20261102_203300_*`.

**Owed:** knowledge#120, the first consumer. #418's gated rehearsal script. The calibrator's second and third runs. #369, #371, #374, #375 and #376 stay open for a provincial run's numbers (#369, #371 and #376 name a provincial `default` run, #374 and #375 a provincial run); whether this run's numbers (`research/study_area_run.md`, #377's runs row) close any of them is the operator's call. Not done at this run: #259's `fit.R` re-fit and #261's `predictors.R` / `correlations.R` re-run on post-#326 minutes, and #446 (the bcfishpass reference pin). **`fresh_default` and `fresh` were not rebuilt:** every re-model earlier status blocks owe them (#326, #396, #399, #401, #402, #429, #432) is still owed, at the next `default` or `bcfishpass` provincial run, which needs a gate of its own.

**Facts not worth re-deriving:**
- **m4 reached m1 through a Tailscale relay mid-copy** (one `tailscale ping m1` at about 22:36 UTC: `via DERP(sea)`), and m1's `barriers` and `streams` copied at about 550 and 870 kB/s, its consolidate 47.6 min against about 13 for each cloud host; at 00:31 UTC the path was direct. The path is not fixed: probe it just before launch (RUNBOOK §8d, "Persistent workers").
- **Learned speeds after one run:** m1 1.18, m4 1.11, cloud 0.95 (`data-raw/logs/host_speeds.tsv`). At equal speeds the cloud legs ran 160 to 183 min against m1's 87 and m4's 103.
- **`verify_extra.sql`'s per-host FWA row counts are `reltuples` estimates**, so their spread across hosts is in the estimates; whether the hosts hold the same FWA rows is not measured.
- **The launcher's `run.log` sits outside the driver's redaction;** `minimal_run_441/run.log` was redacted with the driver's own rule before commit.

## Status (2026-11-02, before launch) — #441's run is ready to launch; its five PRs are merged (0.78.1)

**Five PRs carried Phases 1 to 5 of #441, all merged 2026-11-02:** #443 (the gate borrows history; fresh 0.52.0; 0.78.0), #445 (#415's proof: the minimal network is the full one with fewer cuts; observation lifts move 0 to 1.2 % of km), #447 (`default` at this code equals its last builds; `bcfishpass` parity 48/50), #448 (m4 and m1 primitives refreshed 2026-11-02), and #449 (the gate passed on `default_minimal`, borrowing `fresh_default_history`; the rehearsal passed every check on its second try). 0.78.0 is #443; 0.78.1 releases the rest (no code change). Plan and launch decisions: `planning/active/task_plan.md`.

**Owed before launch:**
- A run branch from `main`; the gate record holds while the merged commits keep `24b2cbb3` an ancestor and nothing on its watched paths changes.
- `~/Projects/repo/bcfishobs` on m4 holds uncommitted files (not this work's) that fail the pre-flight; the rehearsal pointed `BCFISHOBS_DIR` at a clean clone at the same HEAD.
- Just before launch, HEAD the two bchamp objects against `data-raw/logs/hosts_ready_439/load_stamps.csv`; refresh if they moved.
- m1's GitHub token is refused: pak cannot install there. m1 already holds fresh 0.52.0, so `--auto-install` does nothing on it unless the pin moves.
- #446: the driver's bcfishpass reference pin reads the newest ledger row of any kind.

**Facts not worth re-deriving:**
- **The rehearsal's first try stopped at the worker's prep:** `worker_prep.sh` compared `git remote get-url`, which m1's `url.<base>.insteadOf` rewrites. It now reads `remote.origin.url` (tested).
- **The gate's picks on the 241-group history:** SETN, BULK, QUES, LFRA, TOAD, HARR, UPCE, OKAN, TAKL, HORS, SAJR, each within its bound (QUES 12.2 min against its 9.3).
- **On the minimal network rearing rises** (BULK chinook 2,101 to 2,205 km): its connectivity pass drops less on longer segments (`research/minimal_network.md`).

## Status (2026-11-02, later) — the pre-run gate can borrow a parent config's history; fresh 0.52.0 pinned (#442, #441's first PR)

**`pretest_run.sh --history-schema= --history-config=` gates a bundle whose own builds do not yet cover it, from a config it extends, and refuses a history short of the groups the bundle models, in the pick and at launch (0.78.0).** `data-raw/pretest_history_load.sh` copies a host's `log` into a schema of its own. Mechanics: RUNBOOK §8d, "The pre-run gate". Evidence: `data-raw/logs/gate_borrow_442/`, `data-raw/logs/minimal_run_441/`.

**Owed:** #441's remaining phases, in `planning/active/task_plan.md`.

**Facts not worth re-deriving:**
- **Only m1 holds the 241-group history.** m4's `fresh_default` holds 4 groups (`fresh_default_history` there is the copy). Against it the pick takes SETN, BULK, QUES, LFRA, TOAD, HARR, UPCE, OKAN, TAKL, HORS and SAJR, with no unmapped file across link `1d00c04c` to now and fresh 0.42.0 to 0.52.0.
- **`--pick-only` still warns on a range that falls short.** It refuses only a history no range can cover.
- **`pak` over an `R CMD INSTALL`ed fresh is what gives it `RemoteSha`:** the pre-flight needs it.
- **A cloud spin takes about 7 min and a burn about 30 s** (`job1`, 2026-11-02).

## Status (2026-11-02) — a minimal network is defined and named; nothing is modelled on it yet (#415, first PR)

**`default_minimal` (`extends: default`, schema `fresh_default_minimal`) cuts streams only at `gradient_minimal`, `falls` and `barriers_definite`, and resolves to `cut-min` with `default`'s other three tokens (0.77.0).** No R modelling code changed, because `break_order` already supported leaving sources out; the only new behaviour is that `.lnk_config_merge()` refuses a child's `break_order: ~`. The operator's two-PR split: this PR is the bundle, token, docs and proof scripts. Mechanics: RUNBOOK §6b, "How a cut token is keyed". Scripts: `data-raw/logs/minimal_breaks_415/` (its README).

**Owed:** the proof has run (BULK, SETN, MORK, COTR at 0.78.0, every check passed; `research/minimal_network.md`), and the parent attributes are #444. Then the pre-run gate (#372) on `fresh_default_minimal`, borrowing `default`'s history (#442), and the minimal provincial run from m4.

**Facts not worth re-deriving:**
- **The minimal network is not independent of the fish records.** Gradient positions are reduced after observation lifts (`.lnk_pipeline_prep_minimal()`), so a barrier lifted for a species is no longer that species' cut (another species' barrier or a falls may still cut there), and positions above it can become cuts. A record cuts no stream at its own position, but it can move a cut below it. The issue's framing of "segments that know nothing about where fish were caught" holds only with lifts held fixed; knowledge#131's leave-one-out is where that matters. Falls and user-definite barriers cut unreduced.
- **The user habitat overlay under-applies on this network; it does not over-extend.** The issue's first draft had it backwards. `frs_habitat_overlay()` and `lnk_habitat_gate()` keep a flag only where a segment lies wholly inside a range, so with no cut at a range's end the straddling segment is left out: BULK 53 of 291 km.
- **Rearing rises on the minimal network** (BULK chinook 2,101 to 2,205 km), because the connectivity pass drops less on longer segments, so a threshold tuned there is not tuned on the full network's rearing.
- **A full segment is not always inside one minimal segment.** Observations cut first in the full build, and a later cut within 1 m of an existing end is skipped (RUNBOOK §2), so a minimal cut can be missing from the full network. The superset check allows 1.01 m, and the parent join takes the largest overlap.
- **Parent attributes go in their own table, `<full schema>.streams_parent`,** by a post-hoc join, because `streams` has no `ADD COLUMN` path and the export's column list is a fixed contract. Reading the parent's gradient on the full network would be a `grad` token of its own: knowledge archives a setup by link's four tokens, so two readings on one build collide in the archive path.
- **A child's `break_order:` list replaces the parent's whole,** because `pipeline:` merges one key at a time.
- **`dam_dnstr_ind` and `remediated_dnstr_ind` move both ways on this network,** because they read the next feature downstream and an uncounted crossing can expose a dam. The `has_barriers_*` crossing flags lose km, apart from slivers at a cut the full build skipped.
- **The three unused source tables are still built under `default_minimal`,** whatever the comment in `lnk_pipeline_break()` says about opt-out being free. Nothing but the cuts reads them.
## Status (2026-11-02) — `default` pauses KO and RB; a paused species adds no breaks (#432, #433)

**`configs/<name>/species_modelled.csv` pauses a rules species: `lnk_config()` drops it from `cfg$species` into `cfg$species_paused`, so it adds no gradient breaks, is not classified, and gets no access or mapping code; `default` (and `default_tuned` through `extends:`) pause KO and RB, at `acc-v5` (0.76.0).** A group where only paused species are present (BRID, GRNL, LEUT, LNRS, MURT, PITR, UISR) is still modelled for segments, barriers, access annotations and mapping-code rows, because other groups read its barriers; the run stays at 241. `lnk_persist_init()` keeps paused species' tables and columns, a full build clears the group's rows a build no longer classifies, and `study_area_verify.sql` fails a run that leaves them. Mechanics: RUNBOOK §7, "Pausing a species". Measurement and write-up: `data-raw/logs/species_paused_432/`, `research/species_paused.md`.

**Owed:** every `default` group re-models at the next provincial run (KO and RB values go, segmentation moves where their classes stood alone: 73 groups). #402's 141 KO and RB tracker rows stay pending on #432's deferral until the species are sourced or settled.

**Facts not worth re-deriving:**
- **"Off means off" was chosen on tuning** (operator, 2026-11-01, #433): segmentation matters where it moves the gradient a habitat rule reads at scored records. On six groups segments fall 0.2 to 6.0 %, barrier rows and accessible km do not move, habitat moves only in KOTL (BT rearing 20.9 km flips, +5.4 km net) and KETL (0.4 km), and 33 of KOTL's 1,473 records sit on a changed segment (median gradient shift 0.012).
- **A pause must not change the persist schema's shape.** Consolidate replaces per group only in tables both sides hold (`schema_consolidate.R`), so hosts initialised without the paused tables would have left the dispatcher's old KO and RB rows in place (plan review blocker). `lnk_persist_init()` adds `cfg$species_paused` itself.
- **CHUK is not in the run and never was:** its only presence cell is DV, and `lnk_wsg_resolve()` reads raw cells while `lnk_presence()` expands DV to RB. Without counting paused species the resolver drops to 234 groups.
- **Installing link from a branch with `pak::local_install()` reinstalls fresh at the `Remotes:` pin** (0.52.0 back to 0.48.0 on m4, 2026-11-02).

## Status (2026-11-01) — `default`'s presence table carries the first, provisional #402 review

**The decision session set the record rules and decided the tracker in batches; `default`'s `wsg_species_presence.csv` now adds 111 salmon and steelhead cells and removes 10 (80 groups, each row's `notes` naming the review), and `acc-v4` replaces `acc-v3` for `default` and `default_tuned` (0.75.0).** Every call is provisional; each decided tracker row's story opens with its reason. Rules: a salmon or steelhead record does not count when its nearest blocking natural barrier below (`barrier_below`) is FALLS or USER_DEFINITE with at most one other lift-pool record above it; when that nearest barrier is GRADIENT it counts (those records are the evidence for reviewing the access gradients); no elevation rule. Write-up: `research/species_presence.md`, "The decisions in force". Log and evidence: `data-raw/logs/presence_check_402/decision_session/`.

**Owed:** 154 tracker rows pending: 141 KO and RB (`issue` `#432`, waiting on pausing those species), 8 BT cells on DV records and CT FINL / LOMI (to look at their records), TURN ST, CT CLRH and DUNC (literature). The literature PR (McPhail 2007, the provincial range layer, a native-range table) may add Okanagan and Similkameen steelhead and the four Yukon cells. Three records need `data_error` rows (KOTL ST, MESI SK, GUIC CH), but `default`'s `observation_exclusions.csv` is a byte-for-byte bcfishpass copy and an overlay cannot add rows, so they wait on a link-owned exclusions mechanism; none moves a cell. The 80 edited groups, and the groups downstream of an added cell whose code 2 and lifts read its records (12 more, LFRA, SETN and LSKE among them), re-model at the next provincial run, which models every group. Plan agreed 2026-11-01 for the next provincial run, a minimal-breaks one from m4 (no `default` run needed first): build #432 (KO and RB paused; default "off means off"), then #415's minimal bundle and cut token in parallel, its proof builds after #432 merges with #433's keep-or-drop measurement folded in, then the pre-run gate (#372) on the minimal schema. The knowledge repo is public since 2026-11-01, so link text may name its issues.

**Facts not worth re-deriving:**
- **Thresholds picked from the known errors are circular.** 1,400 m and a 5-record bar were both chosen by eye from cases already seen and both dropped; the barrier rule on every barrier caught 36 of 37 known errors only by assuming the access gradients.
- **Many cells' last record is a 1995 FISS synoptic survey,** so a high site count can be one survey (islands and the Stikine especially).
- **The tracker allows only `pending`, `keep`, `add`, `remove`** (`test-dictionaries.R`); a deferral is a pending row with its `issue` set, which the check's merge never overwrites.

## Status (2026-10-31, latest) — every bcfishpass copy is synced, and link's changes to one are an overlay (#429)

**A bundle file whose provenance names bcfishpass is a byte-for-byte copy the weekly sync checks; link's changes to it live in an overlay** (`files: <key>: overlay:`, one row per cell with a reason, applied by `lnk_load_overrides()`). The `bcfishpass` bundle's presence table is bcfishpass's again, and its `ko` column is `overrides/wsg_species_presence_overlay.csv`. The sync now runs per bundle (writes only where declared), stops on a failed fetch, and covers `cabd_*`, `dfo_known_sockeye_lakes`, `wcrp_watersheds` and `observation_exclusions` too. A change that moves an output token spec, or leaves a bundle unloadable, is the `review` kind: a `token-review` PR, not merged. Pulled at `3bd2824`: CH in UTRE and ST in QUES (bcfishpass bundle only, so `acc-bcfp-4` replaces `acc-bcfp-3`), the Keogh and Adams passability rows, three wcrp lines. Mechanics: RUNBOOK §7, "Copies and overlays". Evidence: `data-raw/logs/csv_sync_429/`.

**Owed:** the `fresh` (bcfishpass) schema's UTRE and QUES re-model with CH and ST at the next provincial run (#377's runs row); the pre-run gate (#372) runs again (`R/` and `inst/extdata/` changed); `default`'s presence table as the copy plus an overlay, so #402's decisions land as overlay rows with reasons (#431); the Keogh `cabd_id` note to bcfishpass (drafted in the archive, on the operator's word).

**Facts not worth re-deriving:**
- **The Keogh and Adams rows reach no crossing in either build.** Neither `cabd_id` is in `cabd.dams` (2,592 rows) in local fwapg or in bcfishpass's reference at `v0.7.15-51-g3bd2824c`; Keogh Dam is `242fa0e4…`, still `BARRIER` in NIMP there. The CABD API has no `298b0f7e…`, and lists `1c16395b…` as a decommissioned dam (2026-10-02). Parity cannot move from them.
- **An overlay-added column goes before the first column that sorts after it,** so `ko` sits where it did: column order reaches readers (species order; the observation `VALUES` list). With it, the loaded tables of all three bundles were `identical()` before and after the move.
- **The sync compares token specs on a temporary copy of the bundle, loaded by path:** `lnk_config("<name>")` reads the installed package, which in CI is installed before the script writes.
- **`config_hash` moved for `bcfishpass`, `default` and `default_tuned`** (new provenance entries, the copies, the overlay), so earlier builds read as another bundle in `recompute_readers_check.R` and the export until re-modelled.
- **`user_modelled_crossing_fixes_20240825.csv` is gone from both bundles:** no reader, no `files:` entry, not in the dump.

## Status (2026-10-31, later still) — each fish record is measured before it counts toward presence (#402, part 2)

**`.lnk_presence_measures()` (`R/lnk_presence_measures.R`) measures every bcfishobs record for the presence review and judges none; the operator sets the rules from the numbers.** Per record: whether its own 50k code runs through the group it is filed under, elevation (point Z), major drainage, the nearest natural barrier below that blocks it (CH, CM, CO, PK, SK, ST, KO) with the counting records of its lift pool above it (presence ignored), a rearing lake above that barrier for KO, lake and known-sockeye-lake records, main stem, and a historical distribution zone ("BC Historical Fish Distribution - Zones (50,000)", `data-raw/presence_evidence_load.R`). `.lnk_presence_cell_measures()` rolls them up per cell with distinct sites, waterbodies and years, and the story of every cell with records of its own species carries them (319 of the 351 tracker rows). Mechanics: RUNBOOK §5, "The presence table is checked against the records". Write-up: `research/species_presence.md`, "Measures before a record counts". Evidence: `data-raw/logs/presence_check_402/` (`measures.csv`, `recall.csv`, `evidence/`).

**Owed:** the decision session (the operator sets the record rules from `measures.csv` and `recall.csv`, then decides the 351 rows); a second PR for the literature (McPhail 2007 through the Zotero skills), "Provincial Fish Ranges - Watersheds" (custom download) and a native-range table by major drainage; then the PR that applies the decisions.

**Facts not worth re-deriving:**
- **Two measures catch 46 of the 67 known errors** (`data_error` in `observation_exclusions.csv`): a blocking barrier below with at most 2 class records above (36) and elevation above 1,400 m (21, 10 not caught by the barrier); a segment gradient of 0.25 or more catches 6, all already caught. The other 21 (steelhead likely misidentified rainbow, misplacements within reachable water) have no geometric tell; all 67 carry their own 50k code in their own group.
- **Location tests that look useful are not.** bcfishobs matches A, C and D records by the record's own 50k code, so comparing that code with the matched stream's repeats the match; a UTM zone test is tautological (the point is built from the record's own zone; all 98 disagreements sit within about a degree of a zone edge); gazetted names disagree for lakes against the river through them, accents and renames.
- **`barrier_overrides` cannot judge an absent cell:** lifts count only records of species a group marks present. Bonnington Falls is not a falls row and barriers outside BC are absent, so historic access is a native-range question, not geometry.
- **FWA lake polygons carry no local watershed code** (0 of 386,025): place a lake on the network by the stream segments with its `waterbody_key`.
- **`fwa_downstream(a, b)` is true when b is downstream of a;** the reverse order counted barriers above records and read every ADMS chinook as blocked.
- **375,962 records sit on 179,815 species-locations** (cutthroat aliases folded), so count distinct sites and waterbodies, not records: 117 of the 327 absent-recorded cells rest on one waterbody. bcfishobs gives stream records a group-level `waterbody_identifier` (`00000<group>`), not one per stream, and a record's own 50k code can name the main river it was filed under, so a waterbody is a lake's or wetland's own identifier, else the matched blue line.

## Status (2026-10-31, later) — the presence table is checked against the fish records (#402)

**`data-raw/wsg_species_presence_check.R` judges `default`'s `wsg_species_presence.csv` cell by cell (`.lnk_presence_check()`) and merges each disagreement into `configs/default/wsg_species_presence_review.csv`, with a story drafted from the evidence and decision `pending`.** The rule (operator, 2026-10-30): at least one record dated 1950 or later, releases (tagged as bcfishpass tags them) and `observation_exclusions.csv` out, CT aliases folded, `species_pooling.csv` applied. The first answer was five records, revised before any code: a single fish caught above where the species was recorded before is real evidence. The check never edits the presence table. Mechanics: RUNBOOK §5, "The presence table is checked against the records". Write-up: `research/species_presence.md`. Evidence: `data-raw/logs/presence_check_402/`.

**Owed:** the operator's decision on each of the 351 tracker rows (24 marked present with no counting record, 327 not marked with records), with a `notes` entry naming the rule on each changed cell (#402 stays open for it). Changing cells is its own PR: the presence species columns are in the `acc` token spec, so it needs a new `acc` row and a version bump (since #523 a row naming `next`, filled at the release), and the groups re-model at the next provincial run. The pre-run gate (#372) runs again anyway (`R/lnk_pipeline_prepare.R`, identical SQL, and `pretest_inputs.csv` changed).

**Facts not worth re-deriving:**
- **The tracker is not declared under `files:`, on purpose.** A d declared file enters `config_hash`, so after a review edit link reads every earlier build as another bundle: `recompute_readers_check.R` refuses to recompute the groups outside a partial run that read it (`config_changed_since_run`; the run's own groups still recompute), and an export of an earlier build ships its habitat without the bundle files ("bundle has changed since the build"). `pretest_inputs.csv` maps it `none`; the dictionary is tested by path.
- **An unmarked cell discards that species' records everywhere:** the observation filter reads the cell as written, and `observations_province` keeps each record by its own group's row, so no break, code 2 or lift in any group sees it. Promotion (`lnk_presence()`) reaches only `.lnk_pipeline_prep_minimal()`: a promoted species the bundle models breaks the streams at its barriers, and is still not classified and gets no access or mapping code (those follow `lnk_pipeline_species()`, the cell as written; ADMS PK in `fresh_default` has neither). 114 of the 327 absent flags are promoted.
- **`lnk_species_pooling()` answers only for present species,** so the check resolves pooling against a copy of the table with every species present.
- **The pipeline's filter matches codes exactly** and drops `SST` 404 and `WST` 358 steelhead, `ADV` 79, `ABT` 12, `BT/DV` 57, `DV/BT` 52 and `RB/CT` 23 records; counted, they would change 4 flags. The pipeline-side question is the steelhead and char counterpart of #398, filed as #425.
- **Superseded 2026-12-24 (#658): `default` lifts on 2 records since 1990 since #427** (CH, CM, CO, PK, SK, ST, GR and KO; BT, RB and WCT still on 1). What this said then: **Lifts are a separate threshold:** `default` needs 5 records since 1990 to lift a natural barrier for CH, CM, CO, PK, SK, ST, GR and KO (1 for BT, RB, WCT), so one salmon above a falls gives code 2 and no lift. Raised by the operator during #402; not changed (#427). Records dated exactly 1990-01-01 count toward a lift in link and not in bcfishpass (#426).
- **`.lnk_observation_exclusion_keys()` is the one exclusion rule** for prep, the validator and the check; prep's SQL was proved identical against the pre-refactor function on three inputs.

## Status (2026-10-31) — code 2 counts every group's fish records (#401)

**The access walk's observation call reads `<schema>.observations_province` (every group's records), so a segment reads 2 where the species is recorded upstream in any group; `pipeline: observation_upstream:` picks the rule.** `default` sets `province`. `group_gated` (also when absent, so the `bcfishpass` bundle) also needs a record of any species from the segment's own group upstream: bcfishpass's `spp INNER JOIN ids` (`smnorris/bcfishpass@620dbe4`; our fork's draft is NewGraphEnvironment/bcfishpass#16, not posted upstream). The walk is one `frs_network_features(result = "distinct")` call (fresh 0.48.0, fresh#284, pinned), plus an existence walk over the group's own records under the gate. Breaks still read the group's own records. `acc-v2` and `acc-bcfp-2` retire at 0.73.0 for `acc-v3` and `acc-bcfp-3`. Mechanics: RUNBOOK §2c, "Which records count". Write-ups: `research/known_suspected_km.md` ("After #401"), `research/observation_breaks.md`. Evidence: `data-raw/logs/obs_province_401/`.

**Owed:** every persisted group keeps the group-only code 2 until re-modelled (the recompute passes no observations): `fresh_default` and the `bcfishpass` schema at the next provincial run (#377's runs row), stacked on #326's, #396's and #399's re-models, after the pre-run gate (#372) runs again. Cloud hosts and workers need fresh 0.48.0 (`--auto-install`). #403's export column is unblocked.

**Facts not worth re-deriving:**
- **Small where measured:** six `default` groups and three `bcfishpass` groups built before and after on m1: only code 1 to 2 moved, each piece under a record of the species from another group and none from its own; 25.98 km under `default` (LNTH BT 12.25 km, 3.6 %, the most; LKEL, PARS, ELKR none) and 0.05 km under `bcfishpass` (UPCE BT). `pre_post_diff.R` recomputes code 2 independently of fresh with bcfishpass's join and stopped on two hand edits.
- **`bcfishpass` parity holds and UPCE BT joins it:** 0.00 km observed for BULK BT, CH, CO, PK, SK, PARS BT and UPCE BT (−0.05 km before, a record in another group); steelhead still apart.
- **The walk got cheaper, not dearer:** a distinct walk over every group's records costs less than the array walk over the group's own (LFRA 64–65 → 37–39 s, BULK 20.5 → 8, SETN 47–48 → 44–46). One existence walk per species cost 3 to 7 times more and was dropped for the fresh mode. A Fraser main-stem segment in LFRA has about 79,000 records upstream once each is kept by its group's presence (126,371 raw).
- **A new value of an existing fresh argument is invisible to `lnk_preflight_fresh()`'s formals check;** only the `Imports:` floor guards `"distinct"`.
- **A release that retires a vocabulary token lands its version bump in the PR.** The new rows name the version they are introduced at (`0.73.0` here), and `/gh-pr-merge` infers a patch for an untitled link PR (its NEWS history ties minor and patch), which would tag a version the rows do not name. *Superseded by #523 (Working Conventions, "A vocabulary row names its release `next`"): the PR bumps nothing and states `Bump: minor`.*
- **A temp view depending on a table blocks that table's `DROP`** (found rebuilding `observations_province` under a measurement script's temp view).

## Status (2026-10-30, latest) — a fish record at a segment's start is not upstream of it (#399)

**The access walk's observation call passes `include_equivalents = FALSE` for every bundle, as bcfishpass's own walk does (`FWA_Upstream(…, False, 1)`), so its same-line measure test counts a record as upstream of a segment only at `m >= start + 1`.** Breaks are rounded to the metre, so the segment starting at a species' top record on a line normally reads 1; fwapg's code clauses (tributaries, side channels, which ignore measure) and a top within 1 m of an FWA line end, which does not cut, can keep 2 above it (RUNBOOK §2c). Barrier walks keep `TRUE`. No bundle key (operator). `acc-v1` and `acc-bcfp` are retired at 0.72.0 for `acc-v2` and `acc-bcfp-2`, same specs, so the release is a minor bump. Mechanics: RUNBOOK §2c. Write-ups: `research/known_suspected_km.md` ("After #399"), `research/observation_breaks.md`. Evidence: `data-raw/logs/record_at_start_399/`.

**Owed:** every persisted group keeps the old reading until re-modelled (the recompute passes no observations and keeps a prior 2): `fresh_default` and the `bcfishpass` schema at the next provincial run (#377's runs row), stacked on #326's and #396's re-models, after the pre-run gate (#372) runs again.

**Facts not worth re-deriving:**
- **Only code 2 moved**, built before and after on five `default` groups and two `bcfishpass` groups on m1's local fwapg: same segments and starts, 346.6 and 93.6 km of 2 to 1 (at most 5.4 % of a species' observed km), every piece on a segment with a record of the species within 1 m of its start, no barrier flag, mapping code or habitat change. `pre_post_diff.R` stops on anything else, shown on three hand edits.
- **link's `bcfishpass` builds now equal bcfishpass's observed km** (0.00 km on BULK BT, CH, CO, PK, SK and PARS BT, against m1's reference `v0.7.15-50-g620dbe4`); steelhead stays apart until a reference built after `smnorris/bcfishpass@3bd2824c`.
- **The issue's parity premise was wrong:** it assumed bcfishpass reads a record at a segment's start as upstream. Its SQL passes `False`; link's `TRUE` was a transcription error.
- **psql on m1 needs `PGPASSWORD`** for the local docker; a quiet-database gate whose probe fails reads every minute as busy and waits out its cap.

## Status (2026-10-30, later) — the group rollup splits accessible km by whether the species is recorded upstream (#403)

**`lnk_rollup_wsg()`'s default adds `accessible_observed_km` (`access = 2`) and `accessible_unobserved_km` (`access = 1`)**, over the rows `accessible_km` sums, so the pair adds to it within 0.01 km and all three are NA together; the validator's `summary` carries them. Mechanics: RUNBOOK §2c and the #319 rollup bullet. Write-up: `research/known_suspected_km.md`. Evidence: `data-raw/logs/known_suspected_403/`.

**Owed:** nothing here. The numbers are a baseline before #399 and #401; both builds are in the research file ("After #399", "After #401"). The export column waited for #401, which has landed.

**Facts not worth re-deriving:**
- **link's observed km run above bcfishpass's by exactly the segment above a record with no other record upstream** (BULK and PARS, 1.9 to 29.7 km per species, every disagreeing piece); accessible km agree within 1.3 km. That was #399's reading, fixed there: after it the gap is 0.00 km, steelhead excepted.
- **bcfishpass's `streams_vw_bcfp` codes steelhead 2 from sockeye records** at any reference built before `smnorris/bcfishpass@3bd2824c` (2026-10-23), so a steelhead observed-km comparison needs a newer reference.
- **bcfishpass's `length_spawningrearing_obsrvd_<sp>` is habitat codes 2 and 3** (confirmed by the user habitat classification, modelled or not; CM and PK spawning only), not fish recorded upstream. link persists no classification flag, so it has no counterpart yet.

## Status (2026-10-30) — a partial run recomputes or names the groups outside it that read it (#274)

**After coverage, `run_finish` asks `data-raw/recompute_readers_check.R` which groups the schema holds outside the run read a group it rebuilt (`recompute_deps.R`'s line rule, now computed in every recomputing mode) and recomputes those whose last build matches what the recompute would run now; the rest are named in `<TS>_outside_readers.tsv` and a summary WARN with the re-model.** The recompute set (`ALL_WSGS`) is the union; the compare stays on the run's groups (`CMP_WSGS`). Named readers never change the exit status. Mechanics: RUNBOOK §8d, "Groups outside a partial run". Evidence: `data-raw/logs/partial_readers_274/` (its README).

**Owed:** the first real partial run after the next provincial run exercises it; commit its `<TS>_outside_readers.tsv`.

**Facts not worth re-deriving:**
- **Readers are many wherever a run holds a main-stem group:** North Thompson's six groups have 65 (every Fraser group reads LFRA), the 34-group field scope 78, DUNC alone 1 (KOTL).
- **No local schema has a compatible reader today:** `fresh_default` is at 0.68.0 (`1d00c04c`) and `R/` has moved (*superseded 2026-12-24, #658: it is at 0.78.2, and `R/` has moved since that too*); most of `fresh`'s readers predate the log tables. Until the provincial run, the change names readers.
- **Compatible** means the reader's newest `log` row is closed, carries the config hash, fresh sha and version, crate version and fwapg sha `lnk_stamp()` gives now with both dirty flags FALSE (a `FRESH_GIT_SHA` pin counts only where the installed `RemoteSha` confirms it), has a resolvable `link_sha` with no difference to the working tree on `READERS_PATHS`, and its downstream check would pass (asked with `on_fail = "warn"`, since the real one fails after the rewrite). Anything unknown refuses.
- **One hop:** a recompute writes no barrier rows, so a reader's readers read nothing that moved.
- **The line rule errs wide:** ADMS reads BBAR under it, but none of BBAR's rows lie downstream of ADMS. Nine pairs are linked only by rows the run group holds on the reader's own segments (KOTR's three on KOTL's), which the owner rule misses.
- **`lnk_fanout_judge()` refuses `.rc` files it was not asked for,** so every pool reader of `ALL_WSGS` must see the union; a reader whose recompute fails fails the run.
- **`--pretest-note` cannot record into a schema that does not exist yet** (pre-existing): create the scratch schema first.

## Status (2026-10-29, late night) — every build is named in an output vocabulary (#414)

**`inst/extdata/vocabulary.csv` names what an output is on four axes, and every `lnk_pipeline_run()` writes its tokens to `<schema>.log` (`token_cut`, `token_acc`, `token_grad`, `token_flow`).** `lnk_vocabulary_resolve(cfg, loaded)` derives each axis's spec from what the run reads and matches one live row; a config with none is refused before the log row opens, and `study_area_run.sh`'s local pre-flight asks once before spend. `default` is `cut-full-top acc-v2 grad-seg q-fwapg`, `default_tuned` the same with `q-wet-fill`, `bcfishpass` `cut-full-ssf-all acc-bcfp-2 grad-seg q-fwapg` (since #399; `acc-v1` / `acc-bcfp` before); `default_extrabreaks` / `default_rearbreaks` have no rows and refuse (operator). Mechanics: RUNBOOK §6b, "Output vocabulary". Write-up: `research/output_vocabulary.md`.

**Owed:** the next provincial run's pre-run gate (`R/` changed) and its builds are the first to carry tokens (older rows are NULL; a downstream tuning archive reads them). Variant schemas from `habitat_variants_build.R` carry no tokens of their own (follow-up drafted, not filed). #415 adds the minimal network's cut token.

**Facts not worth re-deriving:**
- **Access is its own axis because #326 cuts only where a modelled species' access changes.** Access gradients, `observation_*` lifts, `cfg$species`, presence, the code-held access-class map and `lnk_presence()`'s groups all move segments. A network is `cut` + `acc`.
- **The spec folds nothing a reader distinguishes.** Code-check rounds 1 and 2 each found folds (locale sort, `t`/`TRUE`, NA/"", upper-cased species, dropped class names, 15-digit doubles, duplicate keys hidden by row sorting); round 3 verified a 17-step enumeration (`planning/archive/2026-10-issue-414-output-vocabulary/review-enumeration.md`). A spurious new token is the accepted direction.
- **Data vintage gets no token:** observation records, the bcfishpass CSVs' rows, `observation_exclusions.csv` (operator: a correction list), FWA. Species pooling is validator-only. Whether the definite-barrier, control and habitat-classification files are present is in the cut spec; their rows are vintage.
- **The append-only test against `origin/main` runs only in a checkout** (`R CMD check` skips it; the `source-tests` job runs it, on a checkout with the whole history). The recompute is not checked against the build's tokens.
- **A code change in link or fresh that moves cuts needs a new token by hand**, and so does any change to `.lnk_vocabulary_canonical()` (it re-specs every `acc` row).

## Status (2026-10-29, night) — the recompute walks each barrier set once and builds arrays only where it reads them (#394)

**link pins fresh v0.47.0 (0.69.6 pinned 0.46.0 for the prefilter, #409), and `lnk_pipeline_access()` asks each walk only for what it reads.** The per-species views and `pscis` take `frs_network_features(result = "exists")` (fresh#281); `anthropogenic` + `dams`, `remediations` (with a crossings table) and the observation walk keep arrays. Species views whose rows `fwa_downstream()` could admit from the group are identical share one walk (`.lnk_walk_keys()`). The access step on SALR, CHWK, LFRA and SETN (access step only, the dispatcher's 2026-10-23 build) went from 3.9 / 21.5 / 89.5 / 347.3 s at the prefilter to 4.0 / 9.3 / 35.3 / 136.5 s (26.9 / 535.0 / 1,145.7 / 763.6 at fresh 0.44.0), every output digest identical; scratch models of ADMS and ELKR digest identical in every persisted table at each step. Mechanics: RUNBOOK §3, "How the walks run". Verdict: `research/recompute_cost.md`. Evidence: `data-raw/logs/recompute_access_394/` (its README indexes it).

**Owed:** launch the next provincial run with `--auto-install` if it uses a persistent worker: cloud hosts install fresh 0.47.0 at prep from the `Remotes:` pin, and a worker still on 0.46.0 fails the pre-flight until `--auto-install` installs it (`lnk_preflight_fresh()` asserts `frs_network_features(result)`; RUNBOOK §8d). The dispatcher (m1) is on 0.47.0. The pre-run gate (#372) must run again, since `R/lnk_pipeline_access.R` and fresh's `R/frs_network_features.R` both changed. The provincial recompute minutes at this release fill #377's runs row.

**Facts not worth re-deriving:**
- **The prefilter is most of the gain where the cost was the probe** (CHWK 25×, LFRA 13×, SALR 7×); SETN, output-bound, gains 2.2× from it, 1.2× more from existence walks and 2.1× more from one walk per set.
- **Repeated walks were 58 % of walk seconds** in CHWK, LFRA and SETN at the existence step (4 of 8 species walks; 57 % over the four groups, SALR included at 0). The key is md5 over `row(id, watershed_group_code, blue_line_key, downstream_route_measure, wscode_ltree, localcode_ltree)::text` in `C` order: `concat_ws()` skips a NULL (153 `fresh_default.barriers` rows have no `localcode_ltree`) and `||` drops the row. It assumes nothing the walks read changes during the group's access step, which is #374's readiness rule.
- **fresh's prefilter costs every walk a fixed overhead** (a group-scoped temp table per walk: 0.2 s in SALR, about 3 s in SETN), so small source walks got slower (SETN `pscis` 0.2 → 3.3 s). Not worth a change at these sizes.
- **`lnk_access()` names its scoped table `zz_lnk_streams_<aoi>`,** the name a live recompute of that group uses, so a measurement through it beside a live run drops the other's table. The measurement scripts take their own names. The table duplicates fresh's per-walk temp table since 0.45.0: #411.
- **The shared R library holds one fresh,** and `load_all()` refuses a fresh below the floor. To measure old against new fresh, install the new one alone into a scratch library (`R CMD INSTALL -l <lib>` from a checkout of the tag; pak also installs dependencies there, see #409's entry below) and run with `R_LIBS=<it>`, so variants interleave.

## Status (2026-10-29, late) — fresh v0.46.0: the recompute's downstream walks read only the features on the group's lines or downstream codes (#409)

**link pins fresh v0.46.0 (floor and `Remotes:`), which carries fresh#272's scoped downstream walk and fresh#242's group-matched connectivity passes; no link code changed, because link passes `aoi` on every downstream walk.** Measured on the dispatcher's 2026-10-23 build, each of five groups' whole recompute run alternately under both versions (each version's fastest run): CHWK 686 → 75 s, LSKE 580 → 178, LKEL 111 → 46, SALR 42 → 23 (77 % less over the four); SETN 1,424 → 804 (60 % less over all five). Recompute outputs digest identical in all five groups, and model-time outputs in the five table kinds compared for ADMS, NATR and ELKR. Record: `data-raw/logs/prefilter_409/` (its README); write-up `research/recompute_cost.md`, "Measured since fresh#272".

**Owed:** re-prep hosts with `--auto-install` before the next dispatch; the full pre-run gate at this pin before the next provincial run (the pin voids the 2026-10-29 record); the provincial recompute's minutes against 2026-10-23's (#377's runs row).

**Facts not worth re-deriving:**
- **The walks are no longer nearly all of a recompute:** under fresh 0.46.0 they are 41 % (SALR) to 83 % (SETN) of each version's fastest run in the five groups, against 66 to 96 % under 0.44.0. The natural walks, summed per group, gain 4.7× to 17× (SETN 2.2×), against #261's 6.3× to 24.6× server-side for the prefiltered walk alone.
- **Every PSCIS and dam walk got slower** (by 1.0 to 1.3 s in SALR, LKEL and CHWK, 2.0 to 2.4 in LSKE, 3.5 to 3.9 in SETN), and a group makes 5 to 11 walk calls. What costs it is not measured: fresh's own timing of its temp-table build is 0.07 to 0.7 s on a province-wide `fresh_default` with no other client active (fresh `data-raw/logs/network_features_272/`), less than the rise. Walking each barrier set once (#394) makes fewer calls.
- **Element order changed between versions in 9 per-species natural walks (CHWK's eight, SALR's CH)**, whose arrays link reduces to membership. fresh 0.45.0 breaks ties on the feature id; natural views hold co-located copies of a barrier persisted once per group (*superseded 2026-12-24, #658: until #479, 0.93.0*; counted on m4's 30-group copy, which holds neither CHWK nor SALR). No two anthropogenic features share a position on the dispatcher's 2026-10-23 build (502,233 rows, 241 groups), so `dam_dnstr_ind` cannot move there (`ties_*` in the record).
- **A scratch library for one arm must hold fresh alone:** `pak::pkg_install(lib = )` also puts the dependencies it resolves there (25 here, RPostgres, DBI and sf among them; sf and s2 newer than the shared copies), so an `R_LIBS` arm would differ in more than fresh.
- **`rerun.R` refuses on company only at its start:** it refuses on any other lock in `fresh_default` or more than one other active client, and does not refuse again (it samples clients at its end only to stamp them; SETN's first 0.46.0 run had another by then). Autovacuum's lock on `streams_access`, set off by the runs' own rewrites, refused one run, and a session running walks back to back left a gap of seconds that the driver started into, so the driver waits for five minutes of continuous quiet (`rerun_all.sh`, `QUIET_S`).
- **`lnk_access()` still builds its own scoped streams table** (CREATE, four indexes, ANALYZE), now redundant beside fresh's: #411. Its step, which also holds the merge `UPDATE`, is 2.7 to 7.7 s per group under 0.46.0.

## Status (2026-10-29) — a scoped pre-run gate before every provincial run (#372)

**`data-raw/pretest_run.sh --config=<c> --schema=<s>` models the groups at the extreme of each input the code changed since the last run drives, and `study_area_run.sh`'s pre-flight refuses a run no passing record clears** (`<schema>.log_pretest`, read by `data-raw/pretest_check.R`). Changed files (link `R/`, `inst/extdata/`, `DESCRIPTION`, the run's data-raw entry points; fresh `R/` and `inst/extdata/` between the pins) map to inputs in `data-raw/pretest_inputs.csv`, one query each in `data-raw/pretest/`. An unmapped changed file refuses. Bound: 3× the group's newest finished minutes, floor 5 min, with a wall-clock kill and a statement bound under it. `--pretest-note="<why>"` runs without a record and writes an `override` row. Mechanics: RUNBOOK §8d, "The pre-run gate". Evidence: `data-raw/logs/pretest_372/` (its README indexes it).

**Owed:** the gate passed at the branch head (`20209b79`, 2026-10-29, `fresh_default.log_pretest`); its record holds after the merge only while nothing on the modelling path lands on main first. Before the next provincial run (#377's runs row), run `pretest_check.R` through `study_area_run.sh --preflight-only`, and re-run the gate if it refuses.

**Facts not worth re-deriving:**
- **The walk's cost input is `conn_max`,** the longest 1400/1450 connector run per waterbody on main flow plus on a side line (fresh `frs_near_river()`'s prefilter). Per group on FWA lines: QUES 63.3 km, TAKL 32.3, CHIR 25.0. **No input picks KTSU** (119th of 143 on dams, lower elsewhere); OKAN is first on dams.
- **A record is valid while nothing on the modelling path changed since the SHA it modelled.** That is checked by diffing the record's SHA to HEAD against the map, and by comparing the fresh pin at both. It is also void if the gate's own scripts changed since it ran, and on a dirty checkout. So a version bump or a CITATION commit keeps it, and an `R/` edit voids it.
- **`none` rows are checked against the call graph,** not trusted. `pretest_reach()` walks codetools globals plus `pkg::`/`pkg:::`/`getFromNamespace()` read from the parse; deparsed text wrapped two of link's four fresh calls across lines. Entry points are read from `wsg_run_one.R`. fresh's graph is walked at the range's fresh tag from a temporary worktree. link reaches 40 `R/` files and 18 fresh files (the same at v0.42.0, v0.44.0 and v0.46.0; #409).
- **The bound is a time, so the gate refuses beside any other active client session** (`--allow-busy` records it) and samples load per group. On 2026-10-28 TAKL (near-river walk) and SAJR were killed at their bounds while another session ran six modelling workers. SAJR had modelled in 0.8 min alone an hour before. The six that finished ran at 36 to 68 % of their 0.68.0 minutes; on a quiet database all eight passed at 36 to 75 % (TAKL 2.4 min, SAJR 0.9).
- **Five code-check rounds,** two of them finding a defect inside the previous fix. The mechanism: every check read a stand-in (a SHA, a pin, a hand list, the rulebook at HEAD) and filtered a missing one out rather than refusing. They ended on an enumeration of every such place (`planning/archive/2026-10-issue-372-pretest-gate/review-round5.md`).
- **Not covered, by design:** correctness and parity, the recompute and the consolidate (named `unexercised`), access cost across groups (scratch `barriers` hold only the picks), dependencies other than fresh, and inputs per config (under `bcfishpass` no rule asks for the walk).

## Status (2026-10-28, night) — a variant's groups run in parallel (#406)

**`habitat_variants_build.R --jobs=N` (1 to 16, default 1) runs a variant's groups on a PSOCK cluster**, each worker with its own connection, longest groups first. Variants still run one after another, and only the build process writes `built.csv` and `variant_timing.csv`. Measured on #331's nine groups on m4 from #404's surviving base (`score404_*`): `--jobs=4` takes `bt_rear_wet_p10`'s pass from 6.23 to 2.10 min and the `default` pass from 8.06 to 3.02, with 45 of 45 digests identical across widths 1, 2, 4 and 8. On #331's 12-rung ladder that saves about 55 of 83 min. Use `--jobs=4`. Record: `data-raw/logs/variants_parallel_406/` (its README).

**Facts not worth re-deriving:**
- **Past four jobs the database stops paying, as #374 found for the recompute.** Eight jobs buy 10 to 13 % over four for 22 to 36 % more summed step minutes. Classify and connect contend (30 to 41 % more summed minutes at four jobs, 48 to 89 % at eight), and persist does not.
- **`variant_timing.csv` has a `jobs` column and one `pass_wall` row per variant** (first dispatch to last return, discharge join included). Read a width's speed from `pass_wall`, never from summed steps, which grow with contention.
- **A build at `--jobs` above 1 that ends other than "build … done" or "variant … failed in …" leaves workers and their Postgres backends writing groups after it exits**, and records none of that variant's groups. The log's `variants: workers <R pid>:<backend pid>` line names what to stop: kill those R pids and `pg_terminate_backend()` those backends before relaunching. `pkill -f workRSOCK` also kills other sessions' workers.
- **`clusterApplyLB()` returns `NULL`, not a list, for no tasks**, so a variant with no groups in `--wsgs` takes the serial branch.
- **Postgres's `could not truncate file … Input/output error` is the data directory's Docker Desktop bind mount**, logged ten times since 2026-10-21 during serial runs too; the drop completes.

## Status (2026-10-28, late) — where a threshold variant's pass spends its time (#404)

**A variant's pass is 0.3 to 1.0 min per group on m4, and the two verification digests are 0.4 % of it.** `data-raw/habitat_variants_build.R` now times each of a pass's seven steps into `<out>/variant_timing.csv` (always on), with the discharge join, `lnk_persist_init()` and the base run's model and recompute per group as rows outside the total; `data-raw/logs/variant_cost_404/analyze.R` splits them. Measured on `bt_rear_wet_p10` over #331's nine groups (fresh 0.44.0, link `45b12b2e`, serial): classify 36.5 %, connect 30.9 %, persist 30.3 %, the access copy with `ANALYZE` 1.6 %, gate 0.3 %, the digests 0.4 %; model 67.7 / verification 0.4 / write 31.9. The `default` pass a variants run makes first (all species, four steps) is 6.8 min over the nine, half classify and half connect. The change named for #377's iteration-speed list is running a variant's groups in parallel (5.6 min to 1.6 at four jobs, about 53 min on #331's 12-rung ladder); nothing was made faster. Record: `data-raw/logs/variant_cost_404/` (its README). Classify and connect minutes per group are on fresh#275.

**Facts not worth re-deriving:**
- **The base is the cost of a tuning iteration, and it is not classify or connect.** The 17-group base modelled in 67.1 min (1.7 to 7.0 per group) and recomputed the nine focal groups in 2.4; one variant's pass over the nine is 8 % of the base model, and its classify-plus-connect 9 % of the base's model time on those groups. What a variant does not re-run (prepare, breaks, barriers, persisting every species) is the rest.
- **Classify and connect scale with segment count** (25,044 to 46,004 here), the all-species pass about twice the one-species pass per segment; persist rises more slowly from a floor of about 0.1 min. A pass's seven steps sum to its printed "done in" minutes within the log's 0.1 min rounding, which `analyze.R` asserts.
- **A variant pass re-run is reproducible:** REVL's pre-flight and the full pass gave the same habitat digests for `default` and the variant.
- **The variants build stopped at load on `main` since #364 (`1ae0c34f`), every `--step`, with `--base=default`:** `write_thresholds()` quoted `species_code` and the edge-type columns by name, and #364's text column `rear_river_measure` (`"model"`) failed its byte-for-byte self-check against the committed `default`, which runs before the step branch. It quotes every column holding a non-numeric value now and reproduces `default`, `bcfishpass` and `default_tuned` exactly.
- **Against #331's 2026-10-15 log on m1** the same variant took 9.8 min over the nine groups (5.6 here) and the base 42.7 (67.1 here); #326 and #396 cut `default`'s segments two- to three-fold since, which is the axis the variant steps scale on, so the comparison says only that the variant pass has not grown.
- **Another process loaded m4 through the variant builds** (1-minute load 2.1 to 6.3 at pass starts); each timing row carries it. UBTN's connect runs 2.4 to 3× its size peers in both passes (at loads 6.3 and 4.4), so that is the group, not the load.
- **m4 had fresh 0.43.0 against the v0.44.0 pin**, and `load_all()` refuses it; installed from the tag (`RemoteSha 22034c1a` equals `git rev-parse v0.44.0^{commit}`).
- **Owed:** the parallel-over-groups change itself (#406, on #377's list), and fresh#275's own province-wide record, which should describe the same calls.

## Status (2026-10-28) — `default` breaks streams at each species' top observation per line (#396)

**`pipeline: observation_breaks: top_per_species` is `default`'s, and `all` (every observation, what bcfishpass does) is the value when absent, which the `bcfishpass` bundle keeps.** `.lnk_pipeline_break_obs()` builds `observations_breaks` from each species' farthest-upstream record per `blue_line_key`; the key is checked at manifest load. Measured on five groups built both ways on m4: segments fall 0.7 to 3.6 %, minutes do not move beyond noise, and the bias in segment length at fish sites closes (UPCE FISS fish / no-fish median segment 98 / 195 m before, 411 / 385 m after). Mechanics: RUNBOOK §2c. Record: `research/observation_breaks.md`. Evidence: `data-raw/logs/observation_breaks_396/` (its README indexes it).

**Owed:** every persisted `default` group re-segments again at the next provincial run, stacked on #326's owed re-model; `fresh` does not. Known-vs-suspected fish (code 2 against 1) is #398 to #403: CT aliases (#398), each species' boundary at its highest record (#399, done), what counts as known (#400), every group's records (#401), presence checked against the records (#402), and the rollup (#403).

**Facts not worth re-deriving:**
- **Until #399, a species' own top break never changed its own code 2.** The walk counted a same-line record upstream of a segment when `m >= start - 1`, so the segment starting at the top still reads 2; a species turns to 1 at the first cut more than 1 m above its raw top. A kept top matters as the place species recorded only below it turn. The issue chose the tops on the opposite premise.
- **The near-exact set is smaller:** per species, the lowest record of any species more than 1 m above its raw top keeps nearly every turn where `all` puts it, at 3 to 31 % of positions against 17 to 59 % for the tops (`exact_set.csv`). Not built, and dropped (operator, 2026-10-28): it only reproduced where `all` turned, which until #399 was not at the fish either, and the tops are the breaks #399 needs to put each boundary at its highest record.
- **Superseded 2026-10-31 (#401): code 2 counts every group's records** (`default`; `bcfishpass` gated by an own-group record, as bcfishpass). What this said then: code 2 read only the group's own records (`<schema>.observations`, filtered to the group), so a main stem read 1 up to its group boundary with the species recorded just upstream; lifts read `observations_province` since #349. The recompute still computes no new 2 (`observations = NULL`).
- **`include_equivalents = FALSE` on the observation walk counts a same-line record by measure only at `m >= start + 1`** (fwapg `fwa_upstream`, fresh's hard-coded 1 m tolerance), so with a break at each species' top the boundary normally lands on the record (RUNBOOK §2c has what keeps 2 above it): a link-side argument, no fresh change (#399).
- **A segment's codes depend only on its start, and both walk tests are monotone in it** (the same-line measure test counts records at `m >= start + 1` since #399, `start - 1` before; the code clauses are constant within an FWA feature; barriers downstream at `b <= start + 1`; segments never span a confluence). So a piece's access can only rise where its segment now starts lower and only fall where it starts higher. `pre_post_diff.R` checks that on every piece (`n_violation` 0 in all five groups); 1 → 2 was 6.1 km in 11 group-species, all at species' tops.
- **Removing an observation break can move a start up.** Observations are the first break source and a later one cuts only more than 1 m from the current ends, so a removed observation cut releases a later break within 1 m of it: 2 → 1 or open → blocked become possible near it (none occurred in the five groups).
- **`bcfishpass` unchanged:** BULK and PARS have the same segment counts, the same census of break classes and every parity value of #326 round 2.
- **The validator scores the same records** (`n_obs`, `n_unattached`, `n_accessible` identical); it already fell back to the segment holding a point.
- **BULK's `default` model stalled once in fresh's near-river walk** (44.6 min, cancelled; the retry took 5.1 min), the OKAN shape again. ELKR's first BEFORE build took 6.67 min and did not reproduce (3.92 on a repeat in reverse order, AFTER 3.80); its cause is not known.
- **FISS absence snapshots cover COTR, LNTH, PINE, UNTH and UPCE only** (`LNK_KNOWLEDGE_DIR`), so a bias measurement needs one of those groups.

## Status (2026-10-27, night) — hosts are packed on measured minutes, and host speeds are learned from each run's legs (#259, folding in #163)

**Measured minutes stay the packing weight, now scored out of sample.** Fitted on 2026-10-17 and scored on 2026-10-23's buckets, with KTSU's and OKAN's stalls left out, minutes put each leg's share of the mean leg within 3.6 points, and FWA segments 28.9 (16.4 against 28.5 as logged). `study_area_buckets.R` now reads host speeds from a learned state (`data-raw/logs/host_speeds.tsv`), behind `--host-speeds` and ahead of equal. It keys them by `--host-names` aliases, with every cloud host one `cloud` class, normalizes measured minutes by the host that measured them, and writes `--plan-out` (one row per group). After a run, `data-raw/host_speeds_calibrate.R` turns that plan and the run's `phases.tsv` into one damped, clamped update with an append-only history; the run's summary prints the command. Mechanics: RUNBOOK §8d, "Learned host speeds". Verdict: `research/study_area_run.md`, "How hosts are packed". Evidence: `data-raw/logs/packing_259/` (its README indexes it).

**Facts not worth re-deriving:**
- **The 12 to 20 % every leg ran over the minutes estimate on 2026-10-23 is drift, not host speed.** The same groups on the same class took 13 to 16 % longer than on 2026-10-17, summed per class (m1 1.130, cloud 1.159). So each correction is divided by the run's pooled one, and the run-wide ratio goes in the history.
- **A host packed on minutes it measured itself predicts its own leg whatever its speed.** Only groups that move host carry evidence, and 10 of 239 moved between the two runs, so the state is seeded equal (m1 1, cloud 1). A simulation (`test-study_area_packing.R`) shows whole-leg calibration converging on a true 0.7 ratio and #163's per-group means running away from it (0.13 to 0.15).
- **A run is calibrated only if it packs on `--minutes-schema` with `--host-names` and keeps the packer's `--plan-out`.** The calibrator refuses a segment-weighted plan and a plan no run host matches by its groups (`<TS>_run_wsgs.tsv`), and leaves out a leg holding a group measured by a host the state does not know.
- **At 0.3 damping only the 2× upper clamp can bind;** 0.7 × old + 0.3 × a positive observation never falls below 0.5 × old.
- **Names reach a committed file,** so both scripts refuse `@`, `:`, `/`, a dot or an address. A worker is learned only under an alias passed in `--host-names`: the calibrator never learns a driver role key (`dispatcher`, `workerN`, `jobN`), and until then the worker takes the median. Each leg is re-projected at the stored factor, from weights re-normalized at the calibrating state (the plan carries each group's raw minutes and who measured them), so the speed and state a run was packed at decide only which groups a host got, never what is learned.
- **Owed:** at the next provincial run (#377's runs row), pack with `--minutes-schema`, `--host-names`, `--minutes-exclude=KTSU,OKAN` (their newest minutes are the 2026-10-23 stall and a post-run re-model) and `--plan-out`, run the calibrator, and re-run `packing_259/fit.R` on post-#326 minutes. #163's three-run acceptance is measured over the runs that follow. fresh#272's release changes the dispatcher's speed; the damping absorbs it.

## Status (2026-10-27, late) — a group's recompute cost is the walk's province-wide probe (#261)

**#261's hypothesis is refuted: recompute cost does not track the barriers downstream of a group** (Spearman −0.08 over 240 groups). Each `fresh::frs_network_features()` walk drives from every feature in the province (7.24 M rows for CH) and probes the group's segments once per feature through its wscode GiST. That probe costs 10.3 µs per feature in CHWK against 1.8 in SALR, so CHWK's CH walk costs 4.1× SALR's, and CHWK's eight natural views hold 4.5× the rows of SALR's two: 18×. A per-group walk timing predicts the 2026-10-23 recompute minutes at Spearman 0.982, against 0.993 between two runs. No link code changed. Verdict: `research/recompute_cost.md`. Evidence: `data-raw/logs/recompute_cost_261/` (its README indexes it).

**Facts not worth re-deriving:**
- **The walks are the job:** CHWK re-run 617.6 s with walks 589.4 s; SALR 46.3 s with walks 28.2 s. Gate and mapping code are under 16 s in both. Both re-runs (from a worktree at `1d00c04c`) digest identical.
- **A prefiltered walk returns the same features:** cutting the feature side to the group's blue lines and the ancestor-or-equal codes of its segments (index lookups, `= ANY (ARRAY(...))`; `IN (SELECT ...)` still reads the whole table). 32 of 32 walks matched; a group's walks ran 3.6× to 24.6× faster in total in eight groups, 1.2× in SETN. Estimated 36 to 51 % of the recompute's summed work; CHWK is 1.9 % of it. Raised as fresh#272, built from the group's own segments, not its outlet.
- **SETN is output-bound** (4.83 M pairs, a 526 MiB sort spill) and gains 1.2×. link keeps only `has_barriers_<sp>_dnstr` from the natural arrays, so an existence test would remove that; not measured.
- **The walk's `ORDER BY` ties for co-located features**, so their array order follows the plan. link reads only the anthropogenic array's first element (`dam_dnstr_ind`), which matched in all nine groups tried.
- **CHWK and LFRA hold coastal codes (`970.…`) beside the Fraser main stem**, so a group's code range is not a cost predictor (SETN's is narrow, and under the same load its walks cost about what CHWK's do).
- **Owed:** re-run `predictors.R` / `correlations.R` on the next provincial build, and on fresh#272's release.

## Status (2026-10-27) — streams break only where a present species' access changes (#326)

**Both configs now break streams where bcfishpass does.** `.lnk_pipeline_prep_minimal()` builds each present species' barrier set after its lifts and reduces it to the downstream-most position per flow path, per species, never on the union. Only those positions and the independent falls, user-definite and subsurface sources break the network. The `bcfishpass` config takes bcfishpass's order-1 rearing exception (`rear_stream_order_bypass = yes` for BT, CH, CO, ST and WCT) through fresh 0.43.0's `frs_order_child(channel_width_max =, gradient_max =)`. `lnk_barriers_unify()` now persists every staged barrier row, including one `FWA_LocateAlong()` cannot place (`.lnk_sql_locate()`). Mechanics: RUNBOOK §2. Record: `research/bcfp_segmentation_parity.md`, "Measured since #326". Evidence: `data-raw/logs/segmentation_326/` (its README indexes it).

**Owed: every persisted group re-segments, in both `fresh` and `fresh_default`, all 241, then the recompute.** That is the next provincial run (#377's runs row) at this release. Until it runs, groups in one schema sit on different segmentations, and the PARS vignette's cross-config `id_segment` join is invalid (its guard refuses; #390).

**Facts not worth re-deriving:**
- **Measured on m4 (dev schemas only).** On the `bcfishpass` config, the 11 cross-section groups hold 0.9995 to 1.006 times bcfishpass's segments (FINA exactly equal). There are 454 link-only breaks, every one with a named source (falls, observations, crossings, endpoints), against 68,118 in PCEA alone before. Parity is 120 of 122, with only BULK SK (parked) over. `default` segments drop 2.1 to 2.7-fold (PCEA 106,079 → 39,566).
- **The segmentation movement in BT habitat is gone.** Rearing differs by at most 1.2 km a side in PCEA, FINA and LKEL. PARS keeps 8.1 km of bcfishpass-only rearing on order-1 lines that `frs_order_child()`'s direct-child test (`stream_order = stream_order_max`, fresh#158) leaves out. Before #326 it was −24.8 km. Link-only BT spawning (FINA 4.6, PCEA 1.8, PARS 5.5 km) is fresh's `>=` against bcfishpass's `>` at exactly 2.0 m, kept: widths sit at two decimals, so a bundle minimum 0.005 above bcfishpass's would reproduce `>` with no fresh change, and the operator chose the unchanged thresholds over a nudged value (2026-10-27; `research/bcfp_segmentation_parity.md`).
- **`FWA_LocateAlong()` returns no row for a measure in FWA's millimetre gap between segments.** It tests rounded measures, and the next segment starts fractions of a mm after the last ends. Called in a SELECT list, that drops the row, and unify was losing 4 to 31 barrier rows per group. The reduction had kept those positions, so the barriers above them went unbroken: 11 of 18 BT cases in round 1. Locate through `.lnk_sql_locate()`, which falls back to the nearest segment on the line and refuses a bare column name (an unqualified name bound to the fallback's own table and gave every row one point).
- **What is left of "accessible segment holding a barrier":** 27 segment-species on 13 positions, each 1.07 to 1.43 m from its nearest break. That is #349's metre-rounded family (fresh#258), not #326.
- **Both named residuals count 0:** a position pruned only by an out-of-AOI barrier (PCEA, LFRA), and a lift held by another group and not this one (11 groups; m4 holds 12 groups' overrides, so the province-wide count waits).
- **The CH / CO / ST / WCT waterbody and edge filter on the order-1 exception is not applied** (fresh 0.43.0's docs list its three forms). It would turn away at most 2.7 km per species per group (BULK CH), and 0 km in LFRA and KOTR.
- **`default`'s recompute stops on the Peace dams in m4's dev schemas** (PCEA, FINA, PARS: Peace Canyon and Site C are in UPCE, which neither schema holds). That is the post-condition, after the work commits.
- **The habitat gate is one-way, so a stale downstream group needs a re-model, not a recompute.** ELKR read pre-#127 LARL rows (a gradient barrier on the Pend Oreille with no overrides) and lost 31 % of BT and WCT habitat. Re-modelling LARL and then ELKR restored it.

## Status (2026-10-26, late) — each group is recomputed while the legs run, once what it reads has landed (#374)

**`study_area_run.sh` now recomputes a group as soon as it and every group whose barrier rows its walk reads have landed on the dispatcher** (`data-raw/study_area_recompute.sh`, `recompute_scheduler`), not after the last leg and consolidate. `--recompute-at-end` keeps the old order. The dependency set is `recompute_deps.R`'s **line** rule (FWA only, ~80 s, during spin and prep, a dispatch gate), and `recompute_audit.R` fails a run in which any group started before a group it reads had landed (exit 1), or in which it cannot prove one did not (exit 2). Replayed on 2026-10-23 without its stalls, the recompute ends 36.7 min sooner at `-j8`, with its load on the dispatcher counted. On the dispatcher and the worker, ten groups built early and at the end match row for row. Mechanics: RUNBOOK §8d, "A group is recomputed once what it reads has landed". Evidence: `data-raw/logs/recompute_early_374/` (its README indexes it).

**Facts not worth re-deriving:**
- **The outlet closure is not what a recompute reads.** A watershed group is not one drainage (coastal groups hold many rivers, inland groups hold tributaries entering another group's main stem), so `frs_wsg_drainage()` misses readers in 150 of 241 groups. Gradient barriers are found along the whole of every line a group touches and persisted under its code (1,224 positions co-held, up to 13 groups), so a group owning no segment of a path can hold a row on it. *Superseded 2026-12-24 (#658): since #479 (0.93.0) one group holds each gradient position, the owner of its segment or, where that group would never hold it, another that scans the line (RUNBOOK §5).* The line rule (every group touching a line whose code is an ancestor of, or equal to, one of the group's) is complete by construction: median 9 readers per group.
- **FWA's `999…` codes** (unassigned, construction lines) make every group an ancestor of every other; leave them out. No persisted segment carries one.
- **A full-width recompute about doubles the dispatcher's modelling** (1.20x at `-j4`, 1.99x at `-j8`; the database saturates past about four jobs), and full width is still best: the pool is throughput-bound.
- **`CREATE OR REPLACE VIEW` takes an AccessExclusiveLock even when nothing changes.** `lnk_persist_init()` replaced `streams_habitat_long_vw`, which every recompute reads, once per dispatcher group; it now replaces it only when the definition key in the view's comment changes.
- **A recompute over only the line rule's groups digests identical to one over every group** (TOOD, NATR); over only the outlet closure, 2 segments differ in each: #361's two segments.
- **`LNK_LOG=0` is refused in early mode:** the audit reads each job's `log_recompute` row. `recompute_sweep.sh` and `recompute_parity.sh` set it; unset it before a run.
- **The scheduler checks for the final set every second, not every poll:** at a 30 s poll a small run's last groups waited 27 s, and early lost to `--recompute-at-end`.
- **A kept host's recovery recomputes the groups that read it** (the `wsg` of `<TS>_recompute_deps.tsv` rows whose `dep` is kept), not "those upstream of it".
- **Owed:** the provincial run's recompute tail and critical path (#377's runs row), against the replay's 60.6 min tail. Copies of one barrier held by several groups can disagree under group-filtered controls (2 rows today); a draft issue asks whether to fix it, which would let the narrower owner rule save ~11 more minutes. *Superseded 2026-12-24 (#658): #479 (0.93.0) applies controls by position and holds each gradient position once; the scheduler's move to the owner rule is what is still open.*

## Status (2026-10-26) — the recompute's per-job `load_all()` measured and kept (#260)

**The recompute job's prologue (R start, `load_all()`, connect, config, overrides) is at most 4.3 % of the 2026-10-23 pool's span, so the `LNK_LOAD` contract (12 `data-raw/` scripts) stays.** On the bench it is 1.63 s beside seven CPU-bound R loops (0.81 min of 110.3), and `library(link)` would save about 0.78 s per job. In the run, a slot sat a median 9.7 s between one job's end and the next job's start (4.7 min of the span), and the bench explains about 3 s of that. `wsg_recompute_one.R` now prints each job's prologue at `t0`, so the next provincial run measures it in place. #377's next item is #374. Evidence: `data-raw/logs/loadall_260/`.

**Facts not worth re-deriving:**
- **A recompute job's logged minutes leave its prologue out:** `t0` and `log_recompute.date_start` are set after the load, connect, config and overrides (`wsg_recompute_one.R:62`). The pool's span minus its summed work over the slots (5.7 min at `-j8`) is everything outside `[date_start, date_end]`: 4.7 min of slot gaps and 1.0 min of tail (`gaps.sql`).
- **The 2026-10-23 run has no `_phases.tsv`** (that began with #375); its 110 min recompute is first start to last end in `fresh_default.log_recompute` (`data-raw/logs/loadall_260/span.sql`).

## Status (2026-10-24, late night) — persistent workers beside the dispatcher and the cloud hosts (#376)

**`study_area_run.sh --workers=<ssh target>,...` adds hosts the driver neither spins nor burns**, keyed `worker1..N`, their `--focal=` lists after the dispatcher's and before the cyphers'. Each must answer over ssh and hold its own database (`system_identifier`), and its schema must hold no rows for its bucket, before any spend. `data-raw/worker_prep.sh` (piped over ssh) resets a clone the driver owns (`~/Projects/repo/link_worker`); the leg runs link by load_all from it. After its leg a worker is accounted, consolidated and released, and its partial groups are dropped from its persist tables (log rows kept). **Every remote status is now read from what the remote shell prints, for cyphers too** (`data-raw/study_area_remote.sh`, `consolidate_remote()`), because Tailscale SSH to macOS exits 0 whatever ran. Mechanics: RUNBOOK §8d, "Persistent workers" and "A remote status is what the remote shell prints".

**Facts not worth re-deriving:**
- **Consolidate could delete a source it had not copied.** On an ssh that exits 0 regardless, a per-table COPY that died part-way loaded its partial file, and while the bucket's total still rose, step 5 deleted the source. Now each remote call reads a stderr trailer, and a persist table's `COPY n` must equal the lines sent.
- **A `~/.Renviron` pin beats any export over ssh** (measured: a user Renviron line wins over the environment, and a cwd `.Renviron` replaces `~/.Renviron`). So worker prep refuses a `FRESH_GIT_SHA` that is not the installed fresh's `RemoteSha` and a `LINK_GIT_SHA` that is not the clone's HEAD. Under load_all link's sha comes from the clone's git.
- **The CY_* maps keyed by any remote host are HOST_*** (`HOST_BUCKET`, `HOST_HOLD`, …); `CY_IP`, `CY_BURNED`, `CY_WS_ARR` stay cypher-only. `HOST_ARR` is workers then cyphers; `HOST_KIND` says which; `HOST_SSH` is each host's ssh target (`cypher@<ip>` for a cloud host).
- **A timing-bound legs test** ("a burn mid-run lists no host that is still modelling") gives a host's consolidate 3 s; it failed twice in seven runs under load, never idle. Pre-existing.
- **Run on a real worker, 2026-10-25** (`data-raw/logs/worker_376/`, its README indexes three runs): A models, consolidates, releases and recomputes six groups on the dispatcher and the worker, exit 0, both verifiers pass; B stalls a worker group under a 2 min bound, the group is named and the worker released, exit 1; C SIGKILLs the worker's loop mid-group, its ssh reports 0, the missing end marker holds the worker and lists it kept, exit 1.
- **A worker's fresh and primitives are brought current by hand, once:** `--auto-install` for fresh, and `snapshot_bcfp.sh` under `bash -lc` (a non-interactive ssh PATH on macOS lacks `psql`, `ogr2ogr` and `bcdata`). RUNBOOK §8d.
- **Another session's database load stalled the dispatcher again** in Runs B and C (`frs_near_river_walk` past 30 min where it takes under 2), with the worker unaffected.
- **Owed:** acceptance 2 (a provincial run with a worker, longest leg within 10 % of its packing estimate; #377's runs row), and the worker's `--host-speeds` value from it. Whether a dropped ssh session (not a killed loop) ends the worker's loop is unmeasured.

## Status (2026-10-24, night) — each cloud host is consolidated and burned when its own leg ends (#369)

**`study_area_run.sh` finishes each cypher as its leg ends** (`data-raw/study_area_legs.sh`: `legs_wait` over `wait -n -p`, then account, consolidate that one source, release, burn), while the other legs keep modelling. The dispatcher's persist is initialised and backed up once before any leg (the dump runs through spin and prep). The driver needs bash ≥ 5.1. Mechanics: RUNBOOK §8d, "Each cloud host is consolidated when its own leg ends". Evidence: `data-raw/logs/consolidate_on_finish_369/` (its README indexes three runs).

**Facts not worth re-deriving:**
- **Three small runs on real droplets.** A: both cyphers burned 12.8 and 6.5 min before the dispatcher's leg ended, consolidate tail 0.0 min. B: a refused host (seeded `dest_log_newer`) was kept with its burn command and burned by hand. C: A again at the final code, and both verifiers pass. Copies of 1 and 5 groups slowed no overlapping dispatcher group (median 1.11× their 2026-10-23 minutes, against 1.19× for the rest).
- **No-op DDL locks.** `CREATE INDEX IF NOT EXISTS` and `ALTER TABLE … ADD COLUMN IF NOT EXISTS` take their table lock before finding the work done, so each group's `lnk_persist_init()` waited behind a running consolidate `COPY`. The `ALTER` also waits behind `pg_dump`. Existing indexes and columns are now read from the catalog first. A live test holds the locks and proves the second init does not wait.
- **`wait -n -p` returns an already-returned job again (bash 5.3), and unsets its variable when it reports none (127).** So the loop removes each pid once returned and reads `${who:-}`.
- **A dispatcher run from a git worktree logged `link_sha` NULL until now.** `.lnk_read_git_head()` read the branch ref beside the worktree's own HEAD, not in the common dir or `packed-refs`. Measured on Run A's 12 dispatcher rows; any earlier dispatcher run from a worktree would carry the same NULL.
- **The launcher's own stdout is outside the driver's redaction** (`<TS>_*` only). Redact a copied `run.log` before committing it.
- **Another session's database load still stalls single groups.** Run C's EUCH took 21.9 min against 1.09 while a four-worker query from another session ran on the same database. That is the 2026-10-23 OKAN shape, and not a cost of the copies.
- **Owed:** the provincial-scale measurement. At the next `default` run: idle cloud minutes per host, consolidate rows inside the model window, and the overlapping groups' minutes against 2026-10-23. It fills #377's runs row.

## Status (2026-10-24, late) — a run records each phase's start and end per host (#375)

**`study_area_run.sh` writes `<TS>_phases.tsv`** (`data-raw/study_area_phases.sh`): one row per phase per host as it ends (`run_uid phase host start_utc end_utc minutes groups status`). The phases are prep, refresh, model, account, consolidate, burn, coverage, views, recompute and compare. A phase that did not run gets a `skipped` row with blank times. The summary prints the table, the critical path (first start to last end) and the longest model leg. `--recompute-only` writes its own file under the run's uid. Mechanics: RUNBOOK §8d, "Where a run's time went". Evidence: `data-raw/logs/phases_375/`.

**Facts not worth re-deriving:**
- **Each model and prep leg writes its own row** from an outer `( … ) >> <leg log> 2>&1 &` wrapper and re-raises its exit status, which `host_wait` reads. The legs are waited on in turn, so a wait's return is not a leg's end. Wrapping code like this changes the context it runs in, and review found two cases: errexit is off on the left of `|| mrc=$?` (so the local leg's `cd` needs `|| exit 1`), and a wrapper left on the driver's stdout holds a `| tee` open for the whole leg.
- **Rows overlap; never sum them.** The run-wide `prep` holds refresh and every cypher's prep. A killed driver closes the open phase `failed` from the EXIT trap, and a leg that outlives it writes a later row with the same start, which wins. `pkill -f study_area_run` reaches the wrappers too.
- **`burn_cyphers` returns its caller's `$?`, not its own result,** so the burn row reads `CY_BURNED` / `HOST_HOLD` instead.
- **Owed:** acceptance criterion 2. The next provincial run's `phases.tsv` gets committed with its evidence, and it fills #377's runs row. That run is also the first to exercise the cypher wrappers, and a structural test pins them until then.

## Status (2026-10-24) — a runaway modelling statement fails its own group (#371)

**`study_area_run.sh --statement-timeout=<minutes>` (default 30) bounds every modelling statement** through `PGOPTIONS='-c statement_timeout=<N>min'` on both legs, with `LNK_STATEMENT_TIMEOUT_MIN` beside it, and `wsg_run_one.R` refuses a connection whose bound differs. A cancelled statement is named on a `TIMEOUT` line and under `statement bound hit:` in the INCOMPLETE summary, and the printed re-model carries the run's bound. The recompute keeps its own 10 min `SET`. Mechanics: RUNBOOK §8d, "A runaway statement fails its group". Evidence: `data-raw/logs/statement_timeout_371/`.

**Facts not worth re-deriving:**
- **fresh's bare `dbExecute` leaves the SQL out of a cancel's error.** A calling handler finds it in DBI's frames (`statement`), and `dbWithTransaction()` re-throws without them, so `.lnk_timeout_statement()` reads `.lnk_db_execute()`'s `Statement:` first.
- **`SHOW statement_timeout` normalises the unit (60min reads `1h`),** so compare `pg_settings.setting` in ms, and accept only a value with its unit: Postgres reads a bare `30` as 30 ms.
- **Parse host logs with `LC_ALL=C` and never fatally:** macOS `sed` aborts on a byte cut mid-glyph in a UTF-8 locale, and under the driver's `set -e` that ended the report.
- **Owed:** acceptance criterion 2 (a full run at the default bound with no group timing out) waits for the next provincial `default` run.
- **Provincial run speed is tracked on #377,** one change at a time: an ordered checklist, a measured line per item and a row per run. Every speed issue carries the `speed` label (`gh issue list --label speed`). Shipped as v0.68.2; the next item is #375, the driver recording each phase's times, which every later measurement reads. A machine-specific host plan stays in the private infrastructure repo, not here.

## Status (2026-10-23, late) — `fresh_default` rebuilt at 0.68.0; a drainage component can be split across hosts (#361)

**run_uid `20261023_074321-24d85e8c` built all 241 `default` groups into `fresh_default` on m1 and three cloud hosts at link `1d00c04c` (0.68.0) on fresh `e9793047` (0.42.0), with `--refresh-primitives` and `--recompute-jobs=8`; the 2026-10-17 build is kept as `fresh_default_20261017`.** Both verifiers pass at `expected_n=241`. The split test modelled the Peace's 26 groups on two hosts in the worst order and found nothing the order can reach that differs from the one-host build, so `study_area_buckets.R --atom=group` and `study_area_run.sh --buckets-exact` exist. Record: `research/study_area_run.md`, "The province-wide `default` run (2026-10-23)"; evidence `data-raw/logs/provincial_361/` (its README indexes it); mechanics RUNBOOK §8d, "The atom can be a single group".

**Facts not worth re-deriving:**
- **The recompute is the guarantee, measured.** Of 442 per-group per-table digests of the split build against the run's own Peace build, 387 are identical; the 55 that differ are cross-host arithmetic (lengths, geometry and 62 snapped barrier positions by at most 3.7e-9 m; the reference Peace was built on an amd64 cloud host, the split on arm64 m1) or the test's 26-group scope (two NATR segments on a Fraser-coded line and two TOOD segments, whose downstream barriers are TAKL's and FROG's, LKEC's, UKEC's and ULRD's, groups outside the scratch schema; 11 digests). MILL and LPCE rebuilt on m1 alone digest identical to the split build in every model-time table, except the habitat rows the recompute's gate blanked. **So "identical across hosts" is a digest after rounding, never of bytes**; on one host a build is byte-identical (#367).
- **Group atoms pay from five hosts.** On this run's minutes (1,077 host-minutes with KTSU's 65; largest component 231) four hosts give 270 min under either atom; five give 216 against 231 (`provincial_361/buckets_group{4,5}.md`). Only `job1`–`job3` tofu workspaces exist.
- **Measured minutes pack well.** Phase 1's packing estimated ~218 min per host; the cloud hosts ran 247 / 260 / 257 min of modelling, m1 306 of which 64 were KTSU's excess. Consolidate 42 min for three hosts; recompute 110 min at `-j8` over 240 groups.
- **One m1 statement ran over four hours and does not reproduce.** OKAN sat in fresh 0.42.0's near-river walk (`CREATE TEMP TABLE pg_temp.frs_near_river_walk AS …`) from 09:19 UTC until cancelled at 13:30 under an operator-approved 30 min role statement timeout (reset after the run); KTSU took 65 min where it takes 1.3. Re-run afterwards on the working tables the run left, the same statement takes 59 s (OKAN, 3.2 M origin × main-stem pairs) and 3 s (KTSU) with the same plan. Both ran in the first 5.5 h after the primitives reload while another session loaded the database; the 54 m1 groups after 13:30 ran at the 2026-10-17 pace with that session still running. Mechanism not identified; no fresh issue filed. The driver bounds no statement: a per-statement timeout and a scoped pre-run gate (groups picked by the input that drives each changed rule) are drafted as follow-ups. The run finished by the #348 path: OKAN re-modelled under the run_uid (7.6 min), then `--recompute-only --wsgs=OKAN` (no BC group drains through OKAN).
- **A failed attempt keeps an open `log` row by design** (`.lnk_log_run_fail()`: `date_end` NULL with notes; NULL with nothing means killed), and `study_area_verify.sql` read it as "started and never finished", so a run that took the #348 path could never pass. It now notes an open row a later finished row supersedes and raises only on one nothing supersedes (negative cases 6f, 6g).
- **Cloud hosts idled about 17 host-hours** after their legs finished (12:12–12:27 UTC) waiting for m1 (17:23) and the consolidate: #369 (consolidate each host when its leg finishes, then burn it). #170 (S3 transit) closed as superseded.
- **`habitat_validate.R` writes to `data-raw/logs/habitat_validate_283/` unless given `--out=`**: a one-off check rewrote the #283 record (restored). The validator accepts `fresh_default` under `default` again. *Superseded 2026-12-24 (#658): since 0.87.0 it wants `streams_near_river.linear_feature_id`, which `fresh_default` lacks, so it refuses.*
- **Edit nothing in a repo a run models from.** The parity re-score's first run stamped 16 of 17 rows `link_dirty` because records were edited in this repo while it modelled; the split test was unaffected only because it ran from a worktree. Run from a worktree, or do not touch the repo.
- **`study_area_run.sh --recompute-only --wsgs=<one group>` is right only when no group drains through it** (check with `lnk_wsg_resolve(expand = TRUE)` over the schema's groups); otherwise recompute every group, as the driver prints.

## Status (2026-10-23) — builds reproducible; `default` sees the dams outside BC (#367)

**link 0.68.0 is the release the next provincial `default` run (#361) is built at.** Two pre-run fixes: the PSCIS pick ports bcfishpass's nearest-modelled-crossing-per-stream step that link had skipped (#277), and `default` sets `pipeline: cabd_additions_barriers`, so the five `cabd_additions` placeholders (Grand Coulee / Chief Joseph, Ross) become barriers (#244). Mechanics: RUNBOOK §2a, §2b and §8c. Evidence: `data-raw/logs/provincial_prep_367/`.

**Facts not worth re-deriving:**
- **At 0.67.0, two builds of the pick minutes apart picked a different modelled crossing for 464 PSCIS crossings; at 0.68.0, none.** ADMS and ELKR built twice are identical in every persisted table, barriers included, since barrier ids are numbered by position too (falls and user-definite also by the joined `linear_feature_id`: one USIK falls point sits in the overlap of two FWA segments and joins both).
- **The pick change moves toward bcfishpass, and bcfishpass parity can move with it.** On the province-wide candidate table any one build makes (17,377 PSCIS picked), 656 PSCIS change modelled crossing and 56 change stream against 0.67.0; on ADMS, ELKR and NATR accessible km are unchanged and no species moves more than 0.094 km of spawning or rearing. The parity re-score after the provincial run measures the rest.
- **bcfishpass does not make the placeholders crossings either, but that is its regression, not its design** (`load_crossings.sql` inner-joins `cabd.dams`; their own `BARRIER` insert stopped matching in v0.7.7 when they moved to `cabd_additions.csv`, NewGraphEnvironment/bcfishpass#15). The `bcfishpass` bundle keeps them off to match the reference DB as built today; flip it once upstream restores them.
- **bcfishpass's dam `barrier_status` ignores `cabd_passability_status_updates`** (`load_crossings.sql` reads raw `cabd.dams`, while `load_dams.sql` applies the updates to `bcfishpass.dams`); link's `.lnk_crossings_union()` reads the updated code. Latent at 2026-10-23: both dams in the updates file already carry the updated code in CABD. A dam added there later is a parity difference (bcfishpass#15).
- **The placeholders move only `DAM` tokens:** segments, habitat and per-species access identical; 19,065 mapping codes in LARL, KETL and SKGT go `NONE` to `DAM`. Upstream groups whose next anthropogenic barrier is a placeholder move too.
- **Under `default`, the guard fails for groups upstream of a placeholder until KETL, LARL and SKGT are persisted at 0.68.0.** *Superseded 2026-12-24 (#658): `fresh_default` has since been rebuilt province-wide (0.78.2).* What this said then: So `fresh_default` (built 2026-10-17) fails `wsg_recompute_one.R`'s error-mode check for those groups until the provincial run re-models it.
- **#316 was measured and left out:** 15,484 km of construction lines lie in wetlands, 97 % with no width; at most 156 km would become BT rearing (comment on #316).

## Status (2026-10-21) — through-wetland lines rear through the stream door; the near-river pair is a threshold (#364)

**`default` rears FWA 1050 / 1150 lines only where they would rear as a stream** (`rear_wetland_flow = stream` for BT, CH, CO, ST, WCT, CT, DV, RB), and **CH's near-river pair** (a river of at least 15 m modelled width, or 3 m³/s under `mad`, within 1 km) **applies to those lines only** (`rear_near_river = wetland_flow`). The pair lives in `parameters_habitat_thresholds.csv` (`<stage>_river_*`, fresh 0.42.0, fresh#262 / fresh#263); `lnk_rules_build()` writes no numbers, only `near_river: false` stamps, always on river-polygon rules. The `bcfishpass` bundle gives CO `rear_wetland_flow = gradient`. Mechanics: RUNBOOK §7, "Through-wetland lines and the near-river pair". Evidence: `data-raw/logs/wetland_door_364/`; write-up `research/habitat_thresholds.md`.

**Facts not worth re-deriving:**
- **The pair on every stream rule was refused, so `default` scopes it to wetland lines** (operator, 2026-10-21). On ADMS, BULK, CHWK, CLWR and SQAM, scope `both` added 275.6 km of CH rearing with 1 location against 19.5 expected; `wetland_flow` added 4.3 km. The door alone removes 43.1 km and no captured location.
- **On `cw` the door keeps most through-wetland CH rearing** (83 to 95 % in four groups), because CH's size test there is a 1.5 m width. The issue's 10,197 → 2,338 km used #346's 0.75 m³/s floor, which `default` does not carry.
- **Superseded 2026-12-24 (#658), in its reasons: `fresh_default` was rebuilt since, at 0.78.2** (`data-raw/logs/access_columns_658/settled.txt`). The validator under `default` still refuses it: its `streams_near_river` has no `linear_feature_id`, which `lnk_persist_init()` adds (#452). What this said then: **`fresh_default` (and every schema built before link 0.67.0) cannot be validated under `default`:** it has no `streams_near_river` and no `log.near_river`, and the validator refuses both. The next provincial run re-models it.
- **Shipped as link v0.67.0 on fresh v0.42.0** (both released 2026-10-22; a PR whose `Remotes:` names an unreleased tag fails its pkgdown check until the tag exists, so re-run it after tagging); cyphers need re-prepping for the pin (`lnk_preflight_fresh()` asserts `frs_habitat_predicates(near_river_table)`).
- **The variants harness varies rules** (`dims`, structure rows, pair anchors) and ANALYZEs a variant's tables before the habitat gate: unanalyzed, one gate count ran over 10 min where it takes 0.2 s.
- **3 m³/s converts to 15 m** (`data-raw/query_mad_width_equivalent.R`), the narrowest well-populated width bin whose median fwapg discharge reaches it; wider bins are sparse and noisy.

## Status (2026-10-20) — habitat flags settled on `streams_access`; lifts counted province-wide (#349)

**`streams_access.access_<sp>` is the authoritative access answer, and `lnk_habitat_gate()` makes the persisted habitat flags follow it**: where `access_<sp>` = 0, `accessible` / `spawning` / `rearing` / `lake_rearing` / `wetland_rearing` go FALSE (known-habitat overlay rows keep spawning / rearing). It runs in `lnk_pipeline_run()` after the second persist, in `wsg_recompute_one.R` after `lnk_access(merge = TRUE)`, and in `habitat_variants_build.R`; `study_area_verify.sql` asserts the invariant. Barrier lifts now count every group's observations (`<schema>.observations_province`), and `default`'s RB row has a rule shaped like BT's (one RB record, only RB counting, any date, no veto). Shipped as v0.66.6. Mechanics: RUNBOOK §3 and §5. Write-up: `research/access_columns.md`; evidence `data-raw/logs/access_disagree_349/`.

**Facts not worth re-deriving:**
- **Four mechanisms split the two columns** (`fresh_default`, 241 groups): metre-rounded breaks (A) and the 0–5 mm near-equal case (A′), each ≈ 0.25–1 % of accessible per species; barriers in another group, invisible to fresh's AOI-filtered breaks (B: RB 457,912, KO 55,498, BT 33,739, GR 20,319 segments); and lifts counted inside one group only (C), which is why B's barriers stayed un-lifted. bcfishpass counts lifts over every group's records (`smnorris/bcfishpass@620dbe4`).
- **Superseded 2026-12-24 (#658): `fresh_default` is settled:** its 2026-11-03 build at 0.78.2, recomputed, has 241 of 241 groups settled (234 gated; the other 7 hold no habitat rows) and no `accessible` row where `access_<sp>` = 0; `fresh` is known settled only for its 12 groups with a run log (`data-raw/logs/access_columns_658/`; `research/access_columns.md`, "Which schemas are settled"). What this said then: **`fresh_default` is not settled,** and its verify now fails on the new invariant. Settling it is the operator's call. **Order matters, because the gate is one-way.** A recompute-only re-gate settles on the access the schema holds today, where the new lifts (province-wide counting, the RB rule) do not exist yet. Re-modelling a barrier-holding group afterwards lifts segments upstream of it whose habitat the re-gate already blanked, and only a re-model of each of *those* groups restores it. So re-model first, then gate: a full re-model (the next provincial run, whose own recompute settles), or re-model the groups whose lifts change under the run's run_uid with `LNK_HABITAT_GATE=0` and then run one recompute-only over the run. A re-gate alone, now, is right only if no re-model is coming. The recompute-only command: `bash data-raw/study_area_run.sh --recompute-only --run-uid=20261017_004619-3f4c713b --config=default --schema=fresh_default`.
- **The gate is one-way.** A later recompute that lifts a settled segment cannot restore its habitat; it is counted (`habitat_gate_lifted`). So `study_area_run.sh` models with `LNK_HABITAT_GATE=0` on both legs and lets the recompute settle; a single-group `wsg_run_one.R` gates at model time.
- **Superseded 2026-12-24 (#658): since #479 (0.93.0) one group holds each gradient position, the owner of its segment where that group would hold it;** a build from before it keeps the copies. What this said then: **A barrier on a line several groups share is persisted under each** (the Peace rows: FINA, LPCE, PCEA, UPCE). A lift reaches a group only through a run of a group holding the barrier, so the #349 verification rebuilt UPCE with CARP and DUNC.
- **Superseded 2026-12-24 (#658): `default` has marked KO in 129 groups since #516, PCEA, FINA and FINL among them and CARP not, and its KO lift threshold is 2 since #427,** so the three Peace rows lift for KO (`data-raw/logs/access_columns_658/lift.csv`). What this said then: **Most KO records upstream of the Peace rows sit in groups the presence table lists without KO** (PCEA 63, FINA 27, FINL 22, …); by each record's own presence 17 count, which clears KO's threshold of 5.
- **Verified on scratch `fresh_349`** (UPCE, CARP, DUNC; the schema was dropped 2026-10-20, its numbers are in `data-raw/logs/access_disagree_349/after/`): forward disagreement 0 after the recompute; no lift lost; CARP KO 3,695 km and RB 4,420 km open; the rollups move by exactly those km. DUNC BT habitat barely moves (#336's 85 km are accessible km, not habitat).
- **Superseded 2026-12-24 (#658): fresh closed that tolerance as not planned (NewGraphEnvironment/fresh#258, 2026-12-03),** so the gate is what settles A and A′. What this said then: **Not done here:** a fresh-side tolerance on its same-line test and override match, which would fix A / A′ at classify time (NewGraphEnvironment/fresh#258).
- **bcfishpass parity at v0.66.6 is 48/50, as on 2026-10-17** (#362, run `20261020_171738-477072be`, scratch `fresh_parity362`; current record `research/bcfishpass_parity.md`). Accessible km did not move; the gate took BT rearing −0.3 / −0.3 / −0.6 km (BULK, BABL, ELKR), as predicted. ADMS CH +0.17 km rearing (+0.09 spawning) is #277, not #349: two same-input builds matched a PSCIS crossing to different modelled crossings on one `linear_feature_id` (the pick tie in `R/lnk_pipeline_pscis_build.R`), on 8 lines of the scored groups. TURN BT cannot be scored: bcfishpass does not model TURN or UKEC. Next: the full provincial run (sizing: `research/study_area_run.md`, "Hosts against wall clock": the dispatcher plus four cloud hosts, because a host takes whole drainage components and the Fraser's, 205 of 873 host-minutes, is the modelling floor; #361 asks whether components can now be split). Recompute with `--recompute-jobs=8`: 1.43x over 4 on 53 groups (about 154 to 108 min), and past that the database VM, not R, looks like the limit (`data-raw/logs/recompute_width_20261020/`).
- **A parity re-score keeps the previous build's schema** (`fresh_parity361` now, `fresh_parity362` until the next re-score; operator, 2026-10-20; `fresh_parity246` dropped 2026-10-23), because `data-raw/logs/parity_0.66.6/moves.R` explains each move by diffing the two builds segment by segment. Match segments on start *and* length: a segment beside a break that moved keeps its start and changes length, and a start-only join reads it as a habitat change.
- **`study_area_verify.sql` reads `fresh` unless given `-v schema=`**, so a scratch-schema run fails with "no rows in fresh.log" until it is passed. **`study_area_run.sh` refuses bash 3.2** (macOS's `/bin/bash`): run it with bash 5.1 or later (since #369).

## Status (2026-10-17) — `fresh_default` is one provenanced `default` build of all 241 groups (#246)

**run_uid `20261017_004619-3f4c713b` built every `default`-modelable group (241) into `fresh_default` on m1 and three cloud hosts.** `study_area_verify.sql` and `data-raw/logs/provincial_246/verify_extra.sql` pass at `expected_n=241`, with one config_hash, one fwapg / bcfishobs / bcfp pin, and every group's newest log row from this run. `fresh` is unchanged; `bcfishpass` parity at the same code passes 48/50 on ADMS, BULK, BABL and ELKR (their 17-group closure built into scratch `fresh_parity246`, the four scored). Record: `research/study_area_run.md`, "The province-wide `default` run".

**Facts not worth re-deriving:**
- **One run_uid, more than one link SHA.** In `log`, 239 groups stamp `ee21eb13` and KITR and UPET `a17e9177`, the fix for the two bugs that failed them, re-run on m1 under the same run_uid. In `log_recompute`, all 241 stamp `a17e9177`, so the shipped `streams_access` / `streams_mapping_code` were written at it. UPET was recomputed again after `91a968ab` (the mapping-code fix, below), from a clean tree at `eb93f343`; one stray row between those is `link_dirty` TRUE (an uncommitted review file), and the clean re-run follows it.
- **The driver read completeness from log text, and it missed 18 finished groups that way** (#347): an R warning put the `done` marker mid-line, the driver consolidated only what it counted, and its burn would have destroyed the rest; the operator held it with `kill -STOP` and consolidated by hand. Since #347 the count is each host's database, a cypher is held from dispatch until no `streams` rows are left on it after consolidate, and a kept host is listed in `<TS>_kept_hosts.tsv` (RUNBOOK §8d, "Which host may be burned").
- **A failed group no longer skips the recompute for every group** (#348). Until then the coverage gate exited before the recompute, and a failed group holding an earlier run's rows passed it unnoticed. Coverage now reads which groups have rows from a build this run finished, the recompute and compare run over those, and the rest are named with a non-zero exit. `--recompute-only --run-uid=<uid>` finishes a run once they are re-modelled under that uid (RUNBOOK §8d, "A missing group costs only itself").
- **A run records its groups, and a refused consolidate source costs only its own groups** (#358). `<TS>_run_wsgs.tsv` is written before any spend, and a bare `--recompute-only` reads it with the log, so a group that failed on a cloud host is named. A source with a recorded outcome that fails consolidate no longer ends the run: its groups are `not_consolidated`, kept out of the recompute, and the run exits non-zero. `<TS>_consolidate_state.tsv` is written `in_flight` before the copy, so a crash mid-copy fails closed for a later `--recompute-only`. The driver's carry-on path has not yet run on real cloud hosts; the next multi-host run is its first exercise.
- **The recompute takes 154 min at 241 groups and `-j4`** (median 2.0 min per group, longest 16 min), not the ~1 h the plan assumed.
- **A present species with no barrier in a group is accessible** (`access_<sp>` 1 or 2) **and has `has_barriers_<sp>_dnstr` FALSE**, so its mapping code is built. Zero barrier rows mean NA ("no data") only when nothing says the species is present. Before `91a968ab` the flag stayed NA and UPET RB shipped with `mapping_code_rb` "" on every segment; UPET RB is the only such case in the 241.
- **`fresh_default` is 31 GB** (14 GB tables, 17 GB indexes; 11.39 M segments), up from 7.3 GB. Summing `pg_total_relation_size()` over every `pg_class` row counts each index twice (48 GB). The fwapg volume is 600 GiB with 253 G free after the run.
- **The run replaced the August KOTL, LARL and SLOC builds and the 2026-10-12 DUNC build** (status below), which published floodplains items had come from. Those four old builds survive in a machine-local `pg_dump`, the driver's pre-consolidate backup: it was taken after m1 had rebuilt its own 76 groups but before the cloud hosts' groups (all four were on job3) were copied in, so it is **not** the whole pre-run schema. The pre-run state of the other pre-run groups m1 rebuilt is gone. Operator, 2026-10-17: no floodplains item needs the old builds restored. **Their log rows were restored from that dump (#354):** DUNC, KOTL, LARL, SLOC and PINE (also cypher-built, not named before) each hold their earlier `log` row again, and their `log_input` rows (5 + 60; `data-raw/logs/consolidate_history_354/`). Since #354 consolidate keeps the dispatcher's history in the three log tables it copies (`log`, `log_input`, `log_recompute`), replacing their rows there by primary key.

## Status (2026-10-16) — `default_tuned` reads wet's discharge; BT's MAD minima 0.043 / 0.043 (#331)

**A bundle picks its discharge with `pipeline: discharge_source: fwapg | wet`.** `default_tuned` reads wet's `discharge.fwa_v1_segment_monthly` (annual pick, 0 read as no value); `default` and `bcfishpass` stay on fwapg. Logged per WSG in `<schema>.log.discharge_source`, named per group in the export manifest (`discharge.source`, with `discharge.wet_load` naming the wet build when a group read wet), checked by `lnk_preflight_discharge()`. Mechanics: RUNBOOK §7. Write-up: `research/habitat_discharge.md`, "MAD on wet's discharge (#331)".
- **BT 0.078 / 0.078 → 0.043 / 0.043.** Rearing scored on held-out groups (P10 → P05 refused). Spawning on any-stage records (operator): the held-out core holds 3 spawning-staged locations.
- **At these values `mad` is the closer model for BT** (Build B): `cw`-only rearing used at 0.18 of the size-matched core, `mad`-only at 1.64; `mad` keeps −19.8 % rearing against `cw`.
- **Nothing moves while every group is on `cw`** (NATR: 0 of 189,200 habitat rows).
- GR, KO and RB keep fwapg-fitted values: #343.

**Facts not worth re-deriving:**
- **wet's lower BT percentiles are coverage, not the source.** On locations both value, P10 is 0.075 (wet) / 0.076 (fwapg). wet adds nine Skeena groups fwapg carries no discharge for (BULK, MORR, KISP, …), on smaller water (P10 0.019), and 41 of the 58 spawning-staged BT locations the producer tests are there. No held-out group is in the Skeena.
- **Score MAD ladders with `--floor=expected`.** `habitat_variants_score.R` defaults to `found`, and #302's floor of record is `expected`. The two differ on a band with under 10 locations found and 10 or more expected (#331's fwapg spawning P05 → P02: `keep` against `refuse`).
- **`data-raw/discharge_wet_load.R` loads the annual pick only, and reloads when given `--force` or an `--expect-load` that differs from the table comment.** On a host holding wet's full load (every month and source: 102.8 M rows, 20 GB, 15.5 min) either one replaces it with the pick. Reload a full host with `wet::wet_db_load(conn, wet::wet_catalog())`.
- **The fwapg DB volume filled during #331** (295 GB). 62 stale `working_<wsg>` / `zz311_*` schemas were dropped; every `score*` schema was kept. A full disk shows as `could not extend file` mid-build.
- **The golden dams test pins 8 ADMS dams; `cabd.dams` now gives 7** (2,594 → 2,592 rows). Re-pin deliberately.

## Status (2026-10-14, late) — README and descriptions rewritten against the code (#338)

**The README, DESCRIPTION, CITATION.cff and Rd describe link as a tool for developing, testing and communicating intrinsic habitat models, whose value is flexibility (rules are config rows).** Operator, 2026-10-15: a high-level summary and a little code with real output, not a feature list or function references, and nothing that isn't fully built (no life stage yet). A figure of real output (`data-raw/readme_figure.R` → `man/figures/readme-pars.png`) shows grayling in PARS. bcfishpass is named in "Data and methods it builds on". CITATION.cff credits the company (`authors_roles` includes `cph`; the CRAN `doi` / `repository` are dropped, because CRAN's `link` is another package). This is the first application of the README convention drafted in the internal conventions repo.

**Facts not worth re-deriving:**
- **Access is resolved past natural barriers only:** gradient, falls, subsurface flow and user-definite barriers. Crossings and dams only mark the barrier below a reach; they never block it.
- **Mapping codes carry the barrier's kind, never its id.**
- **Lake and wetland area for CO has no minimum.**
- **The bcfishpass CSV sync is weekly (Wednesdays), not daily,** and covers only the `bcfishpass` and `default` bundles. `default_extrabreaks` and `default_rearbreaks` are `extends: ~` and hold older copies of their own.
- **bcfishpass's misc crossings are not in link** (#611): no bundle carries the file.
- **Code-check took four rounds to get 18 published claims right.** Archive: `planning/archive/2026-10-issue-338-readme-habitat-connectivity/`.

## Status (2026-10-14) — habitat exported per config as Parquet + manifest; nothing published yet (#308)

**`lnk_scenario_export()` → `manifest.json` → `lnk_catalog()` → `lnk_db_load()`, on wet#7's pattern; driver `data-raw/habitat_publish.R` (BUILD, then `LNK_PUBLISH=1`).** Mechanics: RUNBOOK §6d. PUBLISH to `s3://fresh-bc/habitat/fwa/v1/` (private) has not been run.

**Facts not worth re-deriving:**
- **Superseded 2026-10-20 (#349): the habitat flags are settled on `streams_access`.** What this said, corrected: DUNC BT's 228 of 229 disagreeing segments start within 5 mm of a BT-blocking gradient barrier that fresh's breaks table holds, at a metre-rounded position that lands above the segment's start, or 0–5 mm above the start where fresh's exact `<=` misses it even unrounded; the 2026-10-19 reading that the breaks table lacks them was wrong too (classes: `data-raw/logs/access_disagree_349/`). #336, closed by #349.
- **Superseded 2026-12-24 (#658): every group's newest build in `fresh_default` has logged thresholds** (241 of 241), and `fresh` has the table now, for its 12 logged groups (`data-raw/logs/access_columns_658/settled.txt`). What this said then: **Only builds after #282 logged thresholds.** In local `fresh_default` that is DUNC alone, and `fresh` has no `log_parameters_habitat_thresholds` table, so exported spawning / rearing ratios are NA there (`thresholds_logged` in the manifest).
- **`(blue_line_key, downstream_route_measure)` is unique within a persist schema across groups** (0 duplicates in 1.83 M / 3.80 M segments), so it is the loaded table's key with `config, species`.
- **Provenance is keyed per finished build, never per dispatch.** A dispatch's log rows grow as its groups close and depend on which schemas an export reads.
- **An export replaces each config wholesale.** `.lnk_manifest_regressions()` is the one judgement, for both BUILD and PUBLISH, of what that would lose. It checks config, pairs, newer builds, recomputes, and newer exports with other parts. `replace = TRUE` / `LNK_PUBLISH_REPLACE=1` override it.
- **Parts are byte-reproducible.** duckdb with one thread wrote identical parts two builds apart; provenance write-once compares records, not bytes, because the footer names the duckdb version.
- Follow-ups: #331 discharge from wet, #332 GeoPackage, #333 crate registration, #334 publish gates / versioning / public read, #335 webmap.

## Status (2026-10-13) — source-artifact identity recorded; the vintage gate reads load stamps (#265, #247)

**`provenance.source_artifact` records which version of which object each primitive was loaded from, and each run copies the rows it read into `log_input.artifact_*`.**
- **Why now:** the bchamp store is versioned, but `?versions` is AccessDenied, so a version id not written down at load time can never be named. The 217-WSG run is next.
- **`recorded_by`:**
  - `loader` is written by `snapshot_bcfp.sh`, pinned to the version it heads.
  - `probe` is a HEAD after the fact, for FWA. It is never a baseline, and loader rows for FWA are #270.
- **The gate:** `lnk_preflight_vintage()` judges the four snapshot primitives on their load stamp. An unstamped host fails, so the dispatcher needs one `snapshot_bcfp.sh --force` after this lands.
- **Its own schema, `provenance`:** the table describes the database, not a run. Run logs stay in each persist schema beside their results; `state_clean.sh` drops `fresh` but not `provenance`.
- **Mechanics:** RUNBOOK §6b and §8d.

**Facts not worth re-deriving:**
- **`httr::parse_http_date()` is all-or-nothing:** one NA in the vector makes every element NA. That blanked `last_modified` on the first live snapshot. Use `.lnk_http_date()`.
- **RPostgres does not expand a connection URI given as `dbname`.** `data-raw/artifact_record.R` parses `DATABASE_URL` itself, from the environment, never argv.
- **GDAL sends `?versionId=` on every range GET** of a `/vsicurl/` URL that carries it (`CPL_CURL_VERBOSE=YES`). A bad id is a 404, not a silent fallback.
- **`fwapg_sha` is the checkout's HEAD at run time** (the dispatcher's, on cyphers). It is not the loader's commit and not a data version.

## Status (2026-10-12) — DUNC built into `fresh_default`; that schema is mixed-vintage (#328)

**Superseded 2026-10-17 (#246): all four groups are now this run's builds; see that status.** What this said then: **DUNC is in `fresh_default` under `default` (link 0.63.1, fresh 0.39.0), for the floodplains Columbia region. Its neighbours KOTL, LARL and SLOC are August builds (link 0.45.1, fresh 0.33.0).** The operator chose a HEAD build over rebuilding all four, because those three groups' published floodplains items come from the August build. Evidence: `data-raw/logs/dunc_default_328/`.

**Facts not worth re-deriving:**
- **Superseded 2026-10-17 (#246): `fresh_default` is now one build of 241 groups.** What this said then: **`fresh_default` was not one build.** Of its 56 groups, only PINE, KOTL, LARL, SLOC (August) and DUNC have log rows. The rest predate the log tables (#127). 49 of the 56 have under 1.5 segments per FWA line, which is pre-#223 segmentation. CHWK is at 1.54, and only PARS, PINE and the four Columbia groups are dense, at 2.6 or more (2026-10-12). Read `<schema>.log` per group before comparing flags across groups.
- **`fwapg_sha` is the local fwapg checkout's HEAD, not an FWA data version.** It moves on unrelated fwapg commits. Compare `<schema>.log_input` fingerprints to tell whether two builds read the same FWA data.
- **A single-WSG build of `default` needs `LNK_SCHEMA=fresh_default`.** `default`'s YAML schema is `fresh`. A direct `wsg_run_one.R` run logs `run_uid` NULL, because `study_area_run.sh` sets it per dispatch.
- **Groups missing from `fresh.streams_access` / `fresh.log` are stale, not broken.** They last ran before v0.40.0 or #127 (59 and 39 of 98 groups have them).

## Status (2026-10-11) — BT habitat disagrees with bcfishpass segment by segment because of where streams break (#324)

**PCEA's +1.87 % BT rearing is segmentation, annotated (taxonomy class `SEGMENTATION`); no code changed.**
- **Mechanism:** link breaks streams at every 15 / 20 % gradient position, for every species in `cfg$species` and whatever is present (`.lnk_pipeline_prep_minimal()`, #223). bcfishpass builds the CH / ST models only where those species are present, and breaks at minimal positions.
  - In "BT-only" groups (no CH, CM, CO, PK, SK, ST or WCT present; DV, GR, RB may be), link's finer segments flip BT spawn and rear gradient tests both ways, and the flips join or cut rearing clusters.
  - On the `rearing` row, segmentation alone moves 71–85 km per BT-only group in both directions (PCEA, FINA, PARS), netting +26.2 / −13.0 / +9.8 km; LKEL, which has salmon, 1.4 km. PARS's row (−13.8 km) is negative only because of bcfishpass's width exception (−24.8 km). Figures per scope (flag, `rearing`, `rearing_stream`) are in `*_bt_mechanism_net.csv`.
- **Spawning also has a width rule:** bcfishpass spawns on width > `spawn_channel_width_min`, fresh on ≥ (PCEA 1.78, FINA 4.54, PARS 5.27 km of link-only BT spawning, all at exactly 2.0 m).
- **#319's −8.2 km on PCEA connection lines** is bcfishpass's order-1 / parent ≥ 5 width exception, −8.37 km, offset by +0.17 km of link-only rearing on those lines (a known width below the minimum; NULL widths are never admitted, and fresh's `frs_order_child()` has no width test). The bcfishpass bundle sets `rear_stream_order_bypass = no`, which also accounts for PARS −24.8 km.
- **Tool:** `data-raw/habitat_diff_segments.R <WSG> <sp> <schema> <rearing|spawning>`. It joins on measure-interval overlap per `blue_line_key` and asserts that it reconciles. Write-up: `research/bcfp_segmentation_parity.md`.
- **Follow-up filed as #326** (break only where a present species' access changes, both configs; order-1 exception and optional strict spawning `>` in the bcfishpass config). Still open besides it:
  - a 1.8 km PCEA access residual;
  - whether `default` takes the order-1 exception on measured widths only (issue drafted, not filed).

**Facts not worth re-deriving:**
- **Never join link and `streams_vw_bcfp` on an exact `(blue_line_key, downstream_route_measure)`.** link has about 2.8× the segments (PCEA 106,079 vs 37,957), and its breaks hold all but a handful of bcfishpass's (PCEA 24,392 / 24,393; PARS 30,699 / 30,733). Join on measure overlap, and drop pieces under 1 cm: within each side a segment's upstream measure can overshoot the next one's start by up to 3.93 mm (from FWA), and the sliver pairs the reach above that break with the reach below it.
- **The 15 / 20 % breaks do not come from the orphan-class path.** The bcfishpass bundle models all eight species, so CH (0.15) and ST (0.20) build their own per-model break sets in every group.
- **bcfishpass's order-1 width exception covers BT, CH, CO, ST and WCT rearing** at `@620dbe4`, not CH alone. The CH-only note under "Older closed" (#23) is stale.
- **bcfishpass's five access scripts differ** (groups built in, which observations lift, how many, date cut, control table), and each reduces its barriers to the downstream-most *after* its lifts. `ct_dv_rb` runs only in a fixed list of 14 groups and only in `ng-prod`. The table and link's break history are `research/bcfp_segmentation_parity.md`; read it before touching breaks.
- **Mapping-code parity cannot see segmentation.** `lnk_compare_mapping_code()` is an exact-key inner join, so link's extra pieces drop out (PARS 43,600 joined of 97,538). The "#223 matches bcfishpass" claim (status below, code comment) was never measured.

## Status (2026-10-09) — `rearing_km` means one thing in link's WSG rollups (#319)

**`lnk_rollup_wsg()`'s default `rearing_km` leaves lake connection lines out, and a new default `rearing_lake_connection_km` (0 where there are none) carries them.**
- **What follows:**
  - `lnk_habitat_validate()`'s cost has the same split.
  - `parity_crosssection.R` and `wsg_vignette_data.R` apply `.lnk_sql_lake_connection()` to `fresh.streams_vw_bcfp`.
  - **Capture still reads the `rearing` flag.** About half of in-lake fish records (bcfishobs A / B) sit on a 1450 line, so they are lake evidence.
  - **Still on the flag:** the older one-off scripts with their own SQL (`compare_adms.R`, `exp_gradient_extra_breaks.R`). `lnk_aggregate()` splits connectors out since #478.
- **Measured** (`data-raw/logs/lake_connection_319/`):
  - Cross-section 25/25 pass before and after; FINA BT rearing −393.6 km on both sides.
  - #284's `habitat_change.csv` reproduces 36 / 36.
  - **The #283 baseline flips for BT:** the bcfishpass config's BT cost loses 2,503 km of connection lines (76,872 → 74,369 km), so `default`'s 75,280 km is now ~911 km *more*, not 1,592 km less.
  - Write-up: `research/habitat_rearing_km.md`, "One meaning of `rearing_km` (#319)".

**Facts not worth re-deriving:**
- **No #284 / #300 / #302 re-score runs at any HEAD after #307.** The variant bundles `extends: default` by name, and `default`'s thresholds moved, so the score script's guard stops. Check a cost change directly with `lnk_rollup_wsg()` on the `score*` schemas.
- **SK / KO rear on connection lines in the score schemas, BT / CH / GR / RB do not.** A re-score would move #300's and #305's in-sample KO cost (KOTL 568.63 → 259.06 km); no verdict reads it.
- **A rollup that hangs on one WSG is stale planner statistics, not the SQL.** `score284_bt_rear_0p*` MORR estimated 1 row until `ANALYZE`. And killing an R client leaves its backend query running: cancel it with `pg_cancel_backend`.

## Status (2026-10-08) — lake connection lines kept out of rearing km (#317)

**The compare rollups report FWA lake connectors (1450) as `rearing_lake_connection` km, outside `rearing` and `rearing_lake` km. fresh's `rearing` flag still carries them.**
- **Why in the rollup, not the rule (operator):**
  - The lines join each tributary mouth to the lake's main-flow line, so lake km grew with tributary count (Adams Lake: 148.8 km of 1450 against 62.8 km of 1200).
  - `cluster_rearing` needs them to join inlet rearing to the lake. So the rules are unchanged and nothing re-classifies.
- **One predicate, both sides:** `.lnk_sql_lake_connection()` (lake polygon, edge 1450, NULL-safe; 1400 is construction flow and stays in the km). It is used by the link side and the bcfishpass side of `lnk_compare_rollup()` / `lnk_compare_wsg()`. bcfishpass counts these lines in BT and SK rearing too.
- **`lnk_rollup_wsg()`'s default `rearing_km` stayed the flag total here.** #319 changed that; see the status above.
- **Measured** (ADMS, NATR; `data-raw/logs/lake_connection_317/`):
  - ADMS CH vs bcfishpass +91.1 % → +38.9 %; CO +75.0 % → +28.7 %; BT +16.4 % → +2.0 %.
  - SK rearing km fall 55–95 % (seven WSGs), the same on both sides, so SK parity is 0.0 % on six bcfishpass-config WSGs.
  - KO falls 62 % on NATR, with no bcfishpass reference.
  - Write-up: `research/habitat_rearing_km.md`, "Lake connection lines".

**Facts not worth re-deriving:**
- **ADMS CH / CO stay above bcfishpass because bcfishpass has no CH / CO lake rearing there.** The residual is lake flow lines, #310's call, not a line-type artifact.
- **`data-raw/compare_rollups.R` stops on a pre/post-#317 mix**, detected by the `rearing_lake_connection` row.

## Status (2026-10-07, late) — `default`'s lake and wetland rearing connected to spawning; lake centrelines rear (#310)

**`default`'s buckets keep only polygons with same-species spawning within 10 km (SK and KO excepted), and lake centrelines count in `rearing`.**
- **Rules (`lnk_rules_build()`):**
  - `rear_lake_connected_distance_max` / `rear_wetland_connected_distance_max` stamp `requires_connected: spawning` on the **first** rear L / W rule only.
  - The additive L rule admits lake and reservoir lines (`1000/1100/1200/1250/1300/1350/1400/1450/1475`) with `thresholds: false`.
  - 10 km for BT, CH, CO, GR (lakes only), RB, ST and WCT. CO has no lake / wetland floor. SK / KO are unchanged, and the builder refuses connected rearing or an `area_only` spawning anchor for them.
  - The retired `rear_requires_connected` columns stop the build if set.
- **Rollups split `rearing` km by polygon** (`rearing_stream` / `rearing_lake` / `rearing_wetland`; the `*_centerline` labels are gone), matched against the polygon tables, not edge type.
- **Measured on one segmentation** (ADMS, NATR; `data-raw/logs/lake_connected_310/`):
  - Rearing rises 237–525 km per lake species other than SK / KO (0), almost all lake lines. Spawning is unchanged, and SK / KO are row-identical. Buckets move little (NATR BT wetland ha −2 %).
  - Write-up: `research/habitat_rearing_km.md`, "Lake and wetland rearing connected to spawning".
- **Open (#317):** Adams Lake alone puts 211.6 km on ADMS CH / CO, 149 km of it 1450 connection lines, which takes ADMS CH to +91 % against bcfishpass.

**Facts not worth re-deriving:**
- **Superseded 2026-11-29 (#511): fresh 0.57.0's `lake_rearing` bucket reads lakes and reservoirs**, each under the rule's `lake_ha_min`. What this said then: **fresh's `lake_rearing` bucket reads `fwa_lakes_poly` only**, while its rule compiler also reads reservoirs (fresh v0.39.0 `frs_habitat_predicates.R:205-211`). Reservoir lines rear but are never `lake_rearing` (fresh#250).
- **`fwa_waterbodies` has no row for ~23,000 km of lines inside lake / wetland / reservoir polygons.** Classify a line by the polygon tables, as fresh does.
- **CT and DV have no thresholds row, so `default` emits no rules for them**; their dimension cells are inert.
- **fresh anchors waterbody-connected spawning on the first rear L *or* W rule**, and the additive branch emits W before L.

## Status (2026-10-07) — fresh v0.39.0 pinned; a wetland floor bounds both wetland rear rules (#311)

**link pins fresh v0.39.0 (floor 0.38.0).** A W rule's `wetland_ha_min` now gates `rearing` (fresh#237), and the buckets are area-only (fresh#240). `default*` outputs move with no config change.
- **Operator call: a declared `rear_wetland_ha_min` bounds both wetland rear rules.** `lnk_rules_build()` also puts it on the 1050/1150 wetland-flow rule, as a `waterbody_type: W` rule. Mainlines (1000/1100) in sub-floor wetlands still rear through the stream rule, which has no waterbody test.
  - That rule is emitted **after** the polygon W rule. fresh takes the first W rule as the bucket rule and the `requires_connected` anchor, and the first L/W rule for waterbody-connected spawning.
  - The floor applies only when the polygon rule is also emitted, so `rear_wetland_polygon = no` still means no W rule.
  - `bcfishpass` rules are unchanged.
- **Measured on one segmentation** (ADMS, BULK, NATR, PARS; `data-raw/logs/wetland_floor_311/`):
  - fresh alone reproduces five of its six published numbers exactly. The sixth, sub-floor wetland-flow km, fresh gives as an upper bound: 26.6 here against ~26.4.
  - The floor removes 198.8 km of rearing. That is sub-floor wetland-flow rearing going to 0, plus rearing that `cluster_rearing` then disconnects (17.4 of BULK ST's 23.8 km).
  - It removes 3 of 2,265 observation species-locations on rearing.
  - Write-up: `research/habitat_rearing_rules.md`, "The wetland floor on `rearing`".
- **Cyphers must be re-prepped for the new pin** before the next dispatch.

**Facts not worth re-deriving:**
- **`load_all()` errors, not warns, when the installed fresh is below DESCRIPTION's floor.** To measure an old fresh against new code, run the old code from a frozen `git worktree`, and install the new fresh only after the old runs finish (the library is shared).
- **bcfishobs `match_type` is full text** ("A. matched - stream; …"). Filter on `left(match_type, 1)`. An `IN ('A','B')` probe matched nothing and read as "no observations on any rearing".
- **In `edge_types = "categories"` mode the wetland-flow rule matches nothing.** `wetland` resolves to edge type 1700, which the FWA network does not carry. This predates #311; no shipped bundle uses categories.

## Status (2026-10-06, night) — fresh v0.37.0: area-only, spawning-connected buckets (fresh#240)

**fresh v0.37.0 sizes `lake_rearing` / `wetland_rearing` by polygon area alone, and can keep a polygon only where it connects to spawning.** link pins v0.39.0 since #311, so these buckets are live.
- **Bumping the pin moves `default`'s buckets with no config change.** BT on NATR: lake 309.9 → 521.4 km, wetland 683.9 → 1,287.3 km. The size test was the artifact #307 measured. Ladder at 0.5–10 km: fresh `data-raw/logs/bucket_connected_240/`.
- **Opt-in keys:** on the first rear L / W rule only, `requires_connected: spawning` + a finite `connected_distance_max` (m). fresh refuses them anywhere else at rules load.
  - `lnk_rules_build()`'s `add_rc()` stamps `rear_requires_connected` on every rear rule. That is inert while the column is NA, and fails fresh's loader once it is not. *Fixed in #310: only the first rear L / W rule is stamped, from per-type columns.*
  - Work for both: #310.
- **#310 revised 2026-10-07** (operator):
  - CO keeps lake and wetland rearing with no size minimum. The first draft misread "No. Ditch minimum" as dropping CO lakes.
  - Centrelines stay in `rearing` km by default.
  - Rollups break out stream / lake / wetland km alongside lake and wetland ha, and say that km and ha overlap.
  - Reservoirs count as lakes.
  - SK/KO are unchanged: discarding their lake centrelines would remove all their spawning.

**Facts not worth re-deriving:**
- **fresh's older connectivity passes join habitat on `id_segment` alone** (fresh#242). link is safe because its habitat table is per-WSG; a shared `to_habitat` is not.
- **A spawning-connectivity trace needs a GiST on `geom` and fresh statistics.** fresh's bucket pass now adds both: ~48 s → 2.5 s per species per WSG.

## Status (2026-10-06, late) — `default`'s MAD ranges from its own width minima (#307)

**`default` on `mad` now maps stream habitat for BT, GR, KO and RB, and `cw` and `mad`
inside `default` test one stream size two ways.**
- **The rule:** each width minimum is converted to discharge as the median `mad_m3s` at
  that modelled width, floored to two significant figures:
  - spawning 2 m → **0.041**; GR's 4 m → **0.20**;
  - rearing 1.5 m → **0.021** m³/s;
  - maxima open; KO rearing stays NA (lake-only).

  Producer: `data-raw/query_width_mad_equivalent.R`. It reproduces #302's ad-hoc medians
  exactly.
- **`cw` moves nothing** (NATR and ADMS digests match main). Under `mad`, `default`'s two
  models agree to within about 5 % for BT, GR, KO and RB. `default_tuned` keeps the
  observed ranges, so biology and observation stay contrastable.
- `research/habitat_discharge.md`, "`default`'s minima, converted from its width minima"; evidence in
  `data-raw/logs/habitat_thresholds_307/`.

**Facts not worth re-deriving:**
- **Under fresh < 0.37.0 a rear range also gated `lake_rearing` / `wetland_rearing`.**
  On NATR under `mad`, BT lakes dropped 521 → 304 km and wetlands 1,287 → 710 km. That
  was an artifact (a lake sized by the flow through it), and fresh#240 removed it;
  link pins v0.39.0 since #311. The buckets still ignore spawning connectivity, which is
  #310: in pre-0.37 `fresh_default`, 16,651 of 16,652 BT `lake_rearing` rows were not
  `rearing`.
- **#302's ladders reproduce their committed bundles byte for byte only at v0.58.0
  (`8cb4822`).** Their rungs set `*_mad_max = 9999`, which `default` now carries. From #307
  to #331 `--base=default` stopped on it; since #331 the build drops the cell and builds.
- **Never regenerate `rules.yaml` in place to "check" it.** Its `# Generated:` date moves
  the provenance checksum. Build to a tempfile and compare.
- **Only NATR and PARS hold all four species**, so NATR is the one-WSG check. ADMS is the
  CH/CO/SK control.

## Status (2026-10-06) — discharge filled on river-polygon main stems (#305)

**With main stems filled, `mad` drops only little-used water for BT, GR and RB spawning;
RB rearing reads both ways.**
- **The rule:** `pipeline: discharge_fill` is set in `default_tuned` only. An edge 1250
  line with no `mad_m3s` takes:
  1. the nearest valued line upstream on its `blue_line_key`;
  2. else the nearest valued line downstream on it;
  3. else the largest value on any upstream line.

  Never the receiving river. The fill runs only in covered groups, and only where
  something reads discharge. `.lnk_discharge_fill_applied()` is the one rule for prepare,
  the run log, the validator and the harness.
- **Re-scored on #300's segmentation** (variants only):
  - BT rearing `cw`-only goes from 0.71 to **0.19** (52 found, 269 expected). BT
    spawning goes to 0.13, GR to 0.25 / 0.35, RB spawning to 0.39, RB rearing to 0.64.
  - `mad` still keeps −32 % BT and −76 % GR stream rearing against `cw`.
  - #300's `cw`-favouring verdicts were the discharge gap.
- **Not filled:** 1,862 km of NULL-value rows in 12 northern groups. The tributaries
  there are NULL too.
- `research/habitat_discharge_models.md`, "Filling discharge on river-polygon main stems";
  RUNBOOK §7. Archive: `planning/archive/2026-10-issue-305-discharge-fill/`.

**Facts not worth re-deriving:**
- **"Most edge 1250 has no discharge" holds only province-wide.** Inside the 123 covered
  groups it is 22 % (6,243 of 28,122 km), and two-thirds of that is rows absent from the
  table.
  - The Beatton (UBTN) has no row anywhere along its line.
  - A downstream-line fill would have given it the Peace's value.
- **Superseded 2026-11-29 (#511): fresh 0.57.0's `frs_col_join()` types a subquery's columns from the source;** `.lnk_discharge_join()` still adds its own columns, for its per-group reset. What this said then: **`frs_col_join()` types a subquery's columns `text`.** prepare adds `mad_m3s` as
  `double precision` itself. Otherwise fresh's `BETWEEN` fails on the first `mad`
  classify.
- **The fill state is recorded, not re-derived:**
  - `<schema>.log.discharge_fill` per WSG, which the validator checks;
  - `built.csv` per variant × WSG, from which the score reads it.

  A pre-#305 row reads as raw, which is why #300 re-scores within 7.4e-15.
- **Masking one valued line tells nothing about long gaps.** Neighbours share a
  fundamental watershed. At a 10 km gap the upstream fill runs −26 % (median), and it
  never wrongly admits a line at any MAD minimum.

## Status (2026-10-03) — `cw` against `mad`, scored on observations (#300)

**`mad`'s most-used loss is not a threshold: it is river-polygon main stems with no
discharge.**
- At `default_tuned`'s landed pair, `mad` keeps −36 % BT rearing, −82 % GR and −4 % RB
  against `cw` on #302's held-out WSGs. This is the first build of the pair; #302's P10
  rows were lower bounds.
- `cw`-only water splits in two:
  - **No `mad_m3s`.** For BT rearing, 504 km, mostly edge type 1250, holding 204 of 246
    locations at 2.7× the core rate.
  - **Below the MAD minimum.** For BT rearing, 4,459 km at 0.22 of the size-matched core.
    The minimum removes little-used water; the discharge layer is missing on main stems.
- Size-adjusted verdicts: `cw` is closer for BT and RB spawning. `cw`-only is used like
  habitat for BT rearing (0.71) and GR spawning. GR rearing is 0.49, with no size control
  possible (no small-water core). RB rearing reads both ways.
- **Fill discharge on main stems before any group moves to `mad`.**
- `research/habitat_discharge_models.md`, "`cw` against `mad`"; archive
  `planning/archive/2026-10-issue-300-cw-vs-mad/`.

**Facts not worth re-deriving:**
- **The harness compares models now.**
  - `--base=<bundle>` (the base row's `equals_bundle`).
  - Model-only variants: no column, on `mad`, stepping from the base.
  - `model_{bands,size,reason,verdict}.csv`, with stream-order classes merged until the
    core holds 10 locations.
  - `--step=bundles` writes bundles only; #302's regenerate byte for byte at v0.58.0
    (from #307 to #331, `--base=default` stopped: "variant … equals default").
  - Re-scoring #284 and #302 reproduces their outputs.
- **The local fwapg DB runs in colima, not Docker Desktop** (`docker context`: `colima`).
  Its disk was grown 200 → 300 GiB on 2026-10-03 (`colima stop && colima start --disk
  300`), which stops every container. `fresh-db` comes back (`unless-stopped`); other
  containers do not.
- **Size adjustment needs a small-water core.** BT's rearing ratio went 0.33 → 0.71, while
  GR merged to a single class and stayed at its pooled ratio.

## Status (2026-10-02, late) — MAD ranges for BT, GR, KO and RB in `default_tuned` (#302)

**`default_tuned` now carries mean-annual-discharge ranges for the four species
`default` then left without one (it has width-converted ones since #307); they are inert
while every group is on `cw`.**
- Values (m³/s, maxima open): BT 0.078 / 0.078, GR 0.96 spawn / 0.97 rear, RB 0.011 /
  0.019, KO 0.57 (unscored). Scored on held-out WSGs by a rule fixed before the build;
  every P10 → P05 loosening was refused except RB spawning.
- **Cost before moving any group to `mad`:** at least −33 % BT and −82 % GR stream
  rearing against `cw` on the held-out WSGs. Stream size and sampling effort are not
  separated; a size-stratified core is the next tuning. `research/habitat_discharge.md`,
  "Values in force" (the cost against `cw`: `habitat_discharge_models.md`); archive `planning/archive/2026-10-issue-302-mad-thresholds/`.

**Facts not worth re-deriving:**
- **The variants harness scores MAD ladders now:** `model` / `set` columns, an anchor
  rung (cw base → first `mad` rung, taken by construction), `_min` loosens downward, a
  MAD ladder's core is its rungs only (the cw base cuts on width), `--floor`,
  `--working-prefix` derived from `--prefix`. #284's re-score reproduces all ten outputs.
- **Build classifiers from fresh's compiled SQL, never from `rules.yaml`.** fresh's
  `L` rules include reservoirs (fresh issue drafted, not filed). Before fresh 0.38.0 its
  main rear predicate also ignored a W rule's `wetland_ha_min`, and before 0.37.0 a rear
  size range gated the `lake_rearing` / `wetland_rearing` buckets (#311 pinned v0.39.0).
- **`elevation_adjusted.csv`'s band classes are not the bands.** A segment takes the first
  step whose flags differ, so an anchor's `removed` class is only what no rung restores.
  Quote `bands_pooled.csv` for a band's rate.

## Status (2026-10-02) — the validator scores each group on its own model (#299)

**`lnk_habitat_validate()` re-tests a `mad` group on discharge, not width.**
- **One rule for the model:** fresh's `.frs_habitat_models()`, through `.lnk_wsg_model()`,
  for classify and validator both. The method table is the one in the `cfg` you pass, so
  swap it on that object; `lnk_pipeline_classify(method_csv =)` is invisible to it.
- **Labels are shared** (`fails_width` means the group's size); `model` / `mad_m3s` split
  them. **`no_mad_threshold`** is a `mad` miss a MAD range alone would admit.
- Evidence: `data-raw/logs/habitat_validate_299/`; archive
  `planning/archive/2026-10-issue-299-validate-mad/`.

**Facts not worth re-deriving:**
- **"Persisted TRUE, predicate FALSE" cannot catch a wrong model.** A cw predicate on a
  `mad` run is looser, so the error shows as `post_predicate` (27 BT rearing misses on
  ADMS), never as a disagreement.
- **`no_mad_threshold` is a floor, not a count, and cannot score a fix**: same-cause
  misses also read `width_null` / `fails_gradient_and_width`, and once a range exists the
  label cannot fire. Score MAD thresholds with capture, cost and the band score.

## Status (2026-10-01) — per-WSG `cw`/`mad` habitat model threaded (#286)

**Each bundle's `parameters_habitat_method.csv` reaches fresh as `params_method`.**
- **The table:** all `cw`, a frozen copy of bcfishpass `example_newgraph`. Putting a
  group on `mad` is a reviewed row edit.
- **`mad_m3s`:** on the working streams only, never persisted.
- **fresh pin:** v0.36.2 (floor 0.35.0) at the time; v0.39.0 (floor 0.38.0) since #311.
  Cyphers must be re-prepped before the next dispatch: the preflight asserts the
  argument and hard-fails otherwise.
- **Mechanics:** RUNBOOK §7 "Channel width or discharge, per watershed group". Evidence:
  `data-raw/logs/params_method_286/`.

**Facts not worth re-deriving:**
- **Never give a bundle file `source: https://github.com/smnorris/bcfishpass` unless you
  want it csv-synced.** `sync_bcfishpass_csvs.R` selects on that exact string and
  auto-merges byte drift. A frozen copy uses another `source` plus `derived_from`.
- **A `mad` group with no discharge loses all stream habitat silently.** BULK has none.
  Waterbody rules (L/W, `thresholds: false`) inherit nothing under either model, so BT
  keeps wetland rearing under `mad`.
- **fresh 0.36.0 reversed `frs_db_conn()`'s precedence** (`PG*` first). `lnk_db_conn()`
  still reads `PG_*_SHARE` first; on a machine with both groups set they connect to
  different databases.
- **`lnk_habitat_validate()` scores each group on its own model** (#299), from the
  `cfg` it is given; `no_mad_threshold` names a species with no MAD range.

## Status (2026-09-29) — #284 step 5: BT `rear_gradient_max` 0.1349 scored and held

**Threshold variants are scored on one shared segmentation, never on two full runs.**
- `data-raw/habitat_variants_build.R` models a closure once under `default` into
  `score284_default`, keeps the focal working schemas, and re-classifies each variant
  (a thin bundle, one cell changed) into `score284_<variant>`.
- `data-raw/habitat_variants_score.R` scores each ladder step with the new
  `lnk_habitat_validate_band()`: locations per km on the segments the step moves,
  against the core every step agrees on. Held-out WSGs decide.
- Inputs are data (`data-raw/habitat_score/`). Method and results:
  `research/habitat_scoring.md`, "Step 5".

**Facts not worth re-deriving:**
- **Power first.** A counts-only check before the build showed the planned held-out set
  could decide one step in six (`data-raw/logs/habitat_score_284/power_windows.*`).
  BT was widened to eight held-out WSGs, and CH dropped: unscorable, spread thin.
- **Result.** Steps to 0.1349 take (ratio 0.60 and 0.71; 0.75 and 0.89
  elevation-adjusted). 0.1449 does not (8 found, 25 expected). The change adds
  1,105 km of BT rearing (+5.8 %) across the 12 WSGs, from 2 % (BABL) to 9 % (KOTL,
  UARL); `habitat_change.csv`.
- **Elevation confounds gradient.** Core BT rearing thins 24.6 → 10.2 per 100 km from
  the low to the high third, and steep bands sit high. Weights instead of cutoffs went
  to a separate biology issue, the biology first.
- **The n ≥ 10 floor on locations *found* cannot refuse a band fish avoid.** A floor on
  locations *expected* at the core rate can. Both readings are in `verdict.csv`; they
  agreed here, and the choice is open.
- **Resume trusts nothing it cannot prove.** A base WSG is reused only when its log row
  is clean at this HEAD and its digest sits in the same `--out`; `built.csv` is per
  variant × WSG. Code-check took five rounds to get there (`planning/archive/2026-09-issue-284-step5-scoring/`).
- Loosening a rearing cutoff can **remove** a little rearing (1.1 km against 1,365 km):
  clusters merge.

## Status (2026-09-26, late) — observation validation (#283)

**`lnk_habitat_validate()` scores a run against fish, not against bcfishpass.**
Capture on accessible / spawning / rearing, cost in km, miss reasons from the
bundle's own predicates with gradient and width relaxed, and FISS absences.
Driver: `data-raw/habitat_validate.R --bundles=<config>:<schema>,...`. Method,
baseline and the step-5 command: `research/habitat_validation.md`.

**Facts not worth re-deriving:**
- **fresh#218 is a join artifact, not duplication.** Every persist table is unique
  on `(id_segment, watershed_group_code)`; a bare `id_segment` join fans out 22x
  (#203). Join on the full key and the persist schemas are fine.
- **`default`'s `pipeline.schema` is `fresh`, which the bcfishpass bundle writes.**
  So `schema` is required, and the function stops if `<schema>.log` records a WSG
  under another config. `fresh_default` was built by overriding the schema.
- **CH spawn-staged capture is the overlay.** 237 of 245 locations sit in
  `user_habitat_classification` spawning reaches that `default` forces. Read
  `share_*_outside_uhc`.
- **BT rearing 0.1349 scores in-sample** (it is the P95 of the same locations);
  hold records out via the `observations` argument.
- A FISS site that caught fish but listed no species is **not** an absence. That was
  63 % of BT absences in the first draft. `toupper(NULL)` is `character(0)`, which
  made an absent `--wsgs` select zero WSGs, and only running the driver found it.

## Status (2026-09-25) — per-bundle habitat thresholds (#282); #284 parked

**Thresholds now live in the bundle.** Every bundle declares
`parameters_habitat_thresholds.csv` under `files:`; classify/connect resolve it
from `cfg` and fall back to fresh's copy only for a custom bundle that declares
none. The `bcfishpass` copy is a frozen parity input. Runs log the values in
`<persist>.log_parameters_habitat_thresholds`. `default_tuned` (thin,
`extends: default`) is where #284's calibrated CH/BT values land. RUNBOOK §7
"Where habitat thresholds live" has the details, including which columns are
carried but never applied on link's rules path (edge types; MAD only in groups a
bundle's `parameters_habitat_method.csv` puts on `mad`, #286) and that
`rear_lake_ha_min` needs a rules rebuild.

**`extends:` was broken for provenance until a bundle actually used it.**
Inherited provenance resolved against the child dir (every inherited file
"missing", `config_drift` always TRUE), `config_hash` named inherited files by
absolute path (host-dependent), ignored the parent's `config.yaml`, and a depth-3
chain did not load. All fixed; hashes of non-extends bundles are unchanged.

**Superseded 2026-10-23 (#367, link 0.68.0): full builds are reproducible.** What
this said then: two identical ADMS runs differed by one segment, because the
PSCIS→modelled crossing pick tied when two modelled candidates shared a
`linear_feature_id`. Since 0.68.0 ADMS and ELKR built twice are identical in every
persisted table; see the 2026-10-23 status.

## Status (2026-09-26, late) — observation pooling is data (#290); #284 step 5 unparked

**Which observation species count as which model species is a bundle tracker now, not code.**
- `configs/default/species_pooling.csv` holds one dated, sourced row per decision, scoped to a region, sub-region or WSG.
- `inst/extdata/wsg_regions.csv` is package-level geography: the region is the first segment of each group's *outlet* wscode.
- `species_groups.csv` lets either side of a row be a group.
- `lnk_species_pooling()` resolves it and knows no species.
- **DV → BT pools in the Fraser, Mackenzie and Columbia/Kootenay, and in the Skeena only above Hazelton** (the sub-region `Skeena above Hazelton`: BULK, MORR, KISP, BABL, BABR, SUST, MSKE, USKE). Everything unlisted is not pooled.
  - **Why the split:** interior DV is a legacy name (the DV share of char records is ~90 % before 1990 and under 15 % after 2000). Skeena DV is not: 86 % or more in every decade, and 85 % of Skeena DV streams were re-sampled and still recorded DV. The Skeena split was the operator's call, 2026-09-27.
  - **The optional `obs_year_max` column** limits a row to records dated in or before a year; undated records do not qualify. It is empty in the seed.
- The state of knowledge lives in `research/species_pooling.md`, with the scenarios from `data-raw/species_pooling_evidence.R`.
- **Do not re-hard-code a species pair anywhere**; add a row.
- **`default_tuned`'s BT `rear_gradient_max` of 0.1349 hangs by a thread.**
  - Under the split, the pooled P95 is 0.1309, which clears the 0.13 line that would give 0.1249 by 0.0009.
  - With no Skeena pooling, or with interior pooling limited to pre-1995 records, it gives 0.1249.
  - #284 step 5 scoring should test both values.

**Facts not worth re-deriving:**
- **The region rule alone moved no #284 or #283 number** (all 55 + 59 WSGs are in pooled regions). **The Hazelton split does move them:** 852 DV records in LSKE, KLUM, LKEL and ZYMO drop out. No #284 verdict changes.
- **Where the new rule bites:** 29 BT-present WSGs in the Nass, Stikine, Taku, Yukon and the coast, which pooled before and do not now.
- **"No tracker" means no pooling in the resolver**, but the validator's list default (global DV→BT) is kept for back-compat. The driver resolves pooling **once**, from the first bundle declaring a tracker, and applies it to both bundles.
- **Two presence tables must agree, WSG by WSG**: the pooling bundle's and each scored bundle's. Both drivers stop if they do not, and the comparison is keyed by WSG, never by row position (review found the row-position version).
- **The #284 obs producer is not bit-reproducible.** A double-precision `sum(length_metre)` gives 1-ulp differences in `candidates.csv` between identical runs. This is pre-existing: #293.
- **Hand-kept `consumed_by` file:line refs drift on every edit above them.** The two new dictionaries are now test-checked with a whole-token match.

## Status (2026-09-26) — v0.51.1: first calibrated threshold in `default_tuned` (#284; step 5 open)

**`research/habitat_thresholds.md` is the staging table for tuning CH/BT numbers.** One
verdict per threshold (observation use vs accessible availability, FISS sites, literature).
One cell moved: BT `rear_gradient_max` 0.1049 → 0.1349. `default` and `bcfishpass` are
untouched, and everything is **unscored** until #283's validator exists. Producers:
`data-raw/query_habitat_thresholds_{obs,fiss}.R`.

**Facts not worth re-deriving:**
- bcfishobs carries **no life stage or activity for BT at all**. DV records are pooled with
  BT as the primary BT evidence (operator call, 2026-09-26: inland DV are bull trout under
  the other name, and coastal biology is treated as equivalent). BT-only is kept beside it
  as `evidence_role = comparison`.
- Observations **are** the pipeline's break points. 99 % sit within 1 m of a segment
  boundary; use the segment *starting* there (upstream), or joins double-match.
- The rearing bridge (`cluster_bridge_gradient`) governs only rearing **above** spawning:
  `.frs_cluster_both()` keeps a cluster with spawning anywhere upstream, with no gradient
  test.
- River polygons with NULL width fail the river rule's `channel_width [0, 9999]` (a
  `BETWEEN`), so they drop out of habitat. There is an unfiled draft in the #284 archive.
- FISS data-submission site data (width, gradient, effort, no-fish-captured) is parsed by
  a private repo. Commit aggregates only here, because link is public.
  `average_gradient_percent` there holds proportions.
- About a third of CH observation locations in `fresh_default` are lower Fraser / coastal
  Skeena (ocean-type runs), so the WSG set is not "interior only".

## Status (2026-09-01) — v0.49.0: provenance gaps closed before the 217-WSG run (#262, #257)

**Two of the four reported gaps were wired and unfed; a third named the wrong
source.** `run_label` has been threaded to the INSERT since #127 — NULL only
because nothing set `LNK_RUN_LABEL`. `.lnk_bcfp_log_current()` has been called at
run open just as long — NULL because it queries `bcfishpass.log` and local docker
fwapg holds **zero** `bcfishpass` tables. Building what the issue literally asked
for would have added code beside working code twice and recorded a wrong value the
third time. **Measure before characterising, even when the issue is your own.**

**New: `run_uid`** (one per dispatch, all hosts) beside `run_id` (one per WSG,
the PK) and `run_label` (operator text). **New `<schema>.log_recompute`** — the
recompute rewrites `streams_access` / `streams_mapping_code`, which is what
ships, and logged nothing. **bcfp pin is tunnel-free**, three tiers, with
`bcfp_pin_source` recording which answered; `bcfp_model_run_id` stays NULL there
because `log.json` has no such key, and that is correct. **`link_dirty` means
something again** (#257).

**Four traps worth not re-learning.** `on.exit()` at an Rscript's **top level
never fires** — measured on both `stop()` and `quit()`; `wsg_recompute_one.R`
already carried two dead handlers, the likely source of #246's 49 orphaned
`zz_lnk_mc_scratch_*` tables. `system2()` shell-quotes the command but pastes
**arguments raw**, so `:(top,exclude)`'s parens were eaten by the shell and the
dirty predicate returned `NA` for every input. **psql does not interpolate
`:'var'` inside a dollar-quoted string** — parameters reach the assertion block
via `set_config`. And an env var **exported on the local leg does not cross
ssh**: `LNK_RUN_UID` had to go into the ssh command string too, exactly as
`LNK_GUARD_DOWNSTREAM` did in #227.

**Both the shell-quoting and the psql one were found by running the code, not by
reading it** — each reads perfectly and fails at run time. So did the biggest
one: an end-to-end model+recompute showed the recompute row landing with
`run_uid` NULL, because the env default was wired into `lnk_pipeline_run()` only.
Every unit test passed the value explicitly and so never exercised the default.

`study_area_verify.sql` now takes `-v run_uid=` and **asserts via `RAISE`**, with
`-v expected_n=` supplied from outside — deriving the expected set entirely from
`fresh.log` is circular, since a WSG that never logged vanishes from "expected".
`data-raw/study_area_verify_negative.sh` proves it fails when it should *and
passes when it should*. Suite 1825 pass / 0 fail (HEAD baseline 1719), 16
warnings both sides.

## Status (2026-08-31, late) — first provenanced multi-host run; scope decided; public-repo hygiene

**34 field WSGs modelled across three hosts, verified against the DB rather than
an exit code.** Run `20260831_232553`: 19 on m1 (Fraser), 9 + 6 on two cyphers
(Peace, Skeena). 158 min, ~$0.83. Every post-condition passed — per-host
completeness 19/19 + 9/9 + 6/6, consolidate 2/2, burn clean, coverage verified,
116 compare rows across 34/34. `fresh` grew **93 → 95** (BOWR and PINE modelled
for the first time). Cypher rows carry `fresh_sha` — #246's acceptance criterion,
`NA` on every cypher before that work. Reusable checker: `data-raw/study_area_verify.sql`.

Measured, and they now drive planning: **modelling 83 min, recompute + compare 55
min.**

**Correction 2026-09-02: the recompute runs over the RUN's WSGs, not the whole
schema.** This paragraph used to say the opposite, and the conclusion drawn from
it — that the recompute does not scale with scope, so parallelising it beats
adding machines — does not follow. `ALL_WSGS` is the union of the host buckets
(`study_area_run.sh:1306`), and the 2026-09-01 run logged
`post-consolidate recompute (lnk_access, 34 WSGs, -j4)` for a 34-WSG run against
a 95-WSG schema. Whatever was true when this was written, #205 (cheap
access-only recompute) and #250 (parallelise) changed it and the line was never
updated. It **does** scale with scope, so 217 WSGs means ~6.4x this recompute,
not a constant.

Recomputing all *run* WSGs is deliberate, not sloppy: at ~10 s/WSG it is cheap,
and threshold-filtering by parity is what produced FINA at 75% in May —
"bucketing is now a speed knob, not a correctness lever"
(`study_area_run.sh:1361`). Whether the set can be narrowed to
`run ∪ upstream(run)` at 217 is **#274**, unmeasured.

**Scope decided (#256 closed): all 217 modelable BC watershed groups**, not the
119-WSG closure and not the 34-WSG field set.

**Three operational facts worth not relearning.** Launch long runs **detached**
(`nohup … & disown`) — a tool-managed background process gets reclaimed, which
killed a run at 33 min. **Never touch the repo mid-run**: the dispatcher uses
`pkgload::load_all()` and the recompute re-reads git state for `lnk_stamp()`.
And `fresh_sha` was **NULL on the dispatcher** and non-NULL only on cyphers, so
asserting it everywhere reported a false failure on a healthy m1. **The stated
reason for that was wrong** — corrected 2026-09-01: m1's installed `fresh`
carries `RemoteType: github`, `RemoteRef: v0.33.0` and a `RemoteSha` identical
to the cyphers'. `.lnk_pkg_git_sha()` simply never read `RemoteSha` from the
installed DESCRIPTION. The tolerance was a workaround for an *unread* field,
not an absent one, and **#264 removed both the tolerance and the need for it**
— `fresh_sha` now resolves on every host. Rows logged before v0.50.0 keep the
NULLs.

**link is PUBLIC; the infrastructure repo is PRIVATE; NewGraphEnvironment is a personal account** —
no org policy backstops visibility. 33 host addresses across 101 tracked files
were redacted (`7b83578`), the run now redacts its own logs from the EXIT trap
(`7701ffc`), and `RUNBOOK.md` lost an ssh host alias and credential dates
(`fb07ae8`). None of it was a credential; the cleanup is about how the repo reads
and about link's own rule that infra identity stays in machine-local memory.
Boundary proposal + preserved details are in the infrastructure repo, as is the
pure-infra issue. Open: **#257** (`link_dirty` is `t` on every dispatcher row and is
false — the run's own logs dirty the tree).

## Status (2026-08-31) — v0.47.2 shipped (#246 Phases 1-2; orchestration proven on a real cypher)

**The pre-flight gates exist and are exercised.** #246's Phases 1-2 shipped as
v0.47.0-0.47.2. Root cause of the "silently skips 80 of 119 WSGs" failure was
narrower than the issue stated: `fresh` was declared in **Suggests**, and
`pak::local_install()` resolves hard deps only, so the `Remotes:` pin at
DESCRIPTION was never applied and cyphers ran the image's fresh 0.31.0. Moving
it to Imports fixes it with no change to the pak call. New
`lnk_preflight_fresh()` asserts **symbols, not a version string**, with a drift
guard that walks link's own namespace (not `R/`, which does not exist in an
installed package).

**Four cypher pilots, ~$1.00, four defects** — full record in
`research/run_record_2026_08_31_cypher_pilots.md`, logs in
`data-raw/logs/study_area_run/20260831_*`. Measured rates that now drive
everything: dispatcher **0.0391** vs cypher **0.0872** min per 1000 persisted
segments (**2.23x**), recompute 0.0112, persisted/source ratio ~3.5.

### Three corrections to earlier beliefs — do not re-derive these

1. **A wipe is NOT required for a provenanced rebuild.** #246 Phase 3 proposes
   `DROP SCHEMA fresh CASCADE`. Unnecessary: `lnk_pipeline_persist` replaces per
   WSG (`DELETE ... WHERE watershed_group_code`), and the 93 WSGs in `fresh` are
   a **strict subset** of the 119-WSG run — zero orphans. Re-running overwrites
   everything and adds 26. No destructive step, no empty window.
2. **Only Peace is FWCP.** Fraser and Skeena are **HCTF** (provincial). "The 3
   FWCP study areas" was wrong and propagated into several docs.
3. **Field scope != model scope.** A GIS project's `watershed_groups`
   (in its `project.yml`) is where crews collected; the reporting repo's
   `wsg_code` is what is modelled. Peace is 8 vs 16.

### Scope, honestly

The "provincial" 119 is the drainage closure of *current* focal areas — BC has
246 WSGs and **217 are modelable**. All-BC is 1.76x the work (4.49M vs 2.56M
source segments), so "look anywhere" means 217, not 119.

Estimates at m1+3 cyphers: field scope (34 WSGs) ~1.7h, the 119 ~4.3h, all-BC
~7.3h. The serial recompute becomes the bottleneck past m1+5 — **#250**
(parallelise it) is worth more than three extra machines.

**Primitives refreshed 2026-08-31 21:45** on m1; the vintage gate passes at its
7-day default. Open: **#246** (Phases 3-5), **#247** (`snapshot_stamp` — superseded in scope
by #265). #250 and #257 closed; #262 closed by v0.49.0.

## Status (2026-08-06) — v0.45.1 shipped (WSG drainage closure rebuilt; #227 re-scoped)

`public.wsg_outlet` is **gone as a concept**, not repaired. `fresh@v0.33.0` (fresh#214/#215) rebuilt `frs_wsg_drainage()` on per-group outlet **points** (`blue_line_key` + `downstream_route_measure`) tested with the measure-aware `whse_basemapping.fwa_downstream()`; outlets ship in fresh at `inst/extdata/wsg_outlet.csv` (246 rows, generator `data-raw/wsg_outlet.R`) and reach the DB as a `VALUES` list, so **no table is needed in any database**. Adopted here in #238. The closure-mode `test-lnk_wsg_resolve.R` tests pass again and the suite is clean.

**The old derivation was also wrong, and the missing table was masking it.** `nlevel(wscode_ltree) ASC` picks the shallowest code appearing *anywhere* in a group — including polygon slivers. MORR (Morice) clips a 2-segment, 0 km, order-1 piece of the Bulkley-coded line `400.431358` next to 1,236 segments and 275 km of the order-8 Morice line, so the Bulkley appeared to drain through the Morice. Province-wide: 62/246 groups had over-shallow outlets, 167 distinct outlets for 246 groups, and the 14-group Fraser cluster (all wscode `100`) fell through to an **alphabetical** tiebreak that put LFRA seventh — breaking the DS-first guarantee cross-WSG `;DAM` depends on. **Correct rule: filter to the group's max stream order FIRST, then shallowest code, then lowest measure.** A single ltree can never order two groups on one stem; the 4-arg ltree-only `fwa_downstream` returns FALSE for `UFRA → LFRA`.

**Closures are now tighter** — `PARS + BULK` gives 9 WSGs, not 15 (drops LKEL, MSKE, USKE, LBTN, MORR, FINA, all correctly). Study-area buckets built before and after are **not comparable**; earlier runs were over-inclusive rather than short, so their results stand. **Gotchas:** `lnk_db_conn()` lands on whatever `PG_*_SHARE` names (here the `bcfishpass` reference DB), while `data-raw/study_area_wsgs.R` hardcodes a local docker `fwapg` — two databases, different load states (#222); docker `fwapg`'s `fwa_watershed_groups_poly` has NULL code columns, so derive from `fwa_stream_networks_sp`, which is populated in both. **#227 re-scoped** to just the single-WSG downstream-state guard — its body carries a three-tier design (auto-pass via a 2.4 s `cabd.dams` spatial check, fail loud, override recorded in the #127 run log) and is buildable now the closure is correct.

## Status (2026-08-28) — v0.46.0 shipped (#227 downstream-state guard)

`data-raw/wsg_run_one.R` had stated the DS-first precondition in its header since #175 and **nothing enforced it** — accessibility reads the *already-persisted* barriers of downstream WSGs, so an out-of-order run marks dammed-off segments accessible and exits 0. New exported **`lnk_wsg_downstream_check()`** verifies it. **The predicate is PATH, not membership** — that distinction is the whole design: flagging when a downstream *group contains* a blocking dam fires on BULK (18 dams across LSKE/KISP/KLUM, none below its outlet), which is the issue's own example, and would train operators to override reflexively. Testing each dam with measure-aware `fwa_downstream()` from `fresh::frs_wsg_outlets()` gives PARS its three real dams (Peace Canyon, Site C, Bennett), SLOC the Brilliant Dam, BULK nothing. ~0.5 s. **Do not "simplify" it back to membership** — `RUNBOOK.md` §8c carries the measurement for exactly that reason.

The guard applies link's filters by **sharing** the pipeline's SQL: the `cabd` / `matched` CTEs live once and are consumed by both `.lnk_pipeline_prep_dams()` and the probe (parameterized on source — staged tables vs inline `VALUES`). Refactor verified behaviour-preserving against a golden capture taken first (ADMS/KOTL/PARS byte-identical). Override needs a written justification (bare `TRUE` rejected) and lands in `<persist>.log.notes` beside `wsg_upstream`. `study_area_run.sh` exports `LNK_GUARD_DOWNSTREAM=warn` on **both** legs (local *and* inside the ssh string — missing the second means cyphers hard-fail and WSGs get *skipped*, which `lnk_access(merge=TRUE)` cannot repair); `wsg_recompute_one.R` re-runs it in `error` mode post-consolidate, which is what makes `warn` a deferral rather than a hole. **Also fixed a v0.45.0 defect:** `.lnk_log_create_tables()` built the log tables but never the schema, so a brand-new persist schema failed — the log opens before `persist_init` by design, and every schema tested until now already existed. Follow-up **#244** (`cabd_additions` dams carry `barrier_ind = t` but psc NULL, so they can never become barriers).

## Status (2026-07-11) — #231 closed misdirected; #232 opened (crossings parity)

**Key correction (do NOT re-rabbit-hole):** the pipeline builds `<schema>.crossings` **from DB primitives** (`lnk_pipeline_crossings` → `.lnk_crossings_union`: PSCIS + `fresh.modelled_stream_crossings` + CABD), **not** from `crossings.csv`. The CSV read at `lnk_pipeline_load.R:100` is **vestigial** — the union drops + rebuilds the table before break/classify/mapping_code touch it. So #231 ("consume weekly crossings.csv; repoint pipeline off fresh") was **closed as misdirected**; lessons in `planning/archive/2026-07-issue-231-crossings-from-primitives/README.md`. Freshness lever = `data-raw/snapshot_bcfp.sh` reloading the primitives into the **`fwapg`** DB (last load ~2026-05-26; `lnk_db_conn()` defaults to a `bcfishpass` DB that LACKS them). Opened **#232** — confirm link's built crossings ≈ bcfp's complete `crossings_vw` (the parity reference). Aside: `crossings.csv` was published to `s3://newgraph` before we realized the models don't consume it — **db_newgraph#16** tracks reconsidering that dump.

## Status (2026-07-31) — v0.44.3 shipped (#233 config dictionaries + ownership boundary)

Both config CSVs now have data dictionaries: `configs/dictionary_dimensions.csv` (renamed from `dimensions_columns.csv`) and the new `configs/dictionary_parameters_fresh.csv` (19 rows — type, group, `owner`, `consumed_by`, default, description). **The point was not documentation, it was stopping the re-derivation:** the fresh↔link `parameters_fresh` column-ownership split had been settled long ago by [fresh#129](https://github.com/NewGraphEnvironment/fresh/issues/129) (fresh 0.12.7 *removed* `observation_*` — "fish passage interpretation belongs in link, not the network engine") but was only findable by archaeology through two repos' planning archives, so it kept getting re-worked from scratch. It is now the `owner` column — **14 fresh-owned engine params, 5 link-owned `observation_*`** — read by `audit_configs.R` §3b instead of a hardcoded `grepl("^observation_", ...)`, and written up in [`RUNBOOK.md`](RUNBOOK.md) §7 "Who owns which `parameters_fresh` column". Adding a link-owned column is now a dictionary edit, not a regex edit.

**Two findings from machine-verifying every `consumed_by` file:line (24/24) rather than inferring them:** link never reads the nine `cluster_*` columns at all — it only passes the frame through (`lnk_pipeline_connect.R:107`) to fresh's `.frs_run_connectivity()`; and **`rear_gradient_min` is read by no code in either package** (recorded as unused, not dropped — fresh owns that schema). **Gotcha worth knowing:** the bundles carry *different* column subsets — bcfishpass `dimensions.csv` has 30 columns to the three `default*` bundles' 32 — so any dictionary/coverage check must assert against the **union**, never a single bundle. Guarded in two layers because `data-raw/` is `.Rbuildignore`d and never runs for an installed package: `tests/testthat/test-dictionaries.R` (+23, the CI-side guard) and the audit's coverage / reverse-consistency / missing-dictionary flags (negative-tested — dropping one row exits 1). Also removed `audit_configs.R`'s hardcoded `setwd()` to a home-directory path: the script now derives its repo root from its own location and resolves paths via `repo_path()`, so it runs from any cwd and mutates none. Open follow-ups unchanged: **#224**, **#225**, **#227** (the `public.wsg_outlet` builder — its absence is the one standing test failure, `test-lnk_wsg_resolve.R:138`).

## Status (2026-07-04) — v0.44.1 shipped (#226 vignette accessible_km)

Extended the PARS vignette with an **Accessible habitat (km)** section proving `accessible_km` bcfp-equivalence (link 6,822.5 vs bcfp 6,822.9 km BT, **−0.01%**; table from cached `inst/vignette-data/pars_accessible.rds`). **Gotcha that bit hard:** "regenerate the vignette artifacts" was NOT docs-only — the two persist configs drift in segmentation because only WSGs re-modelled post-#223 are dense. `fresh` (bcfp config) had PARS at 97,538 segs but `fresh_default` (default/grayling) was still pre-#223 (48,558); the gpkg's single `streams` layer joins `fresh` geometry to `fresh_default` `mapping_code_gr` on `id_segment`, so a naive regen attaches grayling tokens to mismatched geometry → corrupt GR map. Fix: re-model the lagging config (`data-raw/wsg_run_one.R` + `merge=TRUE` recompute via `wsg_recompute_one.R` for cross-WSG `;DAM`) so both share segmentation; `wsg_vignette_data.R` now carries a **segmentation-parity guard** that refuses a mixed build. Any cross-config artifact joined on `id_segment` must verify both sides share segmentation first. mapping_code parity refreshed 99.04%→98.91% (denser post-#223). Open follow-ups unchanged: **#224**, **#225**, **#227**.

## Status (2026-07-03) — v0.44.0 shipped (#221 + #223 accessible_km)

Fixed the BT/ST `accessible_km` over-credit: streams now break at **every** gradient frontier (`lnk_pipeline_prepare.R` unions the raw per-model positions into `gradient_barriers_minimal`, not the `frs_barriers_minimal` reduction) — matching bcfp. Added the `accessible_km` roll-up column + `lnk_rollup_wsg()` (#221). Proven across 11 WSGs × 8 species: `accessible_km` 44/44 within 0.05%, habitat holds (parked BULK SK = fresh#190). Validator/proof: `data-raw/parity_crosssection.R` + `research/parity_accessible_habitat_2026_07_03.md`. **Gotcha that bit hard:** `fresh.streams_vw_bcfp` spawning/rearing/access_<sp> are coded 0/1/2/3 → parity uses `IN (1,2)` (a `= 1` under-counts; see `research/bcfp_view_column_coding.md`). Segment count now 2–3.5× (bcfp-matching; intersects #205). Open follow-ups: **#225** (rename `gradient_barriers_minimal` → `gradient_barriers_break`), **#226** (vignette accessible_km demo), **#227** (`wsg_outlet` builder + single-WSG guard; relates to #222), **#224** (bcfp `dam_dnstr_ind` reservoir-inflow quirk — reference-side, not ours).

The 2026-05-25 handoff below (#175 study-area parity) is **complete/superseded** — kept for history.

## Status (2026-05-25) — ACTIVE HANDOFF (#175 study-area mapping_code parity)

**Picking up? Read [`planning/active/task_plan.md`](planning/active/task_plan.md) + [`progress.md`](planning/active/progress.md), then [`research/study_area_run.md`](research/study_area_run.md) and [`RUNBOOK.md`](RUNBOOK.md).** Branch `175-promote-with-mapping-code-flag-to-stand` (pushed, `34b0cd3`). Built a lean tunnel-free, single-dispatcher study-area parity runner (`data-raw/study_area_run.sh` + `study_area_wsgs.R` / `wsg_run_one.R` / `study_area_compare.R`); ran all 3 study areas (50 WSGs) — **authoritative parity median 99.66%** ([`research/provincial_parity_2026_05_25.md`](research/provincial_parity_2026_05_25.md)).

**THE key finding:** per-segment mapping_code parity needs a **post-consolidate recompute** — drainage-closed + DS-first per-host is NOT sufficient (downstream barriers can be cross-bucket / late-in-order; FINA 75%→99% only after re-modelling on the full consolidated barrier set). The recompute is the correctness guarantee; bucketing is just a speed knob. **Next: build #205** (cheap access-only recompute reusing persisted streams/habitat — the current full-pipeline recompute is ~2× on diverged WSGs), then one clean driver-automated run, then annotate the genuine divergences (UNRS reservoir, SETN salmon) + ship. Filed #204 (persist shape-drift) + #205 (cheap recompute). Do NOT start over — the methodology is solved.

## Status (2026-05-19)

Tour-prep complete. Pipeline + comparison are decoupled (#168), the orchestrator runs autonomously (#172), and the QGIS bcfp-shape symbology path is tunnel-free (#187). One local dispatcher drives the cypher workers unattended.

Recent shipped work (v0.36 → v0.40):

- **v0.36.0** (#162) — `lnk_compare_wsg` + provincial parity annotated CSV (single-source-of-truth taxonomy). 5-host orchestrator. Methodology audited on ADMS/SETN/HORS/BULK/THOM (0 UNEXPLAINED at |diff_pct|≥2%).
- **v0.37.0** (#168) — Decoupled bcfp compare from link modelling pipeline. New `lnk_pipeline_run()` (modelling umbrella) + `lnk_compare_rollup()` (reference-agnostic comparison reader). PG-state resume gate via `link:::.lnk_wsg_persisted()` replaces brittle RDS-existence check. Species auto-discovered from PG.
- **v0.38.0** (#172) — Provincial-run autonomy + 8-script noun_verb rename. `wsgs_run_pipeline.sh` / `wsgs_dispatch.sh` / `wsgs_run_host.R` accept `--wsgs=`, `--config=`, `--schema=`, `--no-cyphers`, `--force`. Single-command provincial dispatch.
- **v0.38.1** (#178 Tier 1) — Single-cypher integration test for the autonomous wrapper. Validated cypher spin → prep → dispatch → consolidate → burn cycle. Row-level verification proved consolidate is byte-exact.
- **v0.39.0** (#180, #185) — Additive multi-host runs + bucket-filtered COPY-streaming in `schema_consolidate.R`. `--reset-schema` opt-in; default is additive. Per-source `wgc_tables` enumeration (#185 fix to silent partial-copy bug when source's table set is a subset of destination's).
- **v0.39.1** (#182) — Fail loud on transient cypher prep failures. `data-raw/cypher_prep.sh` replace `set -e` with `set -euo pipefail`; wrap three `| tail -N` pipelines with tempfile + exit-check pattern. Sibling fix to one in the infrastructure repo covering cypher orchestration scripts.
- **v0.40.0** (#187) — Mapping_code tunnel decouple + portable `lnk_mapping_code()` build + `<type>_<role>` rename sweep. Persist `streams_access` + `streams_mapping_code` + `streams_habitat_long_vw` view. `lnk_pipeline_run(mapping_code = TRUE)` builds tunnel-free; access semantics now use link's own per-species barriers (via `blocks_species` predicate from #152). BC: param rename `with_mapping_code` → `mapping_code`, `<role>_species` → `species_<role>`; CLI `--with-mapping-code` → `--mapping-code`. Deprecation shims for one release; removal v0.41.0.

Open follow-ups: #189 (data-drive species residence from `dimensions.csv` — sea-run cutthroat, Dolly Varden); #175 (`lnk_compare_mapping_code` as own family member — unblocked by #187); #176 (`lnk_compare_wsg` → `lnk_compare_run` rename); #177 (persist family reshape); #183 (sibling-host parity hook).

## Architecture

```
bcfishpass CSVs (overrides)  ─┐
DB primitives (crossings)    ─┤→ link (interpret, score) → break_source spec → fresh
bcdata (PSCIS assessments)   ─┘
```

link is connectivity-system agnostic. Column names are configurable parameters with BC/PSCIS defaults. The same functions work for any jurisdiction's crossing data.

## Data Sources

| Data | Source | How |
|------|--------|-----|
| Crossings | database primitives: PSCIS, CABD dams, modelled stream crossings | `lnk_pipeline_crossings()`, per group |
| Override CSVs | `bcfishpass/data/` directory | Filter by `watershed_group_code` |
| PSCIS assessments | `bcdata::bcdc_get_data("7ecfafa6-...")` | BC Data Catalogue API |
| Habitat thresholds | `fresh::system.file("extdata", "parameters_habitat_thresholds.csv")` | Species-specific |

### Override CSVs from bcfishpass

| File | Purpose | Key columns |
|------|---------|-------------|
| `user_modelled_crossing_fixes.csv` | Imagery/field corrections (21k rows) | `modelled_crossing_id`, `structure`, `watershed_group_code` |
| `user_pscis_barrier_status.csv` | Expert barrier status overrides (1.3k rows) | `stream_crossing_id`, `user_barrier_status` |
| `pscis_modelledcrossings_streams_xref.csv` | GPS error corrections (3.6k rows) | `stream_crossing_id`, `modelled_crossing_id` |
| `user_barriers_definite.csv` | User-identified barriers (227 rows) | `blue_line_key`, `downstream_route_measure` |

## Database Connection

`lnk_db_conn()` connects through `fresh::frs_db_conn()` (since 0.87.0, #288), so the two resolve alike: explicit arguments, then the standard `PG*` variables, then `PG_*_SHARE` only when no `PG*` is set (deprecated by fresh, which says so once per session unless every field is given), never mixed, with fresh's 10 s connect timeout and TCP keepalives. Before 0.87.0 link read `PG_*_SHARE` first, so on a machine setting both a bare `lnk_db_conn()` and a bare `frs_db_conn()` reached different databases (#286). DB is needed for match/score/habitat functions that operate via SQL. The override loading and validation can work with any PostgreSQL.

```r
conn <- lnk_db_conn()  # PG* variables, else PG_*_SHARE
```

**Local docker fwapg (dev / parity work).** `lnk_db_conn()` with no args reads whatever the environment names (`PG*`, else `PG_*_SHARE`), which may be the bcfp reference DB — the wrong DB for the `fresh.*` persist. For local-docker work pass explicit args: `lnk_db_conn(dbname="fwapg", host="localhost", port=5432L, user="postgres", password="postgres")`. Bring it up from fresh's `docker/` directory with `docker compose up -d db`. The local DB holds the local `fresh.*` persist + `working_<wsg>` schemas + `fresh.streams_vw_bcfp`; the bcfp reference DB holds `bcfishpass.*`, no `fresh.*`.

**Join persisted `fresh.*` on the full PK** `(id_segment, watershed_group_code)` — `id_segment` is NOT globally unique across WSGs in the consolidated persist, so a bare `id_segment` join fans out cartesian (#203). Length lives on `streams`, not `streams_access` / `streams_habitat_<sp>`.

## bcfishpass reference rebuild cadence

The reference DB's `bcfishpass.*` schema (used as the comparison reference in `compare_bcfishpass_wsg.R`) **rebuilds weekly on Tuesdays around 19:00–23:00 PDT**, fired by an upstream scheduled GHA workflow. Query the cadence + version with:

```sql
-- on the bcfishpass reference DB (dbname=bcfishpass)
SELECT model_run_id, date_completed, model_version
FROM bcfishpass.log
ORDER BY model_run_id DESC LIMIT 5;
```

`model_version` format `<tag>-<commits>-g<short-sha>` (e.g. `v0.7.14-113-ga7373af`) — the trailing SHA is the exact `smnorris/bcfishpass` commit Simon's rebuild used. That SHA is the deterministic ref for matching link's bundle CSVs to the reference DB's input state — required for apples-to-apples comparison.

CSV-sync workflow goal: bundle CSVs in `inst/extdata/configs/bcfishpass/overrides/` should match the reference DB's last-rebuild SHA. Drift between the two means comparison numbers shift for input reasons, not methodology reasons. The sync is `data-raw/sync_bcfishpass_csvs.R`, run weekly by `.github/workflows/sync-bcfishpass-csvs.yml`.

### Pin upstream versions in issue/PR bodies

When an issue or PR body describes upstream behaviour (bcfp SQL, fresh primitives, fwapg, etc.) as the rationale or reference, **pin the upstream version**. Use `<owner>/<repo>@<version-or-sha>` format:

- bcfp: the deterministic ref is `bcfishpass.log.model_version` (e.g. `smnorris/bcfishpass@v0.7.14-125-g6e9cf1c`). Cite `model_run_id` + date alongside for human readability.
- fresh / link / other NGE: tag refs (`fresh@v0.29.0`) or short SHAs (`fresh@f42e86a`).
- fwapg / db_newgraph: same — tag or short SHA.

Without a version pin, "this behaviour exists upstream" claims rot — six-month-old issues end up describing code that no longer exists, and no one knows what was being compared against. Version-pinning makes the issue self-contained and reproducible.

Note: `<owner>/<repo>@<sha>` references a commit; this does **not** trigger GitHub notifications to the referenced repo's participants, unlike an `<owner>/<repo>#<n>` issue/PR reference, which does. In our own issues and PRs, write an upstream `#<n>` reference in backticks.

## Exported Functions

### Core
- `lnk_db_conn()` — PostgreSQL connection factory, through `fresh::frs_db_conn()`: arguments, then `PG*`, then `PG_*_SHARE` (#288).
- `lnk_config(name_or_path)` — load a config **manifest**: paths (`cfg$rules`, `cfg$dimensions`), file declarations (`cfg$files`), pipeline knobs (`cfg$pipeline`), provenance metadata. **Manifest-only — no parsed CSVs.** Cheap to call. Configs may declare `extends:` to inherit from another config. Ships with `"bcfishpass"` and `"default"` variants under `inst/extdata/configs/<name>/`.
- `lnk_load_overrides(cfg)` — materialize the data files declared in `cfg$files`. Returns named list of canonical-shape tibbles. Entries with `source` + `canonical_schema` dispatch through `crate::crt_ingest()`; others fall through to local reads dispatched on path extension. Adding a new source family is a config edit + crate registration — no link R code change.

### Override family: load → validate → apply
- `lnk_load(conn, csv, to)` — read correction CSVs into DB. Two-phase: validate all CSVs before writing any. Multi-file load. Provenance tracking.
- `lnk_override(conn, crossings, overrides)` — find orphans (IDs not in crossings) and duplicates. Non-blocking.

### Match family
- `lnk_match(conn, sources, distance)` — generic N-way matcher on `blue_line_key` + `downstream_route_measure`. Bidirectional 1:1 dedup (closest match wins both directions). Where filters isolated in subqueries. Optional `xref_csv` for hand-curated GPS corrections.

### Barrier rules
- Which crossings are human-made barriers is the bundle's `parameters_barrier_rules.csv` (#341): evaluated in `lnk_pipeline_crossings()` into `crossings.barrier_rule_id` (`.lnk_barrier_rules_apply()`), read by the four barrier sets. Further observation-lift rules per species are `parameters_barrier_lifts.csv` (#236), read with each species' `parameters_fresh` row by `.lnk_lift_rules()`. `lnk_thresholds()`, `lnk_score()` and `lnk_source()` were removed in 0.93.0.

### Rules family
- `lnk_rules_build(csv, to, thresholds, edge_types, strict)` — transforms a species habitat dimensions CSV into the rules YAML format consumed by `frs_habitat()`. Every column is checked against `configs/dictionary_dimensions.csv` (warning, or error under `strict = TRUE`; rendered as `configs/README.md`, #75). Built for `default` (whose dimensions the top-level `inst/extdata/parameters_habitat_dimensions.csv` copies) and the bcfishpass comparison variant.

### Barrier overrides
- `lnk_barrier_overrides(conn, barriers, observations, habitat, exclusions, control, params, to)` — processes fish observations and habitat confirmations into a barrier skip list for fresh. Counts observations upstream of each barrier via `fwa_upstream()` SQL, applies per-species thresholds, unions with habitat confirmations. Control table (`barriers_definite_control` with `barrier_ind = TRUE` rows) blocks override of flagged positions — gated per-species by `params$observation_control_apply` so residents (BT, WCT) can still override anadromous-blocking falls. Habitat path bypasses control entirely (expert-confirmed habitat is higher-trust than observations). Output: `(blue_line_key, downstream_route_measure, species_code)` table that fresh skips during access gating.

### Persist family
- `lnk_persist_init(conn, cfg, species, force_recreate)` — creates the persist schema's tables; adds a missing species' wide-table columns (#204).
- `lnk_persist_write(conn, aoi, cfg, species, schema)` — writes one group's working tables into them (named `lnk_pipeline_persist()` before 0.95.0, #177).

### Pipeline helpers
Six-phase bcfishpass-reproducing pipeline, driven by `lnk_config()` + `lnk_load_overrides()`. Every phase that reads a data table takes both `cfg` (manifest) and `loaded` (the named list from `lnk_load_overrides()`). Callers materialize once and thread `loaded` through.
- `lnk_pipeline_run(conn, aoi, cfg, loaded, schema, dams, cleanup_working, mapping_code)` — modelling umbrella; chains all phases below plus `lnk_persist_init` + `lnk_barriers_unify` + `lnk_persist_write` into one per-WSG call. Writes `<persist_schema>.streams`, `streams_habitat_<sp>`, `barriers`. With `mapping_code = TRUE` additionally writes `streams_access` + `streams_mapping_code` (tunnel-free; v0.40.0). This is the modelling boundary — comparison is separate (`lnk_compare_rollup`, `lnk_compare_run`).
- `lnk_pipeline_setup(conn, schema, overwrite)` — create per-run working schema.
- `lnk_pipeline_load(conn, aoi, cfg, loaded, schema)` — stages the modelled crossing fixes, PSCIS status overrides and field assessments for `lnk_pipeline_crossings()`; builds no crossings table. Reads `loaded$user_modelled_crossing_fixes`, `loaded$user_pscis_barrier_status`, `loaded$crossing_assessments_link`.
- `lnk_pipeline_prepare(conn, aoi, cfg, loaded, schema)` — falls, definite + control, habitat confirms, gradient barriers, `natural_barriers`, barrier overrides, per-model minimal reduction, base segments. Manifest-key gating via `loaded$user_barriers_definite_control` and `loaded$user_habitat_classification` (no DB probes).
- `lnk_pipeline_break(conn, aoi, cfg, loaded, schema)` — sequential `frs_break_apply` in config-defined order: observations → gradient minimal → **barriers_definite (separate break source)** → habitat endpoints → crossings.
- `lnk_pipeline_classify(conn, aoi, cfg, loaded, schema)` — assembles `fresh.streams_breaks` (gradient FULL + falls + **barriers_definite** + crossings, WSG-filtered) and runs `frs_habitat_classify()`. `barriers_definite` enters here directly because bcfishpass appends user-definite post-filter (not via observation override).
- `lnk_pipeline_connect(conn, aoi, cfg, loaded, schema)` — per-species cluster + connected_waterbody.
- `lnk_pipeline_species(cfg, loaded, aoi)` — canonical helper for "species this config classifies in this AOI" (intersects `cfg$species` with `loaded$wsg_species_presence` presence; falls back to `loaded$parameters_fresh$species_code` when `cfg$species` is missing).

### Compare family
- `lnk_compare_rollup(conn, aoi, cfg, reference, conn_ref, species)` — reads `<persist_schema>` (no working schema) + reference DB, returns long-format diff tibble. Species auto-discovered from PG. Reference-agnostic via `reference` arg (`"bcfishpass"` only today). Use for compare-only re-runs against existing PG state.
- `lnk_compare_run(conn, aoi, cfg, loaded, reference, mapping_code, conn_ref, ...)` — the compare umbrella (named `lnk_compare_wsg()` before 0.95.0, #176); bundled convenience wrapper that calls `lnk_pipeline_run() + lnk_compare_rollup()`. For `mapping_code = TRUE` delegates the build to `lnk_pipeline_run`'s mapping_code phase (writes to persist) and then runs the diff against the reference's `streams_mapping_code`.
- `lnk_mapping_code(conn, table_access, table_habitat, table_streams, aoi, table_to, presence, species_resident, species_anadromous, species_spawn_only, cfg, rules_mapping_code)` — portable schema-aware build wrapping `lnk_pipeline_mapping_code()`. Explicit `table_<role>` args (NGE convention) — works against working schema (mid-pipeline) or persist schema (ad-hoc rebuild). Tunnel-free. The QGIS bcfp-shape view consumer entry point (#187).
- `lnk_parity_annotate(rollup, taxonomy, to, tolerance)` — annotates a parity rollup against `research/bcfp_divergence_taxonomy.yml`. Tags each row with `taxonomy_id, class, mechanism, status, refs`. Unmatched rows: `UNEXPLAINED | WITHIN_TOLERANCE | NOT_APPLICABLE`.

### Bridge to fresh
- `lnk_aggregate(conn, crossings, schema, to, config, species, col_id, barriers)` — per crossing and species, the habitat upstream over the whole network (the crossing's stream above it and every tributary, across groups), from a persist schema's `streams` and `streams_habitat_<sp>` (#478, #321). `fresh::frs_aggregate()` refined by bcfishpass's measure-aware `fwa_upstream(..., true, 1)`; exact numeric sums; zeros where nothing is upstream. Writes a long table to `to` (`config`, `species_code`, `spawning_km`, `rearing_km` with connectors out, the stream / lake / wetland split, `rearing_lake_connection_km`), plus `*_belowupstrbarriers_km` given a `barriers` table (to the next human-made barriers upstream). Barriers outside the table (another group's) do not stop the walk.

## Integration with fresh

```r
# link builds the group's crossings; its barrier rules say which are barriers
lnk_pipeline_crossings(conn, "MORR", cfg, loaded, "working_morr")

# link reads fresh output for per-crossing rollup: per species, over the network
lnk_aggregate(conn, "working_morr.crossings", schema = "fresh_default",
              to = "working_morr.crossings_upstream_habitat", config = "default",
              barriers = "working_morr.barriers_anthropogenic")
```

The data flows both directions: link → fresh (crossings and barriers as break sources) and fresh → link (habitat classification for upstream rollup).

## fresh Break Source Label Convention

When link hands fresh a break source, the label values control how fresh treats each point (`lnk_pipeline_classify()` labels crossings from their status):

| Label | What fresh does |
|-------|----------------|
| `"blocked"` | Always blocks access (all species) |
| `"gradient_15"` | Blocks species with access threshold ≤ 15% (CO, CH, SK) but not BT (25%) |
| `"potential"` | Does NOT block by default. Only blocks if user passes `label_block = c("blocked", "potential")` |
| Anything else (`"passable"`, `"bridge"`, custom) | Never blocks |

### `label_block` parameter

`frs_habitat()` and `frs_habitat_classify()` accept `label_block` (default `"blocked"`). This controls which break labels restrict access:

```r
# a break source: a table and its label column
src <- list(table = "working.crossings", label_col = "label")

# Conservative: both high and moderate block
frs_habitat(conn, "BULK",
  break_sources = list(src),
  label_block = c("blocked", "potential"))

# Aggressive: only high blocks
frs_habitat(conn, "BULK",
  break_sources = list(src),
  label_block = "blocked")
```

### `gate` parameter

`gate = FALSE` skips accessibility entirely — classifies all segments by gradient/channel width alone. Useful for total habitat potential before considering barriers. Summed per crossing with `lnk_aggregate()` on a gated and an ungated build, it shows how much habitat each crossing blocks.

### Any AOI

`frs_habitat()` accepts any spatial extent — not just WSG codes:

```r
frs_habitat(conn,
  aoi = "wscode_ltree <@ '100.190442'::ltree",
  species = c("BT", "CO"),
  label = "richfield",
  break_sources = list(src))
```

## Pipeline for any watershed group

The same steps replicate what bcfishpass does, for any `watershed_group_code`:

1. `lnk_load_overrides()` reads the bundle's CSVs
2. `lnk_pipeline_setup()`, then `lnk_pipeline_load()` (stages the crossing overrides) and `lnk_pipeline_prepare()`
3. `lnk_pipeline_crossings()` builds the crossings from the database primitives and applies the overrides and the barrier rules
4. `lnk_pipeline_break()`, `lnk_pipeline_classify()`, `lnk_pipeline_connect()`

`lnk_pipeline_run()` chains these and persists the result.

To run the entire province: loop over watershed groups. Or pass any AOI with `species` for sub-basin work.

## Open Issues

- #20 — Literature/observation evidence for habitat departures
- #21 — GSDD and thermal energy as intrinsic potential variables
- #52 — Channel-class break positions vs gradient thresholds (research)
- #75 — `dictionary_dimensions.csv` as source-of-truth: auto-gen README + `lnk_rules_build()` validation (CSV seeded in v0.17.0)

## Recently closed

- README refresh (PR #81) — rewrote around manifest configs + methodology-as-data narrative. Five-line demo, real BT-row comparison from `dimensions.csv`, `extends:` example, single pkgdown ref link, no per-section function lists. Acknowledgements + License kept verbatim.
- `_pkgdown.yml` cleanup (post-v0.18.1) — dropped manual `reference:` index. With `lnk_*` naming convention doing thematic grouping naturally, the index was duplicate work that broke CI on v0.18.1 release. Now auto-generated; per-function `@title`/`@description` carry the card view.
- #78 → v0.18.1 — Attribution for redistributed upstream data + Title/Description refresh. NOTICE.md, LICENSE-bcfishpass, per-bundle `overrides/README.md` pointers, README Acknowledgements, `Authors@R [ctb]` for Simon Norris. New Title: "Habitat and Connectivity Interpretation for Stream Networks". Description mirrors README's "fresh answers / link answers" framing.
- #76 — Enabled `allow_auto_merge` on the repo so the daily csv-sync workflow's byte-drift PRs auto-merge cleanly. Validated by PR #77 landing unattended.
- #65 → v0.18.0 — `lnk_load_overrides(config)` + manifest/data split. Decomposed `lnk_config()` into manifest-only loader and new `lnk_load_overrides()` ingest with crate dispatch. Single PR, single bump. Config schema flattened into one `files:` map keyed by filename stem; `rules:` and `dimensions:` paths moved top-level (no format suffix). Pipeline phases take `loaded` alongside `cfg`. Bit-identical rollup vs v0.17.0 baseline. Companion crate v0.0.2 release added Convention C `crt_*` prefix family + schema-driven type enforcement (`crt_schema_apply`, `crt_schema_validate`, `crt_schema_read`).
- #1 — Original v0.6-era scope issue closed as superseded by the package's evolution.

## Older closed

- #69 — Dimensions-driven `in_waterbody` + `area_only` emission → PRs #71/#72/#73 (v0.14.0–v0.16.0).
- #68 — Vignette ship — superseded by #74 (v0.17.0). Vignette removed 2026-04-29 once parity claim was retracted.
- #23 — CH spawning stream order exception QA — closed as not-a-bug (premise was a misread of bcfishpass spawning bypass: it uses `waterbody_key IS NOT NULL`, NOT `stream_order_parent`. Stream-order bypass exists in CH **rearing** only, tracked in fresh#158).
- #16 — ADMS comparison (tagged via PRs #41/#42/#43 for targets-driven reproducibility). Note: the "within 5%" framing was on a small set of pre-selected WSGs and missed barrier-class gaps surfaced in 2026-04-29.
- #38 — `_targets.R` pipeline → PRs #41/#42/#43 (v0.3.0/v0.4.0/v0.5.0)
- #44 — `barriers_definite_control` override wiring → PR #47 (v0.6.0)
- #46 — Manifest-driven pipeline probes → PR #50 (v0.7.0 refactor, no bump)
- #48 — `user_barriers_definite` not eligible for observation override → PR #49 (v0.7.0)

## Correctness bar: exact reproduction

The habitat classification pipeline is validated by **exact reproduction of runs**, not by "within 5% of bcfishpass." Same fwapg DB state + same bcfishobs DB state + same config bundle → byte-identical rollup tibble, every time. Any variation between two runs with identical inputs is a defect to root-cause, not to rationalize as "ordering variance."

Comparisons to bcfishpass (including the per-WSG `diff_pct` column in the rollup) are parity diagnostics — informative, not pass/fail. A bit-identical run that drifts from bcfishpass reference is acceptable; a reproducibility failure with the same inputs is not.

When inputs change (fwapg refresh, bcfishobs update, channel_width sync), outputs will correctly differ. That's what the stamp/lineage work (#40) makes explainable — so any observed drift can be traced back to which input moved.

## Config change workflow

When changing a `configs/<name>/dimensions.csv` or any file that feeds `lnk_rules_build()`:

1. **Regenerate + diff rules.yaml before running anything.** `Rscript data-raw/build_rules.R` then `git diff inst/extdata/configs/<name>/rules.yaml`. Confirm the diff matches intent — e.g., toggling `spawn_lake=no` for SK should remove the `waterbody_type: L` rule under `SK.spawn`. Catching an unintended rule here costs seconds; catching it after a 20-min tar_make costs 20 min.
2. **Pre-flight on one WSG, not five.** After reinstalling the package (`pak::local_install(upgrade = FALSE, ask = FALSE)` or equivalent), run the single-WSG workload (`link-tarmake-single <WSG>`) on the smallest WSG impacted by the change before the full `link-tarmake-5wsg`. ADMS is smallest, BULK largest per `workloads.csv` — pick whichever is small AND exercises the affected species. **Always report the pre-flight result framed as departures from bcfishpass reference, not just raw link numbers.** Small config changes (new threshold, edge-type tweak) should land within ~±20% of bcfp values; >50% departure is a flag; >100% or a 10× swing is "investigate before rerun" — bcfishpass is mature and its numbers are a reasonable sanity baseline. The four `sources` buckets from `§6` of the research doc are better signal than the scalar rollup delta — run them on the pre-flight WSG too.
3. **DB-side sanity as shortcut.** When the fix's effect is measurable (e.g., "SK spawning km should drop because lake shoreline edges no longer count"), a direct query on `fresh.streams_habitat` grouped by `edge_type` can confirm direction of change in ~30s without any tar_make.
4. **fresh's copy of the sample rules syncs itself.** `data-raw/build_rules.R` rewrites link's top-level sample, `inst/extdata/parameters_habitat_rules.yaml`, from the `default` bundle (a byte copy of its `dimensions.csv` and its thresholds; `test-lnk_rules_build.R` holds the two rules files equal below the header). fresh ships a copy, which `frs_habitat()` falls back to without a config; fresh's weekly `sync-link-rules` workflow opens one PR (`rules-sync`, never auto-merged) when link main's differs (link#129, fresh PR #332). It needs fresh's Actions setting "Allow GitHub Actions to create and approve pull requests". Run fresh's R-CMD-check on that PR by hand, and release fresh after merging it.

## SRED

Relates to NewGraphEnvironment/sred#24 — crossing connectivity interpretation package.

## Working Conventions

Operating rules learned on this repo. Migrated from machine-local Claude memory
so they travel to every machine.

### A test that reads the source tree runs in `source-tests`, not in `R CMD check`

`R CMD check` tests the built package, which holds no `R/`, no `data-raw/` and no git history (`.Rbuildignore`), so a test guarded by `skip_if_not(dir.exists(<source>))` skips there. The `source-tests` job in `.github/workflows/R-CMD-check.yaml` runs `devtools::test()` from a full-history checkout, with no `PG*` variable (live database tests still skip), lists every skip with its reason, and fails on a test failure, or on a skip whose reason is not on the job's list (no database, a tool or sibling checkout the runner lacks, a locale), so a source file or ref that stops resolving cannot read green. A new test that reads the source tree needs no workflow change; a new kind of accepted skip is added to that list.

**Why:** #622's merge left `test-dictionaries.R` failing on `main` while CI read green (link#635).

**How to apply:** read the job's skip list on a pull request that adds a source-tree test; the job is advisory, not a required check (owner, link#645).

### Surface design decisions before writing code

For load-bearing choices — function naming, family vs singleton, prefix, scope — present two or three concrete options with tradeoffs and let the user pick.

**Why:** Twice in one session (#65 and the `schema_apply` naming) a design was implemented without consulting and had to be redone. Real design decisions sit *between* agreeing on direction and writing the diff; "auto mode" means execute the chosen path quickly, not skip the choice.

**How to apply:** After agreeing the *what*, ask the *how* — which prefix, one function or a family, what does the package already do? Check `soul/conventions/newgraph.md` for `noun_verb-detail` before inventing a name.

### Read the issue before re-deriving its design

When work references a function or feature that has an issue, read that issue body in full — and scan its closed predecessors — before exploring.

**Why:** An entire session went into re-deriving `frs_order_child` decisions that were documented verbatim in fresh#158, including a predecessor link to fresh#156 closed in its favour with its own analysis.

**How to apply:** `gh issue view <N> --repo <owner>/<repo>` first. Search closed issues for rejected predecessors — "closed in favor of" comments carry the rationale. Check `planning/archive/` for prior PWFs on the topic. If the issue contradicts a hypothesis you're about to test, say so before testing. Note that fresh#158 states link's `frs_order_child` is deliberately **not** chasing bcfp parity — don't assume parity is the goal for any link primitive without checking.

### Detective work before scoping a "gap"

When an issue claims data is missing relative to bcfishpass, run a count plus a row-level diff against the real data before scoping any implementation.

**Why:** link#102 (CABD waterfalls "completeness gap") dissolved in five minutes of `psql`: fresh's `falls.csv` per-WSG barrier counts are byte-identical to `bcfishpass.falls WHERE barrier_ind = true` across all 187 WSGs. The "missing famous falls" framing was wrong — those are mostly `barrier_ind = false` (fishways) or live in `cabd.dams`. A research-doc sentence had implied a divergence that didn't exist at row level.

**How to apply:** Counts from both sides → diff at WSG level → row-level spot-check on one representative WSG → only then scope. Costs 5–10 minutes; has closed issues as not-a-bug and avoided multi-day PRs. Even when data does differ, the count diff sizes the work correctly. Compare falls on the barrier subset: `bcfishpass.falls` also holds passable rows (`barrier_ind = false`) that fresh's `falls.csv` leaves out, and counting them inflates the apparent gap about tenfold.

### Build abstract systems, not point solutions

Reuse first, hardcode last, compose. New functions join an existing `lnk_*` family; don't invent a family unless none fits.

**Why:** The pipeline had two near-identical helpers applying CSV-driven `barrier_status` overrides, and a third of the same shape was about to be added. The user wants the system rationalized, not extended — "don't be afraid to start over, might be smarter."

**How to apply:** Before adding a third helper of a shape, consolidate the two that exist. Mirror external systems by view or composition, never a hand-built table. **Don't hide diamonds** — a primitive with utility beyond its caller belongs as a public function at its natural altitude (a "what's downstream" SQL pattern serves water quality stations and sediment samples too, so it belongs in `fresh`'s `frs_network_*`, not a private link helper).

### Never file an issue or PR without body review

Draft the body, show it, and wait for explicit approval before `gh issue create` / `gh pr create`.

**Why:** "Yes write the issue" arrived in the same message as unanswered architectural questions; link#112 was filed prematurely and the user had to edit a public issue after the fact.

**How to apply:** Draft to a tempfile and show it in the response. Architectural questions in the same message mean the design isn't settled — answer those, get sign-off, then file. Only exception: a skill where filing *is* the explicit ask.

### PWF checkboxes are an integrity contract

`- [x]` means the named action ran and reported clean. If it didn't run, the box stays unchecked.

**Why:** `[x] /code-check clean` was ticked on #138 (v0.32.0) without invoking the skill. Run post-hoc, it surfaced three real fragility findings (int4 overflow, silent row loss on FWA-join NULLs, `pts.*` column collision) that should have been caught pre-merge.

**How to apply:** Leave it unchecked, or reword to what actually happened ("deferred — see follow-up"). For a `/code-check` missed on an already-merged PR, run it post-hoc and ship the findings as a follow-up patch.

### Fail loud; the release bar is the full sweep

Before any minor or major release: `devtools::test()`, `devtools::check()`, `lintr::lint_package()`, and live parity **beyond the happy-path case**.

**Why:** Each of these shipped or nearly shipped a quiet regression — a scratch primitive that matched 15613/15647 ADMS arrays but was lossy elsewhere; a consolidate driver that dropped source schemas even when restore failed (lost a cypher's data); a resume gate that conflated "RDS present" with "WSG done" and silently no-op'd a recovery run.

**How to apply:** If you tested ADMS, also test BULK or HORS. If you tested PSCIS barriers, also test dams. When the user says "ship it" and the sweep hasn't run, ask first — seconds versus days. Surface failures inline with a proposed fix rather than papering over them.

### Stamp the environment in every verification log

Verification runs record environment state, not just numbers.

**Why:** A refactor appeared to move BT rearing by 0.4 points against bcfishpass on ADMS. Hours went into hunting an extraction bug that didn't exist — the drift was entirely input state changing between two run dates. Without stamps you cannot tell which input moved.

**How to apply:** Header carries link version + SHA, fresh version + SHA, fwapg dump timestamp or schema hash, bcfishobs row count, bcfishpass reference row counts, and the reference data version. `lnk_stamp()` (#24) should drive this once it ships.

### How to talk about bcfishpass

Never position link or fresh as superseding or replacing bcfishpass. It is the system we learned from and build on.

**Why:** It's community infrastructure maintained by smnorris with contributions from many groups. Framing our work as a replacement misrepresents the relationship.

**How to apply:** "validates against", not "replaces". "builds on the foundation of", not "improves on". "community-maintained override CSVs", not "our data". Frame methodology differences (wetland rearing, intermittent streams) as *our biological defaults*, not corrections. The bcfishpass comparison is a validation step, not the package's goal.

**In link's descriptions** (DESCRIPTION Title / Description, the README opening, which the company website copies), bcfishpass gets one real acknowledgement, in the README's "Data and methods it builds on" section: the method link follows, the community correction data it reads, and the `bcfishpass` config for checking against. Descriptions elsewhere do not name it. Connectivity modelling is a core function of link and is always named in them (operator, 2026-10-14, link#338).

### Never write into smnorris/* without explicit approval

No comments, issues, PRs or any write action in an upstream repo unless the user approves that specific action.

**Why:** Upstream is a third party; every write creates notifications and work for someone else. The user wants a deliberate decision each time, not a judgment call.

**How to apply:** Read-only `gh` calls are fine. Any write (`gh issue create`, `gh pr comment`, `gh api -X POST`, …) waits for "file it" on that specific action. Draft it in chat first. Applies to bcfishpass, bcfishobs, db_newgraph, fwapg, and external orgs generally.

### Sibling-repo work: branch and PR, no comms thread

Working directly in `fresh` or `crate` from a link session is fine when the user directs it. The older comms-first rule was explicitly relaxed.

**How to apply:** Proceed in the sibling repo — but still branch, still open a PR, **never push to a sibling's main**. Keep commits separate per repo; don't bundle a link change and a fresh change into one commit. Ask when an action is destructive or the intent is unclear.

### No issue references in vignettes

Vignettes describe what the package does today. Issue numbers go stale silently.

**Why:** A vignette line reading "seed for link#75, which will turn this CSV into…" would still promise a future state after #75 closed.

**How to apply:** Vignettes link to behaviour and source paths only — no `#NN`, no "will become". Issues are fine and encouraged in NEWS, PR bodies, commit messages, and `research/*.md`. Avoid them in README unless they describe a limitation users need today.

### No manual reference index in _pkgdown.yml

With consistent prefix naming, drop the manual `reference:` section and let pkgdown auto-generate.

**Why:** A manual index recreates groupings the naming already does, and breaks CI whenever a new export isn't added to it — exactly how v0.18.1's pkgdown build failed on `lnk_load_overrides`.

**How to apply:** Keep `_pkgdown.yml` to `url:`, `template:`, and `articles:`. Manual sections only earn their place in packages with mixed prefixes or weak naming.

### fresh tests itself against link's compare script

Both repos can sit on one machine against the same databases. fresh can run link's compare script directly — we are not the middleman.

**How to apply:** A fresh issue should say `Rscript <link checkout>/data-raw/compare_bcfishpass.R BULK` with target numbers, not "we'll test and report back". fresh installs link via `devtools::install_local()` and verifies before pushing.

### Infrastructure identity stays out of this repo

Host aliases, addresses, ssh key names and similar belong in machine-local
memory, not in link. Migrate the *behaviour* — which port, which failure mode,
what to do when a host key rotates — and leave the identity behind.

**Why:** link is **PUBLIC**, the infrastructure repo is **PRIVATE**, and NewGraphEnvironment is a
personal account — no org-level visibility policy backstops anything. 33 host
addresses across 101 tracked files were scrubbed on 2026-08-31 (`7b83578`), and
the run now redacts its own logs from the EXIT trap (`7701ffc`). None of it was
a credential; the rule is about how the repo reads and where infra identity
lives, not about any single string being harmful.

**How to apply:** Write the mechanism, not the address. `db_newgraph` is *ours*
(we pay, Simon runs it) so scrubbing it needs no external approval — but most of
its ~140 mentions here are legitimate workflow documentation and only the
**ssh-host-alias** uses are misplaced. Same word, two meanings: do not blanket-
`sed` it. History still carries what was scrubbed; that is deliberate, and
current state is what matters. The boundary write-up is in the infrastructure repo.

**When auditing for this, prove the search can match before trusting an empty
result.** A repo-wide audit run with `\b` (which BSD grep does not reliably
support) returned nothing and was reported as "no IPs in any tracked file"; a
working pattern on the same tree found 33. Anchor on POSIX classes, and match a
file you know contains one before concluding a repo is clean.

### State the run decisions before launching, never inherit a driver default

Before any modelling run, enumerate what is being chosen and get an answer:
**config**, **persist schema**, the **resolved closure** (which WSGs actually
get modelled, not just the focal ones), the **species** that fall out of
config x presence, and the load-bearing flags — `--refresh-primitives`,
`--recompute-jobs`, `dams`, `mapping_code`.

**Why:** on 2026-09-03 the North Thompson run (floodplains#75, run_uid
`20260903_173205-67013fc3`) went out on `--config=bcfishpass` because that is
what fifteen drivers default to. The operator expected `default` — link ships a
config by that name carrying its own biological positions — and was already
seventeen WSGs deep into a floodplain product line. Two focal WSGs also resolved
to a six-WSG closure, which is a second decision the flag does not show. Their
framing is the load-bearing part: *"We already have bcfishpass available via the
tunnel. If I wanted that I would just grab from there."* link in bcfishpass mode
is a **parity instrument**, not a basis for shipped products.

**How to apply:** State the decision set above the launch command, one line each
with the alternative named — "config: `bcfishpass` (parity, writes `fresh`) or
`default` (link's own, writes `fresh_default`)" — and wait. A surprising default
in a script is not a decision that has been made; it is one that was skipped.
The two persist schemas are **not interchangeable**: TABR sits in both at 14,652
vs 12,948 segments. Explicitly not wanted: a standing "always use X" rule — the
ask is awareness per run, not a fixed answer. Fix tracked in #278, the fleet
sweep in soul, and the bug class is now a row in soul's `code-check.md`.

### A vocabulary row names its release `next`; the release fills it

A row added to `inst/extdata/vocabulary.csv` carries `next` in `introduced`, and a token retired on a branch carries `next` in `retired`. The PR changes no version; its body states `Bump: minor` (a token release is minor). At the release, once `/gh-pr-merge` has written the new version into `DESCRIPTION` and `NEWS.md`, the merging session runs `Rscript data-raw/vocabulary_version_fill.R <version>` in the release tree (it sources `R/lnk_vocabulary.R` alone, so the host needs git and R and no installed dependency, whatever its `Imports:` floors; link#545) and stages `inst/extdata/vocabulary.csv` with the release commit, so the commit and the tag hold versions only. A merge that cuts no version leaves `next` for the next release (link#523).

**Why:** the merge cuts the version, so a branch cannot know it, and two token releases in flight would each name the same version and collide.

**How to apply:** `.lnk_vocabulary_read_path()` refuses anything in those columns but a version or `next`; the append-only test lets `next` become a version and refuses the reverse ("merge main": the default branch has released the row). Until `/gh-pr-merge` runs a repo's fill itself, run it by hand at step 7 and stage the file at step 8, and check the tag's last two fields, which are `introduced` and `retired` (a definition may say "next"): `f=$(mktemp) && git show v<version>:inst/extdata/vocabulary.csv > "$f" && awk -F, 'NR > 1 && ($NF ~ /next/ || $(NF-1) ~ /next/) { n++ } END { print (NR > 1 ? n + 0 : "EMPTY") }' "$f"` prints `0`; no output (the tag or file is missing), `EMPTY` or any other count is a failure. A release that fills `next` changes `vocabulary.csv`, which the pre-run gate maps to `any`, so it voids a gate record taken before it: run the gate at the release commit (RUNBOOK §8d, "The pre-run gate"). `next` keeps versions apart, not token names: two branches minting `acc-v9` still collide, and the backlog's move order keeps them apart.

### A bcfishpass file is a verbatim copy; link's changes are an overlay

A bundle file copied from bcfishpass stays byte for byte as published, and the weekly sync checks it. Where link departs from it, write the change as a row in an overlay beside the copy (`files: <key>: overlay:`), with the reason and the issue, never as an edit to the copy.

**Why:** an edit inside a copy hides what link adds and makes the sync either report drift forever or overwrite link's work. As separate rows with reasons, link's departures can be read at a glance, offered upstream one by one, and retired when bcfishpass adopts them (operator, 2026-10-31, link#429).

**How to apply:** a copy that reads badly is fixed in link's reader, not the file. A new link column or cell goes in the overlay. A parameter or presence position link takes is a candidate for an overlay rather than a forked file; `default`'s presence table is the next to convert. Mechanics: RUNBOOK §7, "Copies and overlays".

### Groom inputs before the engine; never add a switch inside it

Filter, join and clean a source table in link, then hand fresh a clean table. Do not add a conditional inside a generic fresh function to handle one source.

**Why:** A −13 % regression came from applying `user_barriers_definite_control` at the wrong level. bcfishpass applies it when it builds each model's barrier table, not while it computes overrides, and grooming the input at that point was both simpler and correct.

**How to apply:** Shape a CSV in the pipeline phase or driver that knows its source, and keep fresh functions ignorant of where their tables came from. It is the same boundary as fresh#129: interpretation belongs in link, the network engine in fresh. A fresh issue says what fresh needs to support; a link issue says what link does with it.

### Add one input at a time, against a baseline

When wiring a new correction CSV or break source, add it alone and compare against the run before it, then add the next.

**Why:** The `user_barriers_definite_control` regression was caught at once because the baseline from the step before existed. Added together with another CSV, it could have come from either.

**How to apply:** Keep the previous run, wire one input, re-run on one group or on a sub-basin AOI (`aoi = "wscode_ltree <@ '<code>'::ltree"`, much faster than a whole group), diff, then move on.

### Naming: predicates read as a state, parameters noun first, names in full

- A function that returns TRUE or FALSE is named in link's verb-last family with an adjective or a third-person verb (`baseline_current`, `inputs_match`), never Lisp's `_p` suffix. A `_p` predicate exported in #148 was renamed mid-PR when the user asked what it meant.
- Parameters are noun first: `gradient_recompute`, not `recompute_gradient`.
- Issues and docs write column and table names in full: `linear_feature_id`, not `LFID`.
- Write "New Graph Environment" or "newgraph", not the acronym; a config is named for what it is (`default`, not `nge`).

### `RUNBOOK.md` ships with the package, so editing it is a release

`RUNBOOK.md` is not in `.Rbuildignore`, so the built package carries it; a PR that edits it is a patch release at the least, never "no release". Check `.Rbuildignore` before writing "no file the package ships changed" in a PR body (#578 said so and was released as 0.106.1).

### Make a reviewer's copy with `git worktree`, never `cp -r`

Give a `/code-check` reviewer, or any frozen copy, `git worktree add <path> <ref>` of fresh or link, never a `cp -r` of the checkout.

**Why:** On 2026-10-27 two reviewer copies of fresh made with `cp -r` each carried `docker/postgres-data`, the local fwapg database's bind mount (207 and 227 GB, untracked and not ignored). They filled the disk, and a database directory copied while it runs is inconsistent anyway.

**How to apply:** A worktree copies tracked files only, and both test suites reach the database over a connection, so it is enough for a reviewer that runs tests. Check `du -sh` of any copy before handing it over. The planning convention below offers `cp -r` for reviewer copies; in this repo this rule wins.

### Never `pip install` into a shared Python

Install Python tools (the `bcdata` CLI, for example) into an isolated environment: `uv venv` then `uv pip install`, `python3 -m venv`, or `pipx` for a command that belongs on PATH. Never into Homebrew's or the system's Python.

**Why:** On 2026-05-08 a numpy / pandas ABI mismatch under `bcdata` was worked around by upgrading both in Homebrew's Python, which every other tool on the machine shares. The user's verdict: an ad hoc global install is never the fix.

**How to apply:** An ABI or version conflict means a fresh environment with pinned versions, not an in-place upgrade. If unsure, stop and say what is broken.

<!-- BEGIN SOUL CONVENTIONS — DO NOT EDIT BELOW THIS LINE -->


# Agent Operating Rules

How an agent session works here: clocks and waiting, subagents, evidence, and when to come
back to the user. Worked commands and background, under the same headings, are in
soul's `conventions/reference/agent-operations.md`, which no `CLAUDE.md` loads.

Citations sit in `<!-- evidence -->` blocks, which a repo's `CLAUDE.md` omits; the full text
is in `conventions/agent-operations.md`. A new citation goes in its rule's block, and the
remedy stays in the rule (`code-check.md`'s header; `/compact-prep` step 5).

## 1. You Have No Clock Between Tool Calls

**Every duration claim comes from `date`, never from how much waiting felt like
it happened.**

Background `sleep` returns at once, and a count of polls is not elapsed time: two tool calls
15 seconds apart by the clock can feel like ten minutes of waiting.

**How to apply:** before saying *any* duration — "still running after N
minutes", "this has been X a while", "longer than usual" — run `date -u` and
subtract a real start time. `gh run list --json createdAt` gives it for CI. If a
claim about slowness would change what the user does next, it needs a measured
number or it does not get made.

The same rule covers process state: `ps` and task-status listings have both been observed
wrong. Check the artifact (an output file's size, its mtime, the service's own API), not the
wrapper, and the file, not a link to it (`ls -lL`; §2, "Don't trust status").

**Measure in UTC; report clock times to the user in Vancouver time, and write those words.**
An ETA or a "finished at" for the user reads `9:22 AM Vancouver time`, not `16:22Z`, and never
the tz abbreviation, which prints `MST` since BC dropped the clock change; add UTC only when the
exact instant matters. Convert with a tool, never by hand, on a host whose tz database knows BC's
change (`TZ=America/Vancouver date +%z` reads `-0700` in winter; `-0800` means a stale one):
`TZ=America/Vancouver date '+%-I:%M %p Vancouver time'`, or the converter in the reference file for a given instant; keep
an input's trailing `Z`, because a time with no offset is read as machine-local. Durations need
no zone. Stored artifacts stay in UTC: commits, logs, filenames, `research/`, PR and issue bodies.

*16 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### The same blind spot picks the wrong waiting tool

Not having a clock also makes a **chain of background sleeps** feel like
waiting when it is not. Pick the instrument by how many answers you need:

| you need | use |
|---|---|
| one notification when a condition becomes true | `Bash(run_in_background)` with an `until` loop that exits, its probe local or the whole loop on the remote host |
| one per state change, ending on its own | `Monitor` with a command that emits and then exits |
| a value you must have before the next step | a **foreground** call, so the blocking is explicit |
| a long job that notifies when it exits | `Bash(run_in_background)` with the command as plain foreground text: no `&`, no `nohup` |

A repeated `sleep N; grep` suits none of them. **Every background loop has a deadline**
(`timeout 6h …`, or a count), never a `pgrep -f` gate. **Tell: if you are about to spawn a
second waiter for the same thing, the first was the wrong shape.**

**An `until` waiter over `ssh` to a Mac exits 0 whatever the remote command did:** gate on
what it prints (`code-check-shell.md`, "Over Tailscale SSH to a Mac, `ssh` exits 0").

**And a waiter's notification is a wrapper's exit too.** Re-read the condition and the job's
own state in a foreground call before reporting it done, against a marker only this run's end
can produce: clear it at launch, or check it is newer than a stamp touched at launch
(`code-check.md`, "A wrapper's exit is not the work"), never a string grepped out of a log.

A `Monitor` filter must match failure states too: silence reads as "still running".

**Never end a backgrounded call's command with a trailing `&`.** Nothing in it waits on the
job, so the call's wrapper exits at once and notifies **exit 0** whatever the job then does. Pick one mechanism from the table, never two.

*22 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Don't edit files a long-running suite is still reading

`devtools::test()` and its equivalents load each test file **when they reach it**, so edits
made mid-run are half-applied and the result describes a tree that never existed. **The tell
is a moving denominator:** 3490 passes, then 3496, then 3500, on "the same" tree.
`Rscript file.R` parses incrementally too, and there the tell is a **syntax error quoting a
line that does not exist**.

Before a long run, commit. While it runs, touch nothing it reads: do issue bodies, PR text,
reading, planning. If an edit cannot wait, kill the run rather than keep a result that has to be re-litigated. When a long run fails, get the `file:line` before forming any theory: a
mid-flight edit and a real regression look identical in a summary line. **A commit is an edit too** where a pre-commit hook stashes unstaged files: stage what the run reads, or hold the commit.

*10 lines of evidence for this rule are in `conventions/agent-operations.md`.*

## 2. Subagents Are Evidence, Not Dependencies

**Spawn on your own judgment. Don't block on one. Don't trust its status. Verify its claims in both directions.**

### Spawning is your call, not the user's

Deciding to spawn a subagent is an engineering judgment, the same kind as choosing
to write a test or run a grep. **Do not ask permission for it.** Under **Always Away** the work
stalls until the user wakes up, for an answer that was yours to make.

This does not soften `karpathy.md` §1's asks — *"if uncertain, ask"*. Those are about
**what the user wants**: intent, scope, an ambiguous requirement, a tradeoff only they can
weigh. Ask about intent; decide about mechanism.

#### Standing authorization: the harness bars the Agent tool by default on Opus 5

Opus 5 sessions carry a hardcoded CLI instruction, *"Do not call the AgentTool unless the
user requested it"*, which no local setting reaches. **The clause is conditional, so this
convention is the request:** invoking a skill that mandates subagents (`/code-check`'s
rounds, the Plan review in `planning.md`) **is** the user requesting them. Spawn them. This
is a standing user instruction (the owner, 2026-08-29), for the mandated spawns only: the
bounds below hold, and a workflow or deep-research fan-out still needs an explicit ask.

**Spawn without asking** when a skill or convention mandates it, when you want fresh eyes on
your own work, when a sweep will **locate** what matters faster than reading serially (then
read directly whatever you will act on), or when independent items can run concurrently.
**Do it yourself** when one grep answers it, or when the work depends on conversation context
a subagent will not have. If you would sit idle waiting, spawn and keep working, or do it
inline.

**Bounds you enforce yourself, rather than converting into questions:**

- **Two or three concurrent is the working default, and about five per task.** Bound both.
  Past that total, **say so in your next message.**
- **Do not let a subagent fan out again.** `Explore` and `Plan` cannot spawn;
  `general-purpose` can, so put "do not spawn subagents" in its prompt.
- Unnamed, delivering by file — `planning.md` carries the mechanics.
- **Report after, not before.** Say what you spawned, and relay what it found — a subagent's
  report never reaches the user on its own.

*10 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Don't block

Spawn a background subagent, then keep working on the lowest-risk part of the task
(scaffolding, data files, tests). Treat findings as a review of landed work, not a
precondition. If a result must precede the next step, wait for its report
before that step (`/code-check` says how).

*8 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### When your own queue is empty, wait; a new move starts elsewhere

With nothing of the task left while a review or a long run is in flight, wait or finish without
asking, and name the free moves (`planning/backlog.md`, `umbrella.sh next`) in the report. A
waiting session starts none.

*7 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Don't trust status

**Never report an agent as stalled, or as still working, on status alone.** A subagent's
`tasks/<id>.output` is a symlink that `ls -l` reports as frozen; `ls -lL` follows it.
Never read the transcript itself, it overflows the context; even a growing one shows activity,
not that a report will arrive. Decide nothing on it; wait for the event, against a clock:

- **Note the spawn time with `date -u`** (§1) and wait for the completion notification, not a
  file waiter. Until it arrives, the report is "spawned at T, no notification yet", never
  "stalled". Keep working, outside the diff.
- **Deadline:** 60 minutes from the spawn for a `/code-check` round; none for a background
  Plan review, checked against `date -u` at each wake.
- A replacement gets its own findings path, and is a spawn, so it counts toward the bound. The
  original may still deliver: read whichever arrives, both if both do.

**Never record a review as "Clean" on an idle notification.** The reviewer **writes its
findings to a file and reports only the path**; a missing or empty file after the
notification or the deadline means the round is re-run. Spawn reviewers unnamed: a named
spawn idles instead of completing.

*20 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Verify claims, in both directions

Subagent output is evidence, not verdict: acting on a wrong finding and dismissing a late
review wholesale both happen. **Cheap probe first, then act.** Reproduce the claim before you fix it
and before you dismiss it: a finding you cannot reproduce is one you do not yet understand.
Probe a quoted source by reading the passage around the quote, not by finding it.

*6 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Fan out inside one process

A workflow that shells out **once per item** costs one permission prompt per item; **inside
one process** it costs one. An unattended run that stops for approval on item 3 of 200 has
gone idle, and the wrapper reports nothing.

- **Prefer one process doing N items over N processes doing one.** Loop inside the
  language runtime; shell out once, for the batch.
- Where a per-item subprocess is genuinely required, allowlist its command **before**
  the run.
- If a run keeps stopping for approval, look at whether the loop sits inside or outside
  the process boundary before adding allowlist entries.

*5 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A subagent that must not know the answer must be a Plan or Explore type

A `general-purpose` subagent carries the project's `CLAUDE.md`; `Plan` and `Explore` do not.
So a blind reader, a blind reviewer or any control that must not see prior results is spawned
as `Plan` or `Explore`. Check it rather than trusting the brief: a canary of each type, given
no tools and asked whether its context mentions the term, settles it in seconds. Neither
type can write, so take its output from the transcript by script, not by retyping, and audit
the transcript's tool calls for reads outside what it was given.

*4 lines of evidence for this rule are in `conventions/agent-operations.md`.*

---

## 3. Evidence, Not Impressions

**Measure before you characterise. Presence is not provenance. "Unknowable" is a
claim.**

### Measure before you characterise

When a decision turns on **what something contains**, open it and count. Do not
describe it from its structure, from an issue's claim about it, or from a tag list.
A heading tells you a thing is *present*, never that it is *populated*.

**A measurement carries the time it was taken.** One made earlier in the same session is not
a current one, least of all for anything another session can change underneath it. For
anything git-backed, `git fetch` first: reading a local clone and reporting it as the state of the world is the same error
with a longer fuse. **And before hand-rolling a parser for a probe, check whether the code
already has one**: a bespoke parser silently narrows the population it can see.

**It also carries the artifact it was taken from, so two measurements that contradict are
usually two artifacts rather than one wrong number.** A schema and a migrated database, a
changelog and the code, a freshly built table and the persisted one it writes into: each
answers differently, and a rule written from one is wrong about the other. Name the artifact
each was taken from, and which one the claim is about, before calling either wrong.

**A host that times out from one machine is not blocked until the local link is ruled out**:
ping the gateway, try a second machine.

*23 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A share is not robust to an unresolved definition until you measure the spread

When a result is expressed as a share, a ratio or a ranking and called "unaffected by
whichever definition proves correct", **compute the statistic under each candidate
definition and report the spread beside it.** If the spread is material against the claim
being made, the definition is a blocker, so schedule it first. A share is invariant to a
filter only when the filter is uncorrelated with the thing being measured.

*20 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Presence is not provenance

When something's **presence** is offered as evidence for **how it got there**, find
the fact that actually discriminates. **Consistency is not support.** Before offering
"X shows Y", ask what else would produce X. If anything would, X is not evidence. When the
user pushes back on an inference, re-derive rather than defend.

*12 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Documents that share an ancestor corroborate nothing

Finding the same claim in three places is not triangulation if one was written from
another. **The tell is agreement with no independent derivation.** Ask of each
restatement: what did its author read? Prose repeats; code does not, so the discriminating
check is almost always to read the thing the prose describes.

- **A search engine's summary is not a source:** fetch the document it names and read the
  sentence's passage, or attribute the claim to the snippet.
- **Derive every number in a release note from the artifact it describes**, not the issue.
- **For "you can tell X by looking at Y", check that Y separates X from not-X.**
- **A carve-out is a number too:** run the check over the population before writing it.
- **Read the code behind a stated quantity or scope before repeating it;** when one instance
  is stale, grep for the sentence, not the file.
- **Treat `every`, `each`, `all N`, `nothing else`, `roughly doubles` and `between X and Y`
  as words to check:** walk the per-member evidence before writing the quantifier. When review
  keeps finding them, list every claim the diff wrote or changed and each copy of a fact it changed, with a measured verdict
  (`code-check.md`, "A guard's scope, escape hatches, and remedies").

*93 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### "It can only be answered by testing" is a claim with an author

An issue or a colleague saying a question needs a field season, a device or a deploy
is stating a claim, not a property of the problem. Spend the cheap probe first. Then
**bound what the probe closed**: reading a desktop plugin says nothing about the mobile app.
An over-claimed probe is worse than none.

*10 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A real bug is not necessarily the reported bug

A defect found while investigating a symptom is **evidence, not the answer**. Before
offering it as the cause, check that it produces *exactly* the symptom described,
including the details that sound incidental. Write the reported symptom out and ask whether
the proposed cause produces **all** of it, and say which parts are still unexplained: "this
is a real bug and it may not be your bug" is honest and cheap.

*5 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### An enumeration is not a checklist

A probe listing what exists — subkeys present, columns found, files listed — answers
"what is here", never "what do we want". Before a probe's output becomes work, grep for
each item and ask whether anything consumes it. When it duplicates something already done
another way, name the comparison.

*3 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A relative descriptor is meaningless without its anchor

"Upstream", "downstream", "above", "below", "before", "after", "parent" — each is
relative to something named **elsewhere in the document**. Resolve the anchor before
drawing any inference from the term; getting it wrong produces a confident and specific
wrong answer. **Where a source describes a sequence — crossings on a stream, releases in a
changelog, stages in a pipeline, commits on a branch — write the order out before
interpreting a single relative term in it.**

*7 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### A safeguard whose mechanism is a human reading a diff is not a control

When a design says "the writes are uncommitted, so the diff is the review", check
whether anyone reads diffs. Here nobody does, so gate on **blast radius** instead: a write
that reaches one repo just happens; a write that reaches every repo (a soul convention) may
be appended to within its budget but edited or removed only through an issue. Where a real check is
needed, make it mechanical — a grep for a contradicting rule, an assertion that nothing
above the `CLAUDE.md` marker moved, a guard that resolves every heading against a base SHA.
The user still wants a short, honest account of what was written: a report, not a review.

*3 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Not finding it is not evidence it does not exist

Before building a fetcher, harvester, backup or sourcing routine, **search the sibling
packages for the verb** — enumerate the org's installed packages and grep their exports
(the command is in the reference file), and list the directory it names where
operational drivers live outside any package. **Then read the README ownership table and the
above-marker `CLAUDE.md` of any package plausibly adjacent — exports understate remit.**

**Tell:** you are about to write something whose name is a verb the ecosystem already does
somewhere. Fetch, sync, harvest, backup, source, register, publish. **A function existing
in two places is worse than it existing in neither**, and **check what the *architecture*
says, not just what exists**: an issue that already assigned the boundary settles it.

*27 lines of evidence for this rule are in `conventions/agent-operations.md`.*

#### The storage version: one store is not the world

A negative result is only as wide as the store you looked in. **`aws s3` and `s3cmd` address
different clouds and are invisible to each other**, so enumerate the stores before searching
them, and prefer the job that stages data to whatever a bucket happens to hold.
The same holds for **checkouts**: a local `grep` across the local checkouts answers a question
about this disk. Use `gh api -X GET search/code -f q="org:NewGraphEnvironment <term>"`,
which indexes **default branches only**: a file on a feature branch needs
`gh api repos/<owner>/<repo>/contents/<path>?ref=<branch>`. Its index is not complete even
there, so confirm a negative that matters by cloning and grepping the repos it covers. Each
S3 tool lists only its own provider's buckets; the backup script names the rest.

*17 lines of evidence for this rule are in `conventions/agent-operations.md`.*

#### The temporal version: what you build against may be about to change

**Before a design depends on a peer repo's artifact** (a guard comparing against its files,
an extractor reading its output, automation keyed to its layout), **search the peer repo's
open issues and PRs for work that changes it**, and read the body of each adjacent hit, not
only its title. Unquoted words match anywhere; a quoted phrase must match exactly and misses
rewordings. A full 100 rows of either type means the list was cut: narrow the words.

```bash
for t in issue pr; do gh api -X GET search/issues -f q="repo:NewGraphEnvironment/<peer> is:$t is:open <artifact words>" -f per_page=100 --jq '.items[] | "\(.number) \(.title)"'; done
```

*15 lines of evidence for this rule are in `conventions/agent-operations.md`.*

## 4. Decisions Up Front, Then Run

**Ask at the plan gate. After approval, run to the PR. Before a plan exists, a question wants an answer.**

The first three subsections are one rule on one axis, *when* to come back to the user, and
are only correct as a set. The rest decide what the user is handed when you do.

### After plan approval, run every phase to the PR

Plan approval is the authorization for every mechanical step after it. Run every
phase, commit atomically per phase, archive the PWF, push, open the PR, and report
**once**, at the end. Do not stop between phases to report progress. **The merge is a
separate instruction** — *to the PR* ends at the open PR, and `/gh-pr-merge` runs when the
user invokes it or the instruction says so. One exception: soul's `/coordinator` merges a PR
that passes its every merge gate, and builds a parked plan that passes its plan gate.

- **Inside it:** correcting the plan when a review disproves it (reported in the summary),
  unless the correction is itself a fork of the kind below; filing issues, opening PRs and
  editing bodies in NGE repos; pushing the feature branch. Blockers that cannot be resolved
  are filed as issues and named in the final report rather than held open.
- **Not inside it:** posting outside our repos (below), and anything a convention names as
  its own gate — the merge, a change to the machine (`newgraph.md`), a push into an artifact
  a human is testing on (`code-check.md`).

*9 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Before a plan exists, a question wants an answer

The same terseness that means "go" after approval means "answer me" before it. A turn that
ends in a question mark, with no approved plan, gets an answer and a one-line offer of the
work, not the first commit toward it. To explain something, be short and concrete: a worked
example beats a taxonomy. **The mandate starts at plan approval.**

**When the owner agrees a plan or a scope change about an open issue, write it into #N's body**
as `## Plan` / `## Decisions` (a fold names both issues) and say so in the reply: the next
session reads the body, not this conversation.

*6 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### What still interrupts, and where it goes

A decision that permanently shapes stored data — a key, an identifier, a schema
choice, a shim or a hard rename — goes to the user at the
**plan gate**, batched, as two or three concrete options with the recommended one
first and the consequence stated, including a word or field an upstream contract lacks. Found mid-run, still theirs:
ask it the same way, commit, and go on with the phases that do not need it
(`planning.md`, "When Something Keeps Failing": escalating is not stopping).

In plan mode, ask the "this changes what I build" forks together before `ExitPlanMode`.
**Ask only a real fork** (stored data, a post outside our repos, a machine change bar the first-party install `newgraph.md` allows, a merge, scope
and priority); do anything else and report it. A question opens with what is happening (what
started, where, what it does first), a link to catch up from, then the options. A count it
quotes names what it counts.

*9 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Record the owner's answers; promote a class only on the record

A hook (`settings/hooks/answers_log.py`) records each `AskUserQuestion`; record a question
asked in prose with its `--manual` form. `/backlog-sweep` in soul proposes a class after 5
recommended answers in a row; an issue writes an accepted one here. The real forks above,
scope included, are never proposed; work under a promoted class is still reported. The coordinator's gated merge is not a promotion.

**Promoted 2026-11-22: mechanism** (decide it, name it in the report; one reaching upstream
is still asked) **and idle-work** (§2).

*4 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Never post outside our own repos without approval

Never post to a venue outside NGE's own repositories (upstream GitHub issues and PR comments,
mailing lists, forums, third-party trackers) without the user's explicit approval for that
specific post. **Drafting is welcome and expected**: write the
comment, show it, wait. The sending needs the word: an upstream comment is published under
our name, indexed at once, and cannot be unpublished.

- Our own repos are unaffected; filing and editing issues there needs no asking.
- **Reading upstream is unrestricted and worth doing.**
- Offer the draft in the reply, and say plainly that nothing has been posted.

*4 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Upstream, we are guests: fork first, offer an issue, disclose AI

We build on other people's work, with gratitude and humility. Maintainers may read anything
we write about their code: describe what we saw rather than diagnose their design, offer
rather than propose (no imperative, a polite one included), and leave them every road to lead.

- **The finding session captures; a fork session fixes.** The finder files the reprex, versions,
  exact lines and whether it blocks as an `upstream-draft` stub on our fork (in soul if none; the `upstream` track queues them),
  never opens the fork, and files nothing that would not help their other users. The fork
  session fixes, does the homework and drafts: one concern per branch from upstream's default
  branch, no planning files, no `#N` in commits, no whitespace-only hunks (Edit drops trailing
  spaces). Only a blocking defect is fixed the same day, the finder pinning the fork's
  integration branch until upstream holds every fix.
- **Upstream gets a short issue that offers:** thanks, a reprex, the options as we see them,
  and a pull request if it helps; about 200 words besides an inline diff, no SRED line, a design
  change as a question. Send one when asked, or first only where outside pull requests are
  routinely merged. One open item per repo, timed around the maintainers' load.
- **Smallest first, written their way.** When they ask for more, send the smallest fix alone
  and offer the rest one at a time. Match their merged commits; leave their changelog to them
  where their log shows they write it.
- **A fix of a few lines (about 20) goes in the issue as its reviewed diff,** as what we tested, branch and test linked, pull request on offer; only the version that survived `/code-check`. A larger fix is described, linked and offered.
- **Say plainly that Claude Code helped,** from the `upstream-draft` on, and offer an
  `Assisted-by` reword in the pull request unless they have merged a Claude co-authored commit
  (check their log). Where AI help is unwelcome, send no code.
- **Never ping by accident:** in our repos' issues and pull requests an upstream item is
  backticked, never a URL, link or bare `#N`, unless the user wants the ping; commit messages
  name none. In a fork checkout `gh` targets upstream: pass
  `--repo` for our fork.
- **Homework before, notes after:** who contributes, policy, AI use, load, pace, kept in
  soul's `research/upstream-projects.md`, revised after every reply.

*37 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Review and thank outside PRs

Default contributor files: `NewGraphEnvironment/.github`. Review an outside PR as ours, by its
template: first ask, once, when "AI use" is blank or missing, and for `Assisted-by:` where it names
a tool a commit lacks; then close what the guide says we may, with its reason. Thank in `NEWS.md`
where kept, `ctb` if we judge it earned.

*5 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Credit Claude; a session link only on a cloud PR in a private repo

In our repos, commits end with `Co-Authored-By`, PR bodies with "Generated with Claude Code",
and issues carry no Claude line bar an `upstream-draft`'s sentence. A session link has one
home: the PR body a **cloud** session opens in a **private** repo keeps the harness's footer;
commits, local sessions and public repos carry none. The harness's attribution reminder asks
for a `Claude-Session:` trailer and a URL, and defers to a repo's rule: this one.
A cloud session reads no user settings, so in a public repo
only this line guards it. `/gh-pr-merge` step 3b strips a public PR body's link; trailers stay.

*13 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Auto mode refuses a production write whatever the chat says

Auto mode's classifier can refuse a command as a production write (a live store rewritten, a
deploy, a publish), and approval given in chat does not reach it. On the **first** such
refusal, say so once and offer two routes: the user leaves auto mode for that step (Shift+Tab)
and approves the prompt, or runs the bare command themselves (below). Do not retry or suggest a restart.

It names a **category** ("Production Deploy"), not *earlier conversation content*, so it is
not the secret-read clamp (`newgraph.md`), which needs a restart.

**It classifies the command text, so it also fires on a write the file tools can make
safely.** Where what was refused is an edit to a tracked file rather than the publish itself,
take Read and Edit first, as the denial text offers, and say the classification was wrong.
Keep the two routes above for the command that really does publish.

*23 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Hand the user bare commands

When the user must run a command themselves (an interactive login, a sudo-needs-TTY
operation, anything the Bash tool is blocked from running), give the **bare command** in a
fenced block, ready to paste. Never prefix it with `!`: here it does not run, or runs from `$HOME`.

- **Anchor every path**: absolute, or after `cd <repo-root> &&` on the same line.
- Keep it paste-safe, **short enough not to wrap**, and say what the first output line must read (`PUBLISH run`), so a
  dropped flag shows before anything is written.
- **Several commands go on one line.** A multi-line paste can run only its first line, with no
  error: join them with `&&` or a `for` loop over the list, still short enough not to wrap;
  past that, hand one per turn.

**A file under `~/Downloads` may be unreadable by the agent process.** Probe with
`ls ~/Downloads >/dev/null 2>&1 && echo readable || echo blocked`; Desktop and Documents are
granted separately, so probe each. If blocked, ask for one copy into the repo, with absolute
paths.

*13 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Read a name for what it sounds like: the user dictates

Messages often arrive by voice, so names come spelled by sound ("maxxam creek" was Maxan
Creek). Resolve a place name against BC Geographic Names or the Freshwater Atlas before it
lands in an issue, code or a query, and read an odd phrase for the word it sounds like
before asking about it.

### Link every issue and PR you name to the user

When a message to the user names an issue or a PR, make the number a link:
`[repo#12](https://github.com/<owner>/<repo>/issues/12)`,
`[repo PR #13](https://github.com/<owner>/<repo>/pull/13)`.

- **Say what each one is** in a few words, unless its sentence already does: a list of bare
  links fails this. A `Stop` hook, `settings/hooks/reply_links-check.py`, holds a reply that
  breaks either half; its no-context check is a heuristic, so a reply it misjudges may stand.
- **Cross-repo references carry the repo** (`other#12`): a bare `#N` is a working link to the
  wrong repo, and naming the collision in prose afterwards does not fix it; re-qualify the link.
- Before sending a report with many numbers, spot-check two or three through `gh`: the ones
  typed from memory or whose type you inferred.
- Scope is messages to the user, and PR and issue bodies read from outside the repo; commit
  messages autolink already. An upstream item in our repos' GitHub text is backticked (§4, pings).

*11 lines of evidence for this rule are in `conventions/agent-operations.md`.*

### Surface upstream defects and gaps; do not work around them

When a dependency or an external API misbehaves, or its contract lacks a concept you need,
surface it and ask rather than coding around it: a workaround hides the defect from whoever
could fix it, and most such dependencies are **first-party**, so a local patch leaves the bug
for every other consumer.

**How to apply:** first check an installed package is current (`check_pkg_stale.sh`, then our
package's tag and `main`, a CRAN package's CRAN) and state the versions beside the diagnosis.
Then reproduce it minimally, file an issue in the owning repo with the
repro and the exact lines (a third party's: a fork stub, above), report it, and carry on if it is not blocking: *do not hide it*, not *do not continue*.

**A gap is a change request:** file it with the contract's owner before coining a name, and
bring the choice to the plan gate. Tell: you are explaining why your names are not the contract's.

*17 lines of evidence for this rule are in `conventions/agent-operations.md`.*


# Cartography

## Style Registry

Use the `gq` package for all shared layer symbology. Never hardcode hex color values when a registry style exists.

```r
library(gq)
reg <- gq_reg_main()  # load once per script — 51+ layers
```

**Core pattern:** `reg$layers$lake`, `reg$layers$road`, `reg$layers$bec_zone`, etc.

### Translators

| Target | Simple layer | Classified layer |
|--------|-------------|-----------------|
| tmap | `gq_tmap_style(layer)` → `do.call(tm_polygons, ...)` | `gq_tmap_classes(layer)` → field, values, labels |
| mapgl | `gq_mapgl_style(layer)` → paint properties | `gq_mapgl_classes(layer)` → match expression |

### Custom styles

For project-specific layers not in the main registry, use a hand-curated CSV and merge:

```r
reg <- gq_reg_merge(gq_reg_main(), gq_reg_custom("path/to/custom.csv"))
```

Install: `pak::pak("NewGraphEnvironment/gq")`

## Map Targets

| Output | Tool | When |
|--------|------|------|
| PDF / print figures | `tmap` v4 | Bookdown PDF, static reports |
| Interactive HTML | `mapgl` (MapLibre GL) | Bookdown gitbook, memos, web pages |
| QGIS project | Native QML | Field work, Mergin Maps |

## Key Rules

- **`sf_use_s2(FALSE)`** at top of every mapping script
- **Compute area BEFORE simplify** in SQL
- **No map title** — title belongs in the report caption
- **Legend over least-important terrain** — swap legend and logo sides when it reduces AOI occlusion. No fixed convention for which side.
- **Four-corner rule** — legend, logo (our north arrow), scale bar, keymap each get their own corner. Never stack two in the same quadrant.
- **Bbox must match canvas aspect ratio** — compute the ratio from geographic extents and page dimensions. Mismatch causes white space bands, and tmap pads the panel so its scale bar reads short: draw each panel on a canvas of its own box's shape (`tmap_save(width, height = width * dy / dx)`) and stack the PNGs.
- **Consistent element-to-frame spacing** — equal margins from the frame edge
- **Map fills to frame** — basemap extends edge-to-edge, no dead bands. Use near-zero `inner.margins` and `outer.margins`.
- **Suppress auto-legends** — build manual ones from registry values
- **ALL CAPS labels appear larger** — use title case for legend labels (gq `gq_tmap_classes()` handles this automatically via `to_title()` fallback)
- **Google imagery is a link, never an embed beside our map** — its terms bar its services "with or near a non-Google Map", key or not. Link per feature (template in the `cartography` skill), as an undated look
- **A maptiles custom provider URL ends in `.jpg`** (`.../MapServer/tile/{z}/{y}/{x}.jpg`) — an extensionless one fails at `get_tiles()` in maptiles 0.11.0 and is read as PNG from 0.12
- **Ask Wayback, not the map, for newer Esri imagery** — call `dft_wayback_captures(zoom = z)` once per zoom, 10 to 22, and compare: one call keeps one zoom per feature
- **Give a web map hex colours, never R colour names** — MapLibre (mapgl) cannot parse `grey80` and drops the whole layer. Convert with `m <- grDevices::col2rgb(x, alpha = TRUE); grDevices::rgb(t(m[1:3, ]), alpha = m[4, ], maxColorValue = 255)`, refusing `NA` first: it converts to transparent
- **Choose the window by measuring** — grid the area and draw the part where the story separates; the first window tried rarely shows it
- **Every map places its reader** — town labels on every map (from `gns_geographical_names_sp`, gq's `town`, or, on a web map, a basemap naming them), and the river named on the map and in the caption. An article's static map also gets Esri World Topographic Map blended with World Shaded Relief (`gq_basemap_tiles()`, `gq_basemap_blend()`), Freshwater Atlas stream names, and data colours that stand off its blue water
- **Labels follow the registry, with a halo, never a box**
- **Compare two rules side by side** — a pair across the page, each map showing what that rule alone holds
- **Draw in BC Albers with tiles warped to it** (`crs = 3005`), and rasterize a large polygon onto the window rather than `st_crop()` it: both failures cut the layer silently

*29 lines of evidence for this rule are in `conventions/cartography.md`.*

## Self-Review (after every render)

Read the PNG and check before showing anyone.

### Placement

1. Correct polygon/study area shown? (verify source data, not just the bbox)
2. Map fills the page? (no white/black bands)
3. Keymap inside frame with spacing from edge?
4. No element overlap? (each in its own corner)
5. Legend over least-important terrain?
6. Consistent spacing across all elements?
7. Scale bar breaks appropriate for extent?

### Does it communicate?

Every check above is about **where elements sit**; a map can pass all seven and
still not say what it is about. These are the half placement cannot reach.

8. **Is every prominent feature in the legend?** Rank what draws the eye *in the
   rendered image*, then confirm each of the top few is in the legend. A legend
   checked against the layer list always says yes.
9. **Is the subject obvious to someone who has never seen this area?** An AOI
   that renders identically to its surroundings is not delineated by a thin
   boundary line — the reader has to be told where to look. Containment (a fill,
   a dimmed exterior, a mask) is what does it.
10. **Does the symbology have a hierarchy, or is it flat?** If one class holds
    the great majority of the features, it will dominate regardless of how
    correct its size is. Ask what the map is *for* and de-emphasise or filter
    accordingly — and say in the caption or prose that you did.
11. **Does the basemap earn its contrast cost?** A basemap that adds no readable
    terrain is not neutral: it lowers the contrast of everything drawn over it.
    Blend parameters that mute it into a flat field are worse than no basemap; fade
    it only as far as the data reads and the terrain and names still do.
12. **Is the type sized for the width it is published at, not rendered at?** A
    7 in figure in a ~700 px column shrinks about 40%, so `size = 0.5` text lands
    at a few pixels. Check it at its delivered width.
13. **Does every layer's data cover the whole window?** Dim the part of the
    window a layer's data does not reach, in every map that shares the window: a
    layer read for some watershed groups, catalogue items or one model run leaves
    the rest blank, and blank reads as none: no access, no floodplain.
14. **Does it look finished?** Thin bars, white separators between classes, no
    boxes or shadows.

### Why this half exists

Placement checks can all pass on a map nobody can read; these ask whether it communicates.

*12 lines of evidence for this rule are in `conventions/cartography.md`.*

See the `cartography` skill for full reference: basemap blending, BC spatial data queries, label hierarchy, mapgl gotchas, and worked examples.

## Land Cover Change

Use [drift](https://github.com/NewGraphEnvironment/drift) and [flooded](https://github.com/NewGraphEnvironment/flooded) together for riparian land cover change analysis. flooded delineates floodplain extents from DEMs and stream networks; drift tracks what's changing inside them over time.

**Pipeline:**

```r
# 1. Delineate floodplain AOI (flooded)
valleys <- flooded::fl_valley_confine(dem, streams, area_field = "upstream_area_ha")

# 2. Fetch, classify, summarize (drift)
rasters   <- drift::dft_stac_fetch(aoi, source = "io-lulc", years = c(2017, 2020, 2023))
classified <- drift::dft_rast_classify(rasters, source = "io-lulc")
summary    <- drift::dft_rast_summarize(classified, unit = "ha")

# 3. Interactive map with layer toggle
drift::dft_map_interactive(classified, aoi = aoi)
```

- Class colors come from drift's shipped class tables (IO LULC, ESA WorldCover)
- For production COGs on S3, `dft_map_interactive()` serves tiles via titiler — set `options(drift.titiler_url = "...")`
- See the [drift vignette](https://www.newgraphenvironment.com/drift/articles/land-cover-change.html) for a worked example (Neexdzii Kwa floodplain, 2017-2023)


# CI Monitoring

When this repo has GitHub Actions workflows, scan recent runs on session start, so a failed deploy, vignette build or citation update does not linger until someone notices.

## On Session Start

A failure counts only while it is the newest run of its workflow on its branch: a later run
on the same branch that passed fixed it, and a branch whose PR has merged or closed is not the
default branch's problem.

```bash
DEF=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name) || DEF=main
gh run list --limit 20 --json databaseId,headBranch,event,workflowName,conclusion,createdAt \
  --jq 'sort_by(.createdAt) | reverse | .[] | [.databaseId, .headBranch, .event, .workflowName, .conclusion, .createdAt] | @tsv' \
| awk -F'\t' -v OFS='\t' '
    { k = $4 "|" $2 }
    !(k in top) { top[k] = $1; topc[k] = $5 }
    $5 == "failure" || $5 == "cancelled" || $5 == "startup_failure" || $5 == "timed_out" || $5 == "action_required" {
      line = $1 " " $4 " on " $2 " (" $3 ") " $5 " " $6
      if (top[k] == $1) print $2, line (($2 == DEF) ? "" : " · BRANCH")
      else if (topc[k] == "success") print $2, line " · fixed by run " top[k]
      else print $2, line " · newest run " top[k] " " (topc[k] == "" ? "in_progress" : topc[k]) (($2 == DEF) ? "" : " · BRANCH")
    }' DEF="$DEF" \
| while IFS=$'\t' read -r b line; do
    case "$line" in
      *" · BRANCH")
        st=$(gh pr list --head "$b" --state all --limit 1 --json state -q '.[0].state // "none"' 2>/dev/null) || st=unknown
        case "$st" in MERGED|CLOSED) echo "${line% · BRANCH} · branch merged" ;; *) echo "${line% · BRANCH} · branch $b, PR $st" ;; esac ;;
      *) echo "$line" ;;
    esac
  done
```

A row with no suffix is a live failure on the default branch; `· fixed by run <id>` and
`· branch merged` are history. Only a
`success` fixes a failure: a newer run that is still running, was skipped, or died at startup
leaves the failure live, and the row says `· newest run <id> <conclusion>`. A `startup_failure`
(a workflow file pushed broken), a `timed_out` and an `action_required` are failures in their own
right and print as rows. Keep a `cancelled` row only if its annotations report a timeout, or, where they cannot be read, no other
run of its workflow arrived in its last 5 minutes ("A timed-out run reads `cancelled`"); say timed out (or by hand), not failed.

*5 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

If any live failures since the last visit, surface to the user before starting other work:

> Workflow `<name>` failed `<time>` ago (run `<id>`). Investigate with `gh run view <id> --log-failed`. Fix or proceed with current task?

User decides; do not auto-fix. `/gh-pr-merge` watches a fresh merge's runs; this scan is the backstop for failures nobody watched (web-UI merges, schedules, dispatches).

## A green run does not mean the site is current

CI conclusion and published content are two different facts. Check the second one
directly when it matters — the deploy commit, not the run status:

```bash
git fetch -q origin gh-pages && git log -1 --format='%s' FETCH_HEAD
# "Deploying to gh-pages from @ owner/repo@<sha> 🚀"  <- the last commit that started a run?
```

Compare it with the last commit that started a run, not with the tip: a bot commit and a
housekeeping push tagged `[skip ci]` start none, so a site built from the commit below them
is current when they touch nothing the site publishes.

GitHub can create a workflow run minutes after the push that triggered it, and
out of order with a later push, so a parent commit's run can deploy over its child's with
both runs green and the published site one commit stale.

These do **not** fix it:

- `cancel-in-progress: true` — cancels an *overlapping* run. In the measured case the
  runs never overlapped (`created == started` on both, second created after first
  finished), so there was nothing to cancel.
- A `concurrency:` group — the r-lib pkgdown template already sets one at the job
  level (`group: pkgdown-${{ github.event_name != 'pull_request' || github.run_id }}`).
  Grepping for a top-level `concurrency:` key misses it and invites a redundant
  "fix". Serializing runs doesn't order events that arrive late.

There is no workflow-side fix, because the reordering happens before the workflow
exists. The remedy is detection: check the deploy provenance, and re-dispatch
(`gh workflow run <file> --ref main`) if it's behind. Harmless when the stale
commit changed nothing the site publishes — confirm via `.Rbuildignore` / `_pkgdown.yml`
rather than assuming.

*5 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## Don't push to the default branch between a merge and its CI settling

The r-lib templates set `concurrency` with `cancel-in-progress: true`, so a second push
to `main` cancels the first push's still-running workflows. That is correct; the problem is that a **cancelled** run and a **failed** run look
the same in the status column, so a routine follow-up push turns a green merge into
one the next person must read a log about, and the log does not exist.

The routine follow-up is the one that bites, because it is the one nobody counts as a
push: a typo fix, a `.gitignore` line, an untagged `CLAUDE.md` drift sync. `/compact-prep`
step 6 runs `claude_md_drift.sh apply`, which **pushes**. Run by hand after `/gh-pr-merge`,
that lands seconds after the merge; `/gh-pr-merge` step 12, which runs it for you, waits for
step 10's watch to read green first. A housekeeping push carries `[skip ci]`, starts no run and
cancels nothing only where soul's `ci_skip.sh` admits it: every commit touches only
`CLAUDE.md`, `comms/`, `planning/`, `research/` or `.claude/`, in an R package whose shape
it admits. Anywhere else the sync pushes untagged, and this rule holds.

Order them: watch the merge's runs to completion, *then* push anything else.

Where a push has already gone out and cancelled something, `/gh-pr-merge` step 10 has the
reading: `skipped` is `⊘ superseded`, and `cancelled` is too when another run of its workflow arrived
in its last 5 minutes, else `✗` (a timeout or a hand cancel); confirm the newest SHA that started a run passed. Do not re-dispatch the cancelled one.

*3 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## Don't use `gh run watch` to wait

It polls hard enough to trip GitHub's *secondary* rate limit, which `gh api
/rate_limit` does not report — every primary bucket reads full while calls return
403. Retrying extends it. Poll sparsely with `gh run view <id> --json status,conclusion`,
and prefer `git fetch` over the REST API for anything git can answer.

## A setup failure and a build failure look identical in the status column

`gh pr checks` and the Actions UI report one word per job. A run that died fetching its
own toolchain and a run that died because the code is broken both read `fail`, and only
the second says anything about what you just shipped.

```
Error in download.file(...) : status was 'SSL connect error'
download of package 'pak' failed
Error in loadNamespace(x) : there is no package called 'pak'
```

That is `setup-r-dependencies` failing before the package was ever built.

**Read which step failed before drawing a conclusion**, especially on a release commit
where the instinct is to distrust the tag:

```bash
gh run view <id> --log-failed | grep -iE 'error|fatal' | head
```

If it died in dependency setup, rerun once. If it dies the same way again it is the
upstream CDN: say so and stop, rather than spend runs on something no change in the repo can fix.

A job that failed with **no steps** never started, and `--log-failed` answers `log not found`.
Read why from its check run's annotations, `gh api repos/<owner>/<repo>/check-runs/<job id>/annotations
--jq '.[].message'`: a refusal for failed payments or a spending limit is the account owner's to fix, and a
re-run before they fix it is refused the same way.

A PR with **no checks at all** may be conflicted: read `gh api repos/<o>/<r>/pulls/<N> --jq .mergeable_state` first, re-reading while it says `unknown` (GitHub computes it lazily). GitHub creates no `pull_request` run while it reads `dirty`, so merge the base in, resolving the conflicts, instead of waiting or re-dispatching.

*7 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## A timed-out run reads `cancelled`
Read a `cancelled` run's annotations before calling it superseded: its job ids from `gh run view <id> --json jobs --jq '.jobs[].databaseId'`, then `gh api repos/<o>/<r>/check-runs/<job id>/annotations`. A timeout says "The job has exceeded the maximum execution time", and its `--log-failed` is empty. A fine-grained token has no Checks permission, so it cannot read annotations: read the runs instead (`gh api 'repos/<o>/<r>/actions/workflows/<id>/runs?created=%3C%3D<updated_at>&per_page=100'`). The cancel was superseded when another run of its workflow, not from a pull request, was created or started in its last 5 minutes (a group that does not cancel in progress leaves an earlier one waiting); otherwise it was a timeout or a hand cancel.

*7 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## R workflows live in NewGraphEnvironment/flows
Change a runner, timeout or step there and fast-forward `v1`; a workflow marked at its top as its own is changed in its repo. Re-run all jobs: re-run failed reuses the old copy.

## A hung setup step holds the concurrency group for six hours
A run `in_progress` long past its usual duration, with a newer run of it `pending` behind, is a hang: confirm no step moved (`gh run view <id> --json jobs`), then `gh run cancel <id>`; the lasting fix is `timeout-minutes:`. A slow `setup-r-dependencies` may be compiling (`ℹ Building <pkg>`, in the web UI while it runs); sources on `cran.rstudio.com` mean `code-check-r.md`, "pak Behavior".

*9 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*

## A job-level `concurrency` group must vary with the matrix, or the jobs cancel each other

`concurrency` at the **job** level is evaluated **per matrix job**, so a group string that
does not vary with the matrix puts every runner in one group — and with
`cancel-in-progress: true` they cancel each other. At most one platform runs per push.

```yaml
# WRONG: identical for all three entries
concurrency:
  group: check-${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

# right
  group: check-${{ github.workflow }}-${{ github.ref }}-${{ matrix.config.os }}
```

`fail-fast: false` does not help — that governs failures, not cancellation.

**It fails in the quiet direction.** A cancelled run reports `cancelled`, not `failure`, so
two platforms that never ran look like two superseded by a newer push, and nothing says the
coverage was lost. `/gh-pr-merge` step 10 reads it as `✗` when no other run of its workflow
arrived in its last 5 minutes, but the status column does not.

The entries above concern cancellation **between pushes**, which you want; this is cancellation **within one push**, which you never do.

*10 lines of evidence for this rule are in `conventions/ci-monitoring.md`.*


## A push `paths:` filter skips an empty commit, and dispatch and schedule run only from the default branch
Before planning to re-run a workflow on a feature branch, check how it is triggered. An empty commit (`git commit --allow-empty`) changes no files, so a `push` trigger with a `paths:` filter skips it, and the skip is silent: no run is created, so nothing reports anything. `workflow_dispatch` only works for a workflow file already on the default branch, and `schedule` only fires from there. So a branch-only workflow is re-run in one of three ways: push trigger with no `paths:` (the branch filter scopes it), `gh run rerun <id>`, or a commit that touches a filtered path.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A commit pushed by the Actions token starts no workflow, so wait on the SHA you pushed
Key a CI waiter on the SHA you pushed, never on the default branch's tip: a bot commit made with `GITHUB_TOKEN` (an `update-citation-cff` auto-commit, a docs regen) lands on top of yours and, by GitHub's design, triggers no workflow run, so a loop waiting for runs on the tip waits forever.

The tip moves seconds after a release push, which is exactly when a waiter is started. The bot commit also needs no check of its own when it only touches a file the site does not publish; confirm the deploy provenance instead (the `gh-pages` subject names the SHA that was built).

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A pending run cancelled by a `concurrency` group runs no steps, so its failure alarm never fires
With `cancel-in-progress: false`, GitHub keeps one running and one pending run per group, and a newer run cancels the pending one before its job starts. An `if: failure() || cancelled()` alarm step is part of that job, so it never runs and the displaced run disappears silently. Count on the next scheduled run to pick the work up, or dispatch it by hand. Do not write that the alarm covers it.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A deploy commit on `gh-pages` is not yet a served page
Before telling anyone a Pages URL is live, fetch it and compare the bytes with the source: the deploy commit lands on `gh-pages` before the `pages-build-deployment` run publishes it, and until that run finishes the URL still answers 404.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## A Quarto website renders every Markdown file unless `project: render:` lists its pages
Set `render:` in `_quarto.yml` (`["*.qmd", "!comms/"]`, or the site's own pages): with none, a Quarto website renders every `.md` in the repo, `CLAUDE.md` and `comms/` included, so one file Quarto cannot read fails every publish and one it can is published.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

## `gh run list --commit` needs the full SHA, and `--workflow` cannot name the Pages run
Key a CI waiter on `gh run list --commit "$(git rev-parse <ref>)"` and pick a run by name in `--jq`: a short SHA returns an empty list with exit 0, and `--workflow 'pages build and deployment'` fails, because GitHub's built-in Pages run has no workflow file.

Both fail quietly in a waiter: an empty list reads as "no runs yet", so the loop runs to its cap, and a failed `--workflow` lookup leaves the run id empty.

*1 line of evidence for this rule is in `conventions/ci-monitoring.md`.*

# Code Check — Python
Traps in Python: the interpreter, pytest, the HTTP stack under pystac, and MkDocs.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-python.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### A script named after a stdlib module shadows that module when run by path
Name a script so it cannot collide with the standard library (`enum_sites.py`, not `enum.py`).

### Proxy variables do not take a pystac test offline: block at the socket
To make Python tests network-proof, patch the socket layer to refuse every non-loopback lookup and connection, in `pytest_configure`, and clear the proxy variables with `NO_PROXY=*`.

### A conftest guard covers only the invocations that load it
Put a session-wide guard in the repository's root `conftest.py`, and pin it by behaviour in a child process.

### `mkdocs build --strict -q` passes a dead link
Run `mkdocs build --strict` without `-q`, and set all seven `validation:` keys to `warn` in `mkdocs.yml`.

### `tempfile.mkstemp` then `os.replace` leaves the target at mode 0600
Set the temp file's mode before the rename: the target's own (`os.stat(path).st_mode & 0o7777`) when it exists, `0o666 & ~umask` when it does not.

### A line break inside an f-string's braces parses only on Python 3.12+
Parse or test a script under its declared `requires-python` floor (`uv run --python 3.11 --script …`).

### Drive LibreOffice over UNO as an `soffice` macro, not with its bundled Python
Put the script in the private profile's `user/Scripts/python/` and start it as a macro, since on macOS LibreOffice's bundled interpreter run directly is killed at once.

### `re.match` with `$` accepts a trailing newline
Validate a whole string with `re.fullmatch()`, and write `[0-9]` for an ASCII digit.

### `urllib.parse` normalises differently on different routes
Remove dot segments yourself (RFC 3986 §5.2.4) and merge by hand before comparing a path from a URL with a key: `urljoin`, `urlsplit`, `urldefrag` and `posixpath.normpath` each normalise more, on some routes only.

# Code Check — R
Traps in R: the language and base/utils behaviour, package internals (`R CMD build`, `.Rbuildignore`, roxygen, lintr, `data-raw/`, testthat, pak), and the DBI/duckdb/arrow data layer.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-r.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### Read-back shape must match write-back shape
A script that reads a file and writes it **back to the same path** is idempotent only if the reader accepts what the writer produces.

### Moving prose into a code chunk hides it from tools that scan the document
- Tools that scan an R Markdown document for prose (citations, cross-references, spell-check, word counts) skip code chunks.

### `fs::dir_ls(glob = )` matches the FULL path, so a bare filename pattern matches nothing
Give `fs::dir_ls()` an anchored `regexp =`, never a `glob =`: a glob matches the whole path, with `[...]` classes escaped.

### `glue()` trims common leading whitespace
- `glue::glue()` strips the common indentation of its input, so a template whose output must keep exact indentation (XML, YAML, Makefiles, Python) comes out valid-looking and wrongly indented.

### A `glue()` named argument shadows caller variables in the arguments after it
Compute each value before the call and pass the result.

### `f(g(x)) <- v` needs a `g<-`, not an evaluated `g(x)`
- R parses **any** call on the left of `<-` as a replacement function, all the way down.

### A replacement function on an `xml_missing` node is a silent no-op
`xml2::xml_find_first()` returns an `xml_missing` object when nothing matches — not `NULL`, not an error.

### `download.file(quiet = TRUE)` never tells you the HTTP status — read it from `curl`
Read an HTTP status from `curl::curl_fetch_disk()`'s `status_code`, never from `download.file()` messages.

### A URL handed to a reader goes through R's 60 s connection timeout
Download a large remote file to a `tempfile()` with httr2 or curl and read the copy, never `jsonlite::fromJSON(url)`, `readRDS(url(u))`, `read.csv(u)`.

### A raw-accept `gh::gh()` result is bytes, and a GraphQL failure arrives with HTTP 200
Read a raw-accept `gh::gh()` result with `rawToChar(unclass(x))`, and stop on non-NULL `$errors` after `gh::gh_gql()`.

### `on.exit()` at a script's top level never fires
- `on.exit()` registers a handler on the *current frame*.

### A `data-raw/` script must load the source tree, not the installed package
- `requireNamespace("pkg")` succeeds whenever **any** version is installed.

### `lintr` also resolves against the installed package, not the source tree
For a `no visible binding` lint on a constant added on this branch, check `exists(name, asNamespace(pkg))`.

### Regenerated binaries churn git even when nothing changed
- Formats that embed a creation timestamp or other run-varying metadata produce a different file on every rebuild.

### Tests that silently do not run
`expect_snapshot()` **skips on CRAN**, and `testthat` treats a non-interactive run as CRAN by default.

### testthat counts an uncaught error under `error`, not `failed`
Count `r$failed > 0 | r$error` over `r <- as.data.frame(testthat::test_file(f))`, never `failed` alone, and skips from `ProgressReporter`'s `n_skip`.

### A `skip_if_not()` skips only its own `test_that()` block
Before blaming a failure, or its absence, on a skip, find the `test_that()` block the skip sits in.

### `expect_gt()` and friends take no `info` argument
Passing `info =` to `expect_gt`, `expect_lt`, `expect_gte` or `expect_lte` is an **error**, not a warning.

### pak Behavior
- pak stops on first unresolvable package — all subsequent packages are skipped

### Reproducibility
- Branch pins (`pkg@branch`) are not reproducible — document why used; the fuller pin policy (no suffix by default, never a bare SHA) is under "Two repos pinning the same remote" below

### A duplicate knitr chunk label fails the build, and reading the diff will not find it
Chunk labels must be unique **within a document**.

### `R CMD build` ships every top-level directory not in `.Rbuildignore`
- Internal coordination directories (`comms/`, `research/`, `planning/`, `dev/`) land in the tarball and so in the library of anyone installing from GitHub.

### `R CMD build` ships the `.git` FILE when you build from a worktree
A package built from a `git worktree` ships `.git` (a file holding an absolute path); list `^\.git$` in `.Rbuildignore`.

### Shiny serves a dependency's whole `src`
Give an `htmlDependency` a `src` holding only its files: Shiny ignores `all_files`.

### `.Rbuildignore` has no comment syntax — every line is a live regex
`tools:::inRbuildignore` loops over every non-empty line and ORs `grepl()` of it against the file list.

### Base name shadowing in formal args
- Avoid `names`, `length`, `data`, `c`, `t`, `T`, `F`, etc. as formal argument names.

### Cross-function consistency for label/string normalization
- When two functions in a package both decide whether a string is a "system value" (or any normalized form), they MUST use the same comparison.

### `$` on a list partial-matches, so a longer sibling key answers for a missing one
- `x$foo` on a list returns `x$foo_bar` when `foo` is absent and `foo_bar` is the only key with that prefix.

### `modifyList()` can ignore an unnamed or empty list
Set whole named fields, `x[names(val)] <- val`, with every element of `val` named.

### A database driver's value is not a base R type — and it fails twice
A column fetched through DBI does not arrive as the base type its SQL type suggests.

### A value compared as `::text` in SQL has PostgreSQL's spelling, not R's
Write native types from R and cast once in SQL.

### arrow in R: grouped slice needs the duckdb bridge, and `col_select` is tidy-evaluated
- arrow's dplyr backend errors on grouped `slice_max`/`slice_min` (`arrow_not_supported("Slicing grouped data")`).

### as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone
Construct instants explicitly, passing `tz =` at parse time.

### as.POSIXct on character infers ONE format for the whole vector
- `as.POSIXct(x)` on a character vector picks one format, the first that parses **every** element, and `strptime` **ignores trailing characters**.

### Inserting a helper between a roxygen block and its function rebinds `@export`
- roxygen2 attaches a block to **whatever object follows it**.

### open_dataset(unify_schemas = TRUE) requires aligned types
- Schema unification across files only merges what types allow: `timestamp[us, tz=UTC]` will not merge with naked `timestamp[us]`.

### duckdb larger-than-memory dedup: shard the work — settings won't save you
- duckdb's **window operator** (QUALIFY row_number ...) does not spill enough to survive big partitions (OOM'd an 8 GB limit on a ~124M-row input).

### `nzchar(NA)` is TRUE — non-empty checks silently pass NA
- `nzchar(NA)` returns `TRUE`, so the natural "is this cell filled in" test — `all(nzchar(trimws(x)))` — waves through a column full of `NA`.

### A `for` loop that builds `aes()` captures the loop variable lazily
`aes()` quotes its arguments, so `aes(fill = lab[i])` is not evaluated until the plot is drawn, when `i` holds its **last** value.

### ggplot2 legends and labels: a key for an unused factor level, and ggrepel labels that must avoid each other
Keep `drop = FALSE` on the scale and give the layer a named `show.legend` that also sets `FALSE` for each other legend.

### `paste()` with a zero-length argument returns length ONE, not zero
`paste0("x", character(0))` is `"x"`, so a key built per element gains a phantom member for an empty vector; guard that case.

### `strsplit()` drops a trailing empty field, so a trailing separator vanishes
Leading empties survive and trailing ones do not, which is what makes it hard to reason about from memory.

### `identical()` on two reader results tests the reader, not the file
Compare the file itself (`tools::md5sum()`) to show it was not modified, never two reader results.

### Under `R CMD check`, tests run from a temp dir against the INSTALLED package
Three shapes, all green under `devtools::test()` and broken under `R CMD check`, the direction that costs the most time.

### `dbConnect(SQLite(), path)` CREATES the file, so a read has a write side effect
SQLite creates a database on connect.

### CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests
- `readr::read_csv()` defaults to **`trim_ws = TRUE`** and silently strips leading and trailing whitespace.

### readr crashes R on a byte its declared encoding does not define
Before a `readr` read with a single-byte `locale(encoding = )`, refuse a file holding a byte it leaves undefined.

### `R CMD check` rejects a filename containing a space
- "checking for portable file names" fails on any file in the built package whose name has a space.

### `sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent
Sort with `method = "radix"` wherever the order builds a canonical string.

### A library call that dispatches on a global option is not a pure function
A function whose *units* or *algorithm* a session-wide setting chooses behaves differently by what the caller did before reaching it.

### `identical(-0, 0)` is TRUE in R, and the two still digest differently
A hash over R's serialized bytes, as `digest::digest()` takes by default, separates positive and negative zero.

### Two repos pinning the same remote at different tags is an unsolvable install
`Remotes:` pins are per-repo, but resolution is global.

### `file(open = "wb", encoding = )` does not re-encode on write
The `encoding` argument to `file()` governs how bytes coming *in* are interpreted.

### A scalar helper called from `glue()` or `mutate()` recycles instead of erroring
`glue()` vectorises over its inputs.

### Never name a durable artifact by a hash the library reserves the right to change
`rlang::hash()` carries **no cross-version stability guarantee**, and rlang says so in its own NEWS for 1.3.0:

### `vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included
A named `FUN.VALUE` looks like it guarantees row names on the returned matrix.

### `source()`ing a config into the render environment leaks it into the next render
`source(params$config)` inside an Rmd puts every config value into the environment `render()` evaluates in.

### One very long table cell hangs paged.js, and it presents as a Chrome timeout
A ~600-character free-text field in a `kable` cell wedged `pagedown::chrome_print` indefinitely.

### chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`
Serve a page chromote must load from a separate process, and never `throw` inside a paged.js hook.

### `pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`
Run it under `withr::with_envvar(c(TMPDIR = tempdir()))`: on Linux R CMD check reports the leftover `com.google.Chrome.*` directories.

### `kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it without `table.attr`
Pass `format = "html"` to `knitr::kable()` when its `table.attr` must survive `kableExtra::kable_styling()`, and leave `label` at its default.

### `stats::aggregate()` has three separate silent behaviours, and each fails in a different direction
All three measured on R 4.5, all three met inside one 800-line script (drift#67).

### `stats::mad()` is already scaled to an SD
Use `stats::mad(x)` itself as the robust SD: its default `constant = 1.4826` already scales it, so multiplying again inflates it.

### A design matrix does not hold everything a formula says
Refuse an `offset()` or `|` your design matrix loses (`attr(terms(f), "offset")`, `all.names(f)`), and say what `predict()` re-evaluates.

### `deparse(body(f))` excludes formal defaults, so a body scan cannot see a default
A guard that scans function bodies for a forbidden literal is blind to that literal in a **signature**.

### `deparse()` re-encodes non-ASCII, so it answers about itself rather than the file
Scan R source for non-ASCII with `tools:::.check_package_ASCII_code()`, as `R CMD check` does, never `parse()` and `deparse()`.

### `package_version()` errors on a pre-release version string
`package_version("3.9.0beta1")` raises rather than returning `NA`: strip a pre-release suffix before asserting a version floor.

### `chk::chk_whole_number()` passes `Inf` and near-whole doubles
Round the value after `chk::chk_whole_number()`, before arithmetic, and refuse non-finite values separately.

### `tryCatch(warning = )` DISCARDS the value the expression produced
A `warning =` handler is not a filter: it replaces the whole expression.

### Do not abort inside a handler for a warning raised from C++; note it and abort after the call returns
Record a flag in the `withCallingHandlers()` handler, `invokeRestart("muffleWarning")`, and raise after the call returns.

### `match()` treats NA as a matchable VALUE, so two unknowns join to each other
`match(NA, c("1", NA))` is **2**.

### `expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test
testthat 3e captures the first message the expression emits and matches the regexp against **that one**.

### `pak` refuses to install a package that needs no compiler
Install a pure-R package with `R CMD INSTALL <checkout>` when `pak::pak()` reports missing build tools.

### `as.integer("NaN")` is `0`, and `as.integer(NaN)` is `NA`
The string round trip is the bug.

### `expect_false(identical(x, y))` cannot fail when the two are different types
`identical()` is type-strict, so it is already `FALSE` for any pair that differs in storage mode.

### `unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA
Putting per-group results back in input order by naming them looks right and returns nothing:

### `tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks
`expect_equal(x, 12.529, tolerance = 2e-2)` accepts anything within **two percent**.

### `cli` reads `{.name}` as a STYLE, not a variable, and a fold can swallow an interpolation
Three ways a `cli` message misleads: two lose a value, one runs code.

### `[[` on a named ATOMIC vector with an absent key is an error, not `NULL`
A list returns `NULL` for a missing `[[` key.

### `data.frame()` recycles a scalar against a zero-length column
It does not yield a 0-row frame — it raises, because a length-1 column and a length-0 column cannot be recycled together:

### A dot-prefixed column name can be swallowed by the verb's own formal
`mutate(x, .d = expr)` does not create a column called `.d`.

### `summarise()` and `mutate()` evaluate in order, so a later argument sees the summarised column
Once `frames = sum(frames)` has run, `frames` inside the next argument is that one-row sum, not the group's vector.

### `\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`
Leave `<` and `>` unescaped when you build a pattern from data.

### Long non-ASCII text makes base R extraction crawl
Use stringr or stringi, not `gregexpr(perl = TRUE)`, `regmatches()` or `substring()`.

### `tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete
R removes its session `tempdir()` on exit, including after `stop()`.

### R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector
Normalise a numeric YAML sequence at load.

### testthat's failure snapshots land in `tests/` and ride in on `git add -A`
testthat 3e writes `tests/testthat/_problems/*.R` and `tests/testthat/testthat-problems.rds` when tests fail.

### Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it
End every `ORDER BY` on a unique key.

### `sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, which Postgres reads as column names
A numeric formatter such as `sprintf("%.10g", x)` has no SQL form for non-finite values.

### Verify a float-formatting fix in its consumer, not through `as.numeric()`
Compare where the literal is parsed, or compare IEEE 754 bytes, never through `as.numeric()`.

### An `information_schema` lookup by the literal table name misses what Postgres resolves
`WHERE table_schema = 's' AND table_name = 'T'` compares the text you passed.

### Rscript reads a script as it runs, so never edit a script while a run of it is in flight
Run a copy of the script for anything long-running, or leave the file alone until the run exits.

### A range total taken as the difference of two large running totals loses the small ranges
Sum a range directly (per-range `sum()` or grouped sums), not as `cumsum[hi] - cumsum[lo]`, when ranges are small against the running total.

### A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared
List every package a test reaches with `::` in `DESCRIPTION`.

### Inside a dplyr verb, a column named like a local variable wins
Inject a local value into a data-masked verb with `!!x` or `.env$x`, never a bare `x`.

### `earthdatalogin`'s search and download calls overwrite the netrc when they find no Earthdata entry
Search NASA's CMR and download with `curl` given the netrc, or check `earthdatalogin:::has_edl_netrc()` first.

### A fetcher's test helper must make the network fail, not just mock the reader
Where a test mocks a downloader's reader, mock its search and download functions to `stop()` too.

### testthat 3e `expect_message()` returns the condition, not the expression's value
Assign inside the call, `expect_message(h <- f(x), "msg")`, never `h <- expect_message(f(x), "msg")`.

### `c()` dispatches on its first argument, so `c(NULL, <Date>)` is a plain number
Put a Date first when `c()` combines an optional piece with Dates: `c(NULL, <Date>)` returns a bare day count.

### `bind_rows()` of all-`NULL` is a 0 x 0 tibble, and a typed template must take its types from the rows' source
Bind per-group results under a zero-row template so an all-dropped result keeps its columns.

### `sample.int(prob =)` without replacement is not a probability-proportional draw, so weighting its result again double-counts
Draw a subsample to be design-weighted **uniformly** (`sample.int(n, k)`), or keep every unit.

### `system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires
Read the exit status off the result: `st <- attr(out, "status")`, which is `NULL` on success.

### Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS
Fit models in parallel on socket workers (`parallel::makeCluster()` with `parLapply()`), not forks.

### `clusterApply()` returns `NULL` for no tasks, not an empty list
Guard an empty input before naming or indexing a `clusterApply()` or `clusterApplyLB()` result.

### `c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`
Strip the name before you label it: `c(axis = unname(v[1]))` or `c(axis = v[[1]])`.

### `trace(exit =)` also fires when the function raises, and `returnValue()` then has no value
Give `returnValue()` a default and check its length.

### `Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one
Write `Rscript -e 'expr' a b`, not `Rscript -e 'expr' --args a b`.

### `read.delim()` quotes by default, so a `"` in a field silently swallows rows
Read a TSV you wrote unquoted with `quote = "", na.strings = character(), comment.char = "", fill = FALSE`.

### duckdb in R: the query that autoloads `icu` binds unreliably, so `LOAD icu` before it
Run `LOAD icu` on the connection before any query that needs it, or use a function that needs no extension.

### duckdb refuses a parent delete in the transaction that deleted its children
Delete rows a foreign key still points at as separate autocommit statements, children first, never in one `DBI::dbWithTransaction()`.

### `fs::path()` collapses the `//` after a URL scheme, so it cannot build URLs
Join a URL with `paste(base, key, sep = "/")` or `file.path()`, never `fs::path()`.

### R's default curl user-agent fails on canada.ca, and the error names HTTP/2, not the agent
Set a user-agent on every R fetch of a `canada.ca` page: R's default fails with an HTTP/2 error that never mentions the agent.

### `utils::URLencode()` returns its input unchanged once it holds any `%xx`
Encode a URL's raw-unsafe characters with an encoder of your own: `URLencode()` does nothing to a partly encoded string.

### `curl`'s `timeout` handle option drops the fraction of a second
Pass `timeout_ms = round(seconds * 1000)` to `curl::new_handle()`, not `timeout = seconds`, when the limit can be fractional.

### `climr::downscale()` returns its reference-period row even with `return_refperiod = FALSE`
Keep only the observed series (`DATASET == "<obs_ts_dataset>"`, four-digit `PERIOD`) before averaging climr output over years.

### A `function(...)` mock hides arguments the real callee no longer accepts
Assert a `function(...)` mock's argument names against the real callee's `formals()`.

### `expect_message(regexp = "...$")` never matches, because `message()` appends `"\n"`
Do not end-anchor the regexp: the condition message carries the trailing newline.

### `load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree
Run the old-dependency side of a before/after comparison from a `git worktree` of the pre-bump commit.

### `tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one
Record the condition in the handler (`hit <<- TRUE`) and raise after `tryCatch()` returns.

### `fs::file_move()` onto an existing directory nests the source inside it
Move a directory into place with `base::file.rename()` and check its return value, FALSE for a non-empty directory, a symlink or a file target.

### `normalizePath()` renames through a symlink and returns a missing path as it was
Make a path absolute with `file.path(normalizePath(dirname(x), mustWork = TRUE), basename(x))`, which keeps its name.

### Base `file.info()` has no inode column, so `file.info(x)$ino` is NULL and any comparison of it passes
Read an inode with `fs::file_info(x)$inode`.

### `cffr::cff_create()` writes a CRAN DOI for any package that shares a name with a CRAN package
Drop the generated DOI (`x$doi <- NULL`) unless it is your own, and supply your own through `keys = list(doi = ...)`.

### A `{python}` chunk needs reticulate even with `eval = FALSE`
Set `python.reticulate = FALSE` on a Python chunk that only displays code, or declare reticulate.

### `readBin(size = 4)` returns NA for exactly 2^31, so it cannot read an unsigned 32-bit field
Sum the bytes as doubles (`sum(as.numeric(raw[i + 1:4]) * 256^(0:3))`) to read a u32 or u64 from a binary header.

### ajv honours keywords beside a `$ref`; Python's jsonschema ignores them
Keep every `$ref` alone in a draft-07 schema tested with jsonvalidate and read by pystac.

### `load_all()` runs every `.R` file at the top of a package's `data/` as a data script
Keep helper and ad hoc scripts out of `data/`: `load_all()` sources any `data/*.R` it finds there as package data.

### `ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are
Resolve NA before an `ifelse()` whose result must keep a type (`!is.na(x) & x`), or use `dplyr::if_else(..., missing = )`.

### `sub()` takes one replacement, not one per element
Paste a per-element suffix on instead (`paste0(sub("]$", "", x), suffix)`): a `replacement` longer than one uses its first element, with only a warning.

### `officer::body_replace_all_text()` misses a phrase that spans Word runs
Replace whole paragraphs, not phrases inside them.

### Fill an xlsx template through its sheet XML, not openxlsx's `saveWorkbook()`
Write the input cells into the sheet XML with xml2 and re-zip, so only the parts you edit change.

### Copy a live SQLite database with its `-wal`
Keep the pair only if both files' mtime and size held across the copy.

### jsonlite writes an empty name as the element's position
Write a JSON object with an empty key as text, not through `toJSON()`.

### Probing a TMB objective can break `vcov()` on the fit
Compute `vcov()` and `SE()` before probing a TMB objective, or save and restore `env$last.par.best` and `env$value.best`.

### Numeric routines that err at their edge, and `round()`
`besselI(x, nu, expon.scaled = TRUE)` returns 0 with no warning for large `x`.

### knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it
Set `fig.alt` from a call, not from the caption's value.

# Code Check — Shell
Tool-level traps in bash, sed, git and `gh`, and in the host toolchain those commands depend on.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-shell.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### `git diff a..b` compares TIPS; a change on `a` shows up as the branch's
Use three-dot `git diff a...b` for what a branch changed; two-dot compares tips, so changes landed on `a` show up inverted.

### git pathspec excludes: use the long form
- `:!path` is short-form magic, and git keeps parsing magic characters after the `!`.

### `sed 1d f1 f2 f3` strips only the FIRST file's header
`sed` treats multiple file arguments as one stream, so a line-address script applies once across the set, not per file.

### `sed -n '/X/,$d' file` prints nothing at all
`-n` suppresses auto-print, and `d` only deletes — so nothing is ever emitted and the output is empty.

### Reading a file line-by-line drops the last line without a trailing newline
- `while IFS= read -r line; do ...; done < file` skips a final line that has no newline after it.

### Two bash 3.2 traps under `set -u`
Two traps: an empty array, and `BASH_SOURCE` after an imported function.

### Quoting
- Variables in double-quoted strings containing single quotes break if value has `'`

### Heredoc precedence in pipelines
- `cmd1 | cmd2 <<EOF` — the heredoc binds to `cmd2` (the rightmost simple command).

### A heredoc whose body contains its own delimiter ends early, and the rest runs as shell
Give an outer heredoc a delimiter its body cannot contain, or run the script from a file.

### Paths
- Hardcoded absolute paths (`/Users/<name>/...`) break for other users

### Diagnose env/PATH problems in the shell that actually runs, not the ambient one
- Get ground truth **before** forming any theory: `env -i HOME=$HOME TERM=$TERM bash -lc 'echo $PATH | tr ":" "\n" | nl'`.

### Parallel writers sharing one output file interleave mid-record
- `xargs -P N ... >> shared_file` (or any fan-out appending to one path) is safe only while each record fits in one `write()`.

### `mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var
- BSD/macOS `mktemp -d -t <name>` requires the template to contain at least 3 `X`s (`XXXXXX` is the safe default).

### `cmd dir/*` dies on ARG_MAX at scale — and only after the expensive work succeeded
- A glob expands to argv.

### A `curl` in a parallel fan-out needs `--max-time`
- Without it, one hung connection pins a worker slot indefinitely.

### BSD vs GNU sed/grep portability (macOS hits this constantly)
- macOS ships BSD `sed`/`grep`.

### On this Mac `stat` and `date` are GNU, so the same flag letter means something else
Prefer a flavour-free form (`find -newermt`, `python3`), or call the binary by absolute path.

### `&` binds to the whole `&&` list, so assignments never reach the parent
- `cmd1 && VAR=$(...) && nohup prog > "$VAR.log" & disown` backgrounds the **entire list**, not just `nohup`.

### `gh` CLI
- **`gh pr create` resolves branch from CWD, not `--repo`**.

### On a fork, `main` may track upstream by design — comparing it answers nothing
`gh api repos/ORG/REPO/compare/upstream:main...ORG:main` returning `ahead: 0, behind: 0, status: identical` reads as *"no local work"*.

### A destructive setup and its undo must not share one timeout-able command
Never chain a destructive setup and its undo (`git stash && slow && git stash pop`) in one timeout-able command.

### `git checkout <path>` restores from the index, not from HEAD
After a `git add`, `git checkout <path>` reinstates the broken *staged* copy, so the "fix" reproduces the failure.

### Git plumbing calls whose default answers a different question
Pass the flag that names the question you mean.

### A value validated with one numeric grammar and consumed with another
Normalise a numeric string once (digits only and at most 9 of them, then `x=$((10#$x))`, then a bounded range).

### `wait` with no argument waits for every background job in the shell
Wait on the PIDs you started (`wait "$pid"`), because a bare `wait` also blocks on every other background job.

### `if ! cmd; then rc=$?` captures the negation, not the command
Inside the branch, `$?` is the status of the `!` compound — which is **0 by construction**, because the negation succeeded.

### A `pgrep -f` waiter matches a waiter's command line, so it never exits
Wait on a PID with `while ps -p "$PID" >/dev/null 2>&1; do sleep 30; done`, never `pgrep -f "job"`.

### `timeout` is GNU coreutils — a portable deadline
An assertion around something that might hang can only pass or hang, never fail (`code-check.md`, "Restore the bug and prove the guard fires").

### `aws s3 cp` cannot tell a missing key from a missing bucket
Probe `s3api head-bucket` then `head-object`: only a 404 from a reachable bucket means absent, and a 403 is permissions.

### An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count
Verify an upload by comparing each object's ETag with its file, trying every part size that gives its part count.

### A verification command can be shadowed by a shell function or alias
- The shell loads the user's profile, so `diff`, `grep`, `ls` and `cat` may be wrappers, not the binary you assume.

### `pwd` keeps typed case; key on `env pwd -P`
Key on `env pwd -P`.

### psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0
Two traps in the same file type, both of which read perfectly and fail at run time.

### A second `trap … EXIT` replaces the first
`trap` registers **one** handler per signal.

### A `local` statement cannot read a variable it is assigning in the same statement
`local a="$1" lab="$2" m="/tmp/marker_${lab}"` expands `${lab}` **before** `lab` is assigned.

### Inside an `EnterWorktree` session, the Bash tool refuses command text that names git
The harness guards a session that entered a worktree: *"a worktree-isolated session's git operations must target its own worktree."*

### A `git filter-repo` seed carries the source repo's tags, and a path sed misses the language's path constructor
Two traps from seeding one repo out of another's history (2026-09-02), both silent.

### `git check-ignore -v` prints the matching pattern, and its exit status is not a per-file verdict
`-v` reports the **last matching pattern**, negations included.

### `sips -Z` scales up as well as down
`sips -Z N` resamples so the longest side is N — in **either** direction.

### Assert capabilities, not versions — a tool upgrade can remove one silently
A tool upgrade across the fleet can remove a capability without reporting failure.

### An Excel save driven by AppleScript can report success while the file keeps the old version
Read the saved file back from disk (readxl or openpyxl) before every commit, never the save's return.

### An amd64-only image needs `--platform`, and it works on your machine because it is cached
Pass `--platform` to `docker run` for an amd64-only image.

### Headless Qt in a container needs `QT_QPA_PLATFORM=offscreen`, and without it the run hangs or crashes
Pass `-e QT_QPA_PLATFORM=offscreen` to any `docker run` that starts QGIS or another Qt program with no display.

### `s3cmd ls` given several paths lists only the FIRST, and says nothing
Query one path per `s3cmd ls` call, or `--recursive` on the prefix and `grep`: given several it lists only the first, exit 0.

### `grep -c` prints the count AND exits 1 when it is zero
Write `n=$(grep -c …) || n=0`, never `|| echo 0` inside the substitution.

### A failed `git fetch` leaves the comparison you make next reading stale refs
`git fetch` and the check that follows it are two commands, and nothing links them.

### macOS `/usr/bin/awk` aborts when a regex meets a byte slice that cuts a multibyte character
Test a `substr()` slice with `==`, never with `~`, `match()` or `sub()`.

### macOS `sed` dies on an invalid byte, and GNU sed misparses it
Parse logs with `LC_ALL=C sed`: invalid UTF-8 exits 1 on macOS and misparses silently with GNU sed.

### A variable in a sed replacement is parsed, so its `\` and `&` are not literal
Never interpolate data into the replacement half of `sed "s#…#$var#"`: sed reads `\(` as `(` and `&` as the whole match.

### A fetch can fail and still deliver the commit, so when you need an object, test the object
To get a commit, resolve its sha first (`git ls-remote`) and test `git cat-file -e "$sha^{commit}"`, not the fetch's exit status.

### A default `GIT_SSH_COMMAND` outranks the machine's own ssh choice
Supply a default ssh command only when `GIT_SSH_COMMAND`, `core.sshCommand` and `GIT_SSH` are all unset.

### `curl -o` without `-L` saves the redirect page as the download
`curl` does not follow redirects unless it is given `-L`, and it exits 0 on a 3xx.

### `conda run` captures its child's output, so a pipe gets nothing
`conda run -n env cmd` buffers the child's stdout and re-emits it, and that re-emission does not reach a pipe.

### `exit` inside a loop condition ends the shell, not the test
Count instead: `while :; do left=0; for i in $ids; do done_yet "$i" || left=$((left+1)); done; [ "$left" -eq 0 ] && break; sleep 90; done`.

### A failed `cd` lets every later command run in the directory you were already in
Write `cd "$D" || exit 1` (or `cd "$D" && …`), never `cd "$D"; …`.

### macOS `/bin/bash` 3.2 quote-matches a heredoc inside `$( )`, so an apostrophe in the body is a syntax error
Pass multi-line text through a file (`--body-file`, `-F`), never a heredoc inside `$( )`.

### A skill's bash blocks run as separate calls, and its `$` + digits are replaced by its arguments
Open every block after the first with guards.

### An apostrophe in a `${VAR:?message}` inside double quotes is an unterminated quote
Keep apostrophes out of the message of a `"${VAR:?…}"` guard.

### An apostrophe in a comment inside a single-quoted program closes the program
Keep apostrophes out of comments inside an `awk '…'`, `sed '…'` or `python3 -c '…'` program in a script.

### A `git push` can land and still report failure, so confirm the ref rather than the exit code
After a rejected push, read the remote ref first: `git fetch -q origin && git merge-base --is-ancestor HEAD origin/<branch>`.

### Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned
Test what `ssh <mac-host> cmd` prints over Tailscale SSH, never its exit status.

### awk `==` compares version strings as numbers, so `1.1` matches `1.10`
Compare a field to a version as strings, `($i "") == (v "")`.

### `gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`
Branch on `gh api`'s exit status before reading its output.

### Put cleanup on the EXIT trap, not RETURN: a shell killed by a signal never runs RETURN
Clean up temp files and worktrees in one EXIT handler that reads globals.

### `git worktree prune` deregisters every missing worktree in the repo, not only yours
Remove only your own registration: `git worktree remove --force "$wt"`, and on failure delete only its admin dir.

### `git push --porcelain` ends with `Done` on a rejection, so `tail -1` names no reason
Take the reason from the `!` row's third tab field, else the last non-`Done` line.

### In a Perl replacement, `$1` followed by a digit is a different group
Write `${1}` whenever the text after a backreference starts with a digit.

### `for x in $(cmd | grep … || true)` hides a failing `cmd`
Assign the command on its own line under `set -e` (`out=$(cmd)`), then filter `out` with `|| true`.

### A sed/awk range can run to EOF
Never pipe a `sed`/`awk` range extract into an interpreter.

### A Python CLI redirected to a log writes nothing until it exits, so the log cannot show progress
Run a long Python command with `PYTHONUNBUFFERED=1` (or `python -u`) when its output goes to a file.

### `aws s3` progress lines end in `\r`, so a line-based count of a saved log reads zero
Translate before counting: `tr '\r' '\n' < log | grep -c '^upload:'`.

### `a && b || c` runs `c` when any step before the `||` fails
Give each setup step its own `|| exit 1` and branch with `if`.

### An Actions `run:` step with no `shell:` has no `pipefail`
Set `defaults: run: shell: bash` on the job, since a Linux step with no `shell:` runs `bash -e {0}`.

### `git mv -k` on an untracked file exits 0 and moves nothing
Rename an untracked file with `mv` and a tracked one with `git mv` without `-k`, then check the new path exists.

### `pipefail` fails `cmd | head -N | grep -q` on SIGPIPE
Capture the output first (`out=$(cmd 2>&1)`) and test the variable, or run the probe without `pipefail`.

### A list read page by page repeats an item when the list grows between pages
Drop repeats (`awk '!seen[$1]++'`) before anything counts the list or refuses a repeat.

### An `ssh` inside a remote command whose script arrives on stdin reads that script
Pass `-n` to every `ssh` that runs before `bash -s` in a remote command, or the inner `ssh` takes the piped script.

# Code Check — Spatial
terra, sf, bcdata, GDAL/OGR CLIs.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check-spatial.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

### Negative coordinates get parsed as CLI options — every BC bbox hits this
- BC longitudes are all negative, so `--bounds -124.73 49.485 -124.595 49.565` fails with `Error: No such option: -1`.

### bcdata: an empty result raises AttributeError, it does not return an empty collection
- A bbox query matching nothing exits non-zero with an `AttributeError` from geopandas about an unset geometry column.

### bcdata: `filter()` translates the calls inside it, so build strings, value lists and transforms before the query
Compute any query string, value list or transformed geometry into a variable before `bcdata::filter()`, or wrap the call in `local()`.

### terra: operator dispatch and edge cases in package code
- **SpatRaster `%in%` is not dispatched when terra is *imported* (only when *attached*).**

### A classed abort raised while computing an argument to a terra S4 generic loses its class
Compute an argument whose evaluation can abort before calling the terra generic: `pre <- f(); post <- g(); terra::cover(pre, post)`, never `terra::cover(f(), g())`.

### terra: `extract()` returns no row for ground beyond the raster, and counts cells by centre
- Two traps in one call, and both make a partial result look complete.

### A `...` constructor may discard trailing arguments based on the class of the first one
- A constructor that takes `...` is free to branch on **what its first argument is** and build the result from that alone.

### terra: `mask()` is `touches = TRUE`, so two "clip to the polygon" routines disagree by a cell ring
Swapping one polygon clip for another looks like a refactor and is a **methodology change**.

### terra: `sources()` on a derived raster is `""` or a random temp path, never the input
- A raster that came out of `crop()`, `project()`, `mask()`, or arithmetic is **derived**, so it has no source file.

### `sf::st_as_binary()` returns a LIST of raw vectors, so `is.raw()` on it is FALSE
The obvious way to feed WKB into a canonicalizer is a `is.raw(x)` branch that hex-encodes it.

### Canonicalize geometry before hashing it — ring order and orientation are not fixed by topology
`code-check.md`'s cache-key row prescribes hashing WKB (`sf::st_as_binary(sf::st_geometry(x), endian = "little")`) rather than the sfc object.

### sf: `st_join(largest = TRUE)` ignores the join predicate
`st_join(largest = TRUE)` matches by intersection area whatever `join =` says, and drops zero-area geometries, so point and line overlays cannot use it.

### A point on a polygon edge can test outside on arm64 and inside on amd64
Where a point can lie on an edge, use `ST_DWithin(p, geom, 0)` and break ties explicitly: `ST_Intersects` and `ST_Covers` differed between arm64 and amd64.

### sf: name validation must account for the geometry column
- The active geometry column is a named entry in `names(x)`, but its name is **not fixed**.

### sf: `st_intersection()` / `st_difference()` return a GEOMETRYCOLLECTION that QGIS will not draw
- Intersecting or differencing two polygon layers yields a `GEOMETRYCOLLECTION` wherever the inputs *also* touch along a line or at a point.

### sf: reproject the polygon to get a lat/lon bbox, never transform the projected bbox corners
- To hand a geographic (EPSG:4326) bounding box to a bbox-filtered query (WFS/OGC features, `?bbox=`), reproject the whole AOI **geometry** then take its bbox: `sf::st_bbox(sf::st_transform(aoi, 4326))`.

### An offset regex must be anchored to a time, or a date looks like a zone
- Refusing or stripping a trailing UTC offset with something like `[+-][0-9]{2}(:?[0-9]{2})?$` also matches the end of a plain ISO date.

### A reader that accepts a UTC offset may not be applying it
GDAL accepts a UTC offset in a GeoPackage `DATETIME` and silently drops it, returning wall-clock digits that are then read in the machine's zone, so one file gives a different instant on every machine.

### Ask the file about its field names, not R
`sf::st_read()` returns a data frame, and R makes column names syntactic on the way in.

### QGIS embeds a layer's style in the `.qgs`, so rewriting the `.qml` sidecar changes nothing
A `.qgs` carries each layer's style **inside** its `<maplayer>` node — the sidecar's children are copied in when the layer is declared.

### A QGIS value map's empty choice is a fixed GUID value; its `<NULL>` label is editable
When reading a value map's choices from a `.qml` or `.qgs`, drop QGIS's empty choice by its value, `{2839923C-8B7D-419E-B84B-CA2FE9B80EC7}`, not its editable `<NULL>` label.

### An XML comment written into a `.qgs` must not contain `--`, which xml2 writes and every reader refuses
Check comment text for `--` before `xml2::xml_comment()`: XML forbids it inside a comment, xml2 writes it without complaint, and QGIS then refuses the whole project with `Expected '>', but got '[a-zA-Z]'`, a message that names no comment.

### A GeoPackage is a SQLite database, and that leaks in three ways
Writing to one directly (a `layer_styles` row, an attribute fix) is a plain `INSERT` and needs no GDAL.

### The same leak reaches R and OGR SQL, and a GeoPackage's bytes are not its content
Edit a live GeoPackage through GDAL (`ogrinfo -sql`) rather than RSQLite, and assert row state rather than `dbExecute()`'s count, which includes trigger writes.

### Restoring a GeoPackage from a copy: refuse sidecars before the first read, delete them before the copy-back
A byte copy of the main file is a snapshot only when no `-journal`, `-wal` or `-shm` exists and the header is in rollback mode (bytes 18-19 = `01 01`).

### A coordinate stored as an attribute can disagree with the geometry it describes
A spatial layer that also carries `LATITUDE` / `LONGITUDE` columns has the same fact twice, and nothing keeps them consistent.

### GeoJSON in a projected CRS is silently non-portable
`sf::st_write()` and `ogr2ogr` will write GeoJSON from a projected object and emit a `crs` member naming it:

### `sf::st_perimeter()` needs lwgeom on projected data, and lwgeom is not a dependency of sf
An exported sf function whose body branches on `requireNamespace("lwgeom")` is an undeclared dependency.

### terra keeps a result in memory whenever it fits, so a per-class loop over a large grid accumulates full-grid rasters
`ifel()`, `focal()`, arithmetic and `rasterize()` return in-memory SpatRasters whenever the result fits under `memfrac` (60% of RAM by default).

### `geom_sf(data = NULL)` draws nothing, silently
A `NULL` `data` argument does not error and does not warn — the layer inherits the plot's data, which for `ggplot()` with no global data is empty, so it contributes a **zero-row layer**.

### terra: `app()` calls a vector-tolerant `fun` once per CELL, and reads a 5-column return on a 5-column raster as transposed
Two contracts inside `terra::app()` that read as the opposite of what they are, both measured on terra 1.9.34 (drift#9, 2026-09-05):

### terra: `levels<-` and `coltab<-` copy first; `set.cats()` mutates in place, setting or stripping
`terra::set.cats()` mutates the raster it is given whether it strips (`value = NULL`) or sets levels.

### terra `metags()`: the empty case is `NULL`, and the sidecar is half the artefact
Three measured facts about raster **container** metadata, all of which fail quietly (floodplains#83, 2026-09-05, terra 1.9.34 / GDAL 3.8.5).

### terra `metags<-` merges into the tags a raster already has, and its setters work only from 1.8-54
To replace a raster's dataset tags, clear them first (`metags(x) <- NULL`, only when there are any) and then set, and require `terra (>= 1.8-54)`.

### `ggmap`: a fixed `zoom` silently crops points off the basemap, and `calc_zoom()` does not fix it
`ggmap::get_map()` fetches ONE fixed-size image at whatever `zoom` it is given.

### terra: `zonal()` outside its six-function fast path materializes the WHOLE grid in R
`terra::zonal()` dispatches to C++ only when `fun` is one of `max`, `min`, `mean`, `sum`, `notNA`, `isNA`.

### sf: close a rotated ring by copying the first vertex, never by recomputing it
Rotating a polygon by multiplying its whole vertex matrix — `xy %*% rot` — looks exact, and for a ring built closed it is not.

### terra: `plot(type = "classes", levels =, col =)` maps colours by POSITION, per layer
A `levels`/`col` pair is not a value-to-colour mapping.

### terra: `wrap()` carries the tempfile basename in `varnames`, so a committed artifact churns
Set `varnames` and `longnames` before `wrap()` or writing a raster produced with `filename = tempfile()`, or its random basename makes a committed artifact churn.

### `terra::plot()` leaves the device in a state where a keyword-placed `legend()` draws nothing
`graphics::legend("topleft", …)` after a `terra::plot()` or `terra::plotRGB()` **silently draws nothing**.

### A name is not a key: `GNIS_NAME` matches features all over BC
`filter(GNIS_NAME == "Buck Creek")` returns every Buck Creek in the province.

### `sf::st_read()` on a KML drops `<SchemaData>`, silently
GDAL has two KML drivers and picks `KML` by default, which does not read the `<SchemaData>` block.

### GDAL applies `-srcnodata` and an alpha mask together, and the mask loses
Two ways of saying "these pixels are not data" reach `gdalwarp` independently, and giving it both is not an error — it is an instruction to do both.

### Check an alpha-masked raster by its mask flags, not its colorinterp
Assert that rasterio's `ds.mask_flag_enums` is `[per_dataset, alpha]` on every image band, as an absolute check.

### `parallel::mclapply()` over a remote raster aborts every fork on macOS, and the wrapper exits 0
GDAL's curl handles do not survive a fork.

### terra: `align()` defaults to `snap = "near"`, so the aligned window need not contain the input
`terra::align(e, r)` snaps each edge of `e` to the **nearest** cell boundary of `r`, which moves an edge *inward* as readily as outward.

### GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master
Two independent reasons a parallel raster job uses far more memory than its data, both measured on a 64 GB machine (fly#58).

### `terra::distance(x, target = NA)` measures FROM the NA cells, so every data cell reads 0
Reaching for it to answer "how far is each data cell from the nearest nodata" gives the opposite.

### `summarise()` on a grouped `sf` returns an `sf`, and the geometry rides into your CSV
`dplyr::summarise()` dispatches to `summarise.sf` on an `sf` object.

### A raster's drawn footprint is its valid data, not its extent
Before comparing a rendered shape against a raster, get the raster's valid-data window, not its bbox.

### `sf::gdal_utils()` does not raise when GDAL cannot open the source
Test the result for `character(0)` or `NA` before parsing it.

### A shift measured on one grid is wrong when applied on another
Apply a displacement in the CRS it was measured in: transform the point there, add the shift, transform back.

### Writing KML: `<color>` is `aabbggrr`, and a remote icon href renders nothing offline
Do the hex swap in **one** helper and omit `<Icon><href>` entirely.

### `rio cogeo validate` exits 0 when the file is NOT a valid COG
It reports the verdict in text and returns success either way, so the exit status carries no information at all:

### `terra::rast()` on a SpatRaster returns an empty template, not a copy
Pass a SpatRaster through as is (`if (inherits(x, "SpatRaster")) x else terra::rast(x)`): `rast(x)` on one returns a template with the same geometry and **no values**.

### terra integer rasters: `rasterize(filename =)` writes the background as 0, and `project()` keeps NoData as data
Rasterise in memory and then `writeRaster(datatype = …)`, and cast an integer raster to float (`x * 1`) before `terra::project()`.

### GDAL's `average` warp across a rotated CRS weights the wrong pixels; average in the target CRS instead
To move class fractions or means from a fine grid onto a coarser grid in another CRS, resample nearest onto a grid aligned with the target and `fact` times finer, then `terra::aggregate(fact, mean)`.

### `terra::densify()` on lon/lat follows great circles, so a raster extent's parallel edges bow poleward
Pass `flat = TRUE` (with the interval in degrees) when densifying a lon/lat extent before projecting it.

### Planetary Computer STAC: a floodplain-scale read hits three limits a reach never does
Query a large AOI by its convex hull, re-sign items before each tile, and give `datetime` explicit times (`…T00:00:00Z/…T23:59:59Z`).

### gdalcubes records only a failed image OPEN; check `chunk_status`, and know what it misses
Read the `chunk_status` variable of every `write_ncdf()` output with ncdf4 and abort on any value but 0 or the int fill, and on the warning `could not be added to output` once the call returns.

### `gdalcubes::cube_view()` reads an aggregation or resampling it does not know as a default, with no error
Validate `aggregation` and `resampling` against sets measured by round-tripping each value through `cube_view()`, not against `?cube_view`.

### terra reads a multi-variable gdalcubes NetCDF with its variables in alphabetical order
Select layers by name after `terra::rast()` of a `gdalcubes::write_ncdf()` output, never by position.

### terra's COG writer emits a `.aux.json` sidecar when the raster carries a time
Strip `time` (and `units`, `varnames`, `longnames`, `metags`, `scoff`) before `writeRaster(filetype = "COG")`, or have the publisher move `<file>.aux.json` with the raster.

### `sf::st_read()` promotes a mixed POLYGON/MULTIPOLYGON layer to all-MULTIPOLYGON
Read with `promote_to_multi = FALSE` whenever a layer will be written back.

### `sf::st_make_valid()` rewrites geometry that was already valid
Run it on the invalid rows only (`!st_is_valid(x)`), or keep the original geometry and use the made-valid copy just for the computation.

### `st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings
Drop Z with `sf::st_zm()` before any `st_union()` or `st_combine()` on data that may mix XY and XYZ rings and has been through `st_transform()`.

### terra: `unique()` and `freq()` on a factor return its labels, not its codes
Read a factor raster's codes from a copy with its levels stripped (`levels(y) <- NULL`), never from `terra::unique(x)[, 1]` or `terra::freq(x)$value`.

### A GDAL failure partway through `sf::st_read()` returns the rows read so far, with only a warning
Treat any warning during a read whose completeness matters as a failed read: wrap it in `withCallingHandlers(st_read(...), warning = function(w) stop(...))`, retry, then stop.

### `terra::project()` over a remote strip-organised TIFF issues a range request per strip, so download it first
Check `gdalinfo` for `Block=<width>x1` before reading a remote raster through `/vsicurl/`, and where it is strip-organised download the whole file to a tempfile and read that.

### LidarBC tiles can carry an undeclared nodata of -3.4e38, which a mean takes as data
Clamp a LidarBC DEM or DSM to plausible elevations before any aggregate: `terra::clamp(r, -100, 5000, values = FALSE)`.

### bcdata returns a column whose values are all missing as character, not numeric
Coerce every field you do arithmetic on (`as.numeric(v$PROJ_AGE_1)`) right after `bcdata::collect()`.

### The BC WFS caps an un-paged `GetFeature` at 10,000 features and still answers HTTP 200
Hold any raw WFS read to the server's own count.

### bcdata's error text does not carry a WFS failure's cause, so read it from the response
To tell a throttle from any other bcdata failure, record the status off the request itself (wrap `crul:::crul_fetch`), not from the message.

### sf and terra can link different GDALs, so a probe through one says nothing about the other
Check `sf::sf_extSoftVersion()[["GDAL"]]` and `terra::gdal()` before concluding that "GDAL" cannot read something.

### `arrow::write_parquet()` of a geoarrow table is not GeoParquet
Write GeoParquet with GDAL's Parquet driver (`ogr2ogr -f Parquet`), and check the file's schema metadata carries a `geo` key.

### `atan2(0, 0)` is 0, so two points at one place have a bearing of due north
Treat a zero-length step as having no heading: test the step length before taking its azimuth, and return `NA` rather than a bearing when it is 0.

### gdalwarp writes INTO an existing destination and keeps its grid
Delete the output before re-warping to the same path (`unlink(out)` before `sf::gdal_utils("warp", ...)`, or pass `-overwrite`).

### GDAL caches a failed `/vsicurl/` open, so an in-process retry sends no request
Before retrying a `/vsicurl/` read in the same process, set `CPL_VSIL_CURL_NON_CACHED` to the URL's prefix.

### THREDDS NCSS returns one time step unless the request says `temporal=all`
Add `&temporal=all` (or an explicit `time_start`/`time_end`) to every NetCDF Subset Service grid request.

### BC's water rights licence view repeats a row per licensee, so deduplicate before summing quantities
Keep one row per licence, purpose, point of diversion, `QUANTITY_FLAG` and units before summing `QUANTITY` from `WHSE_WATER_MANAGEMENT.WLS_WATER_RIGHTS_LICENCES_SV`.

### QGIS cannot draw Esri Wayback, and a Wayback release date is not a capture date
Fetch Wayback imagery with GDAL or curl into a local raster, choosing the release by its **capture** date (from the release's `metadataLayerUrl`), never by its release date.

### A VRT composites over a source's mask band, so overlapping chips must be clipped with nodata
Clip overlapping rasters bound for one VRT with a nodata value, not a mask band.

### Test HTTP range support by a 206, not by `Accept-Ranges`
Trust a `Range` GET's `206`, not a HEAD's `Accept-Ranges`, and refuse a `200` (the whole object).

### A label slice that ends exactly on a grid edge drops that edge when the stored coordinates drift
Pad a label slice by half a cell (`sel(latitude=slice(60.05, 47.95))`, not `slice(60, 48)`) and assert the cell count of the result before fetching anything.

### `terra::cells(r, lines, touches = FALSE)` gives each line's own cells, so a shared cell can belong to both
Take per-feature cell membership from `terra::cells(r, terra::vect(x), touches = FALSE)`, which returns `ID` and `cell` for exactly the cells `rasterize(touches = FALSE)` burns.

### A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline, not at the confluence
Do not use the `DOWNSTREAM_ROUTE_MEASURE = 0` point of a tributary's main stem as its mouth on the ground.

### `terra::project()` given only a CRS lets GDAL and PROJ choose the grid and the datum step, and their choices move between versions
Pass `terra::project()` a template grid, and between east/north NAD83 CRSs a pinned `pipeline`, when a reprojection must reproduce.

### pystac `Collection.add_item()` rewrites the item's self href and fetches the root over the network
Re-set the item's self href after `add_item()`, and call `collection.set_root(collection)` once its self href is set.

### `pdist::pdist()` loses centimetres at projected coordinates
Subtract a local origin before `pdist::pdist()`: at BC Albers magnitudes it returns 0 for points up to 7 cm apart.

### FWA `upstream_route_measure` misses the next segment's start
Take a segment's top from the next segment's `downstream_route_measure`, and compare measures from different sources within 1 mm.

### FWA main flow is not edge type 1000 alone
Select main flow with `edge_type IN (1000, 1050, 1200, 1250, 1450)`, and test what the layer is for rather than that it is non-empty.

### FWA lookup area follows watershed codes, so side channels get the river's
Never take a side channel's area (edge type 1100, 1150, 1300 or 1350) from `fwa_streams_watersheds_lut`, and check a mouth segment's polygon has its own `wscode_ltree`.

### A relation between FWA watershed codes is not a place
A placement derived from watershed codes needs an independent check before it is trusted: codes say which watersheds are related, not which polygon a segment touches.

### terra: `focal(na.rm = TRUE)` drops NA cells from the vote, so where you fill NA around a filter changes its output
Fill NA with the value you mean (`ifel(is.na(x), 0L, x)`) **before** a `focal()` majority or min/max filter, not after it, whenever those cells should count.

### `terra::plot()` and `plotRGB()` draw at most 500,000 cells, so a large raster's thin features break up
Pass `maxcell = terra::ncell(r)`, or draw with `rasterImage()` at one cell per device pixel, whenever a figure's point is a thin feature.

### lidR's `rasterize_terrain()` masks every cell beyond the points' hull by default, whatever `extrapolate` says
Pass `shape = "bbox"` (or a polygon) to `rasterize_terrain()` when the DTM must cover the whole window.

### A plain difference of two DEMs can hide a half-cell shift between them
Before calling two DEMs the same surface, regress their difference on the reference's gradient, or difference them at each half-cell shift.

### A nodata value written to PNG comes back from magick as alpha
Read a PNG that terra or GDAL wrote with `magick::image_convert(magick::image_read(f), matte = FALSE)`: their nodata becomes a tRNS chunk, which magick reads as alpha.

### An ogr2ogr load's column order depends on whether it was the database's first
Set a loaded table's column order yourself when anything hashes its rows: the first load into a database puts the geometry last, every later one second.

### Headless Chrome's `--screenshot` captures a MapLibre map before it draws
Capture a mapgl or MapLibre page after a real wait (`chromote`, `Sys.sleep(15)`), never with Chrome's `--screenshot --virtual-time-budget`.

### tippecanoe stamps its command line into the file and tiles past an input it cannot open
Run tippecanoe in its own directory with relative names, set `-n` and `-N`, and check each input exists before the call.

# Code Check Conventions
Structured checklist for reviewing diffs before commit.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/code-check.md`; read it before writing or reviewing code in its area. `/code-check` loads it in full.*

## Mechanisms
Fourteen shapes that keep producing bugs.

### A guard that fails toward pass
A check decides whether to do something consequential — cut a tag, run a migration, report a sweep clean.

### A fixture that cannot reach the failure mode
Hand-picked fixtures test the cases you thought of.

### A proxy is not the property
A condition that stands in for the thing you actually want.

### Verification that reads its own output
A check whose reference was produced by the thing it checks cannot disagree with it.

### A guard's scope, escape hatches, and remedies
Every guard grows the things that silently disable it.

### A fix lands in one of two callers that share a harness
Two entry points over one library, two workflows over one action, two scripts sourcing one shell lib.

### Restore the bug and prove the guard fires
A test that stays green against the code it was written to reject is decoration, and reading it will not tell you.

### A shared working tree, and what generators leave in it
A working tree has one checked-out branch.

### A wrapper's exit is not the work
A wrapper reports its own exit.

### Zero-length, empty, and unset are three different things
`paste0(character(0), "x")` is `"x"` — one phantom row from an empty frame.

### The probe is broken before the world is
When an ad-hoc probe reports that long-shipped code is broken, the prior belongs on the probe.

### Written data outlives the fix
Changing the writer changes nothing already written.

### Serialization loses meaning silently
Set `na=` and `null=` explicitly on every writer.

### One fact derived twice
A count taken from one artifact and the things counted produced from another, with a guard comparing the two.

## Rules that stand alone
General, and not an instance of a mechanism above.

### Do not edit files a long test run is reading
- `devtools::test()` (and most runners) load each test file **when they reach it**, not at launch.

### Test a persistent change through its per-process override first
Try a persistent setting's per-process override before changing the setting.

### Adopting Existing Config
When importing config into a canonical location (a legacy `~/.bash_profile` into dotfiles, another project's `settings.json` into soul):

### Test the cold/create path of idempotent code, not just the warm no-op
- Idempotent provisioning has a **cold** path that creates and a **warm** path that finds the artifact present and skips.

### Fetch an expiring credential just before its first use, not at job start
Put the step that fetches short-lived credentials immediately before the first step that uses them.

### Do not write to an artifact a human is testing on
- Handing someone a deployed thing to test (a synced project, a staging database, a preview build) and then pushing changes into it makes two writers for one artifact.

### Percent-encode a URL at construction, not at consumption
- A URL built by string-concatenation from filenames inherits whatever those filenames contain.

### A preview flag is only safe if it previews
- `--dry-run`, `DRY=1`, `--plan` conventionally mean "show me what would happen".

### Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1
- The YAML 1.1 core schema resolves `y`, `Y`, `n`, `N`, `yes`, `no`, `on`, `off`, `true`, `false` (and their case variants) to **booleans**.

### Documentation Staleness
- Moving/renaming scripts: update CLAUDE.md, READMEs, usage comments

### An ordered dispatch makes severity ordering load-bearing, and nothing enforces it
A `CASE`, an `if/elif` chain, or any first-match dispatch that reports a *verdict* carries an unwritten invariant: every serious arm precedes every advisory one.

### A link to a repo-hosted artifact must be *tracked*, not merely present
When the published site **is** the repository (Pages serving `docs/`, or a `raw.githubusercontent.com` URL), "does this file exist" is the wrong predicate.

### An assertion that matches an interpolated value cannot see the claim around it
`expect_error(f(x), "some_column")` looks like it pins the guard.

### A pluralisation marker takes the quantity of whatever was substituted last
`cli`'s `{?a/b}` reads the most recent quantity in the string, and **any** substitution resets it, even a length-1 one the marker is not about.

## Security

### Process Visibility
- Secrets passed as command-line args are visible in `ps aux`

### Secrets in Committed Files
- `.tfvars` must be gitignored (contains tokens, passwords)

### Firewall Defaults
- `0.0.0.0/0` for SSH is world-open — document if intentional

### Credentials
- Passwords with special chars (`'`, `"`, `$`, `!`) break naive shell quoting

### Gitleaks pre-commit hook
Configuration patterns and false-positive handling for the `gitleaks` pre-commit hook:

### "Public bucket" ≠ listable: GetObject vs ListBucket
- A bucket policy granting only `s3:GetObject` on `bucket/*` makes exact-key fetches public but NOT listing.

## Spreadsheets and PDFs

### A stored value is not wrong just because the raw number looks wrong
Before reporting that a spreadsheet value is off by a factor, check the cell's **number format**.

### A `"<>"` criterion counts a formula's `""` as filled
Over a column of formulas, write "has a value" as `"?*"`, never `"<>"`: LibreOffice counts a formula returning `""` as non-empty under `"<>"`.

### Verify PDF links from the annotations, not the extracted text
`pdftotext` returns anchor text, not the href.

### Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers
Never strip non-digits to clean a number extracted from PDF text.

### Merge PDFs with `qpdf`, and check the merged file
Merge with `qpdf --empty --pages a.pdf b.pdf -- out.pdf`, not `pdfunite`, and run `qpdf --check` on the result.


# NGE Feature Workflow

For non-trivial issue-driven work, follow this checklist. Each step exists for a reason — skipping leads to rework, broken builds, and avoidable bugs that we've hit repeatedly.

## The Sequence

1. **Start with `/planning-init <N>`** — given an issue number, enters plan mode for codebase exploration, presents a phase breakdown for user approval, then scaffolds branch + PWF baseline with the approved phases. One command replaces the manual issue → explore → plan → branch → scaffold dance.
2. **Write robust tests first** — failing tests that reproduce the issue or document the new behavior. Tests are the contract; they fail until the work makes them pass.
3. **Name with intent** — functions, parameters, internal helpers carry the naming style of the package they live in. Look at existing exports as the guide; consistency over cleverness. For files rather than functions — shell scripts and operational R scripts under `scripts/` or `data-raw/` — the standard is the `noun_verb-detail` pattern in `newgraph.md`, noun first.
4. **Examples that run** — every exported function gets a runnable `@examples` block. Pkgdown renders them; CI executes them. An example that doesn't run is documentation rot.
5. **Code-check before it merges** — `/code-check` on the staged diff before each commit, or `/code-check branch` once over the branch before the PR ("When to Skip" below). Catches what tests miss: edge cases, hard-coded paths, unguarded variables, security issues.
6. **Atomic commits** — each commit bundles code change + checkbox flip in `task_plan.md`. The diff and the progress live in the same commit, a tick or review file with no code riding in the next one; `git log -- planning/` tells the full story.
7. **`/planning-archive` when complete** — moves PWF to `archive/YYYY-MM-issue-N-slug/`, creates a fresh `active/`. Then `/gh-pr-push` opens the PR; `/gh-pr-merge` handles the release bookkeeping.

## Where the checkpoints are not

Step 1's plan approval is the authorization for every step after it. Run steps 2–7
through to the **open PR** without stopping to report between phases — the merge in
step 7 is outside the mandate unless the instruction includes it; put the decisions that
genuinely change what gets built at the plan gate, batched, with a recommendation
first; report once when the PR is open. The rule, its boundary (before a plan
exists, a question wants an answer) and its exceptions are `agent-operations.md` §4.

## Re-read origin before you open the PR, not just before you cut the branch

Verifying local is current with origin (`code-check-shell.md`, "Before you *cut* a
branch") protects the branch point. It
says nothing about the build window, which is where a parallel session lands, and both
sessions' pre-flight checks pass.

*4 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

Before opening a PR, and again before merging:

```bash
git fetch -q origin
git log --oneline HEAD..origin/main          # what landed while you worked
git diff origin/main -- DESCRIPTION NEWS.md  # a NEWS bullet you did not write
```

**A release you did not make is the tell**, and usually the only one — the tree is
clean, the branch is healthy, and nothing in git hints that someone solved your problem
an hour ago.

On a collision, do not resolve conflicts file by file. The merge conflict hides the
useful question, which is *which body of work survives*. Ask, then re-land the delta on
top of what shipped; two independent attempts at one problem are usually complementary
rather than redundant, and a mechanical resolution keeps whichever half git preferred.

When main only moved under you, with other work and no duplicate, bring it in with
`git merge origin/main`, not a rebase: `progress.md` and the archive README cite the
branch's commit SHAs, and a rebase rewrites every one they name (2026-10-12).

## Re-read the issue body before the baseline

Re-fetch it and diff against the copy you planned from. An edit made during plan mode
is invisible to a plan built on the first read: in stac_airphoto_bc#47 the body gained
two requirements that way, caught only by the plan review after three phases had landed.

## An issue number you did not file yet is somebody else's

GitHub allocates one sequence across issues **and** PRs, on creation. So a number
written down before the issue exists — a branch name, a code comment, a config header,
a commit trailer — is a reservation nobody honours, and in an active repo it will
eventually name a real issue about something else entirely.

That is the expensive direction. A number pointing at *nothing* is obvious; a number
pointing at a **stranger's issue** resolves, renders as a link, and reads as provenance.
Nothing downstream checks that the issue it names has anything to do with the code
beside it.

*5 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

- **Cite an issue only after it exists.** If the work has no issue and does not warrant
  one, write no number: a comment that explains itself is better than a wrong pointer.
- **Before merging, resolve every issue number the branch introduces** and check the
  title is about this work — one call, and it is the only thing that separates a good
  citation from a plausible one:

  ```bash
  git diff --stat origin/main...HEAD >/dev/null   # three-dot: the branch's own changes
  git diff origin/main...HEAD | grep -oE '(^\+.*)(rtj|rfp|gq|soul|link)#[0-9]+' \
    | grep -oE '[a-z_]+#[0-9]+' | sort -u
  # then, per hit:
  gh issue view <N> --repo NewGraphEnvironment/<repo> --json title -q .title
  ```

- **Name the branch for the work when there is no issue** (`<client>-<area>-<year>`), and
  rename it once one exists — `git branch -m` before the first push costs nothing.

Sibling of the section above: both are parallel sessions moving underneath work that
looked settled when it started.

## The version lives in one place

Do not restate the current version in `README.md` or `CLAUDE.md` prose. A version
string typed into prose drifts from the moment it is written — the release step
maintains `DESCRIPTION` and `NEWS.md`, and one report repo's
`CLAUDE.md` was found eight minor versions behind, its `README.md` one behind, with both
canonical files correct. Link to `NEWS.md` instead. Where a claim genuinely must stay in
prose, `/gh-pr-merge` step 7 greps for the previous version string outside the two
canonical files and updates the prose restatements it finds, reporting each.

## When to Skip

The skip covers the **workflow**, never the **review**. Two questions, answered separately:

- **PWF, branch, archive: decided by size.** For one-line fixes, version-bump-only PRs, or
  small documentation edits, the scaffolding is overhead. Use judgment. The threshold is
  roughly: **multi-step issue, multi-file change, or anything that requires scoping** →
  use the workflow.
- **`/code-check`: not decided by size.** Every change to something that runs or is
  loaded as instructions (code, a script, a skill, a convention, config) is reviewed
  before it merges, however short it is. For a lone commit that means before the commit.
  On a PWF branch it means once over the branch's diff (`/code-check branch`), with the
  same three-round floor. Size does not predict whether a review finds something; where
  the change lands does, and a one-line edit to something every repo loads is still a
  one-line edit to something every repo loads.

Three things are exempt, each for a stated reason:

- **Whitespace, and spelling inside a single word.** Changing a word changes what a rule
  says, and one batch's wrong claims each read correctly on their own.
- **Commits a skill writes itself and gates mechanically**: `/gh-pr-merge`'s release
  bookkeeping, CLAUDE.md syncs, `CITATION.cff` refreshes.
- **Unattended skills' capture commits**: `/compact-prep` step 2's, which can carry code,
  and `/claude-memory-audit`'s `CLAUDE.md` and `research/` writes. Not covered, as each
  reaches one repo; a soul `skills/` commit on `main` is the open exception. Convention
  appends get one reviewer instead, held on a finding.

The review is the cheap half. Scaffolding costs a plan, a branch and an archive; a review
costs a few reviewer agents, and its three-round floor stays, because small edits are
exactly where its findings have come from.

*7 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

## Skills That Slot In

- `/planning-init <N>` — start
- `/planning-update` — sync checkboxes mid-session
- `/code-check` — before each commit, or once over the branch (`/code-check branch`)
- `/planning-archive` — when issue closes
- `/gh-pr-push` — open the PR
- `/gh-pr-merge` — merge with release bookkeeping

## Issue bodies get edited, not appended

When work changes what an issue should say, **edit the body**. Don't add a
comment that corrects it, and retitle when the scope moves.

**Why:** an issue is read as a spec by whoever picks it up. A body saying one
thing with a comment three screens down saying the opposite costs the reader the
reconciliation, every time.

**How to apply:** `gh issue view N --json body -q .body` into a file, revise,
`gh issue edit N --body-file`. Name what changed and why when the correction is
load-bearing — the goal is a body that reads correctly top to bottom, not an
erasure of history (a public scrub names neither, below). Comments are for genuine commentary: a merge notice, a
cross-repo pointer, a question. Applies to PR bodies too. Commit messages are
immutable history and are never rewritten this way.

**The failure mode that keeps recurring: research findings feel like
commentary.** They are not — they are the spec. If a finding changes what
someone would *build*, it belongs in the body, with the durable version in
`research/` and the body linking to it. What `research/` holds, how a file is
named and what its header carries is `planning.md`, "`research/` — what is
known, outliving the issue that found it".

**Bodies drift at the moment work finishes, not while it is in flight.** Four
instances in a single day of rfp work, all of the same shape — the code learned
something and the issue did not:

| drift | what a reader saw |
|---|---|
| premise disproved by measurement | an issue arguing for a fix that was no longer needed |
| a conclusion asserted in the body but never landed in code | body and tree contradicting each other |
| the shape of the work moved during exploration | a spec describing a design nobody built |
| a decision made and shipped, body still listing options A–D | "decision needed" on a decision a year old |

Vigilance does not catch this, because the drift happens exactly when attention
moves to the merge. `/gh-pr-merge` reconciles at that moment — see its step 3b.

## Work owed between two open issues stays in both bodies

A task whichever PR merges second must do stays in both issue bodies until it is done, and
the merge that does it ticks both copies. Never write "moved to #M": a move bets on a merge
order nobody has decided. `/gh-pr-merge` 3b re-reads the other issue before writing a pointer to it.

*4 lines of evidence for this rule are in `conventions/feature-workflow.md`.*

## Public-repo text describes the package, and points nowhere private

In a public repo, issues, PRs, comments, commit messages, NEWS and roxygen describe
behaviour **in terms of the package's own inputs and conditions**. Our machines, tunnels,
ports, local env files and private repos stay out, with the two exceptions below. Check
where the text lands before you draft it, naming the destination: with no argument, `gh`
reports the repo the session stands in, which reads private when you file from a private
repo into a public one. A `pre-public` repo (`.claude/visibility`) is held to it from its
first commit.

```bash
gh repo view <owner>/<repo> --json nameWithOwner,visibility --jq '"\(.nameWithOwner): \(.visibility)"'
```

**Why:** a public package is a tool for anyone who installs it. "On our dev box the
tunnel on port N is down" tells an outside reader nothing about the package, and it
publishes our setup. A link to a private repo 404s for everyone outside the
organisation, and it names internal work as it does so.

**How to apply:**

- **Restate an infrastructure-only repro as its general condition.** "Credentials are
  set and the server is unreachable, so the test errors instead of skipping" is the bug.
  Which host it happened on is not. Propose a general mechanism, such as gating on a
  reachable connection, not a workaround for one setup.
- **Host names, tunnels, ports and local env files** (`~/.Renviron` and its like) stay in
  private repos or machine-local notes. A public repo's `planning/` is committed, so it
  is public too. One exception: where the machine is the subject of a measurement, such
  as a benchmark between hosts or a run log named for the host that produced it, its
  label stays. The setup around it still goes.
- **No links to private repos, and no `owner/private-repo#N`, not even as provenance.**
  Describe the dependency in words ("work on a downstream estimate is in progress"), or
  leave it out.
- **One exception: the R&D tracking cross-reference.** `/gh-pr-push` writes it into PR
  bodies, resolved from the tracking issues' titles. It stays: it is deliberate claim
  tagging, and the only private pointer this rule allows.
- **Say what is built and where it goes, never why work is kept private or when it opens:**
  licence questions about others' data, those reasons and plans to open it stay in private records.
- **Name the work, not a campaign** ("habitat map", not "publish").
- **Write about another project's work as its maintainer would read it:** what we do with it,
  never a review of their licence or choices.
- **A scrub's public trace is neutral:** its commit, PR, issue, NEWS and `planning/` describe
  the change ("tighten descriptions"), never what was removed or why.
- **A scrub covers the surfaces you were editing; re-grep the others before merging.** The
  issue body is drafted at plan time and the code later, so scrubbing the tree and the PR
  body leaves the body untouched. `/gh-pr-merge` step 3b is the moment to grep it, then
  read it for the bare names a grep misses. It also refuses a branch whose diff adds a
  private repo's URL, `name#N` or, for the names on its bare list, the bare name to tracked
  files (`private_refs.sh`).
- **A leaked body is recreated, not edited: GitHub shows its edit history to anyone.** A fresh
  issue with no discussion is deleted (`gh issue delete`, admin) and refiled clean, the private
  side in a private-repo issue. Where the number must stay, edit it, then delete each older
  revision in the web UI (the "edited" menu); the API cannot. GraphQL `userContentEdits` lists
  the revisions. A leaked title stays in its `RenamedTitleEvent`, so only deleting the issue
  removes it. A private repo flipping public meets this for every body at once, before the flip.
- **A public repo's `CLAUDE.md` is contributor text, and it is still public.** Package-level
  setup, such as which env vars the connection helper reads and how live tests skip, stays.
  Our host topology does not: which machine runs what, cross-host ssh recipes, tunnel ports.
  Write those as a generic example, or keep them in machine-local memory. The
  conventions synced below the marker are generated, so fix a private reference in them
  at their source, never in place; soul's `check_public_render.sh` fails on one there.

This is the public-repo half of the rule that keeps project and client identifiers out of
public text. Both apply wherever the destination is public, whichever repo the session is
running in.

*29 lines of evidence for this rule are in `conventions/feature-workflow.md`.*


# LLM Behavioral Guidelines

<!-- Source: https://github.com/forrestchang/andrej-karpathy-skills/main/CLAUDE.md -->
<!-- Last synced: 2026-02-06 -->
<!-- These principles are hardcoded locally. We do not curl at deploy time. -->
<!-- Periodically check the source for meaningful updates. -->
<!-- Only the upstream guidelines live here. NGE's own operating rules, once sections 5-8 of this file, are in agent-operations.md. -->

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.


# pkgdown Publishing

What a pkgdown deploy puts on the public internet, and the two ways that has
already gone wrong.

## A pkgdown site publishes every root-level markdown file

`pkgdown:::package_mds()` renders **every** `.md` in the package root except a
hardcoded allowlist — `README`, `LICENSE`, `NEWS`, and two GitHub templates.
There is **no config option to exclude a file**.

So `CLAUDE.md` gets published. So would `INTERNAL.md`, `NOTES.md`, or a PWF
`task_plan.md` left at the root.

**Repo visibility does not protect you.** GitHub Pages serves publicly
regardless of whether the repo is private, and there is no private Pages mode
below Enterprise Cloud. A private repo with a pkgdown deploy has public docs.

Measured 2026-08-23: `CLAUDE.html` was live on six NGE sites. On `rfp` and `gq` —
both private repos, so their `CLAUDE.md` legitimately carried the internal-only
conventions — that put the SR&ED section on the public web: claim structure,
field code, fiscal year, and the consultant by name.

The visibility filter was working correctly the whole time. It rests on an
assumption pkgdown breaks: that a private repo's `CLAUDE.md` stays private.

Pages from a private repo's **branch root** goes further and publishes the repository itself.
With `main` `/` as the source and legacy Jekyll building it, the repository's files are served,
`CLAUDE.md`, `planning/`, `research/` and `comms/` among them. Serve a site from `/docs` or `gh-pages`, and
check a private repo's Pages source with `gh api repos/<owner>/<repo>/pages --jq .source`:
`gh-pages` at `/` is the built site, the default branch at `/` is the repository.

*4 lines of evidence for this rule are in `conventions/pkgdown-publishing.md`.*

### Remove it before the build, not after

There are three copies, not one:

| file | what it is |
|---|---|
| `CLAUDE.html` | the rendered page |
| `CLAUDE.md` | a **verbatim copy of the source**, served as-is |
| `search.json` | the full-text index, containing the text |

Deleting `docs/CLAUDE.html` after the build leaves the other two. It looks like a
fix and achieves nothing. Remove the file from the CI checkout **before**
`build_site()` runs:

```yaml
- name: Keep internal notes out of the published site
  run: rm -f CLAUDE.md
```

### Gate on a declared allowlist

Each repo states which extra root pages it *intends* to publish. Anything else
fails the build, so a new root markdown file cannot leak silently:

```yaml
- name: Fail if an unexpected page reached the site
  run: |
    allowed="404 authors index LICENSE LICENSE-text"   # + declared extras
    ...
```

Add to `allowed` only after deciding the page should be public. `link` publishes
`NOTICE` and `RUNBOOK` deliberately — it is a public repo and both are genuine
documentation. That is the decision the allowlist is meant to record.

Test the gate against **both** known answers before shipping it: it must exit
non-zero on a site that does contain the file, and zero on one that does not. A
guard that only ever returns one value is indistinguishable from a broken one.

## Deploy with `clean: true`

`JamesIves/github-pages-deploy-action` defaults matter here. With
`clean: false`, the action **never deletes** — every file ever deployed stays on
`gh-pages` forever, whether or not the source still produces it.

Two consequences, both observed:

- Removing a file from the repo does **not** unpublish it. Measured on `gq`:
  `task_plan.html`, `progress.html` and `findings.html` were still returning 200
  long after the PWF documents had been moved out of the root.
- A leak cannot be fixed by fixing the build. The stale copies need a separate
  explicit purge, which is a step people forget.

`clean: true` makes the deployed site equal to what the build produced, so
removing a file from source removes it from the web on the next deploy. That is
the property you want, and it makes the site auditable.

### Check before flipping it

`clean: true` deletes anything on `gh-pages` not present in `docs/`. Confirm
none of these exist first:

- **`CNAME`** — a custom domain file would be deleted and the domain would break.
  (NGE repos have none; the domain comes from the org site repo, and project
  sites inherit it as subpaths.)
- **`dev/`** — versioned docs from `development: mode: devel`, if the deploying
  build is not the dev one.
- **hand-added assets** not produced by the build. Favicons and web manifests
  under `pkgdown/favicon/` *are* produced by the build and are safe.

Use `clean-exclude` for anything that must survive.

```bash
gh api "repos/OWNER/REPO/contents?ref=gh-pages" --jq '.[] | "\(.type) \(.name)"'
```

## A local render writes `pkgdown/favicon/` into the source tree

In a repo with a logo and no committed `pkgdown/favicon/`, a local `build_home()` or
`build_site()` builds favicons into the source tree, whatever `destination` says. Commit them
once (`pkgdown::build_favicons()`), or delete the directory before any `git add`.

*3 lines of evidence for this rule are in `conventions/pkgdown-publishing.md`.*

## Removing something already published

1. **Stop generating it** — the pre-build removal above.
2. **Remove the deployed copy** — automatic once `clean: true` is in; otherwise
   an explicit purge.
3. **De-index** — a Search Console removal request per property, *after* the URL
   404s.

Do **not** add a `robots.txt` block first. Blocking crawl prevents crawlers from
seeing the 404, which keeps stale search entries alive longer than doing
nothing.

`gh-pages` history is not a problem the way normal git history is: on a private
repo the branch is not publicly browsable, and only the currently-served content
is public. Deleting the file genuinely ends the exposure — no history rewriting.

## pkgdown drops a footnote's body and keeps its marker

A pandoc footnote — `text[^k]` with a `[^k]: …` block — renders in an article as a
**superscript marker with no footnote section under it**. The marker is emitted
(`class="footnote-ref"`), the content is not, and nothing warns.

So the failure is silent and lands on exactly the material a footnote is for: the caveat, the
definition, the reconciliation. Measured 2026-09-06 in drift#66, where a footnote carrying the
reconciliation of two circulating hectare totals — the sentence that stops a reader treating them
as a disagreement — was absent from the published page while `rmarkdown::render()` of the same
source showed it fine.

- **Do not write footnotes in a pkgdown article.** Promote the content to a block quote, a
  parenthetical, or its own short paragraph. If it is worth a footnote it is usually worth being
  visible.
- **Check the rendered HTML, not the source.** The tell is a marker with nothing to jump to:

  ```bash
  grep -c 'footnote-ref' docs/articles/<name>.html     # markers emitted
  grep -c 'class="footnotes' docs/articles/<name>.html # section emitted — expect these to agree
  ```

Same family as the cross-reference gotcha already noted for vignettes (`\@ref(fig:…)` compiling
to a literal): bookdown output formats do not carry all of bookdown's machinery through pkgdown,
and each missing piece fails quietly in its own way. Verify anything structural — footnotes,
cross-references — against the built page the first time you use it. Numbered captions
are not on the site at all: `r-packages.md`, Vignettes, says why and what `as_is` costs.

## Tables in an article: a footnote goes through kableExtra on an HTML kable

Write a table that needs a note as `knitr::kable(x, format = "html", caption = ) |>
kableExtra::kable_styling(full_width = FALSE) |> kableExtra::footnote(general = , general_title = "")`,
with `kableExtra` in `Suggests`. A pandoc footnote is dropped (above), and a note long enough to
need one does not belong in the caption. Both pieces matter: `footnote()` on a bare `kable()`
numbers the caption twice ("Table 2: Table 3:") and writes `NA` into the table's `style`
attribute, and adding `kable_styling()` without `format = "html"` still doubles the caption.

*3 lines of evidence for this rule are in `conventions/pkgdown-publishing.md`.*


# Planning Conventions

How Claude manages structured planning for complex tasks using planning-with-files (PWF).

## When to Plan

Use PWF when a task has multiple phases, requires research, or involves more than ~5 tool calls. Triggers:
- User says "let's plan this", "plan mode", "use planning", or invokes `/planning-init`
- Complex issue work begins (multi-step, uncertain approach)
- Claude judges the task warrants structured tracking

Skip planning for single-file edits, quick fixes, or tasks with obvious next steps.

## The Workflow

1. **Explore first** — Enter plan mode (read-only). Read code, trace paths, understand the problem before proposing anything. When the work codifies a pattern that already exists in multiple places (reference implementations across repos), read **every** reference in full, not just the canonical one — variation across references surfaces patches before v0.1 instead of as churn later. Don't substitute Explore-agent summaries for direct reads; agents sometimes report existing files as absent.
2. **Plan to files** — Write the plan into 3 files in `planning/active/`:
   - `task_plan.md` — Phases with checkbox tasks
   - `findings.md` — Research, discoveries, technical analysis
   - `progress.md` — One entry per phase, with commit refs
3. **Plan-review with the Plan agent — concurrently, not as a gate** — Once `task_plan.md` is scaffolded, spawn the Plan subagent (`Agent({subagent_type: "Plan", prompt: "..."}`) and ask it to critically review the task_plan against the issue body + actual codebase. Categorize findings as Blocker / Gap / Ordering / Assumption / Scope / Acceptance. The agent reads files fresh — it catches what you miss when you've been thinking about the design too long.

   **Do not wait for it.** Spawn, then start the lowest-risk phase. Background agents have repeatedly returned late — in one case after the entire issue had shipped — so treating the review as a precondition stalls the work for as long as the agent takes (see `agent-operations.md` §2). Fold findings in whenever they land: pre-baseline they edit the plan; mid-implementation they become follow-up commits — unless the finding is a stored-data fork of the kind `agent-operations.md` §4 reserves for the user. If you genuinely cannot proceed without the result, wait for its report before the step that needs it.

   **On a plain park the review runs at the resume, beside Phase 1.** Keep it a review of the plan: read it against the issue, its comments and the code it names. One cheap probe (a grep, a listing) may settle a design fork; anything more becomes a checkbox in the phase that measures it.

   Verify before acting, in both directions. Findings have been confidently wrong (a "BLOCKER" disproved by a 30-second probe) and confidently right about things nobody suspected. Reproduce the claim first.

   **"Both directions" includes the reviewer's conclusions, not just its findings.**
   A review is wrong in the *alarming* direction loudly — a BLOCKER you probe and
   disprove costs one round-trip. It is wrong in the *reassuring* direction
   silently, because nothing prompts you to check a sentence telling you that you
   are finished. Treat *"this is now terminal / complete /
   definitional"* as a claim with an author, exactly like an issue asserting a
   question can only be answered by testing.

   **Spawn review agents UNNAMED.** A named spawn becomes a *teammate* that goes **idle** rather than completing, so its report never arrives on its own; pass `name` only for a collaborator you will keep messaging, and shut it down when done.

   **Get the findings into a file — but check who is doing the writing.** Message delivery can fail silently, by idle pings with no content or by routing to another session. From this side an idle ping is indistinguishable from an agent that had nothing to say, so the loss is invisible. A file (`planning/active/review-<N>.md`) survives routing, survives the agent exiting, and is greppable later. One path per **spawn**: a replacement gets its own, because the original may still deliver into the one it was given, and a missing file reads as a lost review only after the completion notification or the deadline in `agent-operations.md` §2, "Don't trust status".

   **The `Plan` and `Explore` agent types have no Write tool, so they cannot write that file.** Asked to, they return the review as reply text instead. So:

   - **Read-only agent** (`Plan`, `Explore`): ask for the findings **in the reply**, then write them to `planning/active/review-<N>.md` yourself. The file is still the deliverable; you are just the one creating it.
   - **Agent type that can write**: put the file-path instruction in the first prompt, not as a follow-up.

   **A reviewer asked to prove a guard fires will patch your working tree, and that races
   your own test runs.** "Restore the defect and watch it go red" is the right instruction
   (`code-check.md`), and a subagent given it edits the same files the parent is testing.
   From the parent's side the result is a test run that reports failures belonging to
   nobody's code — the reviewer's planted defect, caught mid-flight. Tell reviewers to work
   in a copy (`git worktree add --detach <tmp> <ref>` or `git clone`, never `cp -r` of a
   checkout whose `.git` is a file) and say so in the prompt; they honour it
   when asked. Then snapshot the files you care about and `cmp` them before **and after**
   every run whose result you intend to act on, so "the tree was intact for this
   measurement" is a fact rather than an assumption. Same hazard as a mid-flight edit in
   `agent-operations.md` §1, arriving from an agent instead of from you.

   **A copy protects the files, not where a script writes or the CPU.** A copied script
   still writes where its paths point (an absolute path from anywhere; a relative one or
   `here::here()` when it runs from the repo), so name each output variable to redirect and have the reviewer confirm the
   substitution matched before it runs. And time nothing while a reviewer is probing: start
   a benchmark after its completion notification, or tell it to read and not run code.

   **Review the fixes, not just the code.** The second pass is where the value concentrates, because a fix written under a wrong assumption reproduces the same defect. **Convergence is the signal to stop, not a fixed number of rounds.**

   Convergence is measured, not felt — a quiet round and an exhausted reviewer look
   identical, and a reviewer saying you have converged is a claim. End on a **mechanical
   enumeration of the candidate set showing nothing sits above its source of truth**
   (`code-check.md`, "A guard's scope, escape hatches, and remedies"), a mutation table for
   the guards a fix introduced. `/code-check` treats three rounds as the floor and keeps
   going while a round finds a defect inside the previous fix. In prose, where each round
   rewords the last fix, cut back to the verified claims and end on a claim-by-evidence list.

   Ask for the **mechanism**, not more instances, such as an invariant enforced by two lists happening to agree.

   The thing reviewers catch that self-probing does not is **interop**. Ask the consumer.

*43 lines of evidence for this rule are in `conventions/planning.md`.*

4. **Lock naming before the baseline** — If naming feedback surfaces during planning (legacy filename, inconsistency with an existing file family), fold the rename into the convention + task_plan BEFORE the baseline commit, not as a follow-up. Pre-baseline it's free; retrofitting after implementation cascades.
5. **Commit the plan** — After Plan-agent review + fixes. This is the baseline.
6. **Work in atomic commits** — Each commit bundles code changes WITH their checkbox flips; bookkeeping rides with a neighbour (Atomic Commits, below).
7. **Code check before commit** — Run `/code-check` on staged diffs before committing, or once over the branch with `/code-check branch` before the PR (`feature-workflow.md`, "When to Skip"). Per commit, don't mark a task done until its diff passes review. In branch mode each commit still carries its own checkbox flip (Atomic Commits, below), the Validation box for `/code-check` is the one that waits for the branch review, and its fixes land as follow-up commits.
8. **Archive when complete** — Move `planning/active/` to `planning/archive/` via `/planning-archive`. Write a README.md in the archive directory with a one-paragraph outcome summary and closing commit/PR ref — future sessions scan these to catch up fast. Where the work produced measurements, that README is also the evidence record; see below.

## The archive README is the measurement record

Debugging and benchmarking sessions are systematic investigation: a stated unknown, an
experiment, a number, a conclusion, and usually two or three informative dead ends. That
is SRED evidence, and it scatters — into PR bodies, issue comments, and log files whose
names encode a timestamp and nothing else. In six months the chain *we did not know X,
we measured Y, therefore Z* survives only in a chat transcript.

**The archive README is where that chain lives.** Not a separate run record: the PWF
triple already holds every part of it — the question in `task_plan.md`'s frame, the
method in `progress.md`, the numbers in `findings.md`, the dead ends in its "Errors
Encountered" table. A second document would restate all of it and be half-populated.
The README is the index over them.

So an archive README for work that produced measurements carries two more sections:

```markdown
## Measurement

<host-a> 0.0391 vs <host-b> 0.0872 min/1k segments — hosts are 2.23x apart.
Moved the provincial estimate 5.0 h -> 4.3 h and changed how work packs across machines.

## Evidence

`data-raw/logs/study_area_run/20260831_19*` — four spins, one defect each.
```

Three rules on those sections:

- **Numbers carry units, and say what changed because of them.** A measurement nobody
  acted on is still worth recording if it turned an assumption into a number — say that
  too. "Confirmed the expected" is a real outcome.
- **Cite a prefix or glob, never a file list.** A list rots the moment a run is re-run;
  a prefix survives. This is why campaign subdirectories exist (`newgraph.md`, "Which
  logs to commit").
- **Keep the wrong turns.** A diagnosis made, retracted on a bad inference, then
  confirmed by measurement *is* the evidence of systematic investigation. Sanitising it
  into a tidy conclusion destroys exactly what makes the record worth keeping.

**The case this does not cover.** Measurement that predates an issue has no PWF to
attach to — `/planning-init` takes an issue number, and exploratory runs often *produce*
the issues rather than follow them. That measurement belongs in the issue or PR it
spawned, with the log directory's own README as the index. Do not build a third system
to close this gap. The *finding* it settles goes where every settled finding goes —
`research/`, next section — which is not a third record of the run but the one place its
verdict is kept current.

## `research/` — what is known, outliving the issue that found it

Three homes, one job each: **the PWF archive is the story, committed logs are the
measurements, `research/` is the durable verdict**.
A research file holds what is now *known*: a
settled method, a measured fact about an external system, a search that established an
absence — so that someone picking the work up months later does not re-derive it.
`planning/archive/<issue>/` holds what was *done*, in order, for one issue, and is rarely
opened by anyone who never saw that issue. The research file is the one they will look for.

What does **not** go there: a work log; a run record (Run / Hardware / Software /
Configuration blocks — that is the archive README's `Measurement` and `Evidence`, above);
the raw numbers (committed logs). A living document revised as knowledge moves is the shape
that moves the state of knowledge; a dated run record duplicates the archive.

*8 lines of evidence for this rule are in `conventions/planning.md`.*

### One topic file, revised in place — git is the version record

`research/<topic>.md`, noun-first, **no date in the filename**. A finding revises the statement
it changes and deletes what it supersedes ("until #N, X" only where a reader needs it), adding
no dated sibling and no section per issue. soul's `research_check.sh` flags a file grown into a log
or gone stale; `/backlog-sweep` proposes the fix.
`git log --follow research/<topic>.md` is the dated history, the archive README it cites
is the *why*, and the logs are the numbers — everything an R&D claim needs, with no second
copy of any of it.

Existing dated files — `20260711_…`, `…_2026_05_25.md` — are **not renamed**. They are
cited by path from `CLAUDE.md` files and from other conventions (`bookdown.md`,
`agent-operations.md` §3), and a rename breaks the citation the way it breaks log evidence
(`newgraph.md`, "Which logs to commit"). Convergence is forward-only, and the README says
when.

### The header is the provenance, in prose

No research file in any repo carries YAML frontmatter and nothing consumes it, so
provenance is one line under the H1. floodplains' is the shape to adapt — it already carries
the date and the issues, and names its log prefix in the body:

```markdown
**Date opened:** 2026-07-11 · **Issue:** #8 · **drift:** 0.6.0 (`dft_stac_fetch(tile_size=)`,
drift#36) · **Status:** OPEN — design set, runs pending.
```

Three things the line must carry — `**Verified:** <date> · **Issues:** … · **Produced by:** …`
is the minimal form:

- **When it was last true.** The file's date, and a section-level date wherever one
  section is re-verified alone. A research file whose numbers cannot be re-derived ages
  into folklore, and one that states a scope or a quantity drifts silently when the code
  moves (`agent-operations.md` §3, "Documents
  that share an ancestor corroborate nothing"). When code changes a behaviour a research
  file describes, grep `research/` for the sentence; a rebuild or a data-release bump needs the same grep, for the old values. One header date over a whole file overstates what was re-read: date each section or measurement, and a claim about a live source carries its read date. Merging prose drops the qualifier its heading carried, so test each unqualified sentence's figure against every referent now in scope. Files written before 2026-09-06 gain
  the line when next revised.
- **What produced it.** The script path or log prefix for a measurement; the source list or
  reference-manager collection for a literature review. Never a number without its producer.
- **Which issues it came from and which it spawned.** The issue body links the research
  file (`feature-workflow.md`, "Issue bodies get edited, not appended"); the research file
  names its issues; and an archive README whose `Measurement` was distilled into a research
  file links it. Both ways, every time — one direction leaves the other end unfindable.

### The directory carries a README

An index: one row per file, what it covers — rfp's is the model. Where other repos hold
related work, a "Related work" list of links. Where two naming patterns coexist, the
cutover line in the form `newgraph.md` uses for logs:

```markdown
Naming: `<topic>.md`, revised in place, from 2026-09-06.
Files dated before that carry a `yyyymmdd_` prefix; they are not being renamed.
```

The README is the index. `CLAUDE.md` links the README once and cites an individual file
only where a rule depends on it.

### R packages and public repos

`research/` is top-level and excluded from the tarball: `^research$` in `.Rbuildignore`
(`code-check-r.md`, "`R CMD build` ships every top-level directory not in
`.Rbuildignore`"). Not `inst/notes/` or `inst/research/`, which ship inside the installed
package; the packages carrying those (2026-09-06) migrate by issue, forward-only. In a package, `research/` is also where durable reference notes go, because
`docs/` belongs to pkgdown and `inst/` ships. And a public tool repo's `research/` is
public: report findings from internal work aggregated, never by the names of who it was for.

## Atomic Commits (Critical)

A commit that completes a planned task carries its code and its checkbox flip in `task_plan.md`,
so `git log -- planning/` tells the full story. Bookkeeping rides with a neighbour: a box ticked
with no code goes in the next code commit or the archive, a review round's file in the commit
fixing its findings (after a clean round, the next commit). Only the baseline, the archive,
`/compact-prep`'s session entry and `/planning-update` commit alone. `progress.md` gets one entry
per phase.

## File Formats

### task_plan.md

Phases with checkboxes. This is the core tracking file.

```markdown
# Task: <issue title> (#<N>)

<issue body — Problem section if present, otherwise first paragraph>

## Phase 1: [Name]
- [ ] Task description
- [ ] Another task

## Phase 2: [Name]
- [ ] Task description
```

Mark tasks done as they're completed: `- [x] Task description`

### findings.md

Append-only research log. Discoveries, technical analysis, things learned.

```markdown
# Findings

## [Topic]
[What was found, with source/date]

## Errors Encountered

| Error | Resolution |
|-------|------------|
```

### progress.md

One entry per phase, with commit references.

```markdown
# Progress

## Phase N, YYYY-MM-DD
- Completed: [items]
- Commits: [refs]
- Next: [items]
```

<!-- The Reboot Test and the error ledger below are adapted from -->
<!-- OthmanAdi/planning-with-files (MIT). Soul does not install or invoke that -->
<!-- plugin — the useful parts are carried here as text. Adapted 2026-08-26. -->
<!-- Same precedent as the attribution header in karpathy.md. -->

## The Reboot Test

The planning files exist so the work survives an interruption. Whether they
actually do is checkable: at any point mid-task, these five questions must be
answerable from the files alone, without the conversation.

| Question | Answer source |
|----------|---------------|
| Where am I? | Current phase in `task_plan.md` |
| Where am I going? | Remaining phases in `task_plan.md` |
| What's the goal? | The `# Task: <title> (#N)` frame and problem statement at the top of `task_plan.md` |
| What have I learned? | `findings.md` |
| What have I done? | `progress.md` |

If an answer lives only in the session, **write it down and commit it**. Written
is not sufficient: an uncommitted `findings.md` does not move between machines,
and a repo whose `planning/` is gitignored accepts `git add planning/` with exit
0 while tracking nothing — see Directory Structure below.

This is the operational check for the rule that every interruption should be a
resume point: a session death, sleep, or machine swap should cost a re-run at
most, never lost context. That rule states the goal; this tests it.

Run it before any long wait, before compaction, and before switching machines —
the moments that take a session without warning. `/compact-prep` and
`/planning-update` are where it gets run; this section is what it asks.

## Directory Structure

```
planning/
  active/          <- Current work (3 PWF files)
  archive/         <- Completed issues
    YYYY-MM-issue-N-slug/
```

If `planning/` doesn't exist in the repo, run `/planning-init` first.

**`planning/active/` must be tracked, not gitignored.** The atomic-commit rule
above requires each commit to carry its own checkbox flip in `task_plan.md`; an
ignored `active/` drops it silently, so `git log -- planning/` shows archives
appearing fully-formed with no history behind them. In-flight PWF also stops
surviving a move between machines.

The failure is quiet in both directions. `git add planning/` reports nothing and
exits 0 on an ignored path, and files tracked *before* the rule existed keep
being tracked — including through a `git mv` into the ignored directory. So a
repo can look like it is working right up until the first genuinely new PWF file,
which simply never appears in a commit.

Check rather than assume:

```bash
git check-ignore -v planning/active/task_plan.md   # expect no output
```

*3 lines of evidence for this rule are in `conventions/planning.md`.*

## When Something Keeps Failing

Before a second attempt, name the failure class. A **deterministic** failure
returns the same result to the same inputs, so re-running unchanged only spends a
turn — change the inputs or change the approach. A **transient** failure
(network, a provider read, a rate limit, a resource still settling) is the case
where a re-run *is* the attempt: `code-check-infra.md` prescribes exactly that for a
tofu plan that falsely reports a resource deleted. The rule is not "never retry";
it is never retry unchanged while expecting a different answer.

Escalate rather than iterate once the approach itself is in question. Report what
was tried and the exact error, and hand over the commands to run — the user is
assumed to be away, so a question answerable from a phone beats a retry loop they
cannot see. Escalating is not stopping: commit the current state, then move to
the lowest-risk independent part of the plan while the question is outstanding.

Two classes escalate immediately rather than after retries, because further
attempts make them worse:

- **A clamped session.** Once a live credential has been read, later
  system-mutating commands are refused regardless of route — seven consecutive
  refusals across unrelated routes is the documented case (`newgraph.md`,
  "Reading a secret clamps the rest of the session"). Trying more phrasings is
  the failure mode, not the remedy, and `/permissions` does not clear it.
- **Rate limits.** Retrying extends the block (`ci-monitoring.md`).

### Log the errors that cost a retry

An error that took more than one attempt to get past goes in `findings.md`, so
one task does not hit the same wall twice:

```markdown
## Errors Encountered

| Error | Resolution |
|-------|------------|
| `fatal: Unimplemented pathspec magic '_'` | Long-form `:(exclude)path` |
```

That row is also what graduation looks like: it began as one task's blocker and
now lives in `code-check-shell.md` as a general rule about pathspec magic. Most rows
never make that trip and should not — the ledger's job is to stop one task
repeating itself.

When a failure does generalize, it graduates to the convention that owns its
class: the `code-check*.md` family for a bug class in a diff — `code-check.md` for a
mechanism, `-shell`, `-r`, `-python`, `-spatial` or `-infra` for a tool quirk — `ci-monitoring.md` for CI
behaviour, the domain convention otherwise.

## Skills

| Skill | When to use |
|-------|-------------|
| `/planning-init` | First time in a repo — creates directory structure |
| `/planning-update` | Mid-session — sync checkboxes and progress |
| `/planning-archive` | Issue complete — archive and create fresh active/ |

# Provenance
How an output says what made it and what came out, and how a rebuild is judged against it.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/provenance.md`; read it before writing or reviewing code in its area.*

### One receipt per output, in one shape: output, recipe, result, context
Once the receipt writer for its language ships (rule 4), write one `receipt.json` per output, replacing a `manifest.json` or `provenance.json` when the writer is next touched; until then, write the repo's current format and map its names (rule 10).

### Keep what changes on every rebuild out of the output's bytes
Write time, host and run id beside an output, never inside it, and pin what a format would stamp (GeoPackage `last_change`, layer order), so one recipe writes the same bytes: in new outputs, and in a writer when it is next touched.

### A recipe identity and a result identity; the machine is context
Hash code, config, seed and each input's **recipe** identity into one recipe hash (a receipt's `recipe_id`); never fold an input's result into it, and never let the host or toolchain into either identity, nor the host into a record that is published.

### crate holds the contract; each language implements it once against its test vectors
Write receipts through crate's contract (schema, RFC 8785 `recipe_id`, table fingerprint, test vectors): R packages call `crt_receipt_write()`, Python `stacs.receipt`, and any other writer passes the same vectors.

### Compare two records to one of three verdicts, and name the side that differed
Compare a rebuild with its reference copy and report `identical` (same recipe, same result), `equivalent` (same recipe, result within the declared tolerance) or `different` (another recipe, or past the tolerance), naming which of recipe or result differed and where.

### Declare tolerances per output, beside the code that writes it
State each output's tolerance where its writer lives: exact for a table of counts, a rounding for a floating sum, a declared spread or an invariant ("the same pick and region") for a model fitted with random draws.

### A published output keeps its result and record as the reference copy
Keep what is published, its bytes and its record, as the reference copy in the bucket; anything not published is rebuilt from its recipe and compared to that copy, never assumed equal.

### Read a record to report a difference; refuse only on integrity or same-operation parity
Read a provenance record to **report** what differs; refuse on one only when bytes received differ from what the sender listed, two parties in one operation must hold the same bytes now, or the record is older than its input.

### A per-field register says what a difference in each field does
Keep a register, one row per record field, saying whether a difference refuses, warns or is recorded, make it the comparison's input rather than a description of it, and test it with two records that differ in one field each.

### Map existing names to the shared keys and to STAC's; converge forward-only
Map each existing field name to its key in the receipt and, on a catalogue, to STAC's own (`file:checksum`, `file:size`, `processing:software`, `processing:datetime`), and rename only when the writer moves to a receipt (rule 1).

# Python Conventions
How New Graph Environment repos declare and run Python, the sibling of `r-packages.md`.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/python.md`; read it before writing or reviewing code in its area.*

### Declare dependencies in `pyproject.toml` and commit `uv.lock`
A repo whose Python is a package, or whose scripts import a shared module of the repo's own, declares its dependencies in `pyproject.toml`, commits the `uv.lock` that `uv lock` writes, runs through `uv run`, and adds no `environment.yml`.

### A loose script carries its dependencies inline
A standalone script that imports no module of the repo's own declares its third-party imports in PEP 723 inline metadata and runs with `uv run --script`; one that imports only the standard library needs none.

### Two exceptions, each named in the repo's `CLAUDE.md`
Conda stays where a conda-forge binary that has no wheel is load-bearing, and PyQGIS scripts declare nothing, because QGIS's own interpreter runs them.

### Never `conda run -n` an environment the repo does not declare
A script that runs `conda run -n <env>` against an environment declared in no file of its own repo cannot run from a fresh clone, so declare the dependencies here instead.


# R Package Development Conventions

Standards for R package development across New Graph Environment repositories.
Based on [R Packages (2e)](https://r-pkgs.org/) by Hadley Wickham and Jenny Bryan.

**Reference packages:** When starting a new package, study these existing
packages for patterns: `flooded`, `gq`. They demonstrate the conventions below
in practice (DESCRIPTION fields, NEWS.md style, pkgdown setup, test structure,
hex sticker, etc.). README layout is `readme.md`, with `link` as its worked example.

## Style

- tidyverse style guide: snake_case, pipe operators (`|>` or `%>%`)
- Match existing patterns in each codebase
- Use `pak` for package installation (not `install.packages`)
- Prefer `fs::` helpers over base R for filesystem path operations in build
  scripts and scaffolds: `fs::dir_create()` (creates parents by default, no
  `recursive`/`showWarnings` fiddliness), `fs::path()`, `fs::file_delete()`,
  `fs::file_exists()`, `fs::path_file()`. Avoids cross-platform separator
  issues and silent no-ops on empty paths.
- Prefix column name vectors with `cols_` for discoverability in the
  environment pane: `cols_all`, `cols_carry`, `cols_split`, `cols_writable`.
  Same principle for other grouped vectors (`params_`, `tbl_`, etc.)
- For SQL DDL+INSERT pairs that share a schema, use a single named
  vector as the source of truth. Both `CREATE TABLE` and
  `INSERT (cols) SELECT cols` derive their column lists from the same
  `cols_*` vector. Avoids drift between table shape and write
  projection — when columns change, you edit one place. Example:
  ```r
  cols_streams <- c(
    id_segment           = "integer NOT NULL",
    watershed_group_code = "varchar(4) NOT NULL",
    geom                 = "geometry(MultiLineStringZM, 3005)"
    # …
  )
  # CREATE TABLE consumes both names + types
  ddl_body <- paste(names(cols_streams), unname(cols_streams), sep = " ",
                    collapse = ", ")
  # INSERT consumes names only
  proj <- paste(names(cols_streams), collapse = ", ")
  ```

## Package Structure

Follow R Packages (2e) conventions:
- `R/` for functions, `tests/testthat/` for tests, `man/` for docs
- `DESCRIPTION` with proper fields (Title, Description, Authors@R)
- `NAMESPACE` managed by roxygen2 (`#' @export`, `#' @import`, `#' @importFrom`)
- Never edit `NAMESPACE` or `man/` by hand

## One Function, One File

Each exported function gets its own R file and its own test file:
- `R/fl_mask.R` → `tests/testthat/test-fl_mask.R`
- Commit the function and its tests together
- Use `Fixes #N` in the commit message to close the corresponding issue

## GitHub Issues and SRED Tracking

### Issue-per-function workflow

File a GitHub issue for each function before building it. This creates a
traceable record of what was planned, built, and verified.

### Branching for SRED

For new packages or major features, work on a branch and merge via PR:

```
main ← scaffold-branch (PR body carries the R&D tracking cross-reference)
```

This gives one PR that contains all commits — a single SRED cross-reference
covers the entire body of work. Individual commits within the branch close
their respective function issues with `Fixes #N`.

### Closing issues

Close function issues via commit messages — see Closing Issues in newgraph conventions.

## Testing

- Use testthat 3e (`Config/testthat/edition: 3` in DESCRIPTION)
- Run `devtools::test()` before committing
- Test files mirror source: `R/utils.R` -> `tests/testthat/test-utils.R`
- Test for edge cases and potential failures, not just happy paths
- Tests must pass before closing the function's issue
- Always grep for errors in the same command as the test run to avoid
  running twice:
  ```bash
  Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5
  ```
  For error context: `grep -E "(ERROR:|FAIL )" -A 10 | head -25`

### Common pitfalls

- **`cli::cli_alert_warning()` is not `warning()`.** It's visual only —
  callers can't catch it with `withCallingHandlers(warning = ...)` and
  testthat's `expect_warning()` won't fire. When a function offers a
  `warn` mode that callers may want to react to programmatically, use
  `warning()`. Reserve `cli_alert_warning()` for FYI messages with no
  programmatic contract.

- **`expect_match(x, ..., all = FALSE)` passes silently on `character(0)`.**
  If the input is empty (e.g. no warnings fired), the assertion succeeds
  vacuously and defeats the test. Always pair with
  `expect_gt(length(x), 0)` first when input may be empty.

- **`skip_on_cran()` does not skip on GitHub Actions.** It skips when
  `NOT_CRAN` is unset — and `devtools`, `usethis`'s check workflow and
  `r-lib/actions` all set `NOT_CRAN=true`, precisely so your tests *do* run in
  CI. So a network test guarded only by `skip_on_cran()` runs on every push,
  and any upstream hiccup reddens the build for a reason unrelated to the
  change under review.
  - Use **`skip_on_ci()`** for a test that is meant for a human's machine — a
    live canary against a third-party service, something slow, anything whose
    failure needs a person to interpret it.
  - `skip_if_offline()` is not a substitute: it tests whether the network is
    reachable, not whether the *service* is behaving, and it calls
    `skip_if_not_installed("curl")`, so add `curl` to Suggests or the guard
    itself is what breaks.
  - Read the guard, not the comment above it.

- **`testthat::test_file()` does NOT set `NOT_CRAN`, so re-running one file to
  diagnose a failure can execute none of it.** The mirror of the rule above, and
  the more dangerous direction: `devtools::test()` sets `NOT_CRAN=true`, so a
  `skip_on_cran()`-guarded test runs there and fails; re-running that same file
  with `testthat::test_file()` to investigate reports `SKIP` and looks like
  exoneration.

  ```
  devtools::test()                 -> [ FAIL 1 | PASS 4495 ]
  testthat::test_file("that.R")    -> [ FAIL 0 | SKIP 6 ]   Reason: On CRAN
  NOT_CRAN=true testthat::test_file("that.R") -> [ FAIL 0 | PASS 259 ]
  ```

  Only the third line is evidence. Prefix `NOT_CRAN=true` on any single-file re-run, or
  read the SKIP count rather than the FAIL count.

*4 lines of evidence for this rule are in `conventions/r-packages.md`.*

- **`local_mocked_bindings(.package = )` needs testthat >= 3.2.0.** A package
  pinned at `testthat (>= 3.0.0)` errors rather than skipping on an older
  install. Bump the pin when you first mock another package's binding.

## Examples and Vignettes

### Runnable examples on every exported function

Examples are how users discover what a function does. They must:
- **Actually run** — no `\dontrun{}` unless external resources are required
- **Use bundled test data** via `system.file()` so they work for anyone
- **Show why the function is useful** — not just that it runs, but what it
  produces and why you'd use it
- **Use qualified names** for non-exported dependencies (`terra::rast()`,
  `sf::st_read()`) since examples run in the user's environment

### Vignettes

At least one vignette showing the full pipeline on real data:
- Demonstrates the package solving an actual problem end-to-end
- Uses bundled test data (committed to `inst/testdata/`)
- Hosted on pkgdown so users can read it without installing

What a vignette says, and in what order, is `writing.md`.

**Output format:** Use `bookdown::html_vignette2`, with `bookdown` in Suggests and
`fig.cap` / `caption =` on chunks. It numbers captions in the
installed vignette (R CMD check, `rmarkdown::render()`), **not on the pkgdown site**, which
renders articles through its own `html_document` and prints them unnumbered.
`pkgdown: as_is: true` restores site numbering but drops every htmlwidget's scripts (DT,
leaflet, mapgl, plotly), so an article with a widget does not use it.

**Gotcha: `Table \@ref(tab:foo)` and `Figure \@ref(fig:foo)` compile to a literal `\@ref(...)`
on the site.** Write prose that holds either way ("the table below") and let the captions speak. For real
cross-refs use `bookdown::html_document2` and accept that it is no longer a true package vignette.

**Vignettes that need external resources (DB, API, STAC):** Do NOT use
the `.Rmd.orig` pre-knit pattern: knitr evaluates the chunks during
pre-knit and emits `![](path)` markdown that bookdown can't number in the installed vignette.

Instead, separate data generation from presentation:
1. `data-raw/vignette_data.R` — runs the queries, saves results as `.rds`
   to `inst/testdata/` (or `inst/vignette-data/`)
2. Vignette loads `.rds` files, all chunks run live during pkgdown build
3. A comment in the vignette's setup chunk names the script: `# data from data-raw/script.R`
4. bookdown controls all chunks, so the installed vignette's captions number

Then keep the vignette and its bundle true as both move:

1. **Run the code the vignette shows.** The `data-raw/` script runs each `eval = FALSE`
   recipe as written and refuses to bundle unless it returns the bundled values.
2. **A recipe readers copy works on a fresh machine:** it installs what it loads
   (`code-check-r.md`, "duckdb in R: the query that autoloads `icu`…").
3. **Check every number the prose quotes** with a `stopifnot()` in the chunk that computes
   it, so the build fails when the data no longer supports the sentence.
4. **Prove a refactor did not move the numbers:** render before and after, strip the HTML
   to text, and diff, then compare `alt`, `title`, `aria-label`, `id` and `href` as well: a
   text diff is blind to attributes. Only the prose you meant to change differs.
5. **The bundle carries provenance**, the commit and date it was built at, which the
   vignette prints. A regeneration forced by a script change asserts every other element
   `identical()` to the old bundle; rebuild where it was built when values pass through BLAS.
6. **Install the branch before building an article whose bundle changed.** pkgdown renders
   articles against the installed package, so `system.file("vignette-data", …)` reads the
   installed copy's bundle, while `rmarkdown::render()` after `pkgload::load_all()` reads
   the source tree's: the same article can pass one way and fail the other.

*14 lines of evidence for this rule are in `conventions/r-packages.md`.*

### Test data

- Created via a script in `data-raw/` that documents exactly how the data
  was produced (database queries, spatial crops, etc.)
- Committed to `inst/testdata/` — small enough to ship with the package
- Used by tests, examples, and vignettes — one dataset, three purposes

## Documentation

- roxygen2 for all exported functions
- `@import` or `@importFrom` in the package-level doc (`R/<pkg>-package.R`)
  to populate NAMESPACE — don't rely on `::` everywhere in function bodies
- pkgdown site for public packages with `_pkgdown.yml` (bootstrap 5)

## lintr

Run `lintr::lint_package()` before committing R package code. Fix all warnings — every lint should be worth fixing.

Where the package already carries a standing count, its total cannot say whether the branch
added a lint: compare per file, linter class and source line, in a `git worktree` of `origin/main` and on
the branch, then diff the two. Never stash for the baseline (`code-check-shell.md`, "A destructive
setup and its undo must not share one timeout-able command"), and lint against a scratch install, not a reinstall over the shared library, before trusting a lint
on a name the branch added (`code-check-r.md`, "`lintr` also resolves against the installed
package, not the source tree").

```r
as.data.frame(lintr::lint_package()) |>
  dplyr::count(filename, linter, line) |>   # `line` is the source text, so it survives renumbering
  readr::write_csv("<side>.csv")   # once per side, then diff the two files
```

*4 lines of evidence for this rule are in `conventions/r-packages.md`.*

### Recommended .lintr config

```r
linters: linters_with_defaults(
    line_length_linter(120),
    object_name_linter(styles = c("snake_case", "dotted.case")),
    commented_code_linter = NULL
  )
exclusions: list(
    "renv"
  )
```

- 120 char line length (default 80 is too strict for data pipelines)
- Allow dotted.case (common in base R and legacy code)
- Suppress commented code lints (exploratory R scripts often have commented alternatives)
- Exclude renv directory entirely: an **unnamed** entry excludes a file or directory whole.
  A **named** entry's value must be line numbers or `Inf`, never a string: lintr's
  `validate_named_exclusion()` aborts `lint_package()` in `read_settings()`, before any file is
  read, so a `.lintr` carrying `"renv" = list(linters = "all")` lints nothing at all (lintr
  3.3.0.1, measured 2026-11-01; the snippet matched no documented form at any version). The named form is
  for excluding particular linters from particular files:

  ```r
  exclusions: list(
      "renv",
      "R/legacy.R" = list(pipe_consistency_linter = Inf)
    )
  ```

## Dependencies

- Minimize Imports — use `Suggests` for packages only needed in tests/vignettes
- Pin versions only when breaking changes are known
- Prefer packages already in the tidyverse ecosystem

## Releasing

1. Update `NEWS.md` — keep it concise:
   - First release: one line (e.g., "Initial release. Brief description.")
   - Later releases: describe what changed and why, not function-by-function.
     Link to the pkgdown reference page for details — don't duplicate it.
   - Don't list every function; the pkgdown reference page is the single
     source of truth for what's in the package.
2. **Leave the version to the merge:** add the bullet under the development heading, change no
   version, and put `Bump: major|minor|patch|none` on its own line in the PR body; `/gh-pr-merge`
   releases (the first: `first-release=0.1.0`).
3. With no merge: commit "Release vX.Y.Z", then `git tag vX.Y.Z && git push && git push --tags`.

## Repository Setup

### Scaffold checklist

- Right after `gh repo create`, the repo's `ecosystem.yml` row, with a tagline, in its own soul PR with soul's README re-rendered (`uv run --script scripts/ecosystem/ecosystem_registry.py render --readme README.md`), merged within 7 days, when the daily registry check starts failing a repo with no row
- `usethis::create_package(".")`
- `usethis::use_mit_license("New Graph Environment Ltd.")`; `Authors@R` as in `/citation-cff`
- `usethis::use_testthat(edition = 3)`, with one real test: git keeps no empty `tests/testthat/`, and testthat aborts on one with `No test files found.`
- `NEWS.md` opens `# <pkg> 0.0.0.9000 (development version)`: R never reads entries under a version-less heading, and `R CMD check` notes `No news entries found` until a release sits below it
- `usethis::use_pkgdown()`, then the site URL in `_pkgdown.yml`'s `url:` and in DESCRIPTION's `URL` beside the repo (`URL: https://github.com/OWNER/PKG, https://owner.github.io/PKG/`): `pkgdown::check_pkgdown()` aborts without either
- `usethis::use_directory("dev")` — reproducible setup script
- `usethis::use_directory("data-raw")` — data generation scripts
- Hex sticker: copy soul's `templates/make_hexsticker.R` to `data-raw/` (a repo named `stac_<type>_bc` gets the catalogue layout, `stac` / icon / `<type> bc`, which `Rscript data-raw/make_hexsticker.R <type>` also draws)
- CI: copy soul's `templates/R-CMD-check.yaml` and `templates/pkgdown.yaml` (callers of `NewGraphEnvironment/flows`) to `.github/workflows/`
- Set GitHub Pages to serve from `gh-pages` branch
- Bound for public: `/claude-md-init --pre-public` first

### dev/dev.R

Keep a `dev/dev.R` file that documents every setup step. Not idempotent —
run interactively. This is the reproducible recipe for the package scaffold.

## README

What a README says, in what order, and what stays out of it is `readme.md`, which loads
wherever this file does.

## LLM Workflow

When an LLM assistant modifies R package code:
1. Run `lintr::lint_package()` — fix issues before committing
2. Run `devtools::test()` with error grep — ensure tests pass in one call:
   ```bash
   Rscript -e 'devtools::test()' 2>&1 | grep -E "(FAIL|ERROR|PASS)" | tail -5
   ```
3. Run `devtools::document()` and grep for results:
   ```bash
   Rscript -e 'devtools::document()' 2>&1 | grep -E "(Writing|Updating|warning)" | tail -10
   ```
4. If the repo has a `_pkgdown.yml`, run `Rscript -e 'pkgdown::check_pkgdown()'`
   after adding or removing an export. A new export missing from the reference
   index is an **error**, not a note, so it reddens the pkgdown workflow after
   the PR is already open — the check costs a second locally and saves the round
   trip. (Adding to the index is usually right; `@keywords internal` is the
   alternative it names.)
5. Check `devtools::check()` passes for releases — capture results in one call:
   ```bash
   Rscript -e 'devtools::check()' 2>&1 | grep -E "(ERROR|WARNING|NOTE|errors|warnings|notes)" | tail -10
   ```

# Writing a README
A README tells a stranger what a package is, why it is worth their time, and how to try it, in that order and in the fewest words that stay true.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/readme.md`; read it before writing or reviewing code in its area.*

### Open with what the package is and why it is valuable, not with a list of features
Open with one to three sentences on what the package is, what data it works on, and why that is valuable, naming the conservation or restoration decision it informs where there is one.

### Write the tagline, the description field, the GitHub About and the opening together
Change the README tagline, the DESCRIPTION `Title` (or pyproject `description`) and the GitHub About text together so they say the same thing, and keep the `Description` field and the README opening in step.

### Show a little code and its real output, a figure of real output, or both
Show the package working instead of listing what it can do: a figure of real output where it is spatial or visual, a short example with its real printed output, or both.

### Describe nothing that is not fully built
Leave out every capability that has not shipped, including partly built ones and those framed as a target, a next iteration or a roadmap; add each one when it ships.

### Check each claim against the code path a run takes
Before publishing a README sentence, find the code path a real run takes for it, and check that each "every", "each", "both" or plural holds for every member of its set.

### Sections run in a fixed order
Order a README as: name, hex sticker, a lifecycle badge while unstable, and tagline; the opening; the figure; Installation; the example; Learn more; Ecosystem; Data and methods it builds on; Citation, License and NOTICE.

### State development status with a lifecycle badge, not a warning in the prose
Mark an unstable installable package with a lifecycle badge under the title, and after the install command say that functions change between releases, link NEWS, and show how to pin one.

### A README figure of output is made by committed code
Make every README figure of the package's output from a committed script that runs on real data, check it at its published width, give it alt text and a short caption saying what it shows, and style a map through gq.

### Leave out what another file already keeps
Leave out roadmaps, changelogs, function tables, version strings in prose, counts of published things, and internal hosts or private repos, because each is kept elsewhere and goes stale in a README.

# Writing for the Reader
Anything an outside reader sees answers their questions in their order and carries nothing that served only its authors.

*Index only: each rule's heading and first sentence. The full text is soul's `conventions/writing.md`; read it before writing or reviewing code in its area.*

### Headings are the reader's questions, in the order they ask them
Make each heading a question the reader brings, in their order, within any sections a report template fixes; in a data product's article, limits and validation go last.

### Open with the answer
State the finding, with its numbers, in a sentence or two before any method, so a reader who stops there has the right answer.

### Orient the reader in one sentence per place
Place each site by the river it joins and the nearest town with a compass direction, checked against the Freshwater Atlas, on regional maps with keymaps.

### Write each article to stand alone
Describe each method, bar and comparison on its own terms, never by a sibling article, and carry the sentence the reader needs rather than the sibling's figure or paragraph.

### A number says what it is of, in the sentence that carries it
Write a difference of two shares in percentage points, and a transformed value as what it means.

### Each section, bullet and caption reads alone
Restate in a few words what a passage depends on, since a reader arrives from a link.

### Define a term in its own place, before it is used
Give a term the article depends on its own short section before its first use, with its rule, why it exists, and how many cases fall each way.

### Prefer a plain phrase to a term
Name a quantity by what it does for the reader ("the score; lower is better"), and keep a term only if the article reuses it, giving it its own place.

### Species common names in lower case
Write chinook salmon, coho and steelhead in lower case in prose and captions: it is our house style.

### Choose the form that lands with the reader
Pick a sentence, table, figure or map by which tells the reader the story fastest, judged by its effect on the reader, not a preference for prose.

### A sentence beside a table says what it shows, never what it holds
Say the pattern beside a figure or table and leave its values to it: a restated value is read twice, and one the table lacks has no source on the page.

### A caption names every mark the figure draws
When a figure gains a mark, its caption gains a phrase, or the new mark reads as one the caption already names.

### Define, read and cite every statistic you name
At the table that carries a statistic, say what it compares, how to read its values and its source, with a published rating scale where one exists.

### Cut what serves the authors
Remove what the authors needed and the reader does not: parity with superseded products, paths to internal research, and how a decision was reached.

### State a weakness as what the product does, not what the reader should do
Describe each weakness in one sentence about what the product does, with no advice on working around it beyond the product's own rule.

### State each claim by the code's definition
Describe a set the code defines by that definition, never by its best-known member or a proxy, or the sentence and its guard cover the proxy, not the set.

### State the version a claim holds from, and link code at its tag
State the version a claim about software holds from ("since link 0.81.0") and the build a result came from, and link code at a release tag, not `main`.

### Check that each guard covers the set its sentence names
Guard each claim over the whole set its sentence names, at the precision written, and re-read the guard whenever the sentence moves or is reworded.

### When explaining a decision, list every check and the way it points
Count the checks from the data, not the conclusion, give each its direction, and call a choice the evidence did not make a decision.

### Name, link and cite the software
Cite each package inline at first mention, ours included, data to its publisher and each claim to its page, from one `.bib` of Zotero entries and `citation()`.

### Measure the simplification
Report word and line counts before and after a rewrite, against the forecast, and name what set the floor.

### Lead with what the product does and why it matters
Open every public piece with what the product does for the reader and why it matters, before anything about how it was made.

### Write shared work as one team, and fence nothing off
Where work is shared outside the organisation, write "we" as everyone doing it, say who does what once, and state needs and offers without assigning any part of the work.

### Let visuals carry the story where they land better
Put the story in a map, figure or table when the reader takes it in faster than from prose, and keep the prose to what the visual cannot say.

### Show one case before the statistic that counts cases
Show an effect in one case, a figure or worked example, before the table counting how often it happens, and say in its lead-in why the count matters.

### Review a rendered article where the reader will read it
Offer the rendered page in a form that opens on a phone, before the merge, without being asked.

### Cut any number or caveat that does not change what the reader understands
Drop a number, a precision or a caveat that leaves the reader's understanding where it was: detail the reader does not need walls them off.
