# Enumeration after round 4 (#606)

Round 4 found a defect inside round 2/3's fix, so the loop ends on this enumeration, not on a quiet round.

**Mechanism (rounds 2 to 4):** a shared artifact described by the one member the batch cared about, without opening it to count what it covers: one `pretest_inputs.csv` row covering four override files called the misc file's "gate row"; a test counted as reaching the removed `lnk_override()` call because it names the call, while its fixture (an ADMS row under `aoi = "BULK"`) returns before it.

**The set:** every sentence in batches 51 to 53 (`planning/backlog.md`, word for word in #608's and #609's bodies and in `findings.md`'s two drafts, in short in `task_plan.md`) that states what an artifact covers or how many members it has: 12 claims. Measured 2026-12-12 at HEAD.

| # | claim | verdict | measured by |
|---|---|---|---|
| 1 | five tests read `default` as keyless | holds | `test-lnk_config.R` 759, 825; `test-lnk_habitat_gate.R` 192; `test-lnk_pipeline_classify.R` 335; `test-lnk_pipeline_connect.R` 127 (grep for `"contain"` over `tests/testthat/`: these five and the gate's predicate test at 201, which passes the rule explicitly) |
| 2 | `default`'s `provenance:` block checksums data files only | holds | its 31 entries name no `config.yaml` |
| 3 | `default_extrabreaks`, `default_rearbreaks` are `extends: ~` with no vocabulary row | holds | `config.yaml` lines 72, 68; 0 rows in `vocabulary.csv` |
| 4 | the misc crossings have no staging table, the union no misc branch | holds | `crossings_misc` in `R/`: `lnk_pipeline_load.R` only; 0 hits for `misc` in `R/lnk_crossings_union.R` |
| 5 | after the change `user_crossings_misc` is read by nothing | holds | as 4 |
| 6 | the misc file shares the gate's `crossings` row (line 129) with three other override files | holds (rewritten in round 2/3) | one row of `pretest_inputs.csv` names it; `pretest.R` keeps a hit per matching row |
| 7 | "two load tests" the removed code reaches | **cut** | found short twice (rounds 3, 4); the file stays on Touches; the vacuous test is named in the PR body |
| 8 | three `\dontrun` examples (break, classify, connect) and `exp_gradient_extra_breaks.R` run load and break with no crossings step | holds | each calls `lnk_pipeline_load(` and not `lnk_pipeline_crossings(`; the other callers of load (prepare's and load's own examples) run no break; the `data-raw/logs/` scripts that call break or classify call no load |
| 9 | sixteen Touches paths for batch 52 | holds | 15 exist plus the new log directory (rounds 1, 3) |
| 10 | `test-lnk_wsg_deps.R` has one `pg_class` query for `lnk_deps_%` | holds | line 31, the only hit |
| 11 | BULK carries PSCIS overrides and modelled fixes, USKE and QUES misc rows | holds | round 1's counts |
| 12 | #603's batch shares two files with move 37 (`task_plan.md`) | holds | `lanes`: `CLASH 37 38` on `test-lnk_config.R`, `RUNBOOK.md` |

Nothing in the set sits above its source.
