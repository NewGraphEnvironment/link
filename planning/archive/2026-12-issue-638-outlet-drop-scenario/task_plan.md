# Task: Backlog move 44: A crossing-rule scenario drawn on the tiles, and a roll-up table beside them (#638)

**If we do it:** a map shows what an outlet-drop rule for assessed crossings changes against the province's PSCIS result on BULK and MORR, in the mapping-code classes bcfishpass writes, and a published table beside the tiles gives every reader the same kilometres of spawning and rearing per species, access class, config and barrier scenario. **If we never do:** the crossing comparison stays as counts in `research/barrier_rules.md`, nothing can draw it, and every map page recomputes or copies its numbers.

This is move 44 of `planning/backlog.md` (#633's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 44, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Decided at the gate

The owner's answers, read at the resume from #638's body ("Answered at the plan gate, 2026-12-19"):

1. The scenario is called `default_tuned_xing` (the owner's own name, in place of the options offered).
2. A drop of exactly 0.5 m is a barrier (a).
3. Our own field assessments override the outlet-drop rule (a).
4. A remediated crossing stays passable whatever its old drop (a).
5. Release a new crate version with the barrier column, optional in the existing format (a).
6. The new map files go out as tiles version 2 (a).
7. Publish the trial to a new prefix, `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1` (a).
8. The roll-up table is CSV (a); carried to #631.
9. The roll-up splits km by stream, lake and wetland, lake connection lines in their own rows (a); carried to #631.
10. A reviewer's correction of a crossing's status stands over the drop (a).
11. The roll-up table is its own pull request after this one (a): Phase 5 builds nothing here.

Mechanism, decided in the plan on 2026-12-19 and corrected by the Plan review the same day:

- **The rules are rows; one small source is added to the rule code.** The rows below are decisions 2, 3, 4 and 10. Rows sharing a `rule_id` are ANDed, different ids are ORed, so a field result or a correction overrides the drop only through an `is_null` row on every other PSCIS rule.
- **`status_correction` is a new rule source** (decision 10): PSCIS crossings joined to `<schema>.pscis_fixes`, the rows `lnk_pipeline_load()` stages from `user_pscis_barrier_status.csv`. That table is absent in a group with no rows, so the source's `prepare` makes an empty one; it may be scoped to PSCIS only; two rows for one crossing are refused, as the other sources refuse them.
- **New export column `mapping_code_barrier`**, directly after `access`, `type: string`, `required: false`: `nullif(split_part(mapping_code_<sp>, ';', 2), '')`. NULL, never `""`, where access is blocked, where the build has no mapping codes, and where the table or column is missing. A reader tells "blocked" from `access = 0`. In the tiles it is `<sp>_mapping_code_barrier`.
- **link builds one tiles version at a time.** After this change it writes v2 only; building both is out of scope. The pivot and feature SQL are not edited (the change tiles share them, and their v1 fingerprint would move).
- **A v2 tiles build refuses a config whose parts hold no `mapping_code_barrier` on an accessible segment**, as the change tiles refuse missing access, so an older tree cannot give tiles that silently lack it.
- No change tiles for the scenario: they compare spawning and rearing, which a crossing rule never moves.
- The roll-up function is `lnk_scenario_rollup()`, because it reads the export's parts, not the tiles. It writes one file per root, at `rollup/v1/`, covering every config in the root, so it is always rebuilt whole.
- `barrier_scenario` is the sorted rule ids of the config's `parameters_barrier_rules.csv`, joined with `;`, read from the root's own `config/sha256-<hash>/` copy for the build's `config_hash`, never from `lnk_config()`, which is today's bundle. It refuses where the manifest holds no such copy. A rule id does not hold its threshold, so the manifest entry also records each config's rules file key and md5.

`parameters_barrier_rules.csv` of the scenario (`species` `*` and `outcome` `barrier` throughout):

| rule_id | applies_to | source_table.column_name | operator | value |
|---|---|---|---|---|
| `dam_status` | CABD | crossings.barrier_status | in | BARRIER;POTENTIAL |
| `status_modelled` | MODELLED_CROSSINGS | crossings.barrier_status | in | BARRIER;POTENTIAL |
| `status_modelled` | MODELLED_CROSSINGS | field_assessment.barrier_result_code | is_null | |
| `field_assessment` | PSCIS;MODELLED_CROSSINGS | field_assessment.barrier_result_code | in | BARRIER;POTENTIAL |
| `status_corrected` | PSCIS | status_correction.barrier_status | in | BARRIER;POTENTIAL |
| `status_corrected` | PSCIS | field_assessment.barrier_result_code | is_null | |
| `outlet_drop` | PSCIS | pscis_assessment.outlet_drop | >= | 0.5 |
| `outlet_drop` | PSCIS | crossings.pscis_status | in | ASSESSED;DESIGN |
| `outlet_drop` | PSCIS | status_correction.barrier_status | is_null | |
| `outlet_drop` | PSCIS | field_assessment.barrier_result_code | is_null | |
| `status_unmeasured` | PSCIS | crossings.barrier_status | in | BARRIER;POTENTIAL |
| `status_unmeasured` | PSCIS | pscis_assessment.outlet_drop | is_null | |
| `status_unmeasured` | PSCIS | status_correction.barrier_status | is_null | |
| `status_unmeasured` | PSCIS | field_assessment.barrier_result_code | is_null | |

A drop
recorded as 0 counts as measured. `ASSESSED;DESIGN` is a list because there is no "not equal"
operator: the province's table holds those two and `REMEDIATED` today.

## What planning found

- **Counted on the network #593 built** (PSCIS crossings under `default_tuned`): 160 barriers have a drop of 0.5 m or more and stay (145 BULK, 15 MORR); 880 have a smaller drop (801, 79); 105, all in BULK, have no drop and keep their status.
- **The correction file matters both ways.** 2 crossings with a drop of exactly 0.5 m, 3067 (BULK) and 197962 (MORR, noted "Bridge; Imagery Review"), are passable only because the correction file says so, and would become barriers if the drop decided. 10 BULK crossings with a small drop are corrected to a barrier. So with corrections kept, 870 leave and none join; without, 880 leave and 2 join.
- **Remediated crossings keep their old measurement.** Province-wide, 21 of 114 have a stored drop of 0.5 m or more. None are in BULK or MORR.
- **Nothing in a checkout loads on an older fresh.** `load_all()` refuses anything below 0.60.1, and the planning host's shared library held 0.57.1, so the library step is first.
- **The crate release comes before any export.** An export needs its columns identical to the installed crate's contract, the seed script exports, and a crate version ending `.9000` is refused. The reverse breaks too: with the new crate in a shared library, `main`'s link cannot export until this PR merges. Hence a scratch library.
- **`barriers_seed.R` refuses the scenario**, because its barrier rules differ, so that build models its line-rule groups itself. In #593 those were LKEL, LNAR, MSKE, NASR, UNAR, USKE, WORC and ZYMO, beside the closure LSKE, KLUM, KISP, BULK and MORR: 13 groups.
- **An export refuses to mix old and new columns in one root**, so every config in it is built or exported again.
- **The published parts do not say which lines are in lakes.** The roll-up joins `linear_feature_id` to the Freshwater Atlas (the same waterbody on all 71,399 segments), so it needs a database, as the tiles builder does.
- The mapping code's second token is there on every accessible segment and on no blocked one, in both of #593's builds.

## Phase 1: a library that loads, and the scenario bundle (batch 58, #630)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" NewGraphEnvironment/link 638 638-backlog-move-44-a-crossing-rule-scenario --batch 58` (T from `soul_published_tree`); on anything but `FREE`, build nothing of the batch, write the line under "Open decisions" and stop
- [x] Make a scratch R library outside the repo holding the fresh tag `DESCRIPTION` pins (v0.60.1 at planning) with `R CMD INSTALL -l <lib>` from a worktree of the tag; set `R_LIBS` to it for every test, seed, build and publish command in every phase; `pkgload::load_all()` succeeds
- [x] Tests first: the bundle differs from `default_tuned` only in its rule file and schema, and resolves to the same four tokens (expected `cut-full-top-5 acc-v10 grad-seg q-wet-fill`)
- [x] Tests for each rule: a drop of 0.49, 0.5, 0 and none; POTENTIAL with and without a drop; a modelled crossing; a dam; a field row saying passable over a large drop, and barrier over a small one; a remediated crossing; a correction each way
- [x] Decision 10 (a): the `status_correction` source in `R/lnk_barrier_rules.R`, its load-time checks, `dictionary_parameters_barrier_rules.csv` and the rendered `configs/README.md`, with tests for a group holding no corrections and for two rows on one crossing
- [x] Add the bundle, `extends: default_tuned`: `config.yaml`, `parameters_barrier_rules.csv` (the table above), README, checksum written by hand (`regen_provenance.R` would move other bundles)
- [x] Prove no other bundle moves: tokens, `config_hash` and `barrier_rule_id` under `default` equal before and after

## Phase 2: the barrier token in the export and tiles (batch 58)

- [x] Run the same member check for batch 58
- [x] **Gate on everything after this line:** in the crate package, add the optional column to the segment contract in its own PR; merge and release it on the owner's word (decision 5); install the release into the scratch library, not the shared one
- [x] `R/lnk_scenario_export.R`: write the column; raise the crate version check, its message and RUNBOOK §6d to the new release; older parts still load, with NULL
- [x] Add `tiles_habitat_v2.yaml`, point the contract path at it, and pin its fingerprint; test v1's fingerprint by its file path, beside v2's. v1's file and literal, and the change tiles' fingerprint, do not move
- [x] The v2 builder's refusal of parts with no token, with a test
- [x] `data-raw/pretest_inputs.csv`: a row for `tiles_habitat_v2.yaml` (a test requires one for every file under `inst/extdata/`)
- [x] Update `lnk_tiles_build()` docs, RUNBOOK §2a and §6d, and the export, tiles, tiles diff and publish tests

## Phase 3: build and measure BULK and MORR (batch 58)

- [x] Run the same member check for batch 58
- [x] Check no other session is modelling these 13 groups: builds share `working_<wsg>`, read from each schema's comment and the active sessions
- [x] From one clean commit in a build worktree, with logs written outside it, one config at a time (`default`, then `default_tuned`, then the scenario). For each: create its `zz638_*` schema (the note below needs it); run `bash data-raw/study_area_run.sh --focal=BULK,MORR --config=<c> --schema=<s> --statement-timeout=90 --pretest-note="<why>" --preflight-only` and read the groups it adds; then the same without `--preflight-only`. 90 minutes because KISP, KLUM and LSKE hit the 30 minute bound in #593
- [x] `default_tuned` only, before its run: `barriers_seed.R --from=default:<s> --to=default_tuned:<s> --groups=<the groups in the first run's <TS>_line_added.tsv> --targets=LSKE,KLUM,KISP,BULK,MORR --root=<new dir>`, after which its pre-flight adds no group. The scenario is not seeded and models all 13
- [x] Prove the scenario equals `default_tuned` in segments, access and habitat, and differs only in barrier marks and the second token
- [x] Count crossings that changed from the persisted `barriers` rows with `barrier_source = 'PSCIS'`, by `id_barrier`, both directions (`crossings` is not persisted). Expected with corrections kept: 870 leave, 0 join; without: 880 and 2. Explain any other number
- [x] Check no measured PSCIS crossing in the 13 groups has a status outside `ASSESSED`, `DESIGN` and `REMEDIATED`, which the rule would silently read as passable
- [x] Km per species by token under both configs; write everything to `data-raw/logs/crossing_rule_630/` and `research/barrier_rules.md`

## Phase 4: trial publish and read-back (batch 58)

- [x] Run the same member check for batch 58
- [x] Export one new root with all three configs and build their v2 tiles
- [x] Read each tiles file at z14 against its rows: #593's `check.R` extended to compare text and to read an absent property as NULL; 0 differences; every segment with access 1 or 2 carries a token
- [x] Publish only on the owner's yes (decision 7), then compare downloaded md5s with the manifest

## Phase 5: the roll-up table (batch 59, #631): its own PR (decision 11)

- [x] Run the member check with `--batch 59`. Under decision 11 (a), build nothing here: write this phase and decisions 8 and 9 into #631's body, leave #631 open, and say so in the PR
- [ ] Tests first, then `lnk_scenario_rollup()` in `R/lnk_scenario_rollup.R` (with its test file, man page, `NAMESPACE` and a `pretest_inputs.csv` row): km by group, config, barrier scenario, species, habitat, access, barrier token and, under decision 9 (a), waterbody with lake connection lines as their own value
- [ ] A written column contract for the table, in `inst/extdata/` with its own `pretest_inputs.csv` row
- [ ] Keep known habitat above a barrier (access 0) as its own rows, so totals match
- [ ] Check against `lnk_rollup_wsg()` on the same schema, with unrounded `metrics`: spawning rows, connection lines included, equal `spawning_km`; rearing rows without them equal `rearing_km`; rearing rows on them equal `rearing_lake_connection_km`. `accessible_km` cannot be checked, since the table holds habitat only. State the file's precision
- [ ] Manifest: an entry with the source parts' md5s; `.lnk_manifest_write()` and `.lnk_manifest_previous()` carry it forward, or drop it and its file when any config it covers is exported again
- [ ] `habitat_publish.R --rollup`: `verify_tree()`, the upload list with its content type, `version_id`, the check for what a publish would lose, the stale-delete prefixes (`rollup` is not among them today), and `.lnk_publish_refusals()` for a stale or dirty table; `lnk_catalog()` lists it
- [ ] Build it on Phase 4's root, publish it under decision 7's answer, and read it back

## Owed at the end (reported, done after merge)

- [ ] Tell the Wedzin Kwa webmap the new keys and columns
- [ ] Run the pre-run gate before the next provincial run, since the configs and `R/` changed
- [ ] Drop the `zz638_*` schemas and the build worktrees, on the owner's word

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work (Phase 5's open boxes are #631's own pull request)
- [x] `/planning-archive` on completion
