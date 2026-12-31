## Checklist read

- code-check-python.md: in full.
- code-check.md, 19 of 39 headings read (20 not): the prose of all 14 under "Mechanisms" (table rows skipped), and "Do not edit files a long test run is reading"; "Documentation Staleness"; "A link to a repo-hosted artifact must be *tracked*, not merely present"; "Credentials"; "\"Public bucket\" ≠ listable: GetObject vs ListBucket".
- code-check-r.md, 5 of 142 headings read (137 not): "duckdb in R: the query that autoloads `icu` binds unreliably, so `LOAD icu` before it"; "A database driver's value is not a base R type — and it fails twice" (its first 5 kB); "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree".
- code-check-shell.md, 2 of 79 headings read (77 not): "BSD vs GNU sed/grep portability (macOS hits this constantly)" (its first 4.5 kB); "awk `==` compares version strings as numbers, so `1.1` matches `1.10`".
- code-check-spatial.md, 1 of 103 headings read (102 not): "tippecanoe stamps its command line into the file and tiles past an input it cannot open".

index, diff and changed files read from file

## Findings

- **[severity: bug]** CLAUDE.md:240 (A239) — "so does a position link takes on a parameter or a presence cell: an overlay, never a forked file" sends a parameter change where the model does not read it. For the habitat thresholds, an overlay is loaded and written to the run log, but the model keeps the old value. The run then looks as if the change was applied.
  - Why: `lnk_load_overrides()` applies an overlay to the table in memory (`R/lnk_load_overrides.R:84-107`). Classify and connect hand fresh the thresholds file by its path (`R/lnk_pipeline_classify.R:90`, `R/lnk_pipeline_connect.R:94`, through `.lnk_habitat_thresholds_csv()`, `R/lnk_config.R:378`), so they never see the overlay. The run log prefers the loaded table (`R/lnk_log.R:1055-1057`). The method table is read by path too (`R/lnk_pipeline_classify.R:94`).
  - Shown here: a temporary bundle that extends `default`, with an overlay row setting BT `rear_gradient_max` to 0.15 on `parameters_habitat_thresholds`. No refusal and no warning. The loaded table reads 0.15; the file classify reads, and `fresh::frs_params()` built from it, read 0.1049. Classify itself was not run.
  - It also contradicts current practice. `RUNBOOK.md` §7 says the parameters files are frozen derived copies. `default`'s thresholds are edited in place (0af63868), and `default_tuned` and `default_tuned_review` each carry a whole file of their own. The old `CLAUDE.md` said only that such a position "is a candidate for an overlay"; this branch made it a rule. The next open move (#712) changes exactly such a cell.
  - Smallest correct wording: "A new column or cell in a copy goes in the overlay, a presence cell included. A threshold is not a copy: edit the bundle's own parameters file. An overlay on the thresholds or the method table is loaded but never modelled."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

- **[severity: fragile]** research/recompute_cost.md:13 (A377) — "A group's post-consolidate recompute is mostly its downstream walks: one per distinct set of barriers" states the pre-October share for today's code. "One per distinct set" is the design since 0.69.7, but "mostly" was measured before the three changes (95 % in CHWK, 61 % in SALR). The old file said so in the next paragraph ("That describes the walks up to fresh 0.44.0"); the rewrite dropped that.
  - Evidence against it now: the same file gives 41 % for SALR after the first change alone. In CHWK the work outside the walks was 30 s (74.7 less 44.8, `prefilter_409/recompute/summary_steps.csv`), and its walks take 8.1 s with one walk per set (`recompute_access_394/steps.tsv`). The two were measured in different set-ups, so the share is an estimate, about a fifth. No whole recompute has been split since 0.69.7.
  - Why it matters: this is the file's headline answer, and someone looking for the next saving would start with the walks.
  - Smallest correct wording: "Until October 2026 a group's post-consolidate recompute was mostly its downstream walks. It now makes one per distinct set of barriers …; their share since has not been measured."
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

Neither is a sentence rounds 1 or 2 changed.

## Other checks

- `CLAUDE.md` below the conventions marker equals `origin/main`'s byte for byte, and the head equals the supplied copy.
- Copies of `minutes.R` and `view_rows.R`, run on a fresh read-only download, wrote the three committed CSVs byte for byte.
- Changed files were searched for IPv4 addresses and home paths; nothing private found. Other kinds (host names, credentials, private repositories) were not searched again this round.
- Not run: any model, recompute, test suite, or the reference database.

