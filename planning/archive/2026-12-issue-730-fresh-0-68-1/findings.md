# Findings — Pin the latest fresh before the province-wide builds, checked to give the same output (#730)

## Issue context

**If we do it:** the province-wide builds of #502 run on the current fresh, checked to give link's present results first. **If we never do:** two days of province-wide builds are stamped with a fresh six releases behind, and every machine that already holds a newer fresh has to go back to the old one to join a run.

## Problem

`DESCRIPTION` pins `NewGraphEnvironment/fresh@v0.62.0` (2026-12-23, #654). The latest release is v0.68.0. No finding holds the pin back: no open issue asked for a newer one, so it stayed.

Every machine in a run has to use one fresh, so the pin decides what the whole province is built with. #502's builds are next, and its pre-run gate has to run whatever the pin is, so this is the cheapest time to move it.

What the releases since v0.62.0 say about link's modelling path, to be checked against the code:

- **0.64.0** matches habitat rows to segments by `linear_feature_id` and both route measures, not by `id_segment`, in classify, near-river, cluster, connect, overlay and order-child, adds the two measure columns to the tables fresh writes, and refuses some inputs it took before. It should not move a build that starts from an empty schema; that has not been measured on link's builds.
- **0.66.0** reads the connected spawning check's rearing segments once (sockeye and kokanee), and refuses some rules files. Its notes say link's rules load as before.
- **0.67.0 and 0.68.0** drop internals that link stopped calling in v0.115.1.
- The rest are functions or defaults link does not use.

## Proposed solution

- [ ] Move the pin and the `Imports:` floor to the newest fresh release at the time of the build
- [ ] Build a few watershed groups before and after the pin and compare every persisted table, as `data-raw/logs/fresh_pin_564/` and `fresh_pin_481/` did. The groups between them have to exercise what 0.64.0 and 0.66.0 changed: near-river rules, sockeye or kokanee connected spawning, known habitat, and a flow-sized bundle as well as `default`
- [ ] Update `data-raw/pretest_inputs.csv` for any fresh file whose reach changed
- [ ] If any output moves: stop, and put what moved to the owner before the pin changes
- [ ] Say whether crate (pinned v0.28.0, latest v0.29.0) should move in the same pull request, since one gate pays for both. wet's pin (v0.4.7, latest v0.18.1) is only its loader here; say whether it holds back the flow reload of #687

This merges before #502's pre-run gate, which its new pin voids.

Relates to #502
Relates to #510


## What the plan's exploration measured (2026-12-31, link `b4907017`)

**fresh v0.62.0 to v0.68.0, read on link's modelling path.**

- Link's modelling path reaches the same 20 fresh files at both tags (`data-raw/pretest_reach_fresh.R`, each tag in its own worktree). Of the files that changed, ten are reached (`frs_break.R`, `frs_cluster.R`, `frs_habitat.R`, `frs_habitat_classify.R`, `frs_habitat_overlay.R`, `frs_habitat_predicates.R`, `frs_near_river.R`, `frs_order_child.R`, `frs_params.R`, `utils.R`) and every one has rows in `data-raw/pretest_inputs.csv`. The rest (`frs_feature_find.R`, `frs_feature_index.R`, `frs_network.R`, `frs_network_segment.R`, one example data file) are mapped `none` and are still not reached.
- `R/frs_aggregate.R`, `R/frs_network_features.R`, `R/frs_barriers_minimal.R`, `R/frs_candidates_pick.R`, `R/frs_point_snap.R` and `R/frs_wsg_drainage.R` are the same files at both tags, so the access walks, the recompute, the crossings and the drainage closure cannot move.
- 0.64.0: a habitat row is matched to its segment by `linear_feature_id` and both route measures where both tables carry them, else by `id_segment` as before. In one build's working schema the two name the same segment, provided no two segments share that key. **Checked over every group: `fresh_default.streams` (241 groups) holds no two segments with the same line and measures, and no missing measure,** so the new refusal stops no group of that build. That build is from November; the cuts and the species present have changed since, so it does not clear #502's builds, whose own gate and runs will meet the check.
- 0.64.0 adds two measure columns and a second unique index to `<working>.streams_habitat` and `<working>.streams_habitat_near_river`. `lnk_persist_write()` names the columns it copies, so no persisted table changes shape.
- 0.64.0's `frs_habitat_overlay()` refusal is for its direct mode (`by`); link passes `bridge`. 0.65.0's `frs_break_find()` refusal is for `threshold` and `classes` together; link passes `classes` alone.
- 0.66.0's `frs_params()` refusals: all 13 bundles' rules load at both tags, and the near-river pairs read from them are the same in number (`default` 2, `default_tuned` 4, `bcfishpass` 0, over both size models).
- 0.66.0 reads the connected spawning check's rearing segments once (`MATERIALIZED`): a plan change for sockeye and kokanee, not a change of rows. It also gives a blank `cluster_direction` or `cluster_spawn_direction` its default, where a run used to stop; no bundle has such a blank on a species that clusters.
- The predicate text `frs_habitat_predicates()` returns with its default arguments is identical at both tags for 13 bundles, 11 species and both size models, with and without the line match (572 cases).
- `lnk_preflight_fresh()` passes on v0.68.0. The two fresh internals the tests take (`.frs_state`, `.frs_range_pred`) still exist there.

**Where each path is exercised.** Only the `bcfishpass` bundle asks for the order-1 rearing exception (9 rules; `default` and `default_tuned` none), so only it reaches `frs_order_child()`. `default` models kokanee in BABL, BULK, KOTL and NATR. `user_habitat_classification.csv` has 229 rows naming BULK, 151 MORR, 96 BABL, 88 ADMS and none KOTL.

**Minutes to expect.** On this machine at link 0.105.0 to 0.120.0: BULK 7 to 8 and MORR 5 to 6 under the bundles sized by flow, KOTL about 5. `default` in November: ADMS 3, BABL 7, KOTL 6. Fourteen builds are about 80 minutes one at a time. BABL under `bcfishpass` took about 70 minutes on its own, so it is not in the list.

**crate v0.28.0 to v0.29.0.** No file under `R/` changed. One schema and its registry row were added, and the wording of `nge/discharge/fwa/v1/segment_monthly` changed, no column. The habitat export's contract is untouched.

**wet v0.4.7.** Its `wet_catalog()` read the published manifest on 2026-12-31 (built 2026-12-27, 43 monthly parts). Its `wet_db_load()` takes the table's columns from the first part, creates the table where there is none, and refuses one whose columns differ. The newest wet refuses in the same case. The newest wet asks for crate 0.29.0 or later.

**The gate's pick for `default_mad`.** With `--schema=fresh_default_mad` it is refused: the 19 builds there were stamped from a changed tree. With a schema that does not exist it borrows `default`'s 241 builds and picks 13 groups (171 changed files, none unmapped, at the old pin).

**Installed on the machine that will build.** fresh 0.68.0, crate 0.26.0 and wet 0.17.3 in the shared library, so neither crate nor wet there is the pin.
