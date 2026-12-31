# Task: Pin the latest fresh before the province-wide builds, checked to give the same output (#730)

`DESCRIPTION` pins `NewGraphEnvironment/fresh@v0.62.0` (2026-12-23, #654). The latest release is v0.68.0. No finding holds the pin back: no open issue asked for a newer one, so it stayed. Every machine in a run has to use one fresh, so the pin decides what the whole province is built with. #502's builds are next, and its pre-run gate has to run whatever the pin is, so this is the cheapest time to move it.

## Decided at the gate

Mechanism, decided in the plan (2026-12-31); nothing here is left to the owner unless an output moves.

- **The pin and the `Imports:` floor both move to the newest fresh release at the build** (v0.68.1 on 2026-12-31). Nothing below 0.68.1 gives another answer, so the floor is there to keep every machine of a run on one fresh, not because link calls something new.
- **crate moves in the same pull request, v0.28.0 to v0.29.0.** Its `R/` is unchanged between the tags: it gains one table schema (flow under an emissions pathway) and rewords another. Nothing link reads changes, a host installs both at one visit, and the current wet needs crate 0.29.0 or later.
- **wet's pin stays at v0.4.7, and it does not hold back #687's reload.** The pinned loader reads the manifest published now (build of 2026-12-27), and it makes the table from the columns the files hold, so `area_source` loads once the old table is renamed or dropped. What stops a reload is the old table's columns, at any wet version. Phase 3 shows it on one part. What the newer loader adds (a record of each part loaded) nothing here reads.
- **The shared package library is left alone** *(review)*: both arms, the tests and the wet check run from scratch libraries.
- **Each comparison builds into a schema of its own,** so groups can be built side by side. Two at a time, never the same group twice at once, because a group's working schema is shared.
- **Both arms run the same link code:** before is this branch at its merge of `main` (`dcf44344`) on fresh v0.62.0, after is the next commit, with only `DESCRIPTION` moved. *(At the resume: the plan said the branch point, `b4907017`; `main` had moved, text and one test comment on link's side, so the merge is what keeps the arms one file apart.)*
- **The tag is v0.68.1** *(at the resume, 2026-12-31)*: released after the park. Its only change under `R/` from v0.68.0 is one comment, so the plan's reading to v0.68.0 stands. Every v0.68.0 below reads v0.68.1.
- **No persisted output is expected to move.** If one does, the pin does not change: Phase 2 stops and what moved goes to the owner (the issue's own condition).
- **The pre-run gate is not run here.** #502 runs it at the new pin. This move runs only its pick, to show that no changed file is unmapped.

## Phase 1: Set up the two arms

- [x] Read fresh's and crate's newest release tags again. If fresh has passed v0.68.0, read what changed on link's modelling path since (`findings.md` has the reading to v0.68.0) and use the newer tag throughout
- [x] Two scratch libraries, each holding one fresh and crate v0.29.0 and nothing else: `pak::pkg_install(c("NewGraphEnvironment/fresh@<tag>", "NewGraphEnvironment/crate@v0.29.0"), lib = <dir>, dependencies = FALSE, upgrade = FALSE)`, one with fresh v0.62.0 and one with the new tag. Check each `RemoteSha` against the tag's commit. The shared library is not touched *(review: it holds crate 0.26.0, not the pin, and other sessions use it; bringing it to the pin is #510's host step)*
- [x] `DESCRIPTION`: `fresh (>= 0.68.1)`, `NewGraphEnvironment/fresh@v0.68.1`, `NewGraphEnvironment/crate@v0.29.0`. Floor and pin move together (`test-lnk_preflight_fresh.R` holds them equal). A commit of its own, so the after arm is stamped with a clean commit
- [x] Two worktrees of link: `dcf44344`, and that commit
- [x] `data-raw/logs/fresh_pin_730/`: `run.sh`, `digest.R`, `compare.R`, adapted from `data-raw/logs/fresh_pin_564/` without its three `lnk_aggregate()` arms (fresh's `R/frs_aggregate.R` is the same file at both tags)

## Phase 2: Build before and after, and compare

Seven builds an arm, in groups that hold what fresh 0.64.0 and 0.66.0 changed:

| group | config | what it holds |
|---|---|---|
| ADMS | `default` | sockeye connected spawning, known habitat, chinook's near-river pair by width |
| ADMS | `default_minimal` | the same rules on the longest segments; #502 builds this bundle |
| BABL | `default` | sockeye and kokanee connected spawning beside large lakes, known habitat, steelhead |
| KOTL | `default` | kokanee, westslope cutthroat, bull trout's lake rearing |
| BULK | `default_mad` | sized by flow, the filled discharge, known habitat, the near-river pair by flow; #502 builds this bundle |
| MORR | `default_tuned` | sized by flow, four near-river pairs |
| MORR | `bcfishpass` | the order-1 rearing exception (no other bundle asks for it) and the known-spawning trigger |

- [x] `run.sh <before tree> <before library> <after tree> <after library>` runs both arms in one call. It refuses unless the libraries' fresh reads 0.62.0 and the new version, and unless no `working_<wsg>` of a group it builds exists. It waits **once**, before the first build, for five quiet minutes on the database (the precedent's wait; repeated in a lane, each lane would wait for the other)
- [x] One lane per group, two lanes at a time, longest group first (BULK, MORR, BABL, ADMS, KOTL). In a lane each config's before and after builds run one after the other, because a group's working schema is shared *(Ran three at a time: #406 found this database still gaining at up to four. Six first attempts stalled in the near-river walk, three an arm, and each finished alone.)*
- [x] Each build is `wsg_run_one.R <WSG> <config>` from its arm's tree with `R_LIBS=<library>`, `LNK_LOAD=loadall`, `LNK_SCHEMA=fresh_pin730_<step>_<config>_<wsg>` (all lower case), `LNK_RUN_UID` and `LNK_RUN_LABEL` naming the step, config and group, `LNK_GUARD_DOWNSTREAM=ignore` with its note, and the bound by both `PGOPTIONS='-c statement_timeout=15min'` and `LNK_STATEMENT_TIMEOUT_MIN=15` (the script refuses if the bound did not arrive). `LNK_KEEP_WORKING` stays unset, so a build that succeeds drops its working schema
- [x] A build that fails leaves `working_<wsg>` behind: drop it (this run made it) before the lane's next build, and run the failed build once more, alone, after the lanes end *(Done, but the retry wrote over the failed attempt's log and its stall samples; `run.sh` now keeps it.)*
- [x] `digest.R`: the digest is a function of an open connection and a schema. It covers every persisted table but the log tables, per group, as `fresh_pin_564` did, and stops on a table with no `watershed_group_code` rather than skipping it. From `log` it takes the columns that say what was built (the tokens, `config_hash`, `species`, `near_river`, `discharge_*`, `streams_md5`, `habitat_gate_*`), with the stamps and times left out
- [x] `compare.R` stops unless every build ended, the two arms hold the same tables and groups, and every digest, count and log column is equal
- [x] `compare.R` stops unless both builds of each pair read the same inputs: `log_input` equal on `table_name, source, source_at, artifact_url, artifact_version_id, artifact_etag, artifact_content_md5, table_comment`. If they differ, something reloaded a table between them: build that pair again
- [x] `compare.R` stops unless each changed path did something in the after builds, and writes `exercised.csv`, one count per row, each above 0:
  - near-river, walked: rows in `streams_near_river` for each pair the log names *(Where a species of the group reads the pair: KOTL has no chinook, and the log names the pair whatever the species.)*
  - near-river, used: in ADMS `default`, chinook rearing on 1050/1150 lines narrower than the 1.5 m minimum, or with no width, whose `dist_m` is within the pair's distance (26 segments in the build held now)
  - connected spawning: sockeye spawning in ADMS and BABL, kokanee spawning in BABL and KOTL
  - `lake_rearing` and `wetland_rearing` segments
  - known habitat, overlaid: segments inside a known range in ADMS, BABL and BULK. Not in MORR `bcfishpass`, which leaves the overlay off
  - known-spawning trigger, in MORR `bcfishpass`: segments inside a known-spawning range (by `contain_round`) for chinook, coho or steelhead whose own `spawning` is FALSE (19, 128 and 71 in the build held now)
  - order-1 exception, in MORR `bcfishpass`: rearing order-1 segments under the width minimum with `stream_order_parent >= 5`, leaving out river and construction-line edge types, which rear by another rule (8 for chinook in the build held now)
  - filled discharge, in BULK `default_mad`: `log.discharge_fill` is TRUE
- [x] A planted change is seen: on one connection, `BEGIN`, turn over one habitat flag, digest, `ROLLBACK`. That table's digest changes and no other. And `default` against `default_minimal` in ADMS differs
- [x] **If anything moves: stop.** Compare the two builds on line and start measure to say what moved, where and by how much, write it under a heading `## Open decisions` with its options, `git revert` the `DESCRIPTION` commit, and leave the pin for the owner *(Nothing moved, so not needed.)*

## Phase 3: The gate's map, crate and wet

- [x] `reach.md`: the fresh files link's modelling path reaches at both tags (`data-raw/pretest_reach_fresh.R`). The plan's run found the same 20 files at both, so no row of `data-raw/pretest_inputs.csv` changes; confirm it at the tag pinned
- [x] The gate's pick, from the branch: `pretest_run.sh --config=default --schema=fresh_default --pick-only --out=<dir>`, and `--config=default_mad --schema=fresh_default_mad_pick730 --pick-only --out=<dir>`. That second schema does not exist and is not made: `fresh_default_mad` itself is refused, because its 19 builds were stamped from a changed tree, and a schema with no builds borrows `default`'s history (both tried at the plan). No changed file is unmapped. Commit the list of groups and inputs, without the machine names the pick prints
- [x] Every bundle's rules load on the new fresh, and the predicate text `frs_habitat_predicates()` returns with its default arguments is identical on both versions, for every bundle, species and size model (the plan's run to v0.68.0: 13 bundles, 572 cases, identical). This is what `lnk_habitat_validate()` reads, which no build runs *(564 cases to v0.68.1: the `bcfishpass` bundle's GR and KO, thresholds rows with no `parameters_fresh.csv` row, are left out.)*
- [x] The **pinned** wet loads one small published part. Install wet v0.4.7 alone into a scratch library and check its version, since the shared library holds a newer one. Keep one historical row of `wet_catalog()` for `segment_monthly` (`source=wet_balance`, part `945`, 4,316 rows), set its `dataset` to `wet_pin_scratch/fwa/v1/segment_monthly` (the schema part takes letters and underscores only), and call `wet_db_load()` with that dataset and a temporary `cache_dir`. The table `wet_pin_scratch.fwa_v1_segment_monthly` has `area_source`. Drop the schema. Nothing is written to `discharge`
- [x] `R/lnk_preflight_fresh.R`: one comment line saying what the 0.68.1 floor stands for. No required export or argument changes. `devtools::document()` moves nothing

## Phase 4: Tests, text and the pull request

- [x] The full test suite on the after library with the local database, after the builds end: one R process per test file, six at once (`NOT_CRAN=true`, link installed in the scratch library); then `lintr` on the changed files and `R CMD check`. Read the skip count, not only the failures *(118 files, 11,158 expectations. Two files failed in that run and pass from the source tree: the crossing layer's receipt needs a commit the scratch install did not record, and a timing-bound test in `test-study_area_legs.R` failed under load. `R CMD check` ran without its tests, vignettes skipped: 1 NOTE, `setNames`, in files not touched.)*
- [x] `RUNBOOK.md` §8d, "The pin is fresh v0.62.0": the new pin, what 0.64.0 to 0.68.1 change on link's path, that no output moved and where the evidence is. One sentence: the persisted near-river table holds no measures, so the validator goes on matching it by segment and line (`near_river_extent` stays off)
- [x] `NEWS.md` under a development heading: the pins, that every host needs fresh 0.68.1, that no output, token or `config_hash` moves, and that the gate's record is voided
- [x] `CLAUDE.md`'s #332 section still lists fresh 0.62.0 as owed on each host: name the new pin there, or nothing if #727, which cuts that section, has merged *(#727 has merged and cut it: nothing to change.)*
- [x] `data-raw/logs/fresh_pin_730/README.md`: what was asked, the answer, how, the stamps, how to run it again. Search everything under the directory for home paths and machine names before it is committed, the build logs included
- [x] Remove this move's worktrees and scratch libraries (one library kept until CI is green; the schemas are under "Owed at the end")
- [x] `/code-check branch` and archive, then the pull request, `Bump: patch`, as #654's pin was. If #727 or #729 has merged by then, merge `main` first: both edit `RUNBOOK.md` and `NEWS.md`

## Owed at the end (reported, done after merge)

- [ ] Drop the fourteen `fresh_pin730_*` schemas, before the merge: the evidence README says they were dropped, and the local database stopped answering before it could be done
- [ ] #510's first box and its crate box name the versions this pin sets (fresh 0.68.1, crate 0.29.0)
- [ ] #502's plan installs the pins this move sets, and its pre-run gate runs at them
- [ ] #687's body says that the pinned loader can do the reload, with the evidence

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the pin by `compare.R` over seven builds an arm, with `exercised.csv` and the planted change showing that the comparison could have failed; the gate's map by the call graph at both tags and the pick; crate by the diff between its tags and the export tests; wet by the one part loaded.
