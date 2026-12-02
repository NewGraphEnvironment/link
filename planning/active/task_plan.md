# Task: Backlog move 28: A link-owned table of fish observations, and a barrier rule that reads our own field assessments (#552)

**If we do it:** fish records the provincial database does not hold (our surveys, colleagues' data, the literature) count in link the way bcfishobs records do, each with its source. A bundle's barrier rules can also read what our own crews measured at a crossing, beside the province's PSCIS assessment. **If we never do:** such a record can only be written into a presence tracker's story, where nothing reads it. A crossing we have assessed and the province has not yet published is ruled on its modelled type.

Two batches, one PR: batch 37 is #542 (the observations table), batch 40 is #557 (the field assessments). Moves 23, 26 and 27, which this move waited on, are merged.

## Decided at the gate

No plan gate ran in this pane: the plan was drafted on 2026-12-02 for the coordinator's plan gate, and the owner's decisions are listed under `### The owner's answers (issue body, "Answered at the plan gate, 2026-12-02")

- **1. What the observations table feeds: a.** Everything a bcfishobs record feeds (breaks, code 2, lifts and their evidence, the presence check), through the one build point.
- **2. Bundle files, or datasets loaded into the database: a.** Both tables are bundle files under `overrides/`, with the `config_hash` cost stated in the decision; moves 12 and 15 no longer wait on this move (Phase 0).
- **3. The observation table's columns, key and citation rule: a,** as recommended.
- **4. The first row, the Duncan cutthroat sighting: a.** Header only; the row is owed until the owner supplies its date, place, observer and method.
- **5. The assessment table: a.** Its own file, `crossing_assessments_link.csv`, keyed and read as written.
- **6. Whether `default` reads the field assessments now: b.** `default` adopts the three rules now. With no rows no barrier moves, but every crossing's `barrier_rule_id` and the logged rule set change. A `barrier` rule is left out of the `acc` spec (`.lnk_vocabulary_spec_acc()`), so no token moves. Phase 2 is revised for it: `inst/extdata/configs/default/parameters_barrier_rules.csv` replaces its one `status` row with the three rule ids, and the empty-table proof for `default` expects identity everywhere but `barrier_rule_id` and the logged rule set.

## Open decisions

- **Stopped short on budget (2026-12-02, headless run):** the session's spend cap was reached before the PR. Done and committed: both batches' code, tests (each file passes), registrations, docs (RUNBOOK, research), check scripts, and the empty-table digests for DUNC and ADMS (all equal under both configs) with DUNC's and ADMS's stand-in builds. Owed, in order: BULK's four empty-table builds (`build.sh` was running; rerun `bash data-raw/logs/observations_link_542/build.sh BULK "default bcfishpass" "main branch"` if their logs are incomplete) and `equal.R` over DUNC, ADMS and BULK; BULK's stand-in build (`link-552-scratch/standin`, modelled crossing 1800041 PASSABLE) traced with `standin_diff.R`, written into `data-raw/logs/field_assessments_557/README.md`; ADMS's stand-in traced row by row; NEWS and the `CLAUDE.md` status block; the full `devtools::test()` (not run alongside the builds: some tests use the same group codes), `devtools::check()`, `pkgdown::check_pkgdown()`; `/code-check branch`; `/planning-archive`; `/gh-pr-push` with `Bump: minor`. Lint against main adds only classes the code already carries (SQL hanging indents, long internal names, `object_usage` from the installed 0.78.1).

## Phase 0: The owner's answers, and the lanes

The review moved both boxes here: the answers govern both phases, and the recommended answers already change which files the batches touch.

- [x] Read the owner's answers (the issue body's last `### Answered at the plan gate` subsection), record them under `## Decided at the gate`, move them out of `## Open decisions`, and revise Phases 1 and 2 where an answer differs from the recommendation. All six answered; decision 6 (b) revises Phase 2.
- [x] Before the first edit, rewrite the two batches' `**Touches:**` lines in `planning/backlog.md` to the files these phases name, and run `bash "$T/skills/_shared/backlog_moves.sh" lanes planning/backlog.md` (`T` from `soul_published_tree`). On the recommended answers batch 37 drops `data-raw/snapshot_bcfp.sh` and the three vocabulary files and gains `R/lnk_presence_measures.R`, `data-raw/wsg_species_presence_check.R`, the two presence test files, a dictionary and `inst/extdata/configs/README.md`. Record which moves' waits changed, for the PR body. Done: `lanes` reads FREE for 12 and 15 against 28 (they waited only on `data-raw/snapshot_bcfp.sh`); 28 and 29 still clash (`config.yaml`, `R/lnk_observation_records.R`, `R/lnk_presence_measures.R`, `RUNBOOK.md`, `research/species_presence.md`).

## Phase 1: Batch 37, a link-owned table of fish observations (#542)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 552 552-backlog-move-28-a-link-owned-table-of-fi --batch 37`. On a non-zero exit, or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Tests first, no database, in `tests/testthat/test-lnk_observation_records.R`:
  - a table lacking a column, a duplicate key, a key not of link's form, a date that is not ISO, a species code that is neither a presence column nor a code the tracker names, an empty `source` or `source_ref`, a position that is not a number are each refused by name;
  - a header-only table reads as no rows;
  - `.lnk_observation_source()` returns the plain table name for a bundle with no file and for an empty file;
  - the refusals reach `lnk_vocabulary_resolve()`, so a bad table stops before a run opens (review, finding 4);
  - `.lnk_vocabulary_specs()` is identical with and without rows in the table (review, finding 5);
  - every shipped bundle's file passes its reader.
- [x] The file and its registrations: `inst/extdata/configs/default/overrides/observations_link.csv` (header; the first row if decision 4 is answered), its `files:` entry (`read_as: text`) and provenance entry in `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/overrides/README.md`, the `overrides/` row of `inst/extdata/configs/default/README.md` ("Two files there are link's own"), `data-raw/regen_provenance.R`, the rows in `data-raw/pretest_inputs.csv` (the inputs the presence table's rows name: `observations`, `obs_upstream`, `gradient`, `segments`), `inst/extdata/configs/dictionary_observations_link.csv` with its stem added to the hand list in `tests/testthat/test-dictionaries.R` (without it the dictionary is not held to its file; review, finding 8), and `inst/extdata/configs/README.md` re-rendered by `data-raw/dictionary_readme_build.R`.
- [x] The reader, in `R/lnk_observation_records.R`: `.lnk_observations_link(loaded)` checks the table (the refusals above) and returns typed rows. `.lnk_observation_species_map()` calls it beside the lift rules' refusals, so every reader of the record rule, the vocabulary's included, raises them.
- [x] The source relation, in `R/lnk_observation_records.R`: `.lnk_observation_source(conn, schema, observations, loaded)` stages `<schema>.observations_link` (`LIKE` the source table, writing only the columns that table holds, since test fixtures hold eight) and returns `(SELECT * FROM <observations> UNION ALL SELECT * FROM <schema>.observations_link)`. Each counting row is placed on the Freshwater Atlas from its line and measure: `linear_feature_id`, `wscode` and `localcode` are its segment's (the half-open interval `[downstream, upstream)`, the lower segment in an overlap), and the point is `ST_Force3DZ` of `FWA_LocateAlong()`'s own point, because the source column is `geometry(PointZ, 3005)`, the presence measures read its Z as elevation, and `.lnk_sql_locate()` returns a 2D point a `LIKE` table refuses (review, finding 2). It refuses a row on no segment, a row whose stated group is not the segment's, a key the source table holds (a cheap guard: the key form already rules it out), and a row whose `observation_key_province` the source table does not hold (a typo, or a host whose provincial load predates the record, would otherwise count the record nowhere; review, finding 3). A row whose provincial key is held is left out of the staged table.
- [x] `.lnk_pipeline_prep_observations()` in `R/lnk_pipeline_prepare.R` builds both tables from that relation. `R/lnk_pipeline_break.R` and `R/lnk_pipeline_access.R` change only where their documentation names the source of a record; the staged table goes with the working schema.
- [x] Live tests on the gated connection:
  - a link row reaches `<schema>.observations` and `<schema>.observations_province` as the model species the record rule gives it (an alias code, a pooled code);
  - a row in a group whose cell is absent, a row before its species' lift floor, and a row whose key an exclusion lists do not;
  - a row is its line's top break for its species under `top_per_species`;
  - a segment below it reads code 2;
  - a link row above a natural barrier lifts it where the rule's count is met, and `barrier_override_evidence` names the link key;
  - a row naming a provincial key the table holds counts nowhere, and one naming a key it lacks is refused.
- [x] The presence check reads the same rows: `data-raw/wsg_species_presence_check.R` builds one temporary relation of the provincial records and the link rows and reads it at its three record queries; `.lnk_presence_measures()` in `R/lnk_presence_measures.R` takes the relation as an argument (the provincial table when absent); `R/lnk_presence_check.R` documents the source. Tests in `tests/testthat/test-lnk_presence_check.R` and `tests/testthat/test-lnk_presence_measures.R`: a link row supports its cell, and its `source` shows in the cell's sources.
- [x] `data-raw/observations_link_check.R`, which writes nothing: it runs the database refusals (no segment, wrong group, an unknown provincial key) so they can run before a provincial run, and lists link rows the provincial records now appear to hold (the same species as counted, the same date, within 100 m on the same line), for a person to set `observation_key_province`.
- [ ] (part: DUNC, ADMS done; BULK owed) Proof, into `data-raw/logs/observations_link_542/` with a README that opens with the environment stamp (link and fresh versions and SHAs, the provincial records' loaded version and row count, the host). Each side runs from its own worktree (`main` frozen, the branch), by `data-raw/wsg_run_one.R` with `LNK_RUN_LABEL` set, into scratch persist schemas `zz552_<config>_<side>`:
  - `default` with the header-only file, and `bcfishpass`, on DUNC and ADMS: every persisted table digests identical to `main`;
  - DUNC under `default` with the first row (decision 4 ships the header only, so a scratch copy of the bundle holding a stand-in row, never committed): every difference traced to the row;
  - a scratch bundle with stand-in records above a liftable barrier in ADMS: the lift, its evidence rows and the code 2 that follow.
- [x] Docs: `RUNBOOK.md` §7 ("The record rule": link's own records, what counts, what is left reading the provincial table; "Copies and overlays": the files that are link's own), §6b ("What gets no token": the new file among the data files) and §5 (the presence check); `research/species_presence.md` revised in place (the six cells, the Duncan cell's record); `research/README.md` if a row's summary changes.

## Phase 2: Batch 40, a barrier rule reads our own field assessments (#557)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 552 552-backlog-move-28-a-link-owned-table-of-fi --batch 40`. On a non-zero exit, or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Tests first, no database, in `tests/testthat/test-lnk_barrier_rules.R`:
  - a `field_assessment` rule row scoped to `*` or to `CABD` is refused (a dam can never join, so `is_null` would catch every one);
  - a rule naming `field_assessment` in a bundle that declares no table is refused;
  - a table with two rows for one crossing, a row with neither id, a row with no `barrier_result_code` or `assessment_date`, a measurement that is not a number, a date that is not ISO are refused, through `.lnk_barrier_rules()` and so before a run opens;
  - `bcfishpass` still ships its one reproducing row, `default` ships the three rules, and every shipped bundle's file passes its reader.
- [x] Decision 6 (b): `inst/extdata/configs/default/parameters_barrier_rules.csv` replaces its one `status` row with three rule ids: `dam_status` (CABD, the crossing's `barrier_status` in BARRIER;POTENTIAL), `status_unassessed` (PSCIS and modelled crossings, `barrier_status` in BARRIER;POTENTIAL AND the field assessment's `barrier_result_code` `is_null`), `field_assessment` (PSCIS and modelled crossings, `barrier_result_code` in BARRIER;POTENTIAL). `bcfishpass` keeps its one `status` row. A test holds that `default`'s three rules select exactly the crossings `status` does while the table is empty.
- [x] The file and its registrations: `inst/extdata/configs/default/overrides/crossing_assessments_link.csv` (header only), its `files:` and provenance entries in `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/overrides/README.md`, `inst/extdata/configs/default/README.md`, `data-raw/regen_provenance.R`, rows in `data-raw/pretest_inputs.csv` (`crossings`), `inst/extdata/configs/dictionary_crossing_assessments_link.csv` with its stem in `tests/testthat/test-dictionaries.R`, the `source_table` row of `inst/extdata/configs/dictionary_parameters_barrier_rules.csv`, and `inst/extdata/configs/README.md` re-rendered.
- [x] `lnk_pipeline_load()` in `R/lnk_pipeline_load.R` stages `<schema>.crossing_assessments_link` with typed columns whenever the bundle declares the file, rows or none, so a rule's join always has a relation. It runs before `lnk_pipeline_crossings()` and nothing between drops it. Tests in `tests/testthat/test-lnk_pipeline_load.R`.
- [x] The source, in `R/lnk_barrier_rules.R`: each entry of `.lnk_barrier_rule_sources` gives its table as a function of the working schema and the caller's arguments, replacing the province's special case at its three sites. `field_assessment` is the staged table (alias `fa`, the derived `slope_length`), joined to a PSCIS crossing by `stream_crossing_id`; and, only for a row with no `stream_crossing_id`, to a modelled crossing by `modelled_crossing_id` and to a PSCIS crossing the build matched to that modelled crossing, through `<schema>.pscis`, which holds both ids when the rules are applied (so one assessment never rules two crossings; review, finding 7). `.lnk_barrier_rules_apply()` refuses a table holding two rows that join one crossing. `R/lnk_pipeline_crossings.R` changes only if the call needs the bundle's declaration passed through.
- [x] Database tests in `tests/testthat/test-lnk_barrier_rules.R`, on a fixture that also holds a `pscis` table (today's has none):
  - a modelled culvert our row calls passable leaves `barriers_anthropogenic` and the unified anthropogenic rows under the three-rule file, and stays in them under `status` alone;
  - a modelled crossing the source calls PASSABLE that our row calls a barrier joins them;
  - a PSCIS crossing ruled by our row moves in `barriers_pscis` too, and the four sets (`barriers_anthropogenic`, `barriers_pscis`, `barriers_dams`, `barriers_remediations`) move alike wherever the crossing belongs to one;
  - a crossing with no field row reads NULL and matches only `is_null`;
  - the same crossing once it is a matched PSCIS crossing is read by the province's result under a rule scoped to modelled crossings, and by ours under one scoped to both; left unmatched, our row still rules the modelled crossing.
- [x] `data-raw/crossing_assessments_link_check.R`, which writes nothing: it lists field rows whose crossing the province has since assessed (a PSCIS assessment dated on or after ours), reading a persist schema's `pscis` table for the match and naming the rows whose crossings the build left unmatched.
- [ ] Proof, into `data-raw/logs/field_assessments_557/` with a README that opens with the environment stamp, run as Phase 1's proof is:
  - `default` with the header-only file and its three rules, and `bcfishpass` (which runs the changed `.lnk_barrier_rules_apply()`), on ADMS, which holds dams, and BULK: every persisted table digests identical to `main` but `log_parameters_barrier_rules` (and, under `default`, the log row's `config_hash`), and the working `crossings.barrier_rule_id` differs only in its rule names, never in which crossings carry one;
  - BULK from a scratch bundle holding one stand-in assessment and the three rules: every difference in barrier-below marks, mapping codes and per-crossing totals traced to that crossing, and no access value moved.
- [x] Docs: `RUNBOOK.md` §2a and §7 (the source, its scope, the three rule rows, how a published crossing is read, matched or not; "Copies and overlays") and §6b; `research/barrier_rules.md` revised in place.

## Phase 3: Release notes, the whole-branch review, the PR

- [ ] `devtools::document()`, `lintr::lint_package()` compared per file against `origin/main`, `devtools::test()`, `devtools::check()` (the release bar for a minor bump), `pkgdown::check_pkgdown()`.
- [ ] `NEWS.md` bullet under a development heading (the file opens at 0.102.0 with none), no version changed; `CLAUDE.md` status block for the move (what landed, what is owed, the facts not worth re-deriving).
- [ ] `/code-check branch`, its fixes as follow-up commits. If a fix touches `R/`, run both phases' empty-table digests again before the PR.
- [ ] `/planning-archive`, then `/gh-pr-push` with `Bump: minor` on its own line and Phase 0's changed waits in the body.

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run: `R/`, `inst/extdata/` and `data-raw/pretest_inputs.csv` changed.
- [ ] `config_hash` moves for `default`, `default_tuned`, `default_parent` and `default_minimal` (two declared files): earlier builds read as another bundle in `recompute_readers_check.R` and the export until re-modelled, which the next provincial run does.
- [ ] The Duncan cutthroat row (decision 4): one reviewed row once the owner gives its date and place, then `data-raw/wsg_species_presence_check.R` run again so the Duncan cell's story rests on it.
- [ ] The first field assessment rows (`default` reads them through the three rules from this release, decision 6).
- [ ] Tell the knowledge repository that link ships a table of its own records and how a judged record enters it.
- [ ] Drop the proof builds' scratch schemas (`zz552_*`) and worktrees on the host that ran them.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **An empty table changes nothing.** Per-table digests of `default` and `bcfishpass` builds against `main`, both batches, and the unit test that the source relation is the plain table name.
- **A link row moves no token.** The unit test that the four specs are identical with and without rows.
- **A link record counts as a provincial one does.** The live tests of Phase 1, one per reader (tables, breaks, code 2, lift, evidence, presence check), and the scratch-bundle proof build.
- **A record counts once.** The tests that a row naming a held provincial key counts nowhere and that one naming an unknown key is refused.
- **A bad row stops before a run opens.** The tests that both readers' refusals reach `lnk_vocabulary_resolve()`.
- **A field assessment rules its crossing and no other.** The fixture tests in both directions over the barrier sets, the single-key join, and the proof build's difference traced to one crossing with no access value moved.
- **A crossing with no field assessment reads NULL.** The scope refusals and the `is_null` fixture test.
