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
(`GATE=coordinator`). Everything below was decided in the plan; the owner's forks are under `## Answered at the plan gate (the owner, in #480's body, 2026-12-04)

1. **Table version:** (a) knowledge's tag `v0.7.0`, `data/thresholds.csv` read from the repository at the tag, its
   md5 and the tag in the bundle's provenance.
2. **How a MAD-fitted rule reaches `default_tuned`:** (b) `default_tuned` puts every group on `mad` (its own
   `parameters_habitat_method.csv`, every group of the presence table). No rule-level `mad:` and no rules-builder
   change for it. GR rearing, fitted on width, runs on `default`'s MAD floor (decision 4).
3. **Discharge:** (a) keep wet, said in the research file; **and file a knowledge issue** to tune on wet's
   discharge on the minimal network.
4. **Rows the table does not fit:** (a) `default`'s values; link's own calibrations (BT 0.1349, the BT, GR, RB and
   KO MAD minima) retire.
5. **Which pick:** (a) the table's `value`, `holds_196` per row in the research file; **except BT spawning's
   gradient, which keeps `default`'s 0.0549** (the 0.25 pick is refit in knowledge).
6. **Network:** (a) accept the minimal-network tuning and say so; **and file a knowledge issue** to tune on the
   full network.
7. **Near-river scope:** (a) take the published scope (`both` for BT spawning and CH, CO, ST rearing), through
   `default_tuned`'s own `dimensions.csv` and `rules.yaml`.
8. **MAD maxima on rule-level floors:** moot under 2 (b).
9. **#342's species:** (a) bull trout, at the stage that moves most in PARS.
10. **Batch 18 builds:** (a) all three bundles (`default_mad`, `default`, `default_tuned`) on the five groups and
    their closures, with the 240 group-minute stop per bundle.
11. **Batch 18's line-rule groups** (asked 2026-12-04, when the five groups' 19-group closure plus the 50 groups
    `study_area_run.sh` adds by the line rule came to about 300 group-minutes a bundle at m4's speed, past the
    240 stop): **seed from `default`**. Build `default` with its line-rule groups into `zz480_default`; give
    `default_tuned`'s and `default_mad`'s schemas those groups' barrier rows from it (the three share the `cut`
    and `acc` tokens), so those two model only the closure. The owner: if it works as expected, it is worth
    having for cypher runs too, since we will often run several bundles; and it must be findable so it is not
    reinvented, so the mechanism goes in the RUNBOOK (§8d) and uses what exists (`lnk_scenario_export()` to a
    local root, `lnk_downstream_files()` / `lnk_downstream_load()`) rather than a new copy path.

## Phase 1: Batch 17: `default_tuned`'s thresholds from knowledge's table (#346, #343, #322)

Decisions 1 to 7 above, as answered.

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 480 480-backlog-move-12-thresholds-from-knowledg --batch 17`
      (`T` from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch:
      write the line under `## Open decisions` and stop
- [x] Write `data-raw/thresholds_knowledge_fill.R`: reads `data/thresholds.csv` at the pinned version (decision 1)
      by URL, refuses a row whose `config` is not `default` or whose `link_parameter` is not a column of
      `parameters_habitat_thresholds.csv`, maps each `fitted` row's `link_parameter` and `value` into
      `default_tuned`'s file (`river_measure` sets `<stage>_river_measure`; `exception_q` and `exception_d` fill
      `<stage>_river_discharge_min` and `<stage>_river_distance_max`), fills only `fitted` rows, clears a pair
      whose exception is NA in a fitted rule, clears `<stage>_river_channel_width_min` where the measure is
      `discharge`, and fills the rest per decision 4
- [x] Test it in `tests/testthat/test-thresholds_knowledge_fill.R` on a fixture of the table: a fitted row lands
      in its column, `river_measure` becomes `discharge`, an NA exception in a fitted rule clears the pair, an
      `underpowered` row and a `no_response` row leave `default`'s value (or the kept one), an unknown
      `link_parameter` refuses; restore one defect and see the test go red
