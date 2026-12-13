## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped). The H3s under `Rules that stand alone`, `Security` and `Spreadsheets and PDFs` not read.
- code-check-r.md (by heading): `A data-raw/ script must load the source tree, not the installed package`; `A function(...) mock hides arguments the real callee no longer accepts`; `An information_schema lookup by the literal table name misses what Postgres resolves`; `Rscript reads a script as it runs`; `Postgres row order is never fixed` (several only in part). The rest not read.
- code-check-shell.md (by heading): `A destructive setup and its undo must not share one timeout-able command`; `A failed cd lets every later command run`; `a && b || c`; `Put cleanup on the EXIT trap, not RETURN`; `pipefail fails cmd | head`. The rest not read.
- code-check-spatial.md (by heading): none; the diff uses no terra, sf, bcdata or GDAL.

index, diff and changed files read from file (the long markdown was read around the diff's hunks and by grep, not end to end).

## Findings

- **[severity: fragile]** data-raw/logs/crossings_csv_604/run.sh:101 (also 98) — Commit 20c1cad1 guards the build but not the cleanup. `free()` runs before each attempt, but after a failed build `DROP SCHEMA IF EXISTS working_<w> CASCADE` still runs with no ownership test. The case that matters is a second session starting a build of the same group while ours runs. Its `lnk_pipeline_run()` calls `lnk_pipeline_setup(overwrite = TRUE)`, which drops our schema, so our build fails. Line 101 then drops the other session's live schema. The retry's `free()` passes because we just removed it, and we build over that session again. This window is the whole build, not the instant between check and build. The header's "a schema found then is left alone" does not hold there. Line 98 has the same gap over the shorter digest interval. Remedy: `lnk_pipeline_run()` already stamps the schema comment with the run uid (`609_<step>`, via `.lnk_working_stamp()`). Drop (and digest) only when `obj_description()` of `working_<w>` carries it, else leave it and fail without retrying. The script is running now, so do not edit it until the run ends.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/logs/crossings_csv_604/compare.R:13-27 (with run.sh:90-93 and 108-112) — `compare.R` can report "0 differ" on digests from an earlier run. Its success test is the `exit` column of `status_<step>.tsv`, which run.sh writes before the working digest runs. run.sh never removes the step's old `working_<step>_*.csv` or `persist_*_<step>.csv`. On a re-run where a working digest fails (`return 1`, `RUN609_<step>_FAILED`), or where a persist digest fails or the run is killed after the four builds, the status file reads all `exit 0` and the previous run's CSVs are compared. `compare.R` never looks for `RUN609_<step>_DONE`. A first run is safe (a missing CSV stops `read.csv`). Remedy: have run.sh `rm -f` this step's digest CSVs at launch, after the run ends.
  - **Rule:** code-check.md "A wrapper's exit is not the work" ; code-check.md "A guard that fails toward pass"

No other issues found. Checked and holding:

- `mutate.sh` cannot print "both mutations seen" for an unapplied flip: the two digests would match, and a failed digest or update exits first.
- `digest.R` digests every base table it names, and a table on one side only compares as different.
- Nothing reads `<schema>.crossings` between the load and `.lnk_crossings_union()`.
- The break step reads it for every `break_order`.
- No code under `R/` or `data-raw/` calls `lnk_override()` on the modelling path any more.
- The builds connect to localhost by explicit arguments and load the worktree's own tree under `LNK_LOAD=loadall`.
