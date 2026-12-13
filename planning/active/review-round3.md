## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); under `Rules that stand alone`, `Do not edit files a long test run is reading`, `Test the cold/create path of idempotent code`, `Do not write to an artifact a human is testing on`, `An ordered dispatch ...`, `A link to a repo-hosted artifact ...`, `Documentation Staleness` (the longer ones in part). The other H3s not read.
- code-check-r.md (by heading): `A data-raw/ script must load the source tree`; `A function(...) mock hides arguments`; `Postgres row order is never fixed`; `An information_schema lookup by the literal table name`; `A database driver's value is not a base R type`; `Rscript reads a script as it runs`; `read.delim() quotes by default`; `Under R CMD check, tests run from a temp dir`; `A skip_if_not() skips only its own block`; `testthat counts an uncaught error under error`; `load_all() refuses an installed dependency` (longer ones in part). The rest not read.
- code-check-shell.md (by heading): `A destructive setup and its undo`; `A failed cd`; `a && b || c`; `psql does not interpolate`; `A second trap`; `exit inside a loop condition`; `Put cleanup on the EXIT trap`; `pipefail fails cmd | head`; `A git push can land`; `for x in $(cmd ...)`; `bash 3.2 heredoc`; `grep -c prints the count`; `mktemp template`; `stat and date are GNU`; `A verification command can be shadowed`; `A local statement cannot read`; `BSD vs GNU sed/grep` (longer ones in part). The rest not read.
- code-check-spatial.md (by heading): none; the diff uses no terra, sf, bcdata or GDAL.