- [x] Per decisions 2 (b) and 7 (a): `default_tuned/parameters_habitat_method.csv` with `mad` for every group of
      the presence table (a test refuses a `cw` fallback); `default_tuned` gets its own `dimensions.csv`
      (`default`'s with the published near-river scope on BT spawning and CH, CO, ST rearing) and `rules.yaml`,
      `rules:` and `dimensions:` entries and provenance in `config.yaml`, a `lnk_rules_build()` call for it in
      `data-raw/build_rules.R`, a test that its `rules.yaml` equals a fresh rebuild, a diff of the rules against
      intent. Update the tests that assume `default_tuned` shares `default`'s rules (`test-lnk_config.R`) and reads
      no discharge on `cw` (`test-lnk_discharge.R`)
- [x] Regenerate `default_tuned/parameters_habitat_thresholds.csv`; update `config.yaml`'s description and
      provenance (source knowledge; the tag and knowledge commit in `upstream_version` / `upstream_sha`, the
      table's md5 in a note, the fixed fields `lnk_config_verify` checks recomputed) and the bundle `README.md`
- [x] Add the bundle variant to `data-raw/habitat_variants_build.R` (`equals_bundle=<bundle>`, no column, set or
      dims; every species with that bundle's thresholds, rules, method table and discharge) and its score path,
      with a test on a two-group fixture or a dry run; `data-raw/habitat_score/README.md` documents it
- [x] Check on PARS and BULK (between them BT, GR, CH, CO, ST): classify the new `default_tuned` as a bundle variant
      on `default`'s segmentation, rearing and spawning km per species against `default`, every difference traced
      to a filled row; `habitat_validate.R` on the same builds
- [x] Link's size-matched use rate beside the table's pick for each filled MAD floor (the check the owner kept),
      from `habitat_variants_score.R` on the held-out roles of #331 (`wsg_roles_331.csv`), into
      `research/habitat_thresholds.md`; done before the ladders retire
- [x] Retire the per-threshold ladders in `data-raw/habitat_variants_build.R` and `_score.R` (ladder rows and the
      `variants_*.csv` files that hold only ladders); keep the bundle variant, model-only variants and the roles
      file the use-rate check reads; `README.md` there names what survives
- [x] `data-raw/habitat_validate.R`, `habitat_validate_inputs.R` and `habitat_variants_score.R` read knowledge's
      published absences by URL at the pinned version in place of `LNK_KNOWLEDGE_DIR`, or say why a file has no
      published copy
- [x] Rewrite `research/habitat_thresholds.md` as the state now: the values come from knowledge's table at the
      pinned version, per row `holds_196`, the discharge and network they were tuned on (decisions 3, 6), the
      near-river scope (decision 7), the shared tokens, which link calibrations retired; `research/README.md` row
- [x] Draft the knowledge issue that takes over #343 and #322 (RB, KO and WCT, and GR spawning, tuned in a later
      run) into `findings.md`; file the two knowledge issues the owner asked for (decision 3: tune on wet's
      discharge on the minimal network; decision 6: tune on the full network), after searching knowledge for
      existing ones
- [ ] NEWS bullet under the development heading; `devtools::test()`, `lintr` per file against main,
      `pkgdown::check_pkgdown()` if an export moved; `/code-check`; commit with these ticks

## Phase 2: Batch 18: flow coverage reported, and `default_mad` on five groups (#387, #389)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 480 480-backlog-move-12-thresholds-from-knowledg --batch 18`
      (`T` from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch:
      write the line under `## Open decisions` and stop
- [x] Test first (`test-lnk_preflight_discharge.R`, `test-lnk_log.R`): one internal counter, per group, of the FWA
      lines (distinct `linear_feature_id`, #387's edge types) in groups that read flow by
      `.lnk_discharge_read_each()` (method `mad`, a rule-level `mad:`, or a pair measured by discharge) and how many
      have none in the bundle's `discharge_source` with the fill the run applies; a `cw` group reading no flow
      counts 0 of 0
- [x] Two log columns on `<schema>.log` beside `discharge_source` and `discharge_fill` (`lnk_persist_init()` adds
      them to an existing log; a row from before reads NULL), written at run open from the counter
- [x] `lnk_preflight_discharge()` prints the same counts for a bundle and a set of groups through a new optional
      argument that leaves `.lnk_discharge_join()`'s bare call working; information only, never refuses (a test
      pins that it returns `ok` with lines missing flow)
- [x] `inst/extdata/configs/default_mad/`: `config.yaml` (`extends: default`, `schema: fresh_default_mad`,
      `discharge_source: wet`, `discharge_fill: true`, a `files: parameters_habitat_method` entry and its
      provenance), `parameters_habitat_method.csv` with `mad` for every group of `wsg_species_presence.csv` (246
      rows, a superset of the 241 the run touches; a test refuses any group falling back to `cw`), `README.md`
      saying an unlisted group falls back to `cw` and what `mad` drops (lines with no wet value, the MAD caps CH 100,
      CO 40, ST 60, WCT spawning 59.15); `configs/README.md` regenerated by `data-raw/dictionary_readme_build.R` (it renders dictionaries only and names no bundle: unchanged)
- [x] `lnk_vocabulary_resolve(lnk_config("default_mad"))` returns `default_tuned`'s tokens; if it does not, a
      `next` row in `vocabulary.csv` with `Bump: minor` in the PR body
- [x] Host readiness, stated before spend: wet's annual pick loaded (`lnk_preflight_discharge()`), fresh at the
      `Imports:` floor (this Mac's shared library may lag: a scratch library with `R_LIBS`), the five groups'
      one-level line-rule groups (`study_area_wsgs.R --line-added`) and their group-minutes from the last run
- [x] Run decisions written into `progress.md` above the launch: config `default_mad`, schema
      `fresh_default_mad`, the closure that resolves, species from config × presence, `--refresh-primitives` no,
      the pre-run gate overridden with `--pretest-note` naming a five-group proof, in each schema the run writes,
      each created first (`CREATE SCHEMA`); scratch schemas named `zz480_*`, which the gate never takes as an
      ancestor
- [x] Build per decision 10: the five groups and their line-rule groups into `fresh_default_mad`
      (`study_area_run.sh --config=default_mad`), then (a) `default` and Phase 1's `default_tuned` the same way
      into `zz480_default` and `zz480_default_tuned`, or (b) both classified as bundle variants on
      `fresh_default_mad`'s segmentation; group-minutes scaled by `host_speeds.tsv`; stop and write under
      `## Open decisions` if a bundle's closure passes 240 group-minutes. If Phase 1 is still waiting on its
      decisions, compare against `default` alone and say so
- [x] The log reads `config_name = default_mad`, `discharge_source = wet`, `discharge_fill = true` and the coverage
      counts for each group; under wet, close to no MAD line without flow
- [x] Control: `lnk_preflight_discharge(lnk_config("<scratch bundle path>"), BULK)` on an uncommitted copy of
      `default_mad` with `discharge_source: fwapg` reports its MAD lines without flow (fwapg has none outside the
      Fraser, Peace and Columbia), proving the report fires (`study_area_run.sh` takes only a named config);
      nothing persists
- [x] Rearing and spawning km per species for the five groups, `default_mad` against `default` and
      `default_tuned`, into `data-raw/logs/default_mad_389/` with a README; a section in
      `research/habitat_discharge_models.md`
- [x] NEWS bullet; the RUNBOOK §7 line for the coverage columns and `default_mad`; tests, lint, `/code-check`;
      commit with these ticks

## Phase 3: Batch 19: the PARS vignette from each config's own geometry (#390, #342)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 480 480-backlog-move-12-thresholds-from-knowledg --batch 19`;
      on a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under
      `## Open decisions` and stop
- [x] `data-raw/wsg_vignette_data.R` reads the grayling layer's geometry from `fresh_default.streams` and keeps
      each config's tokens on its own segments; any cross-config comparison joins on measure overlap per
      `blue_line_key` as `data-raw/habitat_diff_segments.R` does; the segmentation guard goes once nothing joins
      on `id_segment`; the vignette's `n_gronly` count and caption, and `data-raw/readme_figure.R` (which reads
      `layer = "streams"`), move to the split layers, the count from a measure-overlap join cached in `data-raw/`
- [x] Classify PARS under `default` and Phase 1's `default_tuned` on one segmentation (the bundle variant), the
      species per decision 9 at the stage that moves most; pick the sub-basin where it reads on a map
- [x] The vignette section: the threshold rows that changed (from knowledge's table at the pinned version), maps of
      the sub-basin side by side, the km difference; data cached through `data-raw/` with a `stopifnot()` on
      every number the prose quotes; no issue numbers in the vignette
- [x] `data-raw/readme_figure.R` draws the README figure from that cache (two configs side by side), checked at
      its published width; the README caption says what it shows
- [x] Render the article before and after, diff its text and attributes; install the branch before
      `pkgdown::build_article()`; NEWS bullet; `/code-check`; commit with these ticks

## Owed at the end (reported, done after merge)

- [ ] File the knowledge issue drafted in `findings.md` on the owner's word, then mark #343 and #322 done by
      hand pointing at it
- [ ] The pre-run gate before the next provincial run (`R/`, `inst/extdata/` changed)
- [ ] The province-wide `default_mad` run beside the other bundles (#389's last item), on the operator's word
- [ ] Drop the scratch schemas and worktrees Phases 2 and 3 leave, named in `progress.md`

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`): 4 rounds, 5 reviewers, ended on an enumeration (`review-verdict.md`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the fill script by its fixture test and a defect restored; `default_tuned` by a
one-group build whose every km difference traces to a filled row; the coverage report by both answers (BULK on
fwapg reports lines without flow, on wet close to none); `default_mad` by its five-group log rows and its km
against the two other bundles at one commit; the vignette by its `stopifnot()` checks and a before/after render
diff.
