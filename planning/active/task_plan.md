# Task: Backlog move 27: Closure runs model the groups the line rule reads (#551)

**If we do it:** a closure run models, or reads, every group whose barrier rows its recompute's downstream check reads, so a scratch closure build passes with no written override. **If we never do:** every closure run into a schema that lacks those groups needs `LNK_GUARD_DOWNSTREAM_NOTE`, and its focal groups' access is computed without those groups' barriers.

Backlog move 27 (`planning/backlog.md`), one batch (36), one member: #546. One phase per batch, one PR.

## Decided at the gate

No plan gate in this pane: a coordinator-dispatched `park review`, gated at the resume by the coordinator's plan gate. The decisions below are this plan's, on mechanism. The owner's forks are under `## Open decisions`. The Plan review's findings are folded in; see `review-plan.md`.

- **The baseline commit moves #549's leftover planning files into its archive.** Main still held #549's `task_plan.md`, `findings.md`, `progress.md` and review files in `planning/active/` after that issue closed (PR #556). Its archive held only `README.md`, which cites those files as evidence. `git mv` into `planning/archive/2026-12-issue-549-backlog-sweep/` keeps their history and makes that README's evidence line true.
- **What is added: one level of the line rule over the whole closure.** Every closure group is recomputed and checked, so its own line-rule groups must be in the run or held. Added = (line-rule groups of each closure group, `.lnk_wsg_line_deps()`) ∩ modelled groups, minus the run's groups, keeping only groups the schema holds no barrier rows for (`.lnk_wsg_unheld()`). A held group already passes the check (#531's `lines_check` accepts it), so re-modelling it buys nothing a closure run asked for.
  - One level is enough for every closure group's post-condition. Dams are read only on the group's own drainage path among modelled groups (`R/lnk_wsg_downstream_check.R:548-553, 583`), and that path is inside the closure. On this Mac no group lacks FWA streams.
- **Where it lives.** An internal helper beside `.lnk_wsg_run_unread()` in `R/lnk_wsg_downstream_check.R`.
  - The line-rule lookup is injectable so it can be tested. Either `.lnk_wsg_line_deps()` gains `fwa =`, as `.lnk_wsg_deps_line()` has, or the helper takes the deps function and is mocked as the existing tests do (`test-lnk_wsg_downstream_check.R:244, 486-497`).
  - `lnk_wsg_resolve()` keeps its signature and meaning, the outlet closure. It is exported and documented as that.
- **The driver's call.** `study_area_wsgs.R --line-added <host1 closure csv> <host2 closure csv> ...` takes the closures in `--focal=` order and prints TSV rows: `wsg`, `added_by` (the closure group whose line rule named it), `host_index`.
  - It sets `cfg$pipeline$schema <- Sys.getenv("LNK_SCHEMA")`, as `study_area_lines_check.R:47` does, and the driver passes `LNK_SCHEMA="$SCHEMA"`. Without this it reads `fresh.barriers`, the `bcfishpass` build, and gives a wrong reason.
- **Which host models an added group.** Among the hosts whose closures name it, the one with the fewest groups in its bucket (ties go to the earlier `--focal=`). First-adder would load the dispatcher, which also consolidates and recomputes.
  - Added groups exclude every run group, so they never overlap a closure bucket. In a bucket, `run_wsgs.tsv`, the worker pre-flight rows, coverage, consolidate and the early scheduler's `RC_DEPS` carry them unchanged.
  - `run_wsgs.tsv` keeps its header, because `run_expected_from_file` accepts exactly two (`study_area_finish.sh:126-128`). The added set gets its own `<TS>_line_added.tsv`, with `run_uid`, `wsg` and `added_by`, written before any spend.
