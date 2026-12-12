# Findings — Backlog sweep 2026-12-11 (#606)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

## Frozen set

#83
#201
#203
#224
#270
#332
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#516
#537
#540
#553
#577
#590
#591
#593
#596
#598
#600
#601
#603
#604
#605
#606

## Draft additions to planning/backlog.md

Written against `origin/main` 7887c429, with the Plan review folded in (`review-plan.md`). Umbrellas are stand-ins (#9038 for move 38, #9039 for move 39) until step 7 files them.

### A new `**Verified:**` paragraph, before "How to use this file:"

**Verified:** 2026-12-11 (second pass) against 34 open issues · **Produced by:** a read of the three open
issues the file did not place (#605, #604, #603) and their comments (none carried any); each premise against
`origin/main` (7887c429, link 0.108.0): `tests/testthat/test-lnk_wsg_deps.R` reads `pg_class` for
`lnk_deps_%` temp tables with no `relnamespace` test; `.lnk_pipeline_load_crossings()` still reads fresh's
`crossings.csv`, appends the misc crossings to the table it writes, and `.lnk_pipeline_apply_fixes()` and
`.lnk_pipeline_apply_pscis()` still update that table, which `.lnk_crossings_union()` drops and rebuilds, while
the staging tables they also write (`crossing_fixes`, `pscis_fixes`) are what the union's overrides read;
`data-raw/pretest_inputs.csv` maps the CSV to `none`; `default` sets no `habitat_range_mode`, which
`tests/testthat/test-lnk_config.R` pins to `contain`; open work in fresh on the overlay
(`repo:NewGraphEnvironment/fresh is:open range_mode`, `... known habitat`: a move whose overlay test could change
which indicator rows count, open) and none in fresh or the knowledge repository on the crossings CSV; the
research check (1 file flagged: the 2026-05-11 parity record on sections, a historical file move 24 left as it
is) · the pass's own issue, #606 · two umbrellas filed, for moves 38 and 39; move 17 waits on move 39, and move 38 lands before it where it can

### Two Moves rows, after move 37's row

| - [ ] 38 | #9038 | 51: `default`'s known-habitat range rule (1 issue) | open | E | 29, 37 | opus |
| - [ ] 39 | #9039 | 52, 53: the crossings CSV read dropped, a temp-table test scoped to its session (2 issues) | open | L | — | sonnet |

### Move 17's row, `waits on` gains 39

| - [ ] 17 | #502 | 25: province-wide builds at the new tokens, and the host steps before them (2 issues; #389's `default_mad` run folded in 2026-12-11) | **waiting** on the operator's word for the provincial runs | C | 3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27, 30, 31, 32, 33, 34, 39 | opus |

### Batch 25's prose: the sentence ending "move 33 (grayling's thresholds, which move it again)." becomes

move 33 (grayling's thresholds, which move it again), and move 39 (it changes `R/lnk_pipeline_load.R`, on the gate's `crossings` input, so the gate runs once after it). Move 38 (`default`'s range rule, which moves the family's `config_hash`) lands before it where it can, as batch 38 does: a wait on it would hold the runs on moves 29 and 37 as well.

### Three `## Order` rows, after batch 50's

| 51 | #9038 | `default`'s known-habitat range rule: #603 | 1 | which rule `default` takes (`contain`, `contain_round` or `overlap`); whether `default_extrabreaks` and `default_rearbreaks` follow it; whether MORR's and BULK's known reaches are measured before the choice | — | one bundle key and one measured build; it moves `config_hash` for the `default` family, so before move 17's provincial runs where it can |
| 52 | #9039 | the crossings CSV read dropped: #604 | 1 | — | likely | the load stops reading a file the union throws away, so the gate's `none` row holds by construction |
| 53 | #9039 | a temp-table test scoped to its session: #605 | 1 | — | likely | one predicate; the same small review and test run as batch 52 |

### Three batch sections, before `## Singles`

### 51. `default`'s known-habitat range rule

- [ ] Carried by move 38, #9038

**Touches:** `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default_extrabreaks/config.yaml`, `inst/extdata/configs/default_rearbreaks/config.yaml`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_habitat_gate.R`, `tests/testthat/test-lnk_pipeline_classify.R`, `tests/testthat/test-lnk_pipeline_connect.R`, `RUNBOOK.md`, a new `data-raw/logs/known_habitat_603/`

#603 (`default` matches a segment to a known spawning range by exact containment, which credits 96.64 of BABL's
97.76 km of listed sockeye spawning; `contain_round` credits 97.73 and `overlap` 97.76, measured in
`data-raw/logs/known_habitat_573/`). Move 34 left `default` at `contain` at its plan gate, and the issue carries
the measured arms. The change sets `pipeline: habitat_range_mode` in `default`'s `config.yaml` (its `provenance:`
block checksums data files only, so no checksum moves) and its README's list of departures from bcfishpass;
`config_hash` moves for the `default` family, and no output token moves. Five tests use `default` as the bundle
with no key (`test-lnk_config.R`'s two, and one each in the gate, classify and connect tests), so they take
another bundle with no key for that case and pin `default` to the chosen rule. Done when: those tests pass, every
`default`-family bundle loads, and the chosen rule's credited km are recorded in the new log directory. Gate: which rule; whether the two standalone `default_*` copies
follow it (neither has a vocabulary row, so neither builds); whether MORR's and BULK's known reaches are measured
first. fresh's open move on the overlay (its indicator matching) could change which rows the rule decides, so the
build measures on the pin in force and says so. It waits on moves 29 and 37, which edit `default`'s
`config.yaml`, `test-lnk_config.R` and `RUNBOOK.md`, and lands before move 17's provincial runs where it can.

### 52. The crossings CSV read dropped

- [ ] Carried by move 39, #9039

**Touches:** `R/lnk_pipeline_load.R`, `R/lnk_crossings_apply_overrides.R`, `R/lnk_pipeline_run.R`, `R/lnk_pipeline_break.R`, `R/lnk_pipeline_classify.R`, `R/lnk_pipeline_connect.R`, `man/lnk_pipeline_load.Rd`, `man/lnk_pipeline_run.Rd`, `man/lnk_pipeline_break.Rd`, `man/lnk_pipeline_classify.Rd`, `man/lnk_pipeline_connect.Rd`, `tests/testthat/test-lnk_pipeline_load.R`, `data-raw/pretest_inputs.csv`, `data-raw/exp_gradient_extra_breaks.R`, `research/bcfp_table_map.md`, a new `data-raw/logs/crossings_csv_604/`

#604 (`.lnk_pipeline_load_crossings()` reads fresh's 533k-row `crossings.csv` into `<working>.crossings`, which
`.lnk_crossings_union()` drops and rebuilds from the database primitives before anything reads it). Decided here,
a mechanism: the issue's option 1, drop the read. The pass found the read is not alone: the misc crossings
appended to that table, the `UPDATE` of `barrier_status` in `.lnk_pipeline_apply_fixes()` and the
`lnk_override()` call in `.lnk_pipeline_apply_pscis()` all write the table the union drops (and would error on
it once it is gone), while the staging tables beside them (`crossing_fixes`, `pscis_fixes`) are what the union
and `.lnk_crossings_apply_overrides()` read, and stay. The misc crossings have no staging table and the union no
misc branch, so after the change `user_crossings_misc` is read by nothing, as its rows already reach no output:
the batch takes `user_crossings_misc` out of the gate's `crossings` row (`data-raw/pretest_inputs.csv` line 129, one pattern that also covers the modelled fixes, the PSCIS status overrides and the xref, which stay on it) into a row of its own mapped to `none` (the gate takes the input of every row a file matches, so a `none` row beside line 129 alone changes nothing), and files an issue for the union's missing misc branch (bcfishpass inserts
them; adding them changes output, so it is outside this batch's proof). The `lnk_override()` call's orphan and
duplicate messages go with it. `lnk_pipeline_load()`'s documented outputs, `lnk_pipeline_run()`'s description of
it, and the two load tests the removed code reaches (one matches the `UPDATE` SQL, one counts `lnk_override()` calls) change with it. Anything that runs load, prepare and break with
no crossings step now fails at the break's crossings source: `data-raw/exp_gradient_extra_breaks.R` and the
`\dontrun` examples of break, classify and connect gain `lnk_pipeline_crossings()`. The gate's `none` row for the
CSV becomes true by construction. Proof: persisted tables digest equal before and after under both configs, on a
group with PSCIS overrides and modelled fixes (BULK) and one with misc rows (USKE or QUES). It changes `R/`, so
the pre-run gate runs again before move 17, which waits on this move.

### 53. A temp-table test scoped to its session

- [ ] Carried by move 39, #9039

**Touches:** `tests/testthat/test-lnk_wsg_deps.R`

#605 (the test's `pg_class` query for `lnk_deps_%` temp tables counts every session's, so it fails while another
session runs `.lnk_wsg_deps_line()`, as it did during move 34's build). The fix the issue names:
`AND relnamespace = pg_my_temp_schema()`. It shares move 39 with batch 52 for one small review and one test run.

## Umbrella bodies

### Move 38 — title: Backlog move 38: `default`'s known-habitat range rule

**If we do it:** `default` credits all of a known spawning reach that lies on its streams, by the rule the owner picks, before the provincial runs where it can. **If we never do:** about 1 % of BABL's listed sockeye spawning stays uncredited under `default`, and other groups' known reaches likely lose a similar edge sliver.

This is move 38 of `planning/backlog.md` (#606's pass). Run `/planning-init <this issue>`: its batch is the scope, one phase, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 38, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 51: `default`'s known-habitat range rule

**Why here:** #603 (`default` matches a segment to a known spawning range by exact containment, which credits 96.64 of BABL's
97.76 km of listed sockeye spawning; `contain_round` credits 97.73 and `overlap` 97.76, measured in
`data-raw/logs/known_habitat_573/`). Move 34 left `default` at `contain` at its plan gate, and the issue carries
the measured arms. The change sets `pipeline: habitat_range_mode` in `default`'s `config.yaml` (its `provenance:`
block checksums data files only, so no checksum moves) and its README's list of departures from bcfishpass;
`config_hash` moves for the `default` family, and no output token moves. Five tests use `default` as the bundle
with no key (`test-lnk_config.R`'s two, and one each in the gate, classify and connect tests), so they take
another bundle with no key for that case and pin `default` to the chosen rule. Done when: those tests pass, every
`default`-family bundle loads, and the chosen rule's credited km are recorded in the new log directory. Gate: which rule; whether the two standalone `default_*` copies
follow it (neither has a vocabulary row, so neither builds); whether MORR's and BULK's known reaches are measured
first. fresh's open move on the overlay (its indicator matching) could change which rows the rule decides, so the
build measures on the pin in force and says so. It waits on moves 29 and 37, which edit `default`'s
`config.yaml`, `test-lnk_config.R` and `RUNBOOK.md`, and lands before move 17's provincial runs where it can.

**Touches:** `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default_extrabreaks/config.yaml`, `inst/extdata/configs/default_rearbreaks/config.yaml`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_habitat_gate.R`, `tests/testthat/test-lnk_pipeline_classify.R`, `tests/testthat/test-lnk_pipeline_connect.R`, `RUNBOOK.md`, a new `data-raw/logs/known_habitat_603/`

**To decide at the gate:** which rule `default` takes (`contain`, `contain_round` or `overlap`); whether `default_extrabreaks` and `default_rearbreaks` follow it; whether MORR's and BULK's known reaches are measured before the choice.

| issue | title |
|---|---|
| #603 | default's known-habitat range rule: keep exact containment or move to contain_round or overlap |

### Move 39 — title: Backlog move 39: The crossings CSV read dropped, a temp-table test scoped to its session

**If we do it:** the load stops reading a 533k-row file the crossings step throws away, the pre-run gate's `none` row for it holds by construction, and a dependency test passes while another session builds. **If we never do:** every group's load keeps reading and writing a table nothing reads, and `test-lnk_wsg_deps.R` fails whenever another session builds beside the suite.

This is move 39 of `planning/backlog.md` (#606's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 39, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 52: The crossings CSV read dropped

**Why here:** #604 (`.lnk_pipeline_load_crossings()` reads fresh's 533k-row `crossings.csv` into `<working>.crossings`, which
`.lnk_crossings_union()` drops and rebuilds from the database primitives before anything reads it). Decided here,
a mechanism: the issue's option 1, drop the read. The pass found the read is not alone: the misc crossings
appended to that table, the `UPDATE` of `barrier_status` in `.lnk_pipeline_apply_fixes()` and the
`lnk_override()` call in `.lnk_pipeline_apply_pscis()` all write the table the union drops (and would error on
it once it is gone), while the staging tables beside them (`crossing_fixes`, `pscis_fixes`) are what the union
and `.lnk_crossings_apply_overrides()` read, and stay. The misc crossings have no staging table and the union no
misc branch, so after the change `user_crossings_misc` is read by nothing, as its rows already reach no output:
the batch takes `user_crossings_misc` out of the gate's `crossings` row (`data-raw/pretest_inputs.csv` line 129, one pattern that also covers the modelled fixes, the PSCIS status overrides and the xref, which stay on it) into a row of its own mapped to `none` (the gate takes the input of every row a file matches, so a `none` row beside line 129 alone changes nothing), and files an issue for the union's missing misc branch (bcfishpass inserts
them; adding them changes output, so it is outside this batch's proof). The `lnk_override()` call's orphan and
duplicate messages go with it. `lnk_pipeline_load()`'s documented outputs, `lnk_pipeline_run()`'s description of
it, and the two load tests the removed code reaches (one matches the `UPDATE` SQL, one counts `lnk_override()` calls) change with it. Anything that runs load, prepare and break with
no crossings step now fails at the break's crossings source: `data-raw/exp_gradient_extra_breaks.R` and the
`\dontrun` examples of break, classify and connect gain `lnk_pipeline_crossings()`. The gate's `none` row for the
CSV becomes true by construction. Proof: persisted tables digest equal before and after under both configs, on a
group with PSCIS overrides and modelled fixes (BULK) and one with misc rows (USKE or QUES). It changes `R/`, so
the pre-run gate runs again before move 17, which waits on this move.

**Touches:** `R/lnk_pipeline_load.R`, `R/lnk_crossings_apply_overrides.R`, `R/lnk_pipeline_run.R`, `R/lnk_pipeline_break.R`, `R/lnk_pipeline_classify.R`, `R/lnk_pipeline_connect.R`, `man/lnk_pipeline_load.Rd`, `man/lnk_pipeline_run.Rd`, `man/lnk_pipeline_break.Rd`, `man/lnk_pipeline_classify.Rd`, `man/lnk_pipeline_connect.Rd`, `tests/testthat/test-lnk_pipeline_load.R`, `data-raw/pretest_inputs.csv`, `data-raw/exp_gradient_extra_breaks.R`, `research/bcfp_table_map.md`, a new `data-raw/logs/crossings_csv_604/`

| issue | title |
|---|---|
| #604 | pretest_inputs.csv maps fresh's crossings.csv to none while the load reads it and discards it |

## Batch 53: A temp-table test scoped to its session

**Why here:** #605 (the test's `pg_class` query for `lnk_deps_%` temp tables counts every session's, so it fails while another
session runs `.lnk_wsg_deps_line()`, as it did during move 34's build). The fix the issue names:
`AND relnamespace = pg_my_temp_schema()`. It shares move 39 with batch 52 for one small review and one test run.

**Touches:** `tests/testthat/test-lnk_wsg_deps.R`

| issue | title |
|---|---|
| #605 | test-lnk_wsg_deps.R counts other sessions' temp tables |
