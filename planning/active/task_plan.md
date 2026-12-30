# Task: Rebuild the Bulkley and Morice under the 0.5 m outlet-drop rule, for default and default_tuned, with roll-up totals (#711)

The only published build of the outlet-drop crossing rule (2026-12-19, #630, #631) predates main rivers being put back in the habitat (#690), so its lines and totals disagree with every current layer. It also holds the rule under `default_tuned` alone, and comparing the tuned model with `default` under both sets of barriers needs all four combinations.

## Decided at the gate

Set by the owner in the issue (2026-12-29): the cutoff is an outlet drop of 0.5 m or more; a crossing with no measured drop keeps the province's result; BULK and MORR only; the 2026-12-19 build stays as it is.

Decided in this plan, each a mechanism:

- **No existing build is reused.** `fresh_default`'s BULK and MORR are from 2026-11-03 at `acc-v5`. `fresh_default_tuned`'s are at the current bundle hash (2026-12-28, `5c875557`) but read an older load of the fish observations and of the PSCIS assessments than the database holds now (findings). The four 2026-12-19 schemas are gone. All four are built at one commit from one load.
- **`default` gets a build of its own under the rule, as a new bundle `default_xing`** (`extends: default`, a byte copy of `default_tuned_xing`'s rules file, schema `fresh_default_xing`). The rules are evaluated on a group's working `crossings`, before the barriers are persisted; the recompute reads persisted barriers and never evaluates a rule. Editing the PSCIS rows of `default`'s schema by hand would leave marks no logged run made. It costs little: its downstream groups' barrier rows then seed `default_tuned_xing`, which `barriers_seed.R` cannot take from `default` or `default_tuned`.
- **Two closure runs and two two-group runs.** `default` and `default_xing` run in closure mode (13 groups each). BULK and MORR read seven other groups; `default_tuned` is seeded with those from `default`, and `default_tuned_xing` from `default_xing`, and each models BULK and MORR alone.
- **The builds go to scratch schemas `zz711_<config>`,** never to `fresh_default` or `fresh_default_tuned`: the first is the provincial build and the review map's next build reads the second.
- **Published at `s3://fresh-bc/habitat-trial/crossing-rule-2/fwa/v1`** (private), because each trial takes its own prefix (RUNBOOK §6d) and the `v1` in the path is the column contract's version, not the build's. Tiles stay contract version 2 and the table version 1.
- **The crossing layer is one GeoJSON file with a receipt,** at `s3://fresh-bc/habitat-trial/crossing-rule-2/crossings/v1/`, beside the export and not in its manifest: about 1,735 points need no tiles, and `.lnk_review_publish()` already sends, reads back and checks a directory with a receipt. Its columns are a written contract, version 1.
- **Not a provincial run,** so the pre-run gate is passed with a written `--pretest-note`, as #690 and #700 did.

## Phase 1: the bundle `default_xing`

- [ ] First, a library holding fresh 0.62.0 and crate 0.28.0, each installed from its tag with the commit recorded, used by the tests and the runs. (Review: moved from Phase 3, since `load_all()` refuses a fresh below 0.62.0 and no test runs without it)
- [ ] Tests first: in `test-lnk_config.R`, `default_xing` is `default` but for its barrier rules and schema (as `default_tuned_xing`'s test), its rules file is byte for byte `default_tuned_xing`'s, and it joins the lists of bundles with no paused species and with the old rearing maxima; in `test-lnk_vocabulary.R` it resolves to `default`'s four tokens
- [ ] `inst/extdata/configs/default_xing/`: `config.yaml`, `parameters_barrier_rules.csv`, `README.md`; checksums by hand, not `regen_provenance.R`. No vocabulary row is added and no other bundle's `config_hash` moves (compare every bundle's before and after)
- [ ] `default_tuned_xing`'s README: `barriers_seed.R` now takes its line-rule groups from a `default_xing` build
- [ ] Seeding: a test compares the loaded overrides and pipeline keys of `default_xing` and `default_tuned_xing` as `barriers_seed.R` does and finds them equal; `test-driver_config.R` runs the script for `default` to each and sees it refuse. (Review: the script connects to the database as soon as a pair is accepted, so the accepting half cannot run it)

## Phase 2: the crossing layer

- [ ] Contract `inst/extdata/crossing_layer_v1.yaml`: one point per PSCIS crossing the builds placed in BULK and MORR, in longitude and latitude, where link placed it on its stream. Columns: `stream_crossing_id`, `watershed_group_code`, `blue_line_key`, `downstream_route_measure`, `outlet_drop` (absent where not measured; 0 is measured), `province_result`, `province_status`, `correction` (a reviewer's, absent where none), `decided_by` (which of the rule's sources decided), `barrier_province` and `barrier_rule` (0 or 1, from the persisted barriers), `change` (`stops`, `starts`, `same`), `main_flow` (0 where the crossing is on a side channel, which no barrier set holds). `decided_by` reads `remediated` for a remediated crossing with a measured drop, which no rule matches and which is passable (review)
- [ ] The contract says which assessments are not in the layer: those link places on no stream, which no build counts. On the 2026-12-28 build that is 216 inside BULK (133 with a drop) and 2 inside MORR; the evidence README gives this build's count (review)
- [ ] Tests first, then `.lnk_crossing_layer_build()` in `R/lnk_crossing_layer.R` (`pretest_inputs.csv` rows for it and the contract). Internal, not exported: one driver calls it. (Review) It reads the two schemas' persisted `pscis`, `barriers` and `streams` (the point's place on its line, and main flow or side channel, which `pscis` does not hold; review), the PSCIS assessment table and the correction file. It refuses: groups whose newest builds are unfinished, or of another bundle than named; a PSCIS assessment table whose content md5 is not the one both builds logged; a placement that differs between the two; a barrier with no placement; a barrier flag that does not follow from the crossing's own drop, status and correction; any row in `crossing_assessments_link.csv`, which decides over all three and is empty today (review)
- [ ] Live tests through `local_test_schema()`; mutations proved: a flipped barrier row, a drop moved across 0.5 m, a changed md5 each refused
- [ ] Driver `data-raw/habitat_crossings_publish.R` (BUILD, then `LNK_PUBLISH=1`), through `.lnk_review_publish()`

## Phase 3: the four builds

Runs from a clean detached worktree at the commit that ends Phase 1, so Phase 2 can be written while it runs. About 3.5 hours: 84, 20, about 90 and 20 minutes from the 2026-12-19 and 2026-12-28 minutes.

- [ ] No other session is modelling in the database, and its free disk is over 50 GB. **No input table is reloaded** (review: other work reads them, and the four builds need only one shared load, which the database holds since 2026-12-29). Where the vintage check refuses, the run goes on with a written `--preflight-note`, as #700's did
- [ ] `working_bulk` and `working_morr` are kept tables of the 2026-12-29 review build, and these runs replace them. Before the first run, confirm that `zz700_kept.bulk` and `.morr` still hold their copies (42,534 and 28,868 segments), and record it (review)
- [ ] A chain script in `data-raw/logs/crossing_rule_711/` (from #700's `run.sh`): `init`, which sets each bundle's schema to `zz711_<config>` before `lnk_persist_init()` and refuses any other name (review: `default`'s own schema is `fresh`, which holds another bundle's builds, and #700's `init` would alter its tables); `default` (closure of BULK and MORR), `seed_tuned`, `default_tuned` (exact), `default_xing` (closure), `seed_tuned_xing`, `default_tuned_xing` (exact), `verify`; statement bound 90 minutes, `--pretest-note`, `--run-label=711`; stops at the first step that fails, and names the groups each run finished
- [ ] `study_area_verify.sql` passes on each run (`schema=zz711_<config>`, 13, 2, 13 and 2 groups expected); no downstream check is overridden for BULK, MORR, KISP, KLUM or LSKE. The groups the line rule added to a closure run may carry its own override note, by design: MSKE, USKE, LNAR, NASR and UNAR read groups outside the run (review); and the four runs' `log_input` names one version or content md5 per input table

## Phase 4: what the rule moves, and what it must not

- [ ] `measure.R` from #630's, taking the two configs' names: for each pair (`default` with `default_xing`, `default_tuned` with `default_tuned_xing`), segments, access, every habitat table and every barrier but PSCIS crossings are equal; the PSCIS barriers are the set worked out from drop, status and correction; the marks follow from them. The tuned pair models two groups and holds seven seeded ones, with no placements, so the expected set runs over the groups both modelled, and the groups held are the modelled and the seeded (review)
- [ ] Across the pairs: segments and access equal between `default` and `default_tuned`, and, in BULK and MORR, the same PSCIS barriers under each rule set
- [ ] The count the issue asks for: how many of BULK and MORR's assessed barriers stop being barriers (870 of 1,145 on the last build), by the reason each stays or goes. A different count is explained crossing by crossing against `crossing_rule_630/measure/crossings.csv`
- [ ] The main rivers are in: `default_tuned`'s rearing on the Bulkley and Morice main stems equals `fresh_default_tuned`'s 2026-12-28 build but where the newer inputs move it, each difference named

## Phase 5: export, tiles, table, crossings; read back

- [ ] No file a build reads changed between the builds' commit and the export's (`git diff` over `R/`, `inst/extdata/`, `DESCRIPTION`, named in the evidence)
- [ ] From a clean detached worktree at a named commit (untracked planning files count as a dirty tree, which PUBLISH refuses; review), BUILD into an empty root: `habitat_publish.R --root=<dir> --configs=default:zz711_default,default_xing:zz711_default_xing,default_tuned:zz711_default_tuned,default_tuned_xing:zz711_default_tuned_xing --wsgs=BULK,MORR --tiles --rollup`. The crossing layer is built from the same worktree
- [ ] Before publishing: each tiles file at zoom 14 against its schema's rows (#630's `check_tiles.R`), and the table against `lnk_rollup_wsg()` on each schema and against Phase 4's token kilometres (#631's `check.R`, four configs, its edited copies still failing)
- [ ] Build the crossing layer from `zz711_default` and `zz711_default_xing`; its `stops` count equals Phase 4's
- [ ] PUBLISH the root with `--first`, then the layer. Read every object back against its md5 or sha256; an unsigned request for the manifest and for each tiles, table and layer file is refused
- [ ] The 2026-12-19 prefix is untouched: its object listing (key, ETag, last modified) is the same before and after

