# Task: Backlog move 44: A crossing-rule scenario drawn on the tiles, and a roll-up table beside them (#638)

**If we do it:** a map shows what an outlet-drop rule for assessed crossings changes against the province's PSCIS result on BULK and MORR, in the mapping-code classes bcfishpass writes, and a published table beside the tiles gives every reader the same kilometres of spawning and rearing per species, access class, config and barrier scenario. **If we never do:** the crossing comparison stays as counts in `research/barrier_rules.md`, nothing can draw it, and every map page recomputes or copies its numbers.

This is move 44 of `planning/backlog.md` (#633's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 44, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Decided at the gate

Mechanism, decided in the plan on 2026-12-19 and corrected by the Plan review the same day. Nobody
approved it in a plan gate here. The owner's forks are under "Open decisions".

- **The rules are rows; one small source is added to the rule code.** The rows below are the recommended answers to decisions 2, 3, 4 and 10. Rows sharing a `rule_id` are ANDed, different ids are ORed, so a field result or a correction overrides the drop only through an `is_null` row on every other PSCIS rule.
- **`status_correction` is a new rule source** (only under decision 10 (a)): PSCIS crossings joined to `<schema>.pscis_fixes`, the rows `lnk_pipeline_load()` stages from `user_pscis_barrier_status.csv`. That table is absent in a group with no rows, so the source's `prepare` makes an empty one; it may be scoped to PSCIS only; two rows for one crossing are refused, as the other sources refuse them. Under decision 10 (b) there is no rule code change.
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

Other answers change it so: 2 (b), `>` for `>=`; 3 (b), drop the `field_assessment` `is_null` row from
the PSCIS rules and scope the `field_assessment` rule to MODELLED_CROSSINGS; 4 (b), drop the
`pscis_status` row; 10 (b), drop `status_corrected` and every `status_correction` row. A drop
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

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" NewGraphEnvironment/link 638 638-backlog-move-44-a-crossing-rule-scenario --batch 58` (T from `soul_published_tree`); on anything but `FREE`, build nothing of the batch, write the line under "Open decisions" and stop
- [ ] Make a scratch R library outside the repo holding the fresh tag `DESCRIPTION` pins (v0.60.1 at planning) with `R CMD INSTALL -l <lib>` from a worktree of the tag; set `R_LIBS` to it for every test, seed, build and publish command in every phase; `pkgload::load_all()` succeeds
- [ ] Tests first: the bundle differs from `default_tuned` only in its rule file and schema, and resolves to the same four tokens (expected `cut-full-top-5 acc-v10 grad-seg q-wet-fill`)
- [ ] Tests for each rule: a drop of 0.49, 0.5, 0 and none; POTENTIAL with and without a drop; a modelled crossing; a dam; a field row saying passable over a large drop, and barrier over a small one; a remediated crossing; a correction each way
- [ ] Decision 10 (a): the `status_correction` source in `R/lnk_barrier_rules.R`, its load-time checks, `dictionary_parameters_barrier_rules.csv` and the rendered `configs/README.md`, with tests for a group holding no corrections and for two rows on one crossing
- [ ] Add the bundle, `extends: default_tuned`: `config.yaml`, `parameters_barrier_rules.csv` (the table above), README, checksum written by hand (`regen_provenance.R` would move other bundles)
- [ ] Prove no other bundle moves: tokens, `config_hash` and `barrier_rule_id` under `default` equal before and after

## Phase 2: the barrier token in the export and tiles (batch 58)

- [ ] Run the same member check for batch 58
- [ ] **Gate on everything after this line:** in the crate package, add the optional column to the segment contract in its own PR; merge and release it on the owner's word (decision 5); install the release into the scratch library, not the shared one
- [ ] `R/lnk_scenario_export.R`: write the column; raise the crate version check, its message and RUNBOOK §6d to the new release; older parts still load, with NULL
- [ ] Add `tiles_habitat_v2.yaml`, point the contract path at it, and pin its fingerprint; test v1's fingerprint by its file path, beside v2's. v1's file and literal, and the change tiles' fingerprint, do not move
- [ ] The v2 builder's refusal of parts with no token, with a test
- [ ] `data-raw/pretest_inputs.csv`: a row for `tiles_habitat_v2.yaml` (a test requires one for every file under `inst/extdata/`)
- [ ] Update `lnk_tiles_build()` docs, RUNBOOK §2a and §6d, and the export, tiles, tiles diff and publish tests

## Phase 3: build and measure BULK and MORR (batch 58)

- [ ] Run the same member check for batch 58
- [ ] Check no other session is modelling these 13 groups: builds share `working_<wsg>`, read from each schema's comment and the active sessions
- [ ] From one clean commit in a build worktree, with logs written outside it, one config at a time (`default`, then `default_tuned`, then the scenario). For each: create its `zz638_*` schema (the note below needs it); run `bash data-raw/study_area_run.sh --focal=BULK,MORR --config=<c> --schema=<s> --statement-timeout=90 --pretest-note="<why>" --preflight-only` and read the groups it adds; then the same without `--preflight-only`. 90 minutes because KISP, KLUM and LSKE hit the 30 minute bound in #593
- [ ] `default_tuned` only, before its run: `barriers_seed.R --from=default:<s> --to=default_tuned:<s> --groups=<the groups in the first run's <TS>_line_added.tsv> --targets=LSKE,KLUM,KISP,BULK,MORR --root=<new dir>`, after which its pre-flight adds no group. The scenario is not seeded and models all 13
- [ ] Prove the scenario equals `default_tuned` in segments, access and habitat, and differs only in barrier marks and the second token
- [ ] Count crossings that changed from the persisted `barriers` rows with `barrier_source = 'PSCIS'`, by `id_barrier`, both directions (`crossings` is not persisted). Expected with corrections kept: 870 leave, 0 join; without: 880 and 2. Explain any other number
- [ ] Check no measured PSCIS crossing in the 13 groups has a status outside `ASSESSED`, `DESIGN` and `REMEDIATED`, which the rule would silently read as passable
- [ ] Km per species by token under both configs; write everything to `data-raw/logs/crossing_rule_630/` and `research/barrier_rules.md`

## Phase 4: trial publish and read-back (batch 58)

- [ ] Run the same member check for batch 58
- [ ] Export one new root with all three configs and build their v2 tiles
- [ ] Read each tiles file at z14 against its rows: #593's `check.R` extended to compare text and to read an absent property as NULL; 0 differences; every segment with access 1 or 2 carries a token
- [ ] Publish only on the owner's yes (decision 7), then compare downloaded md5s with the manifest

## Phase 5: the roll-up table (batch 59, #631; decision 11 may move it to its own PR)

- [ ] Run the member check with `--batch 59`. Under decision 11 (a), build nothing here: write this phase and decisions 8 and 9 into #631's body, leave #631 open, and say so in the PR
- [ ] Tests first, then `lnk_scenario_rollup()` in `R/lnk_scenario_rollup.R` (with its test file, man page, `NAMESPACE` and a `pretest_inputs.csv` row): km by group, config, barrier scenario, species, habitat, access, barrier token and, under decision 9 (a), waterbody with lake connection lines as their own value
- [ ] A written column contract for the table, in `inst/extdata/` with its own `pretest_inputs.csv` row
- [ ] Keep known habitat above a barrier (access 0) as its own rows, so totals match
- [ ] Check against `lnk_rollup_wsg()` on the same schema, with unrounded `metrics`: spawning rows, connection lines included, equal `spawning_km`; rearing rows without them equal `rearing_km`; rearing rows on them equal `rearing_lake_connection_km`. `accessible_km` cannot be checked, since the table holds habitat only. State the file's precision
- [ ] Manifest: an entry with the source parts' md5s; `.lnk_manifest_write()` and `.lnk_manifest_previous()` carry it forward, or drop it and its file when any config it covers is exported again
- [ ] `habitat_publish.R --rollup`: `verify_tree()`, the upload list with its content type, `version_id`, the check for what a publish would lose, the stale-delete prefixes (`rollup` is not among them today), and `.lnk_publish_refusals()` for a stale or dirty table; `lnk_catalog()` lists it
- [ ] Build it on Phase 4's root, publish it under decision 7's answer, and read it back

## Open decisions

1. **What should the scenario be called?** The name is stored in every log row, file path and map layer.
   - (a) Recommended: `default_tuned_outlet_drop`. It says what it starts from and what it changes.
   - (b) `default_tuned_drop50`. Shorter, and it names the 0.5 m, so another threshold would need another name.
   If not answered: (a).
2. **Is a drop of exactly 0.5 m a barrier?** It decides 14 crossings on these two groups' network.
   - (a) Recommended: yes. It matches "0.5 m or more" in #630 and how the province reads its own limits.
   - (b) no. Those 14 become passable.
   If not answered: (a).
3. **Do our own field assessments still override the outlet-drop rule?** We have none recorded yet.
   - (a) Recommended: yes. A crew's result wins, as it does in `default`. Nothing changes on the map today.
   - (b) no. The drop decides even where our crew disagreed.
   If not answered: (a).
4. **Should a remediated crossing stay passable when its old drop was 0.5 m or more?** None are in these two groups.
   - (a) Recommended: yes. The measurement predates the fix. This is an exception to "whatever the province's result says".
   - (b) no. If the scenario is run elsewhere, 21 fixed crossings province-wide show as barriers again.
   If not answered: (a).
5. **May I release a new version of the crate package, adding the barrier column to the export format?** Nothing past the new config can be exported or drawn without it.
   - (a) Recommended: yes, as an optional column of the existing format, as `access` was. Existing files still load; the next province export must redo every config in its root. A release cannot be taken back, only followed by another.
   - (b) yes, but as a second format beside the first. Nothing old is touched, but every reader then has two formats to support. This release cannot be taken back either.
   - (c) no. The build stops after the new config, with no map.
   If not answered: the crate change is prepared as a pull request and the build stops there, with nothing released.
6. **Put the new map files out as version 2, or change version 1?** link makes one version at a time.
   - (a) Recommended: version 2. The version 1 files already published stay where they are, but link can no longer make new ones, so a map on version 1 must move to version 2 to get newer data.
   - (b) change version 1. One address for maps, but it reverses our rule that a released version never changes.
   If not answered: version 2, as (a).
7. **May I publish the trial, and where?** The files are private, and no live province data changes.
   - (a) Recommended: yes, to a new prefix, `s3://fresh-bc/habitat-trial/crossing-rule/fwa/v1`. The current trial stays. It can be undone, by deleting every stored version of the new files, since nothing there expires by itself.
   - (b) yes, over the current trial prefix. Its version 1 tiles and its change map are removed, so a map reading them breaks; old versions stay recoverable in the bucket.
   - (c) no. Build and check locally only.
   If not answered: nothing is published, as (c).
8. **CSV or Parquet for the roll-up table?**
   - (a) Recommended: CSV. A web page, a report or a spreadsheet opens it directly, and it is small.
   - (b) Parquet. It keeps column types, but a web page needs extra code to read it.
   If not answered: (a).
9. **Split the km by stream, lake and wetland?**
   - (a) Recommended: yes, as a column, with lake connector lines in their own rows. Readers can add them up or leave them out.
   - (b) no. A smaller table, but lake km cannot be separated from stream km.
   If not answered: (a).
10. **Where someone has already corrected a crossing's status by hand, does that correction stand over the drop?** The shared corrections list came with bcfishpass and is based on imagery and comments.
    - (a) Recommended: yes. Two crossings with a 0.5 m drop stay passable (one is noted as a bridge) and ten with a small drop stay barriers. It needs a small code change.
    - (b) no. The drop decides, so those two become barriers and those ten become passable.
    If not answered: corrections stand, as (a).
11. **Deliver the roll-up table in this pull request, or in its own after it?**
    - (a) Recommended: its own. The scenario and its map arrive sooner and each review is smaller; the table follows from #631, with a second small trial publish.
    - (b) the same one. Everything arrives together, later, in one large review.
    If not answered: its own, as (a).

## Owed at the end (reported, done after merge)

- [ ] Tell the Wedzin Kwa webmap the new keys and columns
- [ ] Run the pre-run gate before the next provincial run, since the configs and `R/` changed
- [ ] Drop the `zz638_*` schemas and the build worktrees, on the owner's word

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
