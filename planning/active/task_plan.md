# Task: Backlog move 21: fresh 0.57.0 (#533)

**If we do it:** link pins fresh 0.57.0 knowing the one output it changes (reservoirs in `lake_rearing`), drops a workaround fresh no longer needs, and reads its rules under UTF-8 whatever the locale. **If we never do:** link stays below fresh's fixes, and a later bump lands without the pre-run check against the changed `lake_rearing`.

One batch (29), one member: #511.

## Decided at the gate

No plan gate in this pane: a running coordinator dispatched this park (`park review`), so its plan gate reads this file and the review. Decided while planning (mechanism, one line of why each):

- **`.lnk_discharge_join()` keeps its own `ALTER TABLE ... ADD COLUMN`.** #511 item 2 says the `ADD COLUMN` can go once fresh types subqueries; it cannot simply go, because `.lnk_discharge_join()` never calls `frs_col_join()`: it adds the columns, NULLs them for the run's groups, then UPDATEs (R/lnk_discharge.R:329-350). Dropping the ALTER would fail the UPDATE on a table lacking the column, and swapping in `frs_col_join()` would lose the per-group reset that makes the join re-runnable (the variants harness moves a working table between fill states). What changes is the roxygen and the test comment, which give fresh's old typing as the reason; the reason now is the reset. #511's body item 2 is corrected at the PR.
- **One YAML reader for every package read, not only the rules read.** #511 names `lnk_config.R`'s rules read. Measured 2026-11-29: under `LC_ALL=C`, `yaml::read_yaml()` of `default`'s `rules.yaml` returns NULL (fresh's form returns its 11 species), and the same non-ASCII sits in 5 `config.yaml` files (read at R/lnk_config.R:195), `parameters_habitat_rules.yaml` and `research/bcfp_divergence_taxonomy.yml` (R/lnk_parity_annotate.R:77). So `.lnk_yaml_read(path)` (fresh's form: `yaml::yaml.load(readLines(path, encoding = "UTF-8", warn = FALSE), error.label = path)`) replaces all four `yaml::read_yaml()` calls in `R/` (lnk_config.R x2, lnk_scenario_export.R, lnk_parity_annotate.R), and a test refuses a new bare `read_yaml` in `R/`. `data-raw/` (11 calls) stays as it is: drivers, not the package, and out of the batch.
- **`DESCRIPTION` pins fresh `(>= 0.57.0)` and `NewGraphEnvironment/fresh@v0.57.0`.** The floor moves with the pin, as at 0.90.0 (#507), so `load_all()` refuses 0.56.0 and `lnk_preflight_fresh()` refuses a host below.
- **`data-raw/pretest_inputs.csv` is not edited unless a check refuses.** The gate reads fresh from the builds it compares against, so its range is v0.52.0..v0.57.0 (every `fresh_default` group's newest build is link 0.78.2 on fresh 0.52.0, 2026-11-03), not v0.56.0..v0.57.0: 12 fresh `R/` files changed, all mapped. `frs_feature_find.R` stays `none` (reached at v0.57.0 only through `frs_habitat_access()` and `frs_network_segment()`, both off link's path); `test-pretest.R:572-589` re-checks every fresh `none` row at the DESCRIPTION pin. The stale "v0.44.0 and v0.46.0" reasons stay: any edit to the file is a gate-rules change and voids every record (data-raw/pretest.R:608-610).
- **The full pre-run gate stays owed to move 17's launch; this move runs `pretest_run.sh --pick-only`** (the #507 precedent). A record made at this branch head survives only while nothing mapped lands before move 17 launches (pretest.R:605-624), and other moves land in parallel; the gate also refuses to start beside other sessions.
- **Measure from scratch libraries; the shared R library is not touched.** The installed fresh is `a6ef2e89` (fresh main, three commits past the `v0.57.0` tag `cc56d676`, no `R/`, `inst/` or `DESCRIPTION` change), so a build there stamps a `fresh_sha` no other host will have. Phase 2 installs each version alone into its own scratch library (`R CMD INSTALL -l` from a tag worktree, `FRESH_GIT_SHA` set), as `data-raw/logs/fresh_pin_507/run.sh` does. Reinstalling the shared library at the tag is host state, owed.
- **`data-raw/` YAML reads stay out of the locale fix.** `data-raw/pretest.R:85` reads `extends:` with `read_yaml` on the gate and launch path; under C that key survives for all 7 bundles (measured by the review). Under C, `yaml::as.yaml` also escapes non-ASCII values as `<U+00E9>`, so `lnk_rules_build()` run under C would write other bytes for a non-ASCII value: recorded in findings, not changed here.
- **#507's unfinished digest proof (NEWS 0.90.0's `__DIGESTS__`) is not folded in:** it measures another pin; this move's own digests are Phase 2's.
- **Release bump minor**: output changes (`lake_rearing` and lake hectares rise in groups with reservoirs).

## Open decisions

- **Do reservoirs in `lake_rearing` move a token?** The backlog row reserves this for the gate, and the vocabulary does not settle it: its "What stays out of tokens" bullet on results is about values a tuning chooses, not a fresh code change. Recommended: **no token moves.** No axis covers habitat flags (`cut`, `acc`, `grad`, `flow`; research/output_vocabulary.md:49-54), and a new `acc` row would claim access moved when it did not. The consequence: knowledge archives a setup by link's four tokens, so a re-model at 0.57.0 lands under the same tokens with a different `lake_rearing`, told apart only by `log.fresh_version` and `fresh_sha`. The alternative is a new habitat axis, which the vocabulary has never had. Phase 2 measures that nothing but `lake_rearing` moves before this is relied on.

## Phase 1: Batch 29: pin fresh 0.57.0 (#511)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 533 533-backlog-move-21-fresh-0-57-0 --batch 29` (T from `soul_published_tree`). On a non-zero exit, or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Read the owner's answers in #533's body (`### Answered at the plan gate`, if any), record them under "Decided at the gate", move them out of `## Open decisions` (the last one out takes the heading).
- [ ] `DESCRIPTION`: `fresh (>= 0.57.0)`, `Remotes: NewGraphEnvironment/fresh@v0.57.0`. The shared library holds 0.57.0 at `a6ef2e89` (code identical to the tag `cc56d676`): enough for `devtools::test()`, not for any stamped build (Phase 2).
- [ ] `R/lnk_preflight_fresh.R`: `test-lnk_preflight_fresh.R` passes at 0.57.0 (internal formals compared exactly; the comment at :206-208 already names v0.57.0).
- [ ] Locale: tests first (fail at HEAD). Under C, today's reads fail loudly for `default`, `bcfishpass`, `default_extrabreaks` ("missing required keys"), `default_tuned` and `default_minimal` ("argument is of length zero"), and silently for `default_rearbreaks` (returns with no species). (a) For every bundled config, `withr::with_locale(c(LC_CTYPE = "C"), lnk_config(<name>))` is identical to the UTF-8 load, and so are `lnk_vocabulary_resolve()`'s tokens where the config resolves (the acc digest hashes `cfg$species`, R/lnk_vocabulary.R:238); scope the locale around the call only. (b) `.lnk_yaml_read()` on a temp file holding an em-dash, under C, equals the UTF-8 read (covers the taxonomy and scenario manifest reads; `research/` is not in the built package). (c) A source scan refuses `read_yaml(` and `yaml.load_file(` in `R/` outside roxygen, skipping when `R/` is absent (the test-lnk_presence.R:178 pattern). Then `.lnk_yaml_read()` in `R/utils.R` (a gate row `any`; a `none` file would fail test-pretest's reach check), used at R/lnk_config.R:126 and :195, R/lnk_scenario_export.R:36, R/lnk_parity_annotate.R:77.
- [ ] Discharge: rewrite the roxygen of `.lnk_discharge_join()` (R/lnk_discharge.R:314-320) and the test comment at tests/testthat/test-lnk_pipeline_prepare.R:593 to give the per-group reset as the reason for the explicit columns; RUNBOOK.md:1985 the same.
- [ ] Stale text: `.lnk_sql_lake_polys()` roxygen (R/lnk_rollup_wsg.R:293-300, "until that changes no reservoir is flagged") and RUNBOOK.md:2036 now say fresh's `lake_rearing` reads reservoirs (fresh 0.57.0), so lake hectares include them; RUNBOOK.md:2466-2468 names the 0.57.0 pin.
- [ ] Confirm the stricter rules validation refuses nothing link ships or generates: `fresh::frs_params()` at 0.57.0 over every `rules.yaml` in the repo (inst configs, `parameters_habitat_rules.yaml`, `tests/testthat/fixtures/rules_build_0667/*`, `data-raw/logs/*/bundles/*/rules.yaml`; the review loaded all 28). Record in findings that connected spawning with no lake floor now gets no floor (fresh#251's change sits in `.frs_run_connectivity()`), and that every shipped rule with spawn `requires_connected` (SK, KO) declares `lake_ha_min: 200`.
- [ ] `devtools::document()`, then per-test status: `origin/main` worktree with `R_LIBS=<scratch lib holding fresh 0.56.0 alone>` against this branch at 0.57.0 (optionally `origin/main` at 0.57.0 too, to separate fresh's effect from link's); report any new failure by file:line. `test-pretest.R`'s `none` re-check passes at the new pin. `lintr` per file against an `origin/main` worktree.
- [ ] `lnk_preflight_fresh()` refuses fresh 0.56.0 at the new floor: one run with `R_LIBS` on the 0.56.0 scratch library, its output in findings.

## Phase 2: Measure the output change and run the pre-run gate

- [ ] Copy `data-raw/logs/fresh_pin_507/{run.sh,digest.R,compare.R}` to `data-raw/logs/fresh_pin_511/`: before = `origin/main` worktree on a scratch library holding fresh v0.56.0 alone, after = this branch on one holding v0.57.0 at the tag (`FRESH_GIT_SHA=cc56d676...`), same quiet-database wait. Groups, under `default`: NARC (largest reservoir on a stream line, 236 ha, so SK's 200 ha floor is exercised; about 2 min a build) and CHWK (fresh's own measurement, floorless species only); plus NARC under `bcfishpass` (schema `fresh` persists `lake_rearing` too). Not OKAN (stall history). Scratch schemas only.
- [ ] `compare.R` checks the expected set, not "all identical": (1) a digest of every persisted table with `lake_rearing` excluded is identical; (2) every changed `lake_rearing` row goes FALSE to TRUE on a `waterbody_key` in `fwa_manmade_waterbodies_poly`; (3) allowed to move, and reported: `log.habitat_gate_n` / `_km` (R/lnk_habitat_gate.R:139 counts `lake_rearing`); (4) lake hectares from `lnk_compare_rollup()`'s query (R/lnk_compare_rollup.R:241-263; nothing persists them; `lnk_rollup_wsg()` reports km, and `rearing_lake_km` already counted reservoirs). Anything else moving stops the build: it is a new open decision (the token question changes). Evidence README with the stamps.
- [ ] Database busy (another session's modelling): wait as `run.sh` does; if it stays busy, record the measurement as owed, never `--allow-busy`.
- [ ] `data-raw/pretest_run.sh --config=default --schema=fresh_default --pick-only` at the branch head, after the last `/code-check` fix: no unmapped file across link `4dfbfa49`..HEAD and fresh v0.52.0..v0.57.0; its pick in the evidence README. The full gate is owed (Decided at the gate).
- [ ] Drop the scratch schemas, or name them under Owed.

## Phase 3: Release text

- [ ] `NEWS.md`: a new top entry in the form `/gh-pr-merge` writes (NEWS.md has no development heading; the top is the released 0.95.1), the PR body carrying `Bump: minor`: fresh 0.57.0, `lake_rearing` counts reservoirs (what moves, measured), locale-safe YAML reads, the discharge comment; the token answer.
- [ ] CLAUDE.md status block for this move (what landed, Owed, facts not worth re-deriving: the C-locale reads, the silent `default_rearbreaks` load, why the discharge ALTER stays, `yaml::as.yaml`'s escaping under C). Mark two older facts "**Superseded 2026-MM-DD (#511):**" in the file's form (as at CLAUDE.md:543): `frs_col_join()` typing subqueries `text` (CLAUDE.md:976) and `lake_rearing` reading `fwa_lakes_poly` only (CLAUDE.md:872).
- [ ] Edit #511's body: item 2 corrected (the ALTER stays, and why).

## Owed at the end (reported, done after merge)

- [ ] fresh 0.57.0 at the tag into each host's shared library (m1, any worker, and this Mac, whose copy is main's `a6ef2e89`; `--auto-install` for cloud hosts) and a re-prep, since `load_all()` refuses 0.56.0 at the new floor.
- [ ] The full pre-run gate at move 17's launch (`R/`, `DESCRIPTION`'s pin moved).
- [ ] The next provincial run (move 17) re-models at fresh 0.57.0: `lake_rearing` and lake hectares rise in groups with reservoirs.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the locale tests fail at HEAD and pass after; Phase 2's expected-set compare proves only `lake_rearing` (and the counts that read it) move, every change on a reservoir; `--pick-only` finds no unmapped file; `lnk_preflight_fresh()` passes at 0.57.0 and refuses 0.56.0 on a scratch library.