## Phase 6: evidence and docs

- [ ] `data-raw/logs/crossing_rule_711/README.md`: the question, the runs, the counts, spawning and rearing km by barrier token for the four side by side, the addresses, the files
- [ ] `research/barrier_rules.md` (2,991 words, against a 3,000 limit): replace the 0.5 m paragraph's numbers with this build's, not add to them
- [ ] RUNBOOK §6d (the new trial prefix, the crossing layer), §2a where it names the scenario bundle, §7 (the bundle list: an entry for `default_xing`, and the line saying `barriers_seed.R` refuses to seed `default_tuned_xing`; review); `CLAUDE.md` status; a `NEWS.md` bullet under the development heading, no version changed, `Bump: minor` in the pull request

## Owed at the end (reported, done after merge)

- [ ] Tell the map that reads the trial the new prefix, the four config names, the table and the crossing layer's columns
- [ ] The pre-run gate before the next provincial run (`R/` and `inst/extdata/` change)
- [ ] Drop the four `zz711_*` schemas, the build worktree and the local export root, on the owner's word

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the bundle by its tests and every other bundle's unchanged hash; the builds by the verifier and one input load across four runs; the rule by Phase 4's equalities, which fail on anything but PSCIS crossings and the marks they set; the tiles, table and layer by reading the files back against the schemas, each check shown to fail on an edited copy.