- **The added groups' recompute is checked narrowly, not blanket-overridden.**
  - For an added group, `wsg_recompute_one.R` runs the check in warn mode. It errors if any of `wsgs_unheld`, `wsgs_missing` or `wsgs_unloaded` intersects the run's groups, which is a real failure such as a run group lost at consolidate. Otherwise it records the result as an override with a reason naming #546 and the outside groups. This is the same rule as `.lnk_wsg_run_unread()` (`:769-772`).
  - The driver passes the run's groups and the added flag through environment variables. `recompute_one` reads them as `${LINE_ADDED:-}` and the like, so `recompute_parity.sh` and `recompute_sweep.sh`, which `eval` a copy of `recompute_one` under `set -u`, keep working. The set exists before `recompute_scheduler &` starts.
  - An operator's own `LNK_GUARD_DOWNSTREAM_NOTE` still applies to every group, as today.
- **"Unchecked" is recorded when the row closes.** `.lnk_log_recompute_finish()` gains `notes =` (via `concat_ws`), so `date_end`, species and the check's `guard(override)` note land in one `UPDATE`. A separate notes write before the finish would leave a row that reads "ran and errored" if the process died between them (`R/lnk_log.R:1652-1656`).
  - `g` is returned out of `recompute_wsg()`. The note is written for any `override` status, an operator's included.
  - No new column, so no stored-data change.
- **Unchecked is visible where outputs are read.**
  - The summary names a group unchecked by its recorded status, not by membership in `line_added.tsv`. An added group whose check happens to pass is not misreported.
  - `study_area_verify.sql` adds a NOTE, not a FAIL, naming the run's groups whose newest finished recompute row carries `guard(override)`.
  - Added groups are left out of the compare (`CMP_WSGS`): their mapping codes are not a parity claim.
- **`lines_check` with added groups.** `.lnk_wsg_run_unread()` takes the added groups and does not run the check on them (each check costs about 0.5 s). It checks the rest. A refusal on a closure group still refuses the run. The added groups print as one line: "recomputed under the driver's reason, unchecked".
- **`--recompute-only` reads `<TS>_line_added.tsv` in both forms**, bare and `--wsgs=`, and validates its `run_uid` column as `run_expected_from_file` does (`study_area_finish.sh:120-136`). The finish hints that print hand commands (`study_area_finish.sh:898, 962, 1029-1035`) point to `--recompute-only` for an added group rather than a bare `wsg_recompute_one.R`.
- **Exact mode is unchanged.** `--buckets-exact` lists are the operator's, and `lines_check` keeps refusing them as #531 built it.
- **`R/lnk_downstream.R` is not edited under the recommended option.** It is on the Touches line for the export option only.
- **Assumptions the build relies on:**
  - Every modelled group, closure or added, persists at least one `barriers` row. "Held" means any row (`.lnk_wsg_unheld()`), which is #531's rule.
  - `wsg_run_one.R:93` skips with `paused = TRUE`, which matches `lnk_wsg_resolve()`, so no added group is skipped.
  - The `fwa_absent` fold would refuse every group on a database holding only some groups' FWA. That is unchanged here.

## Open decisions

1. **#546's option.** This is the issue's own fork, reserved for the gate in `planning/backlog.md`. Recommended option first:
   - **(a) One level (recommended).** Model the closure plus the groups the line rule names for it. The added groups are recomputed under the narrow check above and recorded as unchecked.
     - Measured on FWA under `default` (`data-raw/logs/study_area_531/closure_line_rule.csv`): FINA's closure of 5 adds 17; PARS + BULK's closure of 9 adds 18; the closure of 35 for #527's 14 groups adds 44.
     - Buildable now. The focal and closure groups' access is computed on every barrier their walk reads.
   - **(b) Load the added groups' barrier rows from a published export** (`lnk_downstream_files()` / `lnk_downstream_load()`) instead of modelling them.
     - Cheaper per run, and no outputs are written for them, so none need marking unchecked.
     - Needs a published export built at 0.93.0 or later. The bucket's export predates that, and the next PUBLISH waits on the operator's word.
     - Could follow (a) as a fallback once such an export exists.
   - **(c) A walk that reads only what the focal groups' paths reach**, so the added set is smaller.
     - Not measured.
     - It leaves the problem (a) and (b) answer for whatever it adds: those groups' own recompute reads groups outside the run.

   Phase 1 is written for (a). Under (b), the helper and driver change stand, and modelling the added groups becomes a load step in `R/lnk_downstream.R`. Under (c), the helper's rule changes and a measurement step comes first.
