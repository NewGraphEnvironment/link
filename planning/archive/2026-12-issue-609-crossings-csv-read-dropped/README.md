## Outcome

Backlog move 39 ([#609](https://github.com/NewGraphEnvironment/link/issues/609)). `lnk_pipeline_load()` now stages the crossing overrides only: it had read fresh's province-wide `crossings.csv` into `<schema>.crossings`, appended the misc crossings and applied two overrides there, all of which the crossings step dropped and rebuilt from the database primitives (#604). `test-lnk_wsg_deps.R` reads its own session's temp tables (#605). The misc crossings reach no table, and the union's missing branch for them is [#611](https://github.com/NewGraphEnvironment/link/issues/611). A script that runs load, prepare and break with no crossings step now fails at the break. The review's rounds found their defects in the proof scripts, not the package: each script statement trusted a fixed name (a working schema, a persist schema, a digest file) to mean "this run's" (`review-round3.md` enumerates them).

## Measurement

- 165 table comparisons equal before and after, 0 differ: 163 digests and `pscis_fixes` absent on both sides for USKE under each bundle. BULK and USKE under `default` and `bcfishpass`.
- `lnk_pipeline_load()` alone on BULK: 1.30 to 1.77 s before, 0.04 to 0.08 s after, five repeats each. Nothing is claimed about a whole build.
- The misc file's content is not validated: a stray quote can fail the load or truncate it with a warning, depending on the line (`review-round4.md`). A first version of that claim, measured on a two-line stand-in, was wrong for the real file.

## Evidence

`data-raw/logs/crossings_csv_604/` (its README).

## Owed

- The pre-run gate runs again before move 17 (`R/` and `data-raw/pretest_inputs.csv` changed), then tick move 39 by hand where `/gh-pr-merge` has not.
- The misc-branch issue's own move: the owner places it at the next `/backlog-sweep`.

Closed by: the pull request for branch 609-backlog-move-39-the-crossings-csv-read-d
