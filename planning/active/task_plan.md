# Task: Backlog move 45: The kokanee spawning step that stops a provincial default run (#644)

**If we do it:** the `default` bundle builds BABL, KOTL and the other kokanee groups in minutes again, and a provincial run of `default` finishes under its statement bound. **If we never do:** BABL takes about two hours, and a provincial run loses the groups that hit the bound (13 on 2026-12-16) and publishes nothing.

Move 45 of `planning/backlog.md`, batch 60: #636 (BABL under `default` takes about two hours: the kokanee connected-waterbody spawning step) and #616 (KOTL's `default` build took about five times longer with kokanee modelled). One PR.

## Decided at the gate

No plan gate in this pane: drafted under the coordinator's plan gate, which reads this file and `review-plan.md`. Decided in the plan (mechanism, named here with why; `review-plan.md` has the review that changed several):

- **The fix is fresh's statement, rewritten to return the same segments; kokanee's rule is not touched.** The issue body says so, and a rule change (`spawn_connected_lake_adjacent: no` for KO) changes output, so it goes to the owner only if Phase 2 cannot meet its target with identical segments (the contingency in Phase 2), never as the plan's route.
- **The slowdown follows the kokanee return, not the fresh pin.** Both #553 states ran at fresh 0.60.1 and KOTL took 4.8 min against 24.7 (`data-raw/logs/kokanee_return_516/README.md`). Supporting: `.frs_connected_waterbody()` and the helpers it calls are byte-identical at fresh v0.58.0 and v0.60.1 (its callers' inputs, `frs_cluster.R` and classify, did change). Phase 1 records this for #636's "Not measured" line.
- **Host m4**, where the before-kokanee minutes (BABL 5.7 to 6.9, KOTL 4.8) were measured.
- **Third group: SHUL.** It is a kokanee group that finished on 2026-12-16 (57.0 min, the slowest that did) and the second sockeye case under `bcfishpass` (44 to 46 min), so one group serves both. KOTL holds no SK: its SK rows are recorded as not applicable.
- **Inputs are captured at the function's own entry, not from a kept working schema.** `LNK_KEEP_WORKING=1` keeps `working_<wsg>` only after the whole run, connect included (`data-raw/wsg_run_one.R`), and kokanee's rearing cluster (`cluster_rearing` TRUE for KO and SK in both bundles) changes `rearing` before the statement reads it. So Phase 1 builds each group to classify into a schema of its own, then runs fresh's `frs_habitat_connect()` once with a `trace()` on `.frs_connected_waterbody` that snapshots the habitat table on entry and stamps entry and exit times.
- **Equivalence is the Phase 2 segment set, old SELECT against new, on that snapshot** (exact, writes nothing, implies everything after it); the final `streams_habitat` after a whole `frs_habitat_connect()`, old library against new from the same snapshot, is the second check.
- **The build's numeric target is the twice-before bound** (BABL 13.8 min, KOTL 9.6 min, whole builds): the statement must fit inside that bound minus the rest of the build, which Phase 1 measures. Every part over that budget is rewritten.
- **Phase 4's reference is a before/after pair at one link commit**, fresh's fix parent against the fix, two scratch libraries and two scratch persist schemas (the pattern of `data-raw/logs/fresh_pin_564/`); `zz608_main` is not a reference (link 0.111.0, built with MORR upstream of BABL).
- **Phase 4 runs at the fresh PR branch's head**, from a scratch library with `FRESH_GIT_SHA` set; after fresh's release the tag is compared with the tested commit, not rebuilt. Merging the fresh PR and tagging its release are fresh's own gate, so the move is expected to go **waiting** on that release with everything else pushed.
- **The fresh change goes in through a fresh issue and a branch and PR there** (never fresh's main). fresh's move 10 (its connectivity-step batch) will edit the same function's caller and is open but not in flight (no claim; waits on fresh moves 5 and 9): this PR changes only the statement inside `.frs_connected_waterbody()`, and whichever lands second merges the other.
- **The pre-run gate gets an FWA-only input for this step.** `data-raw/pretest_inputs.csv` maps fresh's `R/frs_habitat.R` to `segments` only, which need not pick BABL; a new query, run before any build, ranks groups by Phase 1's measured driver from FWA tables alone.
- **Schemas get names of their own** (`zz644w_<wsg>_<bundle>` for the pre-connect builds, `zz644_before` / `zz644_after` for Phase 4), so the existing `working_shul` and `working_takl` on m4, which this move did not make, are never touched.

## Phase 1: Time the step, part by part (#636, #616)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" origin 644 644-backlog-move-45-the-kokanee-spawning-ste --batch 60` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing: write the line under `## Open decisions` and stop.
- [ ] Scratch library holding fresh v0.60.1 alone (`R CMD INSTALL -l <lib>` from a worktree of the tag), run with `R_LIBS=<lib>` and `FRESH_GIT_SHA` set to the tag's commit (an `R CMD INSTALL` writes no `RemoteSha`); record both.
- [ ] Quiet database first: no other client session active (`pg_stat_activity`); every timing row stamps the 1-minute load and the active sessions, as `data-raw/logs/grayling_default_580/variant_timing.csv` does.
- [ ] Write `data-raw/logs/kokanee_connect_636/build_pre_connect.R`: for one group and bundle, call the phases as `R/lnk_pipeline_run.R` does up to classify (`lnk_pipeline_setup`, `lnk_pipeline_load`, `lnk_pipeline_prepare(conn_tunnel = conn)`, `lnk_pipeline_crossings`, `lnk_pipeline_break`, `lnk_pipeline_classify`; neither bundle uses `gradient: source: parent`) into schema `zz644w_<wsg>_<bundle>`, then copy `streams_habitat` to `streams_habitat_classified`. Refuse if the schema exists. Run it for BABL, KOTL and SHUL under `default`, and BABL and SHUL under `bcfishpass`.
- [ ] Write `data-raw/logs/kokanee_connect_636/capture_entry.R`: restore `streams_habitat` from `streams_habitat_classified`, then run fresh v0.60.1's `frs_habitat_connect()` as `lnk_pipeline_connect()` calls it, with `trace(".frs_connected_waterbody", where = asNamespace("fresh"), tracer = <copy the habitat table to streams_habitat_pre_cwb_<sp>; stamp entry>, exit = <stamp exit>)`, also capturing the verbatim SQL of the original `INSERT` statements for the species. Bound each statement at 180 min; record the step's minutes per species.
- [ ] Write `data-raw/logs/kokanee_connect_636/time_parts.R`, on the snapshot (KO under `default`; SK under `bcfishpass`; SK under `default` as the control, its `lake_adjacent: false` running part (a) alone), each part into a temp table under its own clock and a 180 min bound, `EXPLAIN (ANALYZE, BUFFERS)` on any part under 20 min: (0) `.frs_trace_downstream()` from waterbody outlets and its insert into the qual table; (a) `rearing_segs` and `spawn_upstream`; (b) `ST_ClusterDBSCAN` over `spawn_upstream`; (c) `cluster_geoms` and `valid_clusters` against each qualifying lake table. Also time the captured original `INSERT` once whole, and report the parts' sum against it (separate temp tables can plan differently from the one-statement CTE). Record the row counts that drive each: spawning and rearing segments, `spawn_upstream` rows, clusters, the largest cluster's members and bbox area, and the lake polygons each cluster's bbox reaches.
- [ ] KOTL in place: one whole KOTL build under `default` at fresh v0.60.1, alone, through `data-raw/wsg_run_one.R` (`LNK_SCHEMA=zz644_before`, `LNK_RUN_LABEL`, `LNK_GUARD_DOWNSTREAM=warn` with a note, the same in every Phase 1 and Phase 4 build) with the same trace loaded, giving the step's minutes S and the build's minutes T. Report T − S against #553's 4.8, and S / (24.7 − 4.8) as the step's share of KOTL's extra minutes (#616's question), noting the link commits differ. This build is also Phase 4's KOTL "before".
- [ ] `data-raw/logs/kokanee_connect_636/README.md`: the parts table (group, bundle, species, part, minutes, rows), the whole-statement time against the parts' sum, KOTL's share, the budget each group's statement must fit (13.8 or 9.6 minus the rest of its build), the stamps (link sha, fresh tag and `FRESH_GIT_SHA`, fwapg, load), and which parts are over budget. Commit with the scripts and their CSVs.

## Phase 2: Rewrite the statement in fresh, same segments

- [ ] Member re-check, as in Phase 1.
- [ ] Read fresh's open work on the step again (`repo:NewGraphEnvironment/fresh is:open connected`, and the state of fresh's move 10) and note any change since 2026-12-19 in `findings.md`.
- [ ] File a fresh issue carrying Phase 1's parts table and the leading rewrite; branch from fresh's `origin/main` in a worktree (`git worktree add`, never `cp -r`).
- [ ] Rewrite every part Phase 1 found over budget, keeping the segment set equal:
  - Part (c): keep `ST_ClusterDBSCAN(geom, 1, 1) OVER ()` (cluster membership credits members that do not touch a lake); test each `spawn_upstream` segment's own geometry with `ST_DWithin(…, 2)` against each qualifying lake table (one `EXISTS` per table, each with its own area clause, every polygon at or above the floor, not only rearing lakes or the group's), and keep a cluster when any member passes. Exclude rows whose `cluster_id` is NULL (a NULL or empty geometry), which the old `IN` never kept. The set is equal because a collection's 2D distance to a polygon is its nearest member's.
  - Part (a): splitting `EXISTS (A OR B)` into a union of two semi-joins driven from rearing to streams (so the working table's ltree GiST and `(blue_line_key, downstream_route_measure)` indexes can serve) is exact; any shortcut beyond that (for example testing only a lake's outlet segment) is kept only if the per-segment equivalence passes on every case below.
  - Do not change `lake_adjacent`'s meaning, the 2 m distance, the area floor, the downstream trace's result or the additive step.