2. **The variants base's check**, which #551's body reserves for the gate. Under error mode, groups whose lines depend on each other pass in no order. Recommended option first:
   - **(a) Warn mode, one level over the focal groups only (recommended).**
     - `habitat_variants_build.R`'s base checks each group in warn mode before modelling it, recording the note as today.
     - It adds one level of the line rule over the **focal** groups only. Variants read only the focal groups (`:803, 1090-1091`), and only the focal groups are re-settled.
     - The error-mode check on the focal re-settle (`:830`) stays, and it binds.
     - What warn mode gives up: the DS-first dam check (#227) for non-focal closure groups. That is harmless only because the base never reads their access.
   - **(b) One level over the whole closure**, as the driver does. More model time for nothing the base reads.

   Either way, the added groups are written beside `closure.txt`. A resumed base reads "held" as any barrier rows. So a group that persisted its barriers and then crashed before writing its access drops out of the added set. That is acceptable because the focal walk reads only barrier rows.

## Phase 1: Batch 36, closure runs model the groups the line rule reads (#546)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 551 <branch> --batch 36` (`T` from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Read the owner's answers in #551's body (`### Answered at the plan gate`) first. Record them under "Decided at the gate" and take them out of `## Open decisions`; the last one out takes the heading with it.
- [ ] Tests first:
  - The helper, on an injected line-rule lookup:
    - it returns one level over the closure;
    - it drops unmodelled and held groups;
    - it returns nothing for a closure the line rule closes (the KITL/TSAY shape);
    - it assigns each group to the host with the fewest groups.
  - `.lnk_wsg_run_unread()` skips added groups.
  - The narrow check for an added group: an error for each refusal kind that names a run group (`unheld`, `missing`, `unloaded`), and an override when only outside groups are named.
  - `.lnk_log_recompute_finish(notes =)`.
  - `test-study_area_lines.R`, with its exact `Rscript` args assertion (`:61`) updated:
    - `lines_check` passes a run whose only refusals are added groups;
    - it refuses a run where a closure group refuses.
  - Structural tests:
    - the driver writes `<TS>_line_added.tsv` and passes `LNK_SCHEMA` to the bucket calls;
    - `recompute_one` works with and without the added-group variables;
    - `--recompute-only` reads the file in both forms.
- [ ] `R/lnk_wsg_downstream_check.R`:
  - the added-groups helper;
  - the narrow check for an added group;
  - `.lnk_wsg_run_unread()` takes the added groups.

  `R/lnk_log.R`: `.lnk_log_recompute_finish(notes =)`.
- [ ] `data-raw/study_area_wsgs.R`: the `--line-added` mode, with TSV out and `LNK_SCHEMA` read.
- [ ] `data-raw/study_area_run.sh`, closure mode only:
  - pass `LNK_SCHEMA` to every `study_area_wsgs.R` call;
  - make one `--line-added` call after the buckets resolve;
  - assign each added group by bucket size;
  - print the added groups in the decisions block;
  - write `<TS>_line_added.tsv` before spend;
  - include the added groups in `RUN_ALL` and the recompute set;
  - do the same under `--preflight-only`;
  - have `recompute_one` read the added-group variables with defaults;
  - read the file in `--recompute-only` in both forms.

  Also revise the header and help (`:20-30, 42-46`) and the bucket comment (`:1784-1792`).
- [ ] `data-raw/study_area_finish.sh` and `data-raw/study_area_recompute.sh`:
  - leave the added groups out of `CMP_WSGS`;
  - name unchecked groups by their recorded status;
  - make the hand-command hints point to `--recompute-only`;
  - export the variables before `recompute_scheduler &`.
- [ ] `data-raw/study_area_lines.sh` and `data-raw/study_area_lines_check.R`: take the added groups as an argument, check the rest, and print the added ones as recomputed unchecked.
- [ ] `data-raw/wsg_recompute_one.R`:
  - return `g` out of `recompute_wsg()`;
  - use the narrow check for an added group;
  - pass the override note to `.rc_finish()` and `.lnk_log_recompute_finish(notes =)`.
- [ ] `data-raw/study_area_verify.sql`: a NOTE naming the run's groups whose newest finished recompute row carries `guard(override)`.
- [ ] `data-raw/habitat_variants_build.R`: as the owner decides open decision 2. Write the added groups beside `closure.txt`.
- [ ] Commit the code. The proof needs a clean, committed tree: `preflight_local` and `recompute_readers_check.R` refuse a dirty one.
- [ ] Proof, on this Mac's local fwapg:
  - **Choose the focal set by timing candidates on FWA:** the smallest focal set whose closure's one level adds at least one group, and whose closure ∪ added touches **no existing `working_<wsg>` schema**. This Mac holds 124 of them, and `wsg_run_one.R:248-262` drops `working_<wsg>` whatever made it.
    - Record the set, its size and the expected minutes (about 3.6 min a group) before running.
    - If no such set exists, ask the owner before running.
  - **Control at `origin/main`, from a worktree:** `study_area_run.sh --config=default --schema=zz551_closure --focal=<set> --preflight-only` refuses at `lines_check`, with no spend.
  - **On the branch:** the same `--preflight-only` passes `lines_check` with no `LNK_GUARD_DOWNSTREAM_NOTE`.
  - **Then the dispatcher-only run** into the empty scratch schema: `--focal=<set> --pretest-note="link#546 proof on a scratch schema"` and no note.
  - **Assert in the evidence:**
    - every closure group's recompute prints `downstream check pass`;
    - every added group prints `override`, with its note in `log_recompute.notes` on a row with `date_end` set;
    - `study_area_verify.sql -v schema=zz551_closure -v run_uid=<uid>` passes, with `expected_n` equal to |closure ∪ added| and its NOTE naming exactly the added groups.
  - **Evidence** goes in `data-raw/logs/closure_line_546/` with a README.
  - If the primitives' vintage gate refuses (the 7-day window from the 2026-11-30 load), re-snapshot with `PG*` set.
- [ ] Restore each guard's defect and watch its test go red:
  - the added group's reason given to every group;
  - the narrow check accepting a run-group refusal;
  - `lines_check` checking the added groups;
  - the finish's notes dropped.
- [ ] Docs, after the proof (every number from the artifact it describes):
  - `RUNBOOK.md` §8c, the paragraph near line 2362 ("Closure mode does not add those groups"), and the closure paragraph of §8d;
  - `research/study_area_run.md` lines 20 and 34, revised in place;
  - `data-raw/logs/study_area_531/README.md`, which points forward to #546;
  - a `NEWS.md` bullet under the development heading.

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run (`R/` and the drivers changed). Any change to `R/` or `study_area_run.sh` also puts later outside readers' builds on `path_changed` (`data-raw/recompute_readers.R`, `READERS_PATHS`) until they are re-modelled.
- [ ] Drop scratch schema `zz551_closure` on this Mac once the PR merges, along with the `working_<wsg>` schemas the proof made, named in its README (normally none: the run drops them).
- [ ] Moves 12, 17, 28 and 29 wait on this move; the merge's backlog tick frees them.

## Validation

- [ ] Tests pass (`devtools::test()`, with `NOT_CRAN=true` on any single-file re-run).
- [ ] `lintr::lint_package()` adds no lint (per file, linter and line, against `origin/main`).
- [ ] `/code-check` clean (once over the branch with `/code-check branch`).
- [ ] PWF checkboxes match landed work.
- [ ] `/planning-archive` on completion.

How each change is proved:
- The helper, the narrow check and `lines_check`: fixture tests, each of which fails with its guard removed.
- The driver: the structural tests in `test-study_area_lines.R` and `test-study_area_recompute.R`, and the proof run's log.
- "Unchecked": the `log_recompute` rows the proof leaves, and the verify NOTE.
- The variants base: a two-group fixture whose lines depend on each other, which passes under the decided mode.