index (its headings), diff and changed files read from file (the long markdown read around the diff's hunks and by grep, not end to end).

## Findings

- **[severity: fragile]** data-raw/logs/crossings_csv_604/run.sh:76 (with 93 and 134-135) — The round 2 fix removes this step's digest CSVs at launch, but not the schemas the two persist CSVs are digested from. `zz609_<step>` and `zz609_bcfp_<step>` are never dropped or checked at launch, so on a re-run of a step they hold the earlier run's rows. `lnk_persist_write()` replaces a group's rows in `barriers`, `pscis`, `barrier_overrides`, `barrier_override_evidence`, `streams_access` and `streams_mapping_code` only when the working table exists (and clears `streams_near_river` by pair). A re-run whose build no longer produces one of those keeps the old rows, the digest matches the other step, and `compare.R` prints "0 differ". `pscis`, `streams_access` and `streams_mapping_code` are not in the working-schema digest, so nothing else catches it. The run now in flight is not affected: a read-only query during this review found no `zz609*` schema. It bites on a re-run, for example after a fix to the after tree. Remedy, once the run has ended: at launch drop this step's two schemas (this move's own scratch names), or refuse if either exists. If nothing is re-run, stating that each step was built once into new schemas is enough.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard that fails toward pass"

No other defect found. Rest of the diff: nothing between the load and `.lnk_crossings_union()` reads or writes `<schema>.crossings`; the two staging tables keep their names and columns; `4feb480a..HEAD` changes nothing under `R/`, `inst/`, `DESCRIPTION` or `data-raw/wsg_run_one.R`, so the after tree in use builds the branch's code; the override counts in `counts.csv` re-count the same from the four bundle CSVs (BULK and USKE, both bundles).

## Mechanism

A fixed name (a schema, a digest file, a step label) stands in for "what this run made". The writer and the reader agree on the name, and neither the name nor the content says which launch produced it. So whether an object is this run's has to be established again by each statement, and each fix covered the statement it was written beside. The two lists that happen to agree: the names the script writes and later reads (working schemas, persist schemas, CSVs, status file), and the names it asks about or clears first (working schemas after round 1, CSVs after round 2). The persist schemas are on the first list and not the second.

## Enumeration

Population: every statement in the six proof scripts that creates, drops, overwrites or reads a database object or a file (including the writes `run.sh` makes through `wsg_run_one.R`), and every verdict they print with what it is read from. Size: 40 (16 database, 13 files, 11 verdicts).

### Database objects (16)

| # | Member | Verdict |
|---|---|---|
| D1 | run.sh launch loop: reads `pg_namespace` for `working_<wsg>` | holds: refuses the launch |
| D2 | run.sh `free` before each attempt | holds: asked again per build (the instant after it is accepted) |
| D3 | build: creates, drops and writes `working_<wsg>` (`lnk_pipeline_setup(overwrite = TRUE)`, staging drops) | holds behind D2 |
| D4 | build: creates if absent, replaces per group and reads `zz609_<step>` / `zz609_bcfp_<step>` | **defect** (the finding): never cleared or checked at launch |
| D5 | run.sh `ours`: reads the schema comment | holds: the uid names the step, not the launch; a second launch of the same step is kept out by D1 and D2 |
| D6 | digest.R `working`: reads `working_<wsg>` | holds: `ours` before, and again before the drop; a failed second check leaves no persist CSV, so compare.R stops |
| D7 | `MUTATE_KEEP`: drops, creates `zz609_mut_working`; copies `working_<wsg>.crossings` | holds: own name, inside the two `ours` checks |
| D8 | run.sh drop of `working_<wsg>` after a good build | holds: `ours` |
| D9 | run.sh drop of `working_<wsg>` after a failed build | holds: `ours`; an unstamped or foreign schema is left |
| D10 | digest.R `persist`: reads both persist schemas | **defect**, same as D4: digests whatever the schema holds |
| D11 | mutate.sh drops and creates `zz609_mut` | holds: own scratch |
| D12 | mutate.sh reads `zz609_after.streams` | holds: it tests the digest's sensitivity, so any copy serves |
| D13 | mutate.sh reads and updates `zz609_mut_working` | holds: any copy serves; an absent schema stops digest.R; an update of no row prints "NOT SEEN" |
| D14 | mutate.sh drops `zz609_mut`, `zz609_mut_working` | holds: own scratch |
| D15 | timing.R drops, creates, drops `zz609_timing` | holds: own scratch, read by nothing else |
| D16 | run.sh quiet probe: reads `pg_stat_activity` | holds: decides only how long to wait |

### Files (13)

| # | Member | Verdict |
|---|---|---|
| F1 | run.sh removes the step's digest CSVs and `compare.csv` | holds for a launch that starts. A launch refused at lines 51, 53 or 62 exits before it, so the previous run's outputs stay; it says so and exits 2 |
| F2 | run.sh truncates, then appends `status_<step>.tsv` | holds: reset at each started launch |
| F3 | run.sh writes `<step>_<config>_<WSG>.log` | holds for the verdict (a retry overwrites the first try's log) |
| F4 | run.sh reads the worktree's DESCRIPTION, HEAD, status and the library's fresh | holds |
| F5 | digest.R writes `working_<step>_*.csv` | holds: removed at launch, written once at the end |
| F6 | digest.R writes `persist_*_<step>.csv` | holds as a write; its source is D10 |
| F7 | compare.R reads the two status files | holds: the missing-CSV case covers a build that exited 0 but failed to digest |
| F8 | compare.R reads the digest CSVs | holds given F1 and D4 |
| F9 | compare.R writes `compare.csv` | holds: written before the checks, but the exit status is the verdict and F1 removes it |
| F10 | counts.R reads the bundles from the tree it runs in, writes `counts.csv` | holds: numbers re-counted |
| F11 | timing.R reads and appends its output CSV | holds: refuses an arm already there; the arm label is free text and a file from an earlier sitting with one arm would take the other (timings only, no verdict) |
| F12 | mutate.sh temp directory (`w0`, `w1`, `p0`, `p1`, `rc`) | holds: new per run, a failed digest exits before `cmp` |
| F13 | mutate.sh writes `mutate.txt` | holds: overwritten; a run that dies part way leaves no verdict line |

### Verdicts printed (11)

| # | Verdict, and read from | Verdict |
|---|---|---|
| V1 | wrong fresh version, from the library and DESCRIPTION | holds |
| V2 | "is not clean", from `git status` | holds |
| V3 | "exists and this run did not make it", from `pg_namespace` | holds |
| V4 | "is not this step's", from the comment | holds (limit in D5) |
| V5 | `RUN609_<step>_DONE` / `FAILED`, from each step's return | holds: `DONE` prints only after every build and digest succeeds; a failed persist digest exits 1 with neither marker |
| V6 | digest.R "N tables, M rows", from the catalog | holds: an absent or empty persist schema stops it |
| V7 | compare.R "N table digests, M differ", from the CSVs | holds on the rows it reads, given D4. The CSVs carry no commit, so "before against after" rests on the step label: commit `run_<step>.out`, which prints each tree's HEAD |
| V8 | compare.R's absent-table check, from the `n = -1` rows | holds: a table on one side only also stops here |
| V9 | mutate.sh "both mutations seen" / "NOT SEEN", from `cmp` | holds |
| V10 | counts.R printed table | holds |
| V11 | timing.R printed seconds | holds (limit in F11); no verdict |