- [ ] Test in fresh's `tests/testthat/test-frs_habitat_connect.R` (database-backed, `skip_if_no_conn()`): on a fixture with two clusters, one touching a qualifying lake within 2 m and one beyond it, and a sub-floor lake, under `lake_adjacent` TRUE and FALSE, the new code keeps exactly the expected segments. Plant a defect (drop the 2 m test, or test only a cluster's first member) and show the test fails; record both runs locally, since fresh's CI has no database.
- [ ] Equivalence on real data, on Phase 1's snapshots: the Phase 2 segment set, old SELECT against new, is identical for KO under `default` in BABL, KOTL and SHUL; SK under `bcfishpass` in BABL and SHUL; and, where part (a) changed (shared by both branches), SK under `default` in BABL and SHUL. Then the final `streams_habitat` after a whole `frs_habitat_connect()`, old library against new, restored from `streams_habitat_classified`, identical in the same cases. New parts timed beside the old. Commit to `data-raw/logs/kokanee_connect_636/`.
- [ ] fresh's merge gate: run link's test suite against fresh `main` and against the branch, each from a scratch library, compared test by test (fresh's `CLAUDE.md`); `/code-check branch` over the fresh branch; open the fresh PR with the timings and the equivalence.
- [ ] Contingency: if no rewrite meets the budget with identical segments, stop and write the question under `## Open decisions`: keep kokanee's test that spawning above a rearing lake touches the lake, or set KO's `spawn_connected_lake_adjacent` to `no` as `default` already does for sockeye (changes KO spawning output).

## Phase 3: Pre-run gate input and documentation (before the release)

- [ ] Member re-check, as in Phase 1.
- [ ] `data-raw/pretest/<input>.sql`, read by `data-raw/pretest_pick.R` before any build: two columns (group, numeric value), the same for every bundle, FWA tables only, a few seconds. Choose it by Phase 1's driver: for example stream segments upstream of lakes or reservoirs of 200 ha or more per group, or the vertex count of such lakes. Add a `fresh,^R/frs_habitat\.R$,<input>,<why>` row to `data-raw/pretest_inputs.csv` beside the `segments` row (as `frs_habitat_classify.R` has two), and the same input on link's `^R/lnk_pipeline_connect\.R$` row and on the `{config}` rules row if the gate's map allows. Prove it: run the SQL once, apply `pretest_pick()` with `per_input = 2` over `default`'s modelled groups, and show it picks BABL or KOTL; `tests/testthat/test-pretest.R` ("every query input is known") passes. Adding a query voids every bundle's last gate record (`PRETEST_RULES` in `data-raw/pretest.R`), owed below.
- [ ] `RUNBOOK.md` (§7, the connected-waterbody step; §8d, the pin paragraph and the new gate input) and a `CLAUDE.md` status block: the cause, the minutes before and after, the fresh PR, and what is owed.
- [ ] `NEWS.md` bullet under the development heading; PR body states `Bump: minor`.

## Phase 4: Prove the builds at the fix

- [ ] Member re-check, as in Phase 1.
- [ ] A second scratch library holding fresh at the fix branch's head alone, `FRESH_GIT_SHA` set to that commit. "Before" is Phase 1's v0.60.1 library (or the fix's parent commit if fresh `main` has moved past v0.60.1 in `R/` by then).
- [ ] BABL and KOTL under `default`, each alone on a quiet database, through `data-raw/wsg_run_one.R` at this branch's link commit into `zz644_before` and `zz644_after` (same guard note, habitat gate at model time, no recompute), timed by the `log` minutes: the after builds within BABL 13.8 and KOTL 9.6 min. A build that merely finishes under a 60 min bound proves nothing (KOTL took 24.7 in #553). BABL's before build is about 2 h and also stamps the step in place.
- [ ] Every persisted table of BABL and KOTL equal between `zz644_before` and `zz644_after` by digest (the method of `data-raw/logs/fresh_pin_564/digest.R` and `compare.R`), only `log` rows differing.
- [ ] The other 11 groups the 2026-12-16 run lost (BULL, CLRH, FINA, FRAN, OKAN, PARA, PCEA, REVL, STUL, TAKL, UNRS): build each into `zz644_after` under the provincial run's 60 min bound (`PGOPTIONS='-c statement_timeout=60min'`, `LNK_STATEMENT_TIMEOUT_MIN=60`) with the trace loaded, or name it with the time it took or why it was not built; record build minutes and step minutes.
- [ ] Push everything here. If fresh's release carrying the fix is not out, mark move 45 **waiting** on that release in `planning/backlog.md` and stop: merging without the pin would tick the move and free move 17 with the step still slow.

## Phase 5: Pin the fresh release (after the tag)

- [ ] Member re-check, as in Phase 1.
- [ ] `git diff v0.60.1 v<release> -- R/ inst/extdata/` in fresh: name every change beyond the fix in `findings.md`, and `command cmp` the tag's `.frs_connected_waterbody()` with the tested commit's. If `R/` changed beyond the fix since the tested commit, re-run Phase 4's BABL and KOTL after builds at the tag.
- [ ] `DESCRIPTION`: `fresh (>= <release>)` and `Remotes: NewGraphEnvironment/fresh@v<release>`; install the tag on this host (shared library, or a scratch one recorded).
- [ ] `R/lnk_preflight_fresh.R`: re-check the pinned internals' formals at the release (`tests/testthat/test-lnk_preflight_fresh.R`); change nothing unless fresh moved one.
- [ ] `inst/extdata/configs/dictionary_parameters_fresh.csv`: re-read every `fresh/R/frs_habitat.R:<line>` reference against the tag (all are one line off at any tag after v0.61.0) and fix the stale `R/lnk_pipeline_connect.R:131` reference (`params_fresh =` is line 133); rebuild `inst/extdata/configs/README.md` with `Rscript data-raw/dictionary_readme_build.R` (`tests/testthat/test-dictionaries.R` checks it).
- [ ] `devtools::test()`, `lintr::lint_package()` per file against main, `devtools::check()`.

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run of every bundle (`DESCRIPTION`, the pin, `pretest_inputs.csv` and a new `data-raw/pretest/` query changed); move 17's provincial `default` runs wait on it.
- [ ] fresh's release into each host's shared library and a re-prep.
- [ ] Drop `zz644_before`, `zz644_after`, the `zz644w_*` schemas, the scratch libraries and the fresh worktree, on the owner's word.
- [ ] Mark #636 and #616 done by hand once the PR merges if the merge does not close them.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: Phase 1's parts table names the cause with minutes, against the whole statement's time; Phase 2's equivalence is identical segment sets and identical final habitat, old against new, on every group-bundle-species case above, plus a fresh test shown red against a planted defect; Phase 4's after builds meet the twice-before bound alone on a quiet database, with every persisted table equal to the before build at the same link commit.