## Verdicts

"Old head" is `CLAUDE.md` above the marker before this branch. An item resting on it alone is carried over, and its story was not re-derived.

A1-A3 ok lifecycle badge in README.md:4; DESCRIPTION "Under active development"; Imports fresh
A4-A5 ok RUNBOOK.md tracked; §2, §3, §4 (barriers, access, mapping_code), §6b to §8d (runs)
A6 opinion
A7 ok research/README.md tracked, one row per file
A8 ok NEWS.md tracked
A9 ok the reference URL answers 200 after a redirect; man/ tracked
A10 opinion scope of the file
A11-A17 ok DESCRIPTION, repository name, default branch
A18 ok planning/backlog.md "How to use this file" and its Moves columns (state, waits on)
A19 ok backlog "How to use": one umbrella, one PR, /gh-pr-merge step 9c ticks
A20 ok backlog names /backlog-sweep for an unplaced issue
A21-A22 opinion
A23 ok counted in the old head: 119 "## Status" sections, 294,205 bytes
A24-A31 ok the places named exist (NEWS.md, RUNBOOK.md, research/, planning/archive/, data-raw/logs/); the rest is instruction
A32-A36 ok R/lnk_pipeline_crossings.R:43 (PSCIS through bcdata), data-raw/snapshot_bcfp.sh:10; order of phases in R/lnk_pipeline_run.R
A37 opinion division of work
A38 ok R/lnk_pipeline_run.R; RUNBOOK §1 and §8d; data-raw/study_area_run.sh
A39 ok 14 dictionary_*.csv match the 14 sections of configs/README.md; research/bcfp_table_map.md:29-35 covers the main copies
A40 ok fresh R/frs_habitat.R:52,314 (aoi, label_block, gate); R/frs_habitat_classify.R:72,76
A41 ok R/lnk_pipeline_classify.R:129 (label_block "blocked"), :290 (user-definite is "blocked"), :298-303 (the four labels); R/lnk_barriers_views.R access view takes natural and user-definite sources only
A42-A43 ok R/lnk_pipeline_crossings.R; no R/ code reads crossings.csv
A44 ok data-raw/snapshot_bcfp.sh steps 1 to 4
A45-A46 ok .lnk_sync_targets() on both bundles: 14 copies each; not synced: the presence overlay, and in default three *_link.csv
A47 ok the sync loops over bcfishpass and default only (sync_bcfishpass_csvs.R:75); RUNBOOK.md:2428
A48 ok .lnk_habitat_thresholds_csv(), R/lnk_config.R:378; a child inherits its parent's
A49-A50 ok R/lnk_db_conn.R details; fresh .frs_conn_resolve()
A51 ok first half R/lnk_db_conn.R; what the reference database holds is carried from the old head, not checked (local database only)
A52 ok R/lnk_db_conn.R: a call giving all five fields reads nothing from the environment
A53 ok data-raw/wsg_run_one.R:240-270; R/lnk_working_schemas.R; fresh.streams_vw_bcfp exists. Describes wsg_run_one.R: a direct lnk_pipeline_run() drops on failure too, and habitat_variants_build.R:868 keeps its focal schemas
A54-A55 ok fresh docker-compose.yml, container_name fresh-db
A56 ok docker-compose.yml "Image" note: a routine `up` can start the data on another image
A57-A58 ok both columns present on streams, streams_access and streams_habitat_bt
A59 ok fresh_default.streams: 5,546,370 rows, 80,538 distinct id_segment; #203 open
A60 ok information_schema: among fresh_default's streams* tables a length column is on streams (and streams_parent), not on access or habitat
A61-A63 ok data-raw/logs/bcfp_baselines.csv: five completions, Tuesdays 20:21 to 23:17 Vancouver time
A64-A66 ok query as in the old head; not run on the reference database
A67 ok bcfp_baselines.csv, e.g. v0.7.15-60-gff36d9f with head_sha=ff36d9f
A68 opinion
A69 ok both files exist; the workflow is weekly
A70-A71 opinion the form asked for is consistent
A72-A73 opinion
A74-A75 opinion the bar
A76 ok research/study_area_run.md "The split test": identical on one host, equal after rounding between hosts
A77-A78 opinion
A79 ok RUNBOOK.md §6b, log_input
A80-A81 ok lnk_rules_build() reads dimensions and thresholds
A82-A84 ok built both ways in a temporary file: with spawn_lake "yes" SK.spawn has an L rule, with "no" it does not
A85 opinion
A86 ok R/lnk_rules_build.R:697 writes the date
A87 ok data-raw/build_rules.R builds default, the sample, default_tuned and bcfishpass
A88 ok fresh_default: ADMS 15,716 segments, BULK 42,458, mean 23,014; LNK_LOAD in wsg_run_one.R:71
A89 ok wsg_run_one.R:73, library(link) otherwise
A90 ok RUNBOOK.md §8, the bold recipe of that name
A91 opinion rule of thumb, from the old head
A92 ok research/default_vs_bcfishpass.md:96
A93-A94 ok edge_type is on streams, so the query joins habitat to it on the full key
A95-A96 ok data-raw/build_rules.R; fresh .github/workflows/sync-link-rules.yml, weekly
A97 ok the workflow's header: a PR opened by the Actions token starts no checks
A98-A100 ok .Rbuildignore (data-raw); a built package has no R/ sources or git history
A101 ok R-CMD-check.yaml source-tests (fetch-depth 0, no PG*); data-raw/source_tests_run.R
A102 ok issue #635's title and the old head
A103-A104 ok the job prints its skips; `known` in source_tests_run.R
A105 ok the repository's one ruleset holds deletion and non_fast_forward only; #645
A106-A107 opinion
A108-A109 ok old head
A110 opinion
A111 ok soul conventions/newgraph.md:400
A112-A113 opinion
A114 ok fresh#156 is closed "in favour of #158"; the session's story is the old head's
A115-A117 opinion
A118 ok fresh#158's comment: "methodology-divergent", "direct-child semantics … per this issue's design"
A119-A120 opinion
A121 ok old head (187 groups); #102 closed
A122-A123 opinion
A124 ok fresh's falls.csv: 3,294 rows, all barrier_ind TRUE; "tenfold" is the old head's, not re-counted (reference database)
A125-A127 opinion
A128-A130 ok old head
A131-A133 opinion
A134-A135 opinion
A136 ok old head
A137-A139 opinion
A140-A142 opinion
A143 ok old head, the three faults named there
A144-A145 opinion
A146-A148 ok the four commands exist
A149 ok old head, the same three cases
A150-A152 opinion
A153-A154 opinion
A155 ok old head
A156-A157 ok R/lnk_stamp.R; RUNBOOK.md §6b
A158 opinion
A159 ok lnk_stamp()'s db slot holds bcfishobs and FWA counts only
A160-A161 opinion
A162-A163 ok README.md "Data and methods it builds on"
A164-A167 opinion
A168 ok README.md:92-94 has the three parts; no bcfishpass in DESCRIPTION or the README opening
A169 opinion
A170 ok DESCRIPTION Title and Description, README tagline; #338
A171-A176 opinion
A177-A181 opinion the relaxed older rule is in the old head
A182-A183 ok vignettes/ holds one article; a search for #NN finds colours only
A184-A186 opinion
A187-A188 ok _pkgdown.yml has url and template and no reference
A189 ok old head ("v0.18.1's pkgdown build failed")
A190-A191 opinion
A192-A193 opinion
A194 ok data-raw/parity_crosssection.R header: reads persisted tables
A195 ok research/bcfishpass_parity.md:92 "Re-scoring": build, verify, score
A196-A198 opinion
A199 ok RUNBOOK.md §0
A200-A203 ok old head
A204 ok study_area_run.sh:752-820 redacts from its exit trap; RUNBOOK.md §8d names what it misses, which "any other log" covers
A205 ok old head
A206-A207 ok old head; git grep and BSD grep treatment of \b is in code-check-shell.md
A208-A211 ok both flags are in study_area_run.sh; dams and mapping_code are arguments of lnk_pipeline_run()
A212-A215 ok old head, the quotation included
A216 opinion
A217 ok study_area_run.sh:418, pretest_run.sh:87, wsg_run_one.R:51, wsg_recompute_one.R:26, barriers_views_build.R:28 and the other drivers searched
A218 ok TABR: 12,637 segments in fresh_default, 9,695 in fresh_default_minimal
A219 opinion
A220-A222 ok R/lnk_vocabulary.R:32-41
A223 ok vocabulary_version_fill.R checks DESCRIPTION and the first NEWS heading first
A224 ok it sources R/lnk_vocabulary.R alone; base and utils
A225 ok script header
A226 ok #523
A227 ok R/lnk_vocabulary.R:75-89; test-lnk_vocabulary.R:204,254
A228 ok link tracks no .claude/release_hook, so the fill is still by hand. /gh-pr-merge step 7 already runs one where a repository declares it, so that file is all that is missing
A229 ok run on v0.127.0: prints 0; the last two columns are introduced and retired
A230 ok follows from the command
A231 ok data-raw/pretest_inputs.csv:208 maps the file to `any`
A232 ok the reader checks versions, not a clash between branches
A233-A234 ok .lnk_sync_targets(): all 14 copies in the two synced bundles
A235 ok .lnk_overlay_apply() needs a reason on every row; the file has an issue column
A236-A237 ok old head; #429
A238 opinion
A239 FALSE an overlay on the thresholds or the method table is loaded but not modelled; see Findings
A240 ok RUNBOOK.md:2368
A241-A243 opinion
A244 ok old head
A245-A246 opinion
A247-A248 opinion
A249 ok old head
A250 opinion
A251-A252 ok lnk_baseline_current() exists; `inputs_match` is an example of the form
A253-A254 ok fresh R/frs_network_segment.R:31
A255-A257 opinion
A258-A259 ok .Rbuildignore has no RUNBOOK line
A260 opinion
A261-A262 opinion
A263 ok fresh docker/.gitignore:1 ignores it; the folder is 340 GB now; the two copies are the old head's
A264 opinion
A265 ok a worktree holds tracked files; tests connect through lnk_db_conn()
A266 opinion
A267 FALSE the shared convention no longer offers it: soul conventions/planning.md:57-59 says a worktree or a clone, "never `cp -r` of a checkout whose `.git` is a file". Carried from the old head and harmless, since both say to use a worktree, so not a finding; the sentence can go
A268-A271 ok snapshot_bcfp.sh's prerequisites install bcdata with `uv tool`
A272 ok old head
A273-A274 opinion
A275 ok NEWS.md:1
A276 ok RUNBOOK.md §0
A277 ok RUNBOOK.md:494 "Distinct species"
A278 ok RUNBOOK.md §8 (one group), §6 (two builds, the hanging query), §8d (two versions of fresh)
A279 ok e.g. the species-residence gap removed and #200's wiring, in the diff
A280-A281 ok origin/main's 0.90.0 entry against data-raw/logs/fresh_pin_507/README.md
A282 ok worded as an expectation
A283 ok fresh_pin_507/README.md "Not yet run to completion", both attempts stalled; no compare.csv in the folder
A284 ok title
A285 ok the prefix lists with credentials
A286 ok relative link resolves
A287 ok the export holds seven runs' recompute records; the four of 241 groups are the four named, all `default`; the stop is minutes.R:29-35
A288 ok columns of both CSVs
A289 ok re-run: 241 groups, 7,746,602 rows; filter equal to R/lnk_barriers_views.R's access view
A290 ok file present
A291 ok records of the 2026-11-14 run are still there under three later builds; RUNBOOK.md:1661
A292 ok the live manifest was built 2026-12-30T20:22Z by link 0.127.0, after that run's last recompute (20:16Z)
A293 ok against each run's model log: 43, 43, 43 and 26 of 241 recomputes started before the last model ended
A294 ok link and fresh versions differ between the runs; one recompute host per run
A295-A298 ok the sync line was run as written with another local folder
A299-A301 ok outputs reproduced byte for byte; no host column in either CSV
A302-A303 ok the four run ids exist with 241 groups each
A304-A315 ok ran; same minutes as committed
A316-A323 ok the stop covers rows, distinct groups, unfinished and non-positive minutes
A324-A328 ok an end sorts before a start on a tie, since -1 < 1; gives 8 for each run
A329-A342 ok ran, output identical
A343-A346 ok the two sync lines were run as written with another local folder
A347-A349 ok filter and 1 m window as in R/lnk_barriers_views.R
A350-A357 ok ran; 241 groups
A358-A371 ok ran; the array text splits as the comment says
A372-A373 ok output identical
A374 ok DESCRIPTION 0.127.0, Remotes fresh@v0.62.0; the issues exist and #377 is open
A375 ok four folders, each with a README
A376 ok the three October READMEs name that run; the minutes table names its own runs
A377 MISLEADING "is mostly" is the share before October 2026; see Findings
A378-A379 ok R/lnk_access.R:216-226 (observations = NULL) and .lnk_access_merge_case(), which keeps a prior 2
A380 ok recompute_cost_261/README.md
A381 ok correlations.tsv: -0.083, n 240; README "Seven of the nine"
A382 ok correlations.tsv: 0.982 and 0.993
A383 ok fresh v0.45.0 and v0.47.0 on 2026-10-28; link 0.69.6 and 0.69.7 on 2026-10-29
A384 ok 763.6/136.5 = 5.6, 535.0/9.3 = 57
A385 ok study_area_run.md:105. The other run before them summed 597 at half the width, which the table shows
A386 ok table: 126.8 to 219.7; 4.99 M and 5.55 M against 11.39 M
A387 ok recompute_cost_261/README.md "Every walk has one plan"
A388-A390 ok recompute_cost_261/README.md: 5.5 to 8.4 s; 1.8, 10.3 and 21.2 µs
A391 ok same README: 545.7 against 29.7 s, 4.1, 5.7, 4.5
A392 ok steps_CHWK.tsv 589.4 of 617.6; steps_SALR.tsv 28.2 of 46.3
A393-A394 ok same README, 7,240,975 features
A395 ok view_rows.csv, re-run
A396 ok NEWS 0.93.0; barrier_rules.md:9
A397 ok barrier_rules.md:13; 1,864 / 7.24 M = 0.026 %
A398 ok heading
A399-A400 ok NEWS 0.69.6; fresh tag v0.45.0
A401 ok fresh R/frs_network_features.R at v0.62.0, "Scoped downstream walks"; both downstream calls in R/lnk_pipeline_access.R:247,277 pass aoi
A402 ok recompute_cost_261/README.md "The same walk, prefiltered"
A403 ok pool.tsv: 50,352 s; 18,221 to 25,534 s; 0.178; 934 s
A404-A405 ok NEWS 0.69.7
A406 ok walk_result(), R/lnk_pipeline_access.R
A407 ok fresh's SELECT DISTINCT over the same join
A408-A409 ok array_roles, R/lnk_pipeline_access.R
A410 ok NEWS 0.73.0; obs_walk(observations, "distinct")
A411-A412 ok ceiling.tsv: 0.576, 0.569, 0.578, together 58 %; SALR 0
A413 ok .lnk_walk_keys(); steps.tsv walks 11 and 7
A414 ok recompute_access_394/README.md
A415-A416 ok steps.tsv, `runs` 2, 2, 4, 2
A417 ok prefilter_409/README.md: four runs per group, two under each version
A418-A419 ok prefilter_409/README.md "Outputs"; recompute_access_394/README.md "Scratch models are identical"
A420 ok summary_steps.csv: 9.6 of 23.2 and 666 of 804; 27.5 of 41.9 and 658 of 686
A421 ok heading
A422 ok summary_walks.csv; the README's 0.07 to 0.7 s. LSKE's 2.0 to 2.4 s is left out, not contradicted
A423 ok 7 walks against 11
A424-A425 ok fresh R/frs_network_features.R, order ends on the id; dam_dnstr_ind also tests membership in the whole dams array, which order cannot move
A426 ok prefilter_409/README.md
A427 ok R/lnk_access.R:190-207; #411 open
A428-A429 ok heading; log_recompute
A430 ok study_area_run.md:93,101,105,112
A431-A432 ok table header
A433-A434 ok study_area_run.md:112; widths -j4; longest SETN 16.2 in the #246 archive README and misses.tsv
A435-A436 ok study_area_run.md:105
A437-A438 ok fresh_default_minimal.log_recompute: 126.8, HOMA 5.0, at most 8 at once
A439-A440 ok fresh_default.log_recompute: 156.2, at most 8 at once
A441-A448 ok minutes_summary.csv, re-run
A449 opinion supported by the list under it
A450 ok NEWS 0.69.0 and 0.69.2
A451 ok 4 against 8; the reason is study_area_run.md:37
A452 ok one recompute host per run in every record read; the October machine is study_area_run.md's
A453 ok NEWS 0.68.6; measured 46, 27, 43, 43, 43 and 26 of 241 beside modelling, so "many" is 11 to 19 %
A454-A455 ok NEWS 0.76.0, 0.91.0 and 0.109.0; species_modelled.csv at v0.78.2 and v0.82.0
