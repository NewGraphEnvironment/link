# Review round 3, enumeration: backlog sweep 2027-01-02 (#746)

Read at d4ec44f5 (`origin/main` b9bcb58b, fetched during the round, nothing newer on it), 2027-01-02, by reading alone. No database query, no test run and no model run.

## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of all 14 H3s under "Mechanisms", without the table rows and the evidence blocks, and with lines cut at 900 characters; "Documentation Staleness". The other 24 of 39 headings not read past the index
- code-check-r.md: "Tests that silently do not run", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" and "Two repos pinning the same remote at different tags is an unsolvable install", with long lines cut. The other 142 of 145 not read past the index
- code-check-shell.md: none of its 81 headings read past the index; the diff adds no shell script
- code-check-spatial.md: "FWA `upstream_route_measure` misses the next segment's start" (for batch 82's rule on one line), with long lines cut. The other 102 of 103 not read past the index

index, diff and changed files read from file: the index in part (the Python and most of the R entries whole, the later headings alone), its first sentences also from the copy in the project instructions; the diff of `planning/backlog.md` and the plan files from the checkout, which is at the same commit; `planning/active/backlog_edits.py` not read, `planning/backlog.md` at its added lines and where a search led

## The mechanism

A batch's file list was written from the files its issues name, and not from a search of the repository for what the change makes false. Each round found the next files that state the same fact in other words: three dictionary rows, a research file, two config files. One kind of statement escapes a search for words too: a **line number** kept by hand, which an edit to the cited file makes false without touching the words around it. That is this round's finding.

## A. Every file that states, tests, pins, hashes or reads what a batch changes

Method: the 719 tracked files outside `planning/`, `data-raw/logs/` and `NEWS.md`; 23 of them are binary or very large and were not searched (images, `.rds`, `.gpkg`). Comment marks stripped and lines joined, so a sentence that wraps still matches; then, for each batch, several wordings of each fact, and every `file:line` reference to a file the batch edits. Files a batch creates are left out. Paths that begin with a bundle's name are under `inst/extdata/configs/`.

### Batch 81: 60 files

Facts: the pin and the floor; the four tokens; what `frs_barriers_minimal()` keeps; the parent stream near a confluence (0.68.3); the dictionary's line references; that the call now needs temporary tables and one backend (#744 says it).

| file | what it states, pins or reads | mark | why |
|---|---|---|---|
| `DESCRIPTION` | pin, floor | on the line |  |
| `R/lnk_preflight_fresh.R` | floor sentence, line 186 | on the line |  |
| `inst/extdata/vocabulary.csv` | the four tokens | on the line |  |
| `inst/extdata/configs/dictionary_parameters_fresh.csv` | parent stream; `consumed_by` | on the line |  |
| `inst/extdata/configs/README.md` | render of the dictionaries; `test-dictionaries.R` compares it | on the line |  |
| `default_mad/README.md` | token | on the line |  |
| `default_minimal/README.md` | says `cut-min`, line 10 | on the line |  |
| `default_minimal_mad/README.md` | token | on the line |  |
| `default_parent/README.md` | tokens, two pins behind already | on the line |  |
| `default_tuned_xing/README.md` | token | on the line |  |
| `default_xing/README.md` | token | on the line |  |
| `tests/testthat/test-lnk_vocabulary.R` | pins every live token per bundle | on the line |  |
| `tests/testthat/test-lnk_gradient_parent.R` | pins `grad-parent-2` and its cut | on the line |  |
| `tests/testthat/test-lnk_log.R` | pins the cut token, line 745 | on the line |  |
| `research/output_vocabulary.md` | token table | on the line |  |
| `research/habitat_thresholds.md` | token, line 11 | on the line |  |
| `research/bcfp_segmentation_parity.md` | what the function keeps, line 45 | on the line |  |
| `RUNBOOK.md` | pin, tokens, the code-change rule | on the line |  |
| `R/lnk_gradient_parent.R` | `cut-min` in a comment; reads the cut from the spec | no change | the token is looked up, not written |
| `data-raw/streams_parent.R` | `cut-min-2` in comments and a pattern | no change | takes any numbered successor |
| `data-raw/streams_parent_build.R` | `cut-min (or cut-min-N)` | no change | generic |
| `data-raw/README.md` | `cut-min` (or a numbered successor) | no change | generic |
| `default_parent/config.yaml` | `token grad-parent`, line 4 | no change | names the axis value, already unnumbered; on batch 83's line |
| `default_tuned_parent/README.md` | tokens by a call to the function | no change | nothing written down |
| `default_tuned_review/README.md` | the same | no change | nothing written down |
| `tests/testthat/test-streams_parent_build.R` | `cut-min-2`, `cut-full-top-5` in fixtures | no change | the fixtures are the judge's own input |
| `tests/testthat/test-lnk_streams_parent.R` | old tokens in a fixture log | no change | never resolved |
| `tests/testthat/test-lnk_scenario_export.R` | old tokens in a fixture log | no change | never resolved |
| `tests/testthat/test-lnk_preflight_fresh.R` | holds the `Remotes:` tag to the floor | no change | passes when both move, as the batch says |
| `tests/testthat/test-dictionaries.R` | README render; fresh's column set | no change | fresh's own file has the same columns at v0.69.0 |
| `tests/testthat/test-pretest.R`, `test-update_hosts.R`, `test-worker_prep.R` | made-up fresh tags | no change | fixtures (three files) |
| `data-raw/pretest.R` | reads the pin | no change | by pattern |
| `data-raw/pretest_inputs.csv` | rows for the three changed fresh files | no change | all three are mapped; the range adds no fresh file under `R/` or `inst/` |
| `data-raw/vocabulary_version_fill.R`, `.claude/release_hook` | fill `next` | no change | work on whatever rows hold it (two files) |
| `data-raw/barriers_seed.R` | compares tokens | no change | resolved at run time |
| `scripts/update_hosts.sh`, `data-raw/worker_prep.sh` | read the pin | no change | by pattern, as the cloud prep script does (two files) |
| `R/lnk_pipeline_connect.R` and its help page | name `cluster_confluence_m` | no change | say only that it is a parameter (two files) |
| the four `parameters_fresh.csv` files | hold the column | no change | values do not move (four files) |
| `R/lnk_pipeline_prepare.R` and its help page | call the function; "downstream-most per flow path" | no change | still the function's own title; the call's arguments are unchanged (two files) |
| `R/lnk_pipeline_break.R`, `R/lnk_barriers_views.R` | name the reduced tables | no change | true as written (two files) |
| `tests/testthat/test-lnk_pipeline_prepare.R` | stubs the function | no change | its arguments do not move |
| `research/accessible_km_divergence.md` | quotes the old reduction, line 85 | no change | headed "as of 2026-07" |
| `research/minimal_network.md`, `research/study_area_run.md`, `research/default_vs_bcfishpass.md`, `research/README.md` | older tokens | no change | each names the build it measured, or the kind of network (four files) |
| `research/bcfishpass_comparison.md` | the confluence check, line 39 | no change | about another step of the clustering |
| `dictionary_parameters_habitat_thresholds.csv`, `dictionary_parameters_habitat_method.csv` | cite lines of fresh | no change | the files they cite are the same at both tags (two files) |
| `dev/habitat-bcfishpass.Rmd.draft` | names the function | no change | a draft, not built |
| `CLAUDE.md`, `README.md`, `.github/workflows/`, `vignettes/` | searched | no change | no hit for a token, the pin or the two behaviours |

### Batch 82: 20 files

Facts: a new step in `.lnk_pipeline_prep_minimal()`; a group can stop there; the step's stubs; the help page; the lines of `R/lnk_pipeline_prepare.R` move.

| file | what it states, pins or reads | mark | why |
|---|---|---|---|
| `R/lnk_pipeline_prepare.R` | the step | on the line |  |
| `man/lnk_pipeline_prepare.Rd` | generated from lines 1 to 111 of that file | on the line |  |
| `tests/testthat/test-lnk_pipeline_prepare.R` | four stubs of the function, lines 283 to 1338 | on the line |  |
| `tests/testthat/test-lnk_pipeline_load.R` | runs the step for real | on the line |  |
| `RUNBOOK.md` |  | on the line |  |
| `inst/extdata/configs/dictionary_parameters_fresh.csv` | line 3 cites `R/lnk_pipeline_prepare.R:746` | **MISSING** | finding 1 |
| `inst/extdata/configs/README.md` | the render of that row | **MISSING** | finding 1 |
| `data-raw/pretest_inputs.csv` | five rows for the file | no change | a function added inside a mapped file is covered |
| `R/lnk_pipeline_run.R`, `data-raw/wsg_run_one.R` | call the phase; a stop fails the group | no change | the caller's handling of an error is what the batch wants (two files) |
| `R/lnk_pipeline_break.R`, `R/lnk_barriers_views.R`, `R/lnk_barriers_unify.R` | name the working tables | no change | the tables do not change (three files) |
| `tests/testthat/test-lnk_pipeline_run.R`, `test-lnk_pipeline_access.R`, `test-lnk_log.R` | name the phase | no change | none reaches the reduction (three files) |
| `data-raw/exp_gradient_extra_breaks.R`, `data-raw/habitat_variants_build.R` | call the phase | no change | same arguments (two files) |
| `research/bcfp_segmentation_parity.md`, `research/accessible_km_divergence.md` | describe the reduction | no change | the check does not change it; the second cites lines "as of 2026-07" (two files) |
| `RUNBOOK.md` line 686 | cites line 519 of the file | no change | an account of an earlier state, and on the line already |
| the other dictionaries | `consumed_by` references held to their line by `test-dictionaries.R` | no change | none cites the prepare file |

### Batch 83: 46 files

Facts: a parent build on one machine only; cloud machines only after a reload; a cloud machine's prep loads that day's data; machines are compared with each other; the watched paths; the hash of two `config.yaml` files.

| file | what it states, pins or reads | mark | why |
|---|---|---|---|
| `data-raw/study_area_run.sh` | the reload rule, `compare_inputs()` | on the line |  |
| `data-raw/study_area_hosts.sh` |  | on the line |  |
| `data-raw/schema_consolidate.R` |  | on the line |  |
| `data-raw/snapshot_bcfp.sh` |  | on the line |  |
| `data-raw/pretest.R` | the watched paths | on the line |  |
| `data-raw/pretest_inputs.csv` | a row for the new script | on the line |  |
| `data-raw/README.md` |  | on the line |  |
| `default_parent/README.md` | one machine only, line 18 | on the line |  |
| `default_parent/config.yaml` | one machine only, lines 12 and 13 | on the line |  |
| `default_tuned_parent/config.yaml` | one machine only, lines 15 and 16 | on the line |  |
| `research/minimal_network.md` | one machine only, line 119 | on the line |  |
| `RUNBOOK.md` | lines 1364 to 1366, 3495 to 3500 and 3585 to 3594 | on the line |  |
| `tests/testthat/test-driver_config.R` | cuts the reload block out of the driver | on the line |  |
| `tests/testthat/test-study_area_hosts.R` | reads the local pre-flight out of the driver | on the line |  |
| `tests/testthat/test-schema_consolidate.R` |  | on the line |  |
| the cloud prep script and its test (two files) | the test cuts the loader block by its first and last line | on the line | in words |
| `data-raw/streams_parent_build.R` | "runs on the host holding both persist schemas", line 9 | no change | the join still does |
| `data-raw/streams_parent.R` | reads the watched paths | no change | by name |
| `R/lnk_gradient_parent.R` | both judgements | no change | as the batch says; neither asks which machine it is on |
| `default_tuned_parent/README.md`, `default_tuned_review/README.md` | how to run it | no change | neither says one machine (two files) |
| `default_tuned_review/config.yaml` | inherits a hashed file | no change | its own text is true; the moved hash is in (8) |
| `R/lnk_log.R`, `data-raw/barriers_seed.R`, `data-raw/recompute_readers.R` | hash or compare the configs | no change | the effect is in (8) (three files) |
| `tests/testthat/test-lnk_config.R`, `test-lnk_vocabulary.R` | load the parent bundles | no change | no hash or description text is pinned (two files) |
| `tests/testthat/test-pretest.R` | every watched path has a row | no change | holds once the row is added |
| `R/lnk_artifact.R`, `tests/testthat/test-lnk_artifact.R`, `data-raw/host_inputs.R` | `.lnk_inputs_agree()` compares machines with each other | cannot tell | point (4)'s comparison can go here or stay in the driver (three files) |
| `R/lnk_preflight_vintage.R`, `data-raw/host_vintage.R`, `data-raw/study_area_verify.sql` | ask each machine for a load record under its own name | cannot tell | a machine given its tables by copy has none unless the copy writes it; true as written otherwise (three files) |
| `data-raw/state_clean.sh`, `tests/testthat/test-state_clean.R` | the list of processes that mean a run is live on a machine | cannot tell | depends on what the copy runs there; #745 adds its own new script to this list, so the plan should ask it (two files) |
| `tests/testthat/test-snapshot_bcfp.R` | each script that reloads names its database once | cannot tell | holds unless the prep gains a second reload |
| `tests/testthat/test-study_area_phases.R`, `test-study_area_remote.R`, `test-study_area_legs.R`, `test-lnk_pipeline_prepare.R` | read other lines of the driver | no change | the legs' commands and status, which the batch does not touch (four files) |
| `research/study_area_run.md`, `research/upstream_input_provenance.md`, `research/study_areas.md` | describe the run | no change | neither the reload rule nor the one-machine rule is stated (three files) |
| `data-raw/scheduler/README.md` | who reloads the snapshot | no change | still true |
| `CLAUDE.md`, `README.md`, `.github/workflows/`, `vignettes/` | searched | no change | no hit for either rule |

The rows marked "cannot tell" are true as written today. Whether batch 83 edits them depends on its design, so none is counted as missing.

## B. Every sentence written or changed in planning/backlog.md: 118

Cut by script at each sentence end, semicolon and table row of the added lines, so headings and labels have rows too.

| # | sentence, or the part of one that makes a claim | source read | verdict |
|---|---|---|---|
| 1 | **Verified:** 2027-01-02 against 26 open issues | open list on GitHub now: 29, less #747, #748, #749 | held |
| 2 | **Produced by:** a read of the six open issues the file did not place (#746, #745, #744,… | the same list; #745 has one comment, a claim | held |
| 3 | each premise against `origin/main` (b9bcb58b, link 0.130.0): link pins fresh v0.68.1 and… | `DESCRIPTION` 33, 45; fresh's latest release | held |
| 4 | nothing compares a reduced barrier table with the one it came from | `R/lnk_pipeline_prepare.R` 860; every file naming the function | held |
| 5 | the dictionary's text on the parent stream is as #741 quotes it | dictionary line 10 | held |
| 6 | `RUNBOOK.md` asks for new `cut` tokens whenever `frs_barriers_minimal()` changes, which… | `RUNBOOK.md`, "Code changes can need a token too"; the issue's edit history was not read | held for the rule; cannot tell for "before this pass" |
| 7 | of the minimal network a parent build reads the log rows alone, so less has to be copied… | `.lnk_gradient_parent_judge()`, `_apply()`, `.lnk_streams_parent_builds()`; driver 1393 to 1410; both live bodies | held; cannot tell for what #743 lacked before |
| 8 | open work in the organization's fresh, knowledge, crate and infrastructure repositories… | searches of fresh and the knowledge repository made again; crate and infrastructure not | held for two, cannot tell for two |
| 9 | (`is:open frs_barriers_minimal`, `... barriers minimal`, `... default_parent`, `... stre…` | fresh#439, #440, #444 open; knowledge: two open issues on the parent builds, one waiting on #490 by name | held |
| 10 | the outside waits re-read: crate's snapshot contract (move 15), fwapg's decision on the… | crate#66 and fwapg#36 open; the map not checked | held for two, cannot tell for the map |
| 11 | move 17 was claimed at this read, with its `default_parent` run going, and #745 was clai… | #502, "Answered by the owner, 2027-01-02"; #745's claim | held |
| 12 | the research check (2 files flagged: the 2026-05-11 parity record on sections, a histori… | the `Verified:` dates of `research/`: one file is older than 60 days, and it is this one; the sections flag not re-run | held for the age flag and #749 |
| 13 | the pass's own issue, #746 | #746 | held |
| 14 | two umbrellas filed, for moves 57 and 58 | #747, #748 | held |
| 15 | - [ ] 57 / #747 / 81, 82: fresh 0.69.0 and the tokens it moves, a check that the reduced… | sections 81 and 82, three members; lane letter used once | held |
| 16 | - [ ] 58 / #748 / 83: cloud machines in a province-wide build under a parent bundle (1 i… | section 83, one member; lane letter used once | held |
| 17 | 81 / #747 / fresh 0.69.0 and the tokens it moves: | section 81 | held |
| 18 | #744, #741 / 2 / — / likely / one pin | #744, #741 | held |
| 19 | the dictionary's text stops being true at it, and the next province-wide rebuild needs i… | fresh's NEWS for 0.68.3; #744 | held |
| 20 | 82 / #747 / a check that the reduced barriers hold: | section 82 | held |
| 21 | #740 / 1 / — / likely / it stops groups on the old fresh, so it comes after the pin | #740, "Order" | held |
| 22 | one pre-run gate on the branch serves both | `pretest_inputs.csv` 43 to 47 and 166 | held |
| 23 | 83 / #748 / cloud machines in a province-wide build under a parent bundle: | section 83 | held |
| 24 | #743 / 1 / whether one cloud machine is rented for the measurement and the proof / — / i… | the three Touches lines | held |
| 25 | ### 81. fresh 0.69.0, and the tokens it moves | heading | held |
| 26 | - [ ] Carried by move 57, #747 | #747 | held |
| 27 | **Touches:** `DESCRIPTION`, `R/lnk_preflight_fresh.R`, `inst/extdata/vocabulary.csv`, `i…` | part A | held for batch 81 |
| 28 | #744 (pin fresh v0.69.0, whose `frs_barriers_minimal()` keeps a barrier on every blocked… | fresh's NEWS and `back.tsv` at v0.69.0: 19 groups, the 19 of #744 | held |
| 29 | What the plan has to know: | lead-in | held |
| 30 | (1) **After move 17's last run.** Its builds are on v0.68.1, and its branch takes `main`… | move 17's plan on its branch, "Was held, now lifted" | held |
| 31 | (2) **New tokens.** `RUNBOOK.md` ("Code changes can need a token too") has a change to t… | `RUNBOOK.md`, the same passage | held |
| 32 | `cut-full-top-5`, `cut-full-ssf-all-4` and `cut-min-2`, each with a successor on the sam… | `vocabulary.csv`: the three live `cut` rows | held |
| 33 | `grad-parent-2` names `cut-min-2` in its spec, so it gets a successor too, on a spec tha… | the same file; `.lnk_vocabulary_spec_grad()` builds the spec from the live cut token | held |
| 34 | Both columns take `next`, and the pull request is a minor bump. | `CLAUDE.md`, the vocabulary rule | held |
| 35 | What follows, for `NEWS.md`: stored builds stand, but a group built again under a parent… | `.lnk_gradient_parent_judge()`, the `want` list; `barriers_seed.R` 158 to 168 | held |
| 36 | (3) **Which release.** v0.69.0, or a later one that moves no output of link's. | a rule the batch sets | held |
| 37 | Two faults still open in fresh move access by more than this one (about 52 and 33 km): a… | fresh#439 and #440, open; #744 | held |
| 38 | (4) **#744's last box, the rebuild of what is stored, is not this pull request's work.**… | #744, last box | held |
| 39 | It is owed in the 19 groups #744 lists, in every build made on fresh 0.68.1 or earlier. | #744, last box | held |
| 40 | The issue quotes the owner's decision of 2027-01-01 that the fix goes into the next prov… | #502, "2027-01-01, later" | held |
| 41 | (3), and says that #203 is read before it. | #203, last section | held |
| 42 | (5) The test builds take the groups #744 names, none of which has been built on the fix:… | #744, "What moves": four groups were built before and after, none of these | held |
| 43 | They go into scratch schemas, while no other build runs on that database. | a rule the batch sets | held |
| 44 | The stored builds of 2027-01-01 can be the side before only where the source data is sti… | driver 1393 to 1410; #502, decision 1 | held |
| 45 | #741 (two rows of the dictionary on the parent stream near a confluence, true up to fres… | dictionary lines 10 and 15; fresh's NEWS for 0.68.3 | held |
| 46 | `inst/extdata/configs/README.md` is generated from the dictionary. | `test-dictionaries.R`, the render test | held |
| 47 | Most of its rows, those two among them, name lines of code that no longer hold what they… | every reference printed at both tags: 18 of the 19 rows hold a stale one. `R/lnk_pipeline_prepare.R:746` is one that still stands, until batch 82 edits that file | held when batch 81 ends, false when the branch does: finding 1 |
| 48 | Gate: none. | no decision left open | held |
| 49 | Closes when every box of #744 but the rebuild and both of #741's are ticked, every bundl… | #744 (six boxes), #741 (two) | held |
| 50 | Members: | label | held |
| 51 | #744, #741. | the Order row | held |
| 52 | ### 82. | heading | held |
| 53 | A check that the reduced barriers hold | heading | held |
| 54 | - [ ] Carried by move 57, #747 | #747 | held |
| 55 | **Touches:** `R/lnk_pipeline_prepare.R`, `man/lnk_pipeline_prepare.Rd`, `tests/testthat/…` | part A | two files short: finding 1 |
| 56 | #740 (after each species' reduction, every barrier is in the reduced table or has a kept… | #740, first two boxes | held |
| 57 | What the plan has to know: | lead-in | held |
| 58 | (1) It comes after batch 81 in the same branch: on fresh 0.68.1 the check stops the grou… | #740, "Order" | held |
| 59 | (2) The place is the loop in `.lnk_pipeline_prep_minimal()`, right after the call to `fr…` | `R/lnk_pipeline_prepare.R` 800 to 862 | held |
| 60 | (3) The rule is the issue's. | #740, first box | held |
| 61 | On one line the measures alone answer: the kept barrier is the same one, a lower one, or… | #740, first box | held |
| 62 | Between two lines `fwa_upstream()` answers. | #740, first box | held |
| 63 | Asked on one line too, it can contradict the measures, and the fault passes. | fresh's `.frs_barriers_reduce()`, its comment | held |
| 64 | On one line fresh itself wants both the function's yes and the lower measure, so the che… | the same: both conditions, and a strictly lower measure | held |
| 65 | (4) The tests of this step run on a stand-in connection that records statements and retu… | `test-lnk_pipeline_prepare.R` 293 to 325: a string for a connection and a stubbed statement helper | held in effect; a query would stop, not return nothing |
| 66 | The two new tests in the issue, the reduction that drops a needed barrier and the one on… | #740, third box | held |
| 67 | (5) `R/lnk_pipeline_prepare.R` voids the pre-run gate's record, as the pin does, so one… | `pretest_inputs.csv`; `pretest_record_check()` on the pin | held |
| 68 | The release then fills `next` in the vocabulary, which voids that record too, so the gat… | `RUNBOOK.md` §8d | held |
| 69 | (6) The time it adds is measured on the largest groups, against each group's whole build… | #740, fourth and fifth boxes | held |
| 70 | Gate: none. | no decision left open | held |
| 71 | Closes when #740's five boxes are ticked. | #740, five boxes | held |
| 72 | Members: | label | held |
| 73 | #740. | the Order row | held |
| 74 | ### 83. | heading | held |
| 75 | Cloud machines in a province-wide build under a parent bundle | heading | held |
| 76 | - [ ] Carried by move 58, #748 | #748 | held |
| 77 | **Touches:** `data-raw/study_area_run.sh`, `data-raw/study_area_hosts.sh`, `data-raw/sch…` | part A | held; no file found missing |
| 78 | also the cloud machines' prep script and its test, in words because the scan of public t… | both files exist | held |
| 79 | #743 (send each cloud machine the rows a parent build reads, so that it can share the pr… | #743 | held |
| 80 | What the plan has to know: | lead-in | held |
| 81 | (1) **After move 17, and after #745.** The copy is timed on a database that move 17's ru… | #743, "Order" | held |
| 82 | #745 changes the same driver files. | #745's plan on its branch names the driver and two of its libraries | held |
| 83 | (2) **Measure first.** The issue's own rule: where the copy takes most of the hours it s… | #743, last line of "Proposed" | held |
| 84 | (3) **Of the minimal network, only its `log` rows have to travel.** The two judgements r… | as row 7; 9 GB from #743, not measured | held by its text |
| 85 | Whether any barrier rows have to travel is the first box's question: a run on exact list… | driver 53 to 63; #743, first box | held |
| 86 | (4) **The source data is the hard part.** This build needs the data its full network was… | `.lnk_gradient_parent_apply()` refuses other segments | held |
| 87 | Today a cloud machine's prep loads that day's data, and the driver refuses a run with cl… | the prep script, its step 5; driver 1393 to 1410 | held |
| 88 | That load moves the crossings, and the build then refuses its groups. | #743, "Problem" | held |
| 89 | So the driver's rule gets an exception for a parent bundle, the machines take their sour… | `compare_inputs()`, driver 1622 to 1663 | held |
| 90 | `RUNBOOK.md` §8d says to build such a chain without cloud machines, and changes with it. | `RUNBOOK.md` 3585 to 3594 | held |
| 91 | (5) **The proof builds one group new, and touches no stored build:** both networks, the… | #743, fifth box | held |
| 92 | A parent bundle names its minimal network by bundle and takes that bundle's own schema,… | `.lnk_gradient_parent()`, lines 102 to 119 | held |
| 93 | Built so, the proof does not depend on whether move 57 has merged. | the judgement asks for this build's own tokens and one fresh on both networks | held |
| 94 | (6) `R/lnk_gradient_parent.R` does not change. | #743, fourth box | held |
| 95 | Both judgements are expected to pass on a cloud machine as they stand, and the proof sho… | the code names no machine | held as an expectation |
| 96 | (7) For `NEWS.md`: the driver and `data-raw/schema_consolidate.R` are files the pre-run… | `pretest_inputs.csv` 231 and 203: `unexercised`, which `streams_parent_code_why()` refuses | held |
| 97 | (8) Five files say that such a build runs on one machine only: | a search in nine wordings over 719 files | held: five |
| 98 | `RUNBOOK.md`, the bundle's `README.md`, `research/minimal_network.md` and the two `confi…` | the five lines | held |
| 99 | A `config.yaml` is hashed whole (`.lnk_config_hash()`), so correcting those two moves th… | `R/lnk_log.R` 52 to 91; the `extends:` of every bundle; `barriers_seed.R` 162 | held |
| 100 | So the plan says whether the two sentences change with this pull request or with the nex… | left to the plan | held |
| 101 | **Gate:** whether one cloud machine is rented for the measurement and the proof. | the Order row | held |
| 102 | (a) Recommended: yes, one machine for up to a day, about 6 dollars at the 0.25 dollars a… | #502's comments: three machines at 0.25 an hour each; 24 hours | held |
| 103 | It holds copies only, and is deleted at the end. | a rule the batch sets | held |
| 104 | (b) no. | label | held |
| 105 | The time the copy would take is an estimate from its size, and the change is tested with… | follows from (b) | held |
| 106 | The group built both ways then becomes an issue of its own, and a province-wide run does… | the closing sentence says the same | held |
| 107 | **Done when:** #743's boxes are ticked, the group built both ways in this move or, under… | #743, six boxes | held |
| 108 | or the measured copy takes most of the hours it saves and #743 is closed with those numb… | #743, last line of "Proposed" | held |
| 109 | Members: | label | held |
| 110 | #743. | the Order row | held |
| 111 | - #203: a globally unique `id_segment` re-models every persist schema | #203 | held |
| 112 | the export's key is the stream line and its measures, and stays. fresh's half is done (v… | #203; unchanged text | held |
| 113 | Move 56 mended the one live join that used the number alone (PR #742). | PR #742's files hold `data-raw/build_species_views.R` | held |
| 114 | The change would owe a new province-wide build of every schema, so read it again before… | #203, last section | held |
| 115 | batch 81 files the issue for the next of them. | batch 81 (4) | held |
| 116 | - #745: a second try for a group whose statement hit its time limit. | #745 | held |
| 117 | Its plan is on its own branch, parked on 2027-01-02, and its own pull request closes it. | its branch: one commit of 2027-01-02, four plan files | held |
| 118 | Move 17's later runs wait for it (the owner, 2027-01-02), and move 58 edits the same dri… | #502, "Answered by the owner, 2027-01-02"; batch 83 (1) | held |

## C. Copies of the facts the earlier rounds changed

| copy | against the file |
|---|---|
| #747, #748 | every line of the three sections is in the body, compared by script, so finding 1 is in #747 too |
| #740 | agrees with batch 82: the rule, the order, five boxes |
| #741 | agrees with batch 81. It asks for the text alone; the line references are the batch's addition, and nothing in it contradicts them |
| #743 | agrees with batch 83: log rows alone, the exception to the reload rule, one group built new, the five files that say one machine, the order |
| #744 | agrees with batch 81: the four tokens and the new one's spec, the rebuild as an issue of its own, the order |
| #749 | agrees with the Verified paragraph; unplaced on purpose |
| `planning/active/task_plan.md` | agrees: most rows of the dictionary, the five clashes, the 19 groups, the reload rule |

Every path on the three Touches lines exists, or is marked "a new" and does not exist yet.

Private text: the added lines of `planning/backlog.md` and the bodies of #740, #741, #743, #744, #747, #748 and #749 were read for home paths, host names, addresses, credentials and machine names. Nothing found.

## Findings

- **[severity: fragile]** planning/backlog.md, batch 82, the **Touches** line, and batch 81, the #741 paragraph (both also in #747) — batch 82 makes false a line reference that batch 81 has just checked, and neither file that holds it is on batch 82's line. Batch 81 tells the builder to read every line reference in the dictionary's `consumed_by` column again. One of them is `R/lnk_pipeline_prepare.R:746`, in the `access_gradient_max` row (`inst/extdata/configs/dictionary_parameters_fresh.csv` line 3, and its copy in `inst/extdata/configs/README.md`). It is right today: line 746 reads `access_gradient_max`. Batch 82 comes after batch 81 in the same branch and edits that file above line 746: its Touches line names `man/lnk_pipeline_prepare.Rd`, which is generated from the help text in lines 1 to 111, and the step's own help text is in lines 715 to 733. Any line added there moves the reference.
  No test sees it. `test-dictionaries.R` holds line references to their lines for five other dictionaries, and its README test only compares the README with the dictionary. So the branch would close #741 with a reference gone stale again, in the column the batch set out to repair.
  Add both files to batch 82's Touches line, or have batch 81 say that the references are read after batch 82's last edit to `R/lnk_pipeline_prepare.R`. Round 1 already had the #741 paragraph rewritten; batch 82's Touches line has not been changed by any round, and round 1 called it complete.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "Documentation Staleness"
