# Task: Backlog move 12: Thresholds from knowledge's published table, MAD everywhere, and the PARS vignette (#480)

**If we do it:** `default_tuned` reads knowledge's versioned thresholds, a MAD-everywhere bundle is proven on
five groups, and the vignette shows the difference. **If we never do:** link keeps a second calibration harness
beside the evidence it reads.

**No longer waiting** (2026-12-03): the owner decided in knowledge's baselines review that knowledge's tuning
sets link's flow numbers, link reading `data/thresholds.csv`; link's size-matched use rate is reported beside it
as a check. The owner also asked for batch 18 (#387, #389) to go ahead now on today's minima.

Members: batch 17 #346, #343, #322; batch 18 #387, #389; batch 19 #390, #342. One phase per batch, one PR.

## Decided at the gate

No plan gate in this pane: this park was launched by `/backlog-dispatch` under a running coordinator
(`GATE=coordinator`). Everything below was decided in the plan; the owner's forks are under `## Open decisions`.

- **The flow method** (the owner, 2026-12-03, in knowledge's baselines review): knowledge's tuning pick sets
  link's flow numbers; link's size-matched use rate is a check beside it, not a second setter.
- **Batch 18 runs on today's minima** (the owner, 2026-12-03): `default_mad` extends `default` and reads its
  thresholds unchanged, so it does not wait on batch 17's values.
- **What knowledge's table holds, measured 2026-12-03** (tag v0.7.0, `data/thresholds.csv`, 43 rows; corrected by
  the plan review, which read `river_measure` and `near_river_scope` the planning pass had misread as blank): fitted
  rules for BT rearing (MAD floor 0.35, gradient 0.1049) and spawning (width 2, gradient 0.25, a near-river pair
  of 1 m³/s within 500 m), CH rearing (MAD 0.75, gradient 0.09, pair 3 m³/s within 1,000 m), CO rearing (MAD 0.1,
  gradient 0.0549, pair 3 m³/s within 2,000 m), GR rearing (width 1.5, gradient 0.0549) and ST rearing (MAD 0.5,
  gradient 0.0849, pair 1 m³/s within 250 m); WCT rearing is `underpowered`; every spawning stage but BT's is
  `no_response`; RB and KO are `not_modelled` (paused in the build it was tuned on). Every row was tuned on
  link run `20261102_203300-60ab009d`, tokens `cut-min acc-v5 grad-seg q-fwapg`: the minimal network and
  fwapg's discharge. Every near-river row (`exception_q`, `exception_d`, 14 rows, NA values included) carries
  `river_measure = discharge`; BT spawning, CH, CO and ST rearing carry `near_river_scope = both`. An NA
  exception inside a `fitted` rule (BT and GR rearing) means the rule has no pair (`rule` ends `|none`). Nothing is in the bucket (`s3://fresh-bc/knowledge/` holds `fdis/` and `nuseds/` only).
- **#343 and #322 cannot be filled from the table** (RB and KO not modelled, WCT underpowered, GR spawning no
  response). #346's own plan transfers them to knowledge; this move drafts that knowledge issue and closes
  neither (see Owed).
