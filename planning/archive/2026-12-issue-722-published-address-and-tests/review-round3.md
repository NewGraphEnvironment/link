## Checklist read
- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3 under `## Mechanisms`, plus "Documentation Staleness", "Do not edit files a long test run is reading", "Public bucket ≠ listable"; 22 headings not read.
- code-check-r.md: "Under `R CMD check`, tests run from a temp dir…", "Two repos pinning the same remote…", "A `skip_if_not()` skips only its own…", "A `function(...)` mock hides arguments…", "A `pkg::` call in a test…", "testthat counts an uncaught error…", "Postgres row order is never fixed…" (the long ones in part); 135 headings not read.
- code-check-shell.md: "`wait` with no argument…", "`timeout` is GNU coreutils…", "A `pgrep -f` waiter…", "Two bash 3.2 traps under `set -u`", "A second `trap … EXIT`…", "Parallel writers sharing one output file…"; 73 headings not read.
- code-check-spatial.md: "FWA `upstream_route_measure` misses the next segment's start"; 102 headings not read.
- index, diff and changed files read from file (large changed files around their hunks only).

## Clean
No issues found.

## The mechanism behind rounds 1 and 2
A sentence written from inside the authoring session, committed with its frame left
implicit. It assumes the reader stands where the writer stood: knows whether the thing
is done or still owed (round 1), which machine was measured (round 2), and when it was
read. The code is not reached by it; every prose statement the diff adds is.

Places it reaches, each checked:

1. `RUNBOOK.md` §6b, the later copy of the proof script (reworded in round 1): holds.
   `data-raw/logs/rearing_limits_690/proof.R` compares `artifact_url` in its input check,
   runs only the two bundles that read wet's table, and that row's URL is
   `.lnk_discharge_wet_manifest()`.
2. `RUNBOOK.md` §6d, the two tuned configs in `habitat/fwa/v1/`: a reading of that date,
   written without the date. Members: `default_tuned_parent` and `default_tuned_review`
   (the third listed config is `default`), which agrees with the publish scripts under
   `data-raw/logs/`. True now, so not a finding.
3. `RUNBOOK.md` §6d, the grant prefix: the three private review prefixes named above it
   sit beside `fwa/v1/` under `habitat/`, not inside it; the grant is still written as
   future.
4. `NEWS.md`: the five places in code all carry the new address; `prefix` is an argument
   of the two bucket functions, so the old address still works there.
5. `CLAUDE.md`, the `gq` subsection: fresh's `link-tests` workflow (local checkout's
   `origin/main`) runs on every pull request with no filter, installs both packages'
   dependencies in one step and reads link's default branch; both pin one `gq` tag today.
6. Test comments. `test-study_area_legs.R`, "order from the stubs": in all 15 tests the
   order either comes from the stubs or does not change the result, apart from the accepted
   one-second margin. "Every wait gives up after 40 s": both waits do. `test-lnk_bucket.R`,
   "five places": a search finds those five. `test-lnk_barriers_unify.R`, "on any
   database": the stand-in removes the dependence on the database's function; the test
   still needs the two FWA lines, as the older one does.
7. `planning/`: the statements in `findings.md` about the local database and checkout give
   general conditions (a stock fwapg setting, a linked worktree), no host, spec, port or
   path. The full-suite result names the commit it ran at, so the later test edits do not
   make it misleading.

## Also checked
- `run.sh` now redirects its own output, so `run_legs()` returns when the driver exits and
  no longer when the background legs close the pipe. Every assertion reads what the driver
  wrote or a leg the driver waited for. A probe showed R's `timeout` still kills a looping
  script after that redirect (status 124).
- The stub's wait file is read line by line; `put()` ends the last line, so both wanted
  lines are read.
- The added lines of the full diff hold no home paths, machine names, IP addresses or
  private repository names.
