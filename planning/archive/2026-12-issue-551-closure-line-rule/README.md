## Outcome

Backlog move 27 (#551) lands #546 under the owner's gate answers (1a, one level; 2a, the variants base in warn mode over its focal groups). A closure run now adds, for each closure group, the modelled groups its line rule names that the run leaves out and the schema holds no barrier rows for (`.lnk_wsg_line_added()`, `study_area_wsgs.R --line-added`), each to the host with the fewest groups among those naming it, listed in `<TS>_line_added.tsv` before any spend. Their recomputes take a narrow check (`.lnk_wsg_check_added()`): a refusal naming a run group fails, one naming only outside groups is recorded as an override with `date_end`. `lines_check` skips them, the compare leaves them out, the summary and `study_area_verify.sql` name the overrides, `--recompute-only` and the recovery hints read the file, and the speed calibrator refuses a run that added groups. The variants base keeps held line-rule groups so its resume test re-models a stale one. What was learned: the change widens "the run's groups" from the closure to closure plus added, and every consumer of that set (kept-host recovery, the calibrator, the variants resume) had to be found by enumeration; and the prose describing the added groups kept stating the proof case (BELA, whose check reads ATNA) as if it held for every added group, which took four review rounds to strip. The claim that one level suffices for every closure group's check was cut, not qualified: under `bcfishpass` a group can drain through an unmodelled one whose FWA the check also needs.

## Measurement

On m4's local fwapg under `default` into an empty schema (`pick.csv`): 241 groups, 201 whose closure's one level adds at least one group, 3 of those touching none of the 124 `working_<wsg>` schemas (LDEN adds UDEN, NECL adds BELA, TSAY adds KITL). Larger closures add more: FINA's 5 adds 17, PARS + BULK's 9 adds 18, #527's 35 adds 44 (`data-raw/logs/study_area_531/closure_line_rule.csv`). The proof run (NECL + BELA, run_uid `20261201_235559-7ba053a8`) took about 11.6 min, exit 0: NECL's check passed, BELA's recorded an override naming ATNA, and the verify's NOTE named exactly BELA. The control at `origin/main` refused the same preflight naming BELA. The first build's summary missed BELA because it read a per-job directory the finish deletes; it now reads `<TS>_recompute.log`. Guards: 8 of 8 mutations red at the proof, plus 4 added in review (`keep_held`, the calibrator refusal, the summary hint, the kept-host banner). Full suite at `3bfe04e0`: 7,455 pass, 0 fail. Review: 7 rounds, ended on an enumeration of the 72 prose claims the branch adds (`review-verdict.md`).

## Evidence

`data-raw/logs/closure_line_546/` (its README), `data-raw/logs/study_area_run/20261201_235559_*`.

## Owed

- The pre-run gate before the next provincial run (`R/` and the drivers changed). Any change to `R/` or `study_area_run.sh` also puts later outside readers' builds on `path_changed` (`data-raw/recompute_readers.R`, `READERS_PATHS`) until they are re-modelled.
- Drop scratch schema `zz551_closure` on this Mac once the PR merges, along with the `working_<wsg>` schemas the proof made, named in its README (normally none: the run drops them).
- Moves 12, 17, 28 and 29 wait on this move; the merge's backlog tick frees them.

Closed by: the pull request for branch 551-backlog-move-27-closure-runs-model-the-g