- **#342's premise moved:** the table's BT rearing gradient is 0.1049, `default`'s value, so the 0.1049 → 0.1349
  change #342 was written to show is gone. The vignette shows whichever stage the filled `default_tuned` moves
  most in PARS, measured (GR rearing's gradient goes 0.0349 → 0.0549 on a `cw` rule, so it is the likely one).
- **The fill** (mechanism, from the review): only `status = fitted` rows fill (`underpowered` WCT values never do);
  `<stage>_river_measure` is set to `discharge` as the table gives it (blank means fresh's `model`, which stops
  `frs_params()` for BT spawning and silently keeps `default`'s 15 m for CH), and the stage's
  `<stage>_river_channel_width_min` is cleared; an NA exception in a fitted rule clears that stage's pair.
  Filling a discharge-measured pair makes `.lnk_discharge_read_rules(default_tuned)` true, so wet's discharge and
  the fill load for every group and `log.discharge_fill` reads true; this is expected and said in the NEWS.
- **The harness gains a bundle variant** (mechanism, from the review): `habitat_variants_build.R` today varies one
  species and one column per row, and `set` may name only `*_mad_*` and `*_river_*` cells. Phase 1 adds a row
  kind, `equals_bundle=<bundle>` with no column, set or dims, that classifies every species with that bundle's own
  thresholds, rules, method table and discharge, before any ladder retires. Phases 1 to 3 use it.
- **The coverage counts are one counter** (mechanism, from the review): distinct `linear_feature_id` on edge types
  1000, 1050, 1100, 1150, 1250, 1350, 2000, 2300 (#387's set), joined to `.lnk_discharge_sql()` with the fill the
  run would apply, for groups `.lnk_discharge_read_each()` says read flow (method `mad`, a rule-level `mad:`, or a
  pair measured by discharge). The log row opens before prepare builds the working streams
  (`R/lnk_pipeline_run.R:203` against `:253`), so the counter reads FWA lines, not working streams, and
  `lnk_preflight_discharge()` and the log both call it.
- **No vocabulary row** (mechanism): the flow axis's spec is `discharge_source` and `discharge_fill` only, and the
  vocabulary's header says threshold tuning and width against flow get no token. So `default_mad` resolves to
  `default_tuned`'s four tokens and `default_tuned`'s new thresholds move none. Batch 18 checks this with
  `lnk_vocabulary_resolve()` rather than assuming it. Consequence, said in the research file and the knowledge
  draft: `default_mad` and `default_tuned` (before and after this move) share all four tokens, so anything keyed by
  token alone conflates them; `config_name` and `config_hash` tell them apart.
- **The five-group proof** (from #389's body): PARS, ELKR, LNIC, BULK, MORR, schema `fresh_default_mad`,
  `discharge_source: wet`, `discharge_fill: true`, a BULK control on fwapg in an uncommitted scratch bundle.
- **Mechanism:** the comparison against `default` and `default_tuned` is built at this branch's commit into scratch
  schemas, not read from `fresh_default` (built 2026-11-03 at `acc-v5`; the bundles are at `acc-v9` now).

## Open decisions

Decisions 6 to 10 come from the plan review.

1. **Which version of the table `default_tuned` is pinned to.** (a, recommended) knowledge's tag `v0.7.0`:
   `data/thresholds.csv` read from the repository at the tag (it is public), its md5 and the tag recorded in the
   bundle's provenance; (b) wait for knowledge to upload `knowledge/thresholds/v1` to the bucket and pin the
   manifest's object version. Nothing is uploaded yet, so (b) waits on the owner's word in knowledge.
2. **How a MAD-fitted rule reaches `default_tuned`, whose every group sizes streams by width.** The table fits BT,
   CH, CO and ST rearing as MAD floors. link chooses `cw` or `mad` per watershed group, not per species, so a
   filled `rear_mad_min` moves nothing on a `cw` group. (a) fill the values; the floors stay inert until a group
   moves to `mad`, and `default_tuned` then differs from `default` only in gradients, widths and near-river
   pairs (BT rearing would equal `default`); (b) `default_tuned` puts every group on `mad`, as `default_mad`
   does, so GR rearing (fitted on width) runs on a MAD floor the table does not give; (c, recommended)
   `lnk_rules_build()` emits a rule-level `mad:` test on each species × stage whose published rule is a MAD
   floor (fresh already applies one on a `cw` group), with that stage's width minimum cleared, so each rule
   runs as published. (c) is a rules-builder change and a rules regeneration; (a) is a data edit.
3. **The discharge the floors are read on.** The table was tuned on fwapg's discharge on the minimal network;
   `default_tuned` reads wet's, on the full network. (a, recommended) keep wet and say so in the research file:
   where both value a location they agree (#331: BT P10 0.075 wet, 0.076 fwapg), and the difference was coverage;
   (b) `default_tuned` reads fwapg, as the table did, and loses flow on the nine Skeena groups fwapg lacks.
4. **Rows the table does not fit.** (a, recommended) take `default`'s values, so `default_tuned` departs from
   `default` only where the published tuning does; link's own calibrations (#284, #302, #331: BT 0.1349, the
   GR, RB and KO MAD minima) retire with the ladders; (b) keep link's calibrated values in those rows.
5. **Which pick.** (a, recommended) the table's `value` (the one-standard-error pick), with `holds_196` carried
   into the research file per row; (b) the 1.96 pick (`rule_196`), which keeps `default` for BT spawning, GR and
   WCT and moves CO to width 1.5 at 4 %.

6. **The network and gradient the rules were tuned on.** Every row was tuned on segment gradients of the minimal
   network (`cut-min`); `default_tuned` classifies on the full network (`cut-full-top-5`), where a threshold tuned
   on the minimal network is not tuned (rearing rises there). It matters most for BT spawning's gradient,
   0.0549 → 0.25. (a, recommended) accept it and say so in the research file and the knowledge draft;
   (b) `default_tuned` extends `default_parent` (the parent's gradient on the full network), which runs only where
   `streams_parent` exists; (c) ask knowledge to tune on the full network next and fill nothing until then.
7. **CH rearing's near-river scope.** The table gives CH (and CO, ST rearing, BT spawning) scope `both`, the pair on
   every stream line; `default` scopes CH to through-wetland lines (`rear_near_river = wetland_flow`), because
   `both` added 275.6 km at 5 % of the core rate and was refused in `default` (#364). The scope is a
   `dimensions.csv` column, so taking it needs `default_tuned`'s own dimensions and rules. (a) take the published
   scope; (b, recommended) keep `default`'s scope and say the departure in the research file.
8. **MAD maxima on rule-level floors** (only under decision 2 (c)). The published rules have no maximum; `default`
   carries `rear_mad_max` CH 100, CO 40, ST 60, which on a `cw` group would be a new cap the width model never had.
   (a, recommended) emit 9999, as published; (b) keep `default`'s maxima.
9. **#342's species.** BT spawning moves under every option (gradient 0.25 and a pair), BT rearing moves under
   decision 2 (c), GR rearing's gradient moves too. (a, recommended) bull trout, as #342 is titled, at the stage
   that moves most in PARS; (b) whichever species × stage moves most.
10. **What batch 18 builds.** #389 asks for `default_mad` on five groups (estimated 47 min). Comparing it with
   `default` and `default_tuned` at this commit means three bundles, each with the five groups' closures and their
   one-level line-rule groups: about 120 to 160 group-minutes each, 6 to 8 hours serial on the dispatcher.
   (a, recommended) build all three, in that order, with the 240 group-minute stop per bundle; (b) `default_mad`
   alone into `fresh_default_mad` and compare against `default` and `default_tuned` classified on its segmentation
   with the bundle variant (one build, a like-for-like habitat comparison, no second and third closure).

## Phase 1: Batch 17: `default_tuned`'s thresholds from knowledge's table (#346, #343, #322)

Reads Open decisions 1 to 5 from the issue body's `### Answered at the plan gate` first.

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 480 480-backlog-move-12-thresholds-from-knowledg --batch 17`
      (`T` from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch:
      write the line under `## Open decisions` and stop
- [ ] Write `data-raw/thresholds_knowledge_fill.R`: reads `data/thresholds.csv` at the pinned version (decision 1)
      by URL, refuses a row whose `config` is not `default` or whose `link_parameter` is not a column of
      `parameters_habitat_thresholds.csv`, maps each `fitted` row's `link_parameter` and `value` into
      `default_tuned`'s file (`river_measure` sets `<stage>_river_measure`; `exception_q` and `exception_d` fill
      `<stage>_river_discharge_min` and `<stage>_river_distance_max`), fills only `fitted` rows, clears a pair
      whose exception is NA in a fitted rule, clears `<stage>_river_channel_width_min` where the measure is
      `discharge`, and fills the rest per decision 4
- [ ] Test it in `tests/testthat/test-thresholds_knowledge_fill.R` on a fixture of the table: a fitted row lands
      in its column, `river_measure` becomes `discharge`, an NA exception in a fitted rule clears the pair, an
      `underpowered` row and a `no_response` row leave `default`'s value (or the kept one), an unknown
      `link_parameter` refuses; restore one defect and see the test go red
- [ ] Per decision 2: (a) nothing more; (b) `default_tuned/parameters_habitat_method.csv` with `mad` for all 241
      groups; (c) `default_tuned` gets its own `dimensions.csv` (`default`'s plus the new column) and `rules.yaml`,
      `rules:` and `dimensions:` entries and provenance in `config.yaml`, a `lnk_rules_build()` call for it in
      `data-raw/build_rules.R`; the builder emits the rule-level `mad:` (maximum per decision 8) on every
      inheriting rule of the stage, the stream rule and the 1050/1150 rule, never the river-polygon, lake or wetland
      rules, with a test that checks so and a test that `default_tuned`'s `rules.yaml` equals a fresh rebuild;
      the dictionary row; a diff of the rules against intent. Decision 7 (a) uses the same machinery for the scope.
      Update the tests that assume `default_tuned` shares `default`'s rules (`test-lnk_config.R:314-329`) and reads
      no discharge on `cw` (`test-lnk_discharge.R:194-216`); revisit `.lnk_hv_stage_min()`
      (`R/lnk_habitat_validate.R:1053-1058`), which relaxes size to the CSV minimum and never a rule-level `mad`;
      note that the export's `rearing_ratio_cw` goes NULL for a stage with no width minimum
- [ ] Regenerate `default_tuned/parameters_habitat_thresholds.csv`; update `config.yaml`'s description and
      provenance (source knowledge; the tag and knowledge commit in `upstream_version` / `upstream_sha`, the
      table's md5 in a note, the fixed fields `lnk_config_verify` checks recomputed) and the bundle `README.md`
- [ ] Add the bundle variant to `data-raw/habitat_variants_build.R` (`equals_bundle=<bundle>`, no column, set or
      dims; every species with that bundle's thresholds, rules, method table and discharge) and its score path,
      with a test on a two-group fixture or a dry run; `data-raw/habitat_score/README.md` documents it
- [ ] Check on PARS and BULK (between them BT, GR, CH, CO, ST): classify the new `default_tuned` as a bundle variant
      on `default`'s segmentation, rearing and spawning km per species against `default`, every difference traced
      to a filled row; `habitat_validate.R` on the same builds
- [ ] Link's size-matched use rate beside the table's pick for each filled MAD floor (the check the owner kept),
      from `habitat_variants_score.R` on the held-out roles of #331 (`wsg_roles_331.csv`), into
      `research/habitat_thresholds.md`; done before the ladders retire
- [ ] Retire the per-threshold ladders in `data-raw/habitat_variants_build.R` and `_score.R` (ladder rows and the
      `variants_*.csv` files that hold only ladders); keep the bundle variant, model-only variants and the roles
      file the use-rate check reads; `README.md` there names what survives
- [ ] `data-raw/habitat_validate.R`, `habitat_validate_inputs.R` and `habitat_variants_score.R` read knowledge's
      published absences by URL at the pinned version in place of `LNK_KNOWLEDGE_DIR`, or say why a file has no
      published copy
- [ ] Rewrite `research/habitat_thresholds.md` as the state now: the values come from knowledge's table at the
      pinned version, per row `holds_196`, the discharge and network they were tuned on (decisions 3, 6), the
      near-river scope (decision 7), the shared tokens, which link calibrations retired; `research/README.md` row
- [ ] Draft the knowledge issue that takes over #343 and #322 (RB, KO and WCT, and GR spawning, tuned in a later
      run, on wet's discharge if decision 3 keeps it) into `findings.md`
- [ ] NEWS bullet under the development heading; `devtools::test()`, `lintr` per file against main,
      `pkgdown::check_pkgdown()` if an export moved; `/code-check`; commit with these ticks

## Phase 2: Batch 18: flow coverage reported, and `default_mad` on five groups (#387, #389)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 480 480-backlog-move-12-thresholds-from-knowledg --batch 18`
      (`T` from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch:
      write the line under `## Open decisions` and stop
- [ ] Test first (`test-lnk_preflight_discharge.R`, `test-lnk_log.R`): one internal counter, per group, of the FWA
      lines (distinct `linear_feature_id`, #387's edge types) in groups that read flow by
      `.lnk_discharge_read_each()` (method `mad`, a rule-level `mad:`, or a pair measured by discharge) and how many
      have none in the bundle's `discharge_source` with the fill the run applies; a `cw` group reading no flow
      counts 0 of 0
- [ ] Two log columns on `<schema>.log` beside `discharge_source` and `discharge_fill` (`lnk_persist_init()` adds
      them to an existing log; a row from before reads NULL), written at run open from the counter
- [ ] `lnk_preflight_discharge()` prints the same counts for a bundle and a set of groups through a new optional
      argument that leaves `.lnk_discharge_join()`'s bare call working; information only, never refuses (a test
      pins that it returns `ok` with lines missing flow)
- [ ] `inst/extdata/configs/default_mad/`: `config.yaml` (`extends: default`, `schema: fresh_default_mad`,
      `discharge_source: wet`, `discharge_fill: true`, a `files: parameters_habitat_method` entry and its
      provenance), `parameters_habitat_method.csv` with `mad` for every group of `wsg_species_presence.csv` (246
      rows, a superset of the 241 the run touches; a test refuses any group falling back to `cw`), `README.md`
      saying an unlisted group falls back to `cw` and what `mad` drops (lines with no wet value, the MAD caps CH 100,
      CO 40, ST 60, WCT spawning 59.15); `configs/README.md` regenerated by `data-raw/dictionary_readme_build.R`
- [ ] `lnk_vocabulary_resolve(lnk_config("default_mad"))` returns `default_tuned`'s tokens; if it does not, a
      `next` row in `vocabulary.csv` with `Bump: minor` in the PR body
- [ ] Host readiness, stated before spend: wet's annual pick loaded (`lnk_preflight_discharge()`), fresh at the
      `Imports:` floor (this Mac's shared library may lag: a scratch library with `R_LIBS`), the five groups'
      one-level line-rule groups (`study_area_wsgs.R --line-added`) and their group-minutes from the last run
- [ ] Run decisions written into `progress.md` above the launch: config `default_mad`, schema
      `fresh_default_mad`, the closure that resolves, species from config × presence, `--refresh-primitives` no,
      the pre-run gate overridden with `--pretest-note` naming a five-group proof, in each schema the run writes,
      each created first (`CREATE SCHEMA`); scratch schemas named `zz480_*`, which the gate never takes as an
      ancestor
- [ ] Build per decision 10: the five groups and their line-rule groups into `fresh_default_mad`
      (`study_area_run.sh --config=default_mad`), then (a) `default` and Phase 1's `default_tuned` the same way
      into `zz480_default` and `zz480_default_tuned`, or (b) both classified as bundle variants on
      `fresh_default_mad`'s segmentation; group-minutes scaled by `host_speeds.tsv`; stop and write under
      `## Open decisions` if a bundle's closure passes 240 group-minutes. If Phase 1 is still waiting on its
      decisions, compare against `default` alone and say so
- [ ] The log reads `config_name = default_mad`, `discharge_source = wet`, `discharge_fill = true` and the coverage
      counts for each group; under wet, close to no MAD line without flow
- [ ] Control: `lnk_preflight_discharge(lnk_config("<scratch bundle path>"), BULK)` on an uncommitted copy of
      `default_mad` with `discharge_source: fwapg` reports its MAD lines without flow (fwapg has none outside the
      Fraser, Peace and Columbia), proving the report fires (`study_area_run.sh` takes only a named config);
      nothing persists
- [ ] Rearing and spawning km per species for the five groups, `default_mad` against `default` and
      `default_tuned`, into `data-raw/logs/default_mad_389/` with a README; a section in
      `research/habitat_discharge_models.md`
- [ ] NEWS bullet; the RUNBOOK §7 line for the coverage columns and `default_mad`; tests, lint, `/code-check`;
      commit with these ticks

## Phase 3: Batch 19: the PARS vignette from each config's own geometry (#390, #342)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 480 480-backlog-move-12-thresholds-from-knowledg --batch 19`;
      on a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under
      `## Open decisions` and stop
- [ ] `data-raw/wsg_vignette_data.R` reads the grayling layer's geometry from `fresh_default.streams` and keeps
      each config's tokens on its own segments; any cross-config comparison joins on measure overlap per
      `blue_line_key` as `data-raw/habitat_diff_segments.R` does; the segmentation guard goes once nothing joins
      on `id_segment`; the vignette's `n_gronly` count and caption, and `data-raw/readme_figure.R` (which reads
      `layer = "streams"`), move to the split layers, the count from a measure-overlap join cached in `data-raw/`
- [ ] Classify PARS under `default` and Phase 1's `default_tuned` on one segmentation (the bundle variant), the
      species per decision 9 at the stage that moves most; pick the sub-basin where it reads on a map
- [ ] The vignette section: the threshold rows that changed (from knowledge's table at the pinned version), maps of
      the sub-basin side by side, the km difference; data cached through `data-raw/` with a `stopifnot()` on
      every number the prose quotes; no issue numbers in the vignette
- [ ] `data-raw/readme_figure.R` draws the README figure from that cache (two configs side by side), checked at
      its published width; the README caption says what it shows
- [ ] Render the article before and after, diff its text and attributes; install the branch before
      `pkgdown::build_article()`; NEWS bullet; `/code-check`; commit with these ticks

## Owed at the end (reported, done after merge)

- [ ] File the knowledge issue drafted in `findings.md` on the owner's word, then mark #343 and #322 done by
      hand pointing at it
- [ ] The pre-run gate before the next provincial run (`R/`, `inst/extdata/` changed)
- [ ] The province-wide `default_mad` run beside the other bundles (#389's last item), on the operator's word
- [ ] Drop the scratch schemas and worktrees Phases 2 and 3 leave, named in `progress.md`

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the fill script by its fixture test and a defect restored; `default_tuned` by a
one-group build whose every km difference traces to a filled row; the coverage report by both answers (BULK on
fwapg reports lines without flow, on wet close to none); `default_mad` by its five-group log rows and its km
against the two other bundles at one commit; the vignette by its `stopifnot()` checks and a before/after render
diff.
