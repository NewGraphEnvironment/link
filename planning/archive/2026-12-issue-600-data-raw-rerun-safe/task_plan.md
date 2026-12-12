# Task: Backlog move 36: Two data-raw scripts made safe to re-run (#600)

**If we do it:** two `data-raw/` scripts can be re-run safely: the variants builder's worker pool starts on a port nothing else holds, and the width-to-MAD script cannot overwrite #307's committed evidence. **If we never do:** about one variants start in a thousand stalls four minutes and fails where another program listens on a port the pool picks, and a re-run of the width-to-MAD script without `--out` silently rewrites a committed evidence directory.

Two members: #591 (batch 47) and #596 (batch 48). One phase per batch, one PR.

## Decided at the gate

No plan gate was held in the planning pane: these are the move's own decisions and this plan's mechanism choices (2026-12-11).

- **Batch 48 takes #596's option 1, refuse to run without `--out`** (the move's body, #600). The plan found no reason for option 2: the defect is the default. An explicit `--out=` naming #307's directory is still written to, as a deliberate act, and the header stops suggesting it.
- **The refusal sits above `load_all()` and above any write** (mechanism). It then needs neither the package nor a database, and its test can run the script from an empty temp directory, where even the old script can write nothing.
- **`.lnk_free_port()` is used as it is** (mechanism). Its failure message says "for the aws pool"; rewording it is an `R/` edit, on the pre-run gate's paths and pinned by `test-lnk_publish.R`, for a message that shows only when 50 candidate ports are all taken.
- **Scope stays at #591 and #596.** Seven other `data-raw/` scripts default `--out` into a committed evidence directory (`findings.md`, "The same shape elsewhere"). They are not changed here; a follow-up issue is drafted there.

## Before running anything (added by the Plan review)

- **`R_LIBS`, from Phase 1 on.** `load_all()` refuses a `fresh` below `DESCRIPTION`'s floor (0.60.1). Where the host's shared library is older, set the environment variable `R_LIBS` to a library that holds it (machine memory names one) on every R command. The variable, not `.libPaths()`, so PSOCK workers and `Rscript` children inherit it. A `load_all()` failure is never grounds for writing "not run".
- **`PGCONNECT_TIMEOUT=10` on every R and `psql` command.** Neither the test helper nor the two scripts set a connect timeout, so a database that does not answer hangs them. Probe first: `PGCONNECT_TIMEOUT=10 PGPASSWORD=postgres psql -h localhost -U postgres -d fwapg -Atc 'select 1'`. If it fails, take the no-database path each live step names. Do not restart the database container: other sessions use it.
- **`R_ENVIRON_USER=/dev/null` on every test run.** When the local database does not answer, `skip_if_no_db()` (`tests/testthat/setup.R`) falls back to `PG*`, which a user `.Renviron` can point at another database, and the tests create schemas there.

## Phase 1: Batch 47, the variants pool on a free port (#591)

- [x] Before building: `source <soul>/skills/_shared/soul_shared.sh && T=$(soul_published_tree <soul> --offline-falls-back-to-head) && bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 600 600-backlog-move-36-two-data-raw-scripts-mad --batch 47`, all in one command since shell state does not persist (`<soul>` is the soul checkout). Expected: `FREE #591`. On a non-zero exit or any line not starting `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Failing test first, in `tests/testthat/test-driver_config.R`: parse `habitat_variants_build.R` (through `driver_path()`) and walk every call. Copy the walker in `tests/testthat/test-lnk_presence.R` (about line 187): its `if (!missing(a))` is needed, because a walker without it dies on this script's `x[cond, ]`. Take the call's name from `h <- e[[1]]`, using `h[[3]]` when `h` is a `::` call; for every `makeCluster` / `makePSOCKcluster` hit require `identical(e[["port"]], quote(.lnk_free_port()))`, and `expect_gte(length(hits), 1L)` so a rename cannot pass it empty. Red on the current script (one hit, no `port`).
- [x] `data-raw/habitat_variants_build.R:1110`, in `start_cluster()`: `cl <- parallel::makeCluster(n, outfile = "", port = .lnk_free_port())`, with a one-line comment naming link#575. Nothing under `R/` changes. The test goes green.
- [x] Live proof, both ways, from the repo root after `load_all()`:
  - A listener on `127.0.0.1` alone, in `python3` (R's `serverSocket()` cannot bind loopback only), as `local_loopback_listener()` in `test-lnk_publish.R` does; stop it afterwards. Set parallel's default port to it: `list2env(list(port = lo, setup_timeout = 10), envir = utils::getFromNamespace("defaultClusterOptions", "parallel"))`.
  - In the global environment define `say` (a `message()` wrapper taking `sprintf` arguments), `variant_helpers <- character(0)` and `conn_args` (the script's local-docker values), then evaluate only the `start_cluster <- function ...` expression taken from a parsed script. Never source the whole script.
  - Old: parse `git show origin/main:data-raw/habitat_variants_build.R` from text. `start_cluster(2L)` fails, and the error must say `workers failed to connect` (any other error proves nothing). The orphaned workers then print `Execution halted`; that is expected.
  - New: the branch's definition starts two workers; stop them. They only read `pg_backend_pid()`, so nothing is written.
  - No database: the old run needs none. For the new side, call `parallel::makeCluster(2L, outfile = "", port = .lnk_free_port())` against the same held port, stop it, and say `start_cluster()` itself was not run.
  - Put both outputs in `findings.md`.
- [x] Commit, naming #591.

## Phase 2: Batch 48, `--out` required in the width-to-MAD script (#596)

- [x] Before building: the same `members_check.sh` command with `--batch 48` (expected: `FREE #596`).
- [x] Failing test first, in `tests/testthat/test-driver_config.R`, in this shape. Do **not** call `run_r_driver()` or `driver_path()` after changing directory (their path is relative, so the test would skip), and do not copy the file's `with_dir(testthat::test_path("..", ".."), ...)`, which runs the script from the repo root:

  ```r
  p <- driver_path("query_width_mad_equivalent.R")   # before any chdir
  d <- withr::local_tempdir()
  withr::local_dir(d)
  # then, per case:
  # system2(file.path(R.home("bin"), "Rscript"), c(shQuote(p), args),
  #         stdout = TRUE, stderr = TRUE)
  ```

  - No arguments, and `--out=`: both exit non-zero and both outputs hold `--out=<dir> is required`.
  - `--out=x`: the output does **not** hold `is required` and does hold `DESCRIPTION` (it got past the check and stopped at `load_all()`, which finds no package there). Without this case a script that always refuses would pass.
  - After all three, `d` is still empty.
  - The red run must show failures, not skips. On the current script every case dies at `load_all()` there and writes nothing. Never run the old script from the repo root: that rewrites #307's directory.
- [x] `data-raw/query_width_mad_equivalent.R`: move `opt()` above the `load_all()` block; right after it, `dir_out <- opt("out", "")` and, when empty, `stop("--out=<dir> is required: ...", call. = FALSE)`; delete the defaulted `dir_out` line (now line 64).
- [x] Same file's header: the usage block shows `--out=<dir>` as required (not `[--out=data-raw/logs/habitat_thresholds_307]`), and the parenthetical "(and by default it writes into #307's committed directory; pass --out=)" goes. It wraps over two lines (about 15-16); keep the full stop and the `#302 measured ...` sentence that follows.
- [ ] It still runs: `--out=<absolute scratch dir outside the repo>` against the local fwapg exits 0 and writes `width_mad_equivalent.csv`, `width_mad_conversion.csv` and `stamp.txt` there, and `git status --porcelain data-raw/logs/habitat_thresholds_307` prints nothing. Values are not compared with #307's (the persist schema has been rebuilt since). If the database does not answer the probe or holds no `fresh_default`, say it was not run; the `--out=x` test case still shows the argument is accepted. **Not run yet (2026-12-11, 17:19 UTC): the local fwapg did not answer (both containers `unhealthy`, left alone); retry the probe at Phase 3.**
- [x] Commit, naming #596.

## Phase 3: Close out

- [x] Run `test-driver_config.R`, `test-lnk_publish.R`, `test-lnk_presence.R` and `test-lnk_wsg_downstream_check.R` from the source tree (the last two read `habitat_variants_build.R`), with the three variables above; read the skip count, and say which skips are database skips. With a database up, these tests create a `working` schema and scratch schemas: expected.
- [x] A NEWS bullet under a new `# link (development version)` heading above `# link 0.108.0`; no version change in the branch. Commit it.
- [x] Then, with everything committed: `git diff --name-only origin/main...HEAD` holds no path that `PRETEST_LINK_PATHS` (`data-raw/pretest.R`) covers, so no gate record is voided.
- [ ] The PR body says `Bump: patch` and closes #600, #591 and #596.

## Owed at the end (reported, done after merge)

- [ ] Show the owner the drafted follow-up issue about the other `data-raw/` scripts whose `--out` defaults into a committed evidence directory (`findings.md`); file it only on their word.

## Validation

- [x] Tests pass
- [x] `/code-check branch`: three rounds (1 and 2 Clean; 3 found one NEWS claim short of its evidence, reworded; none inside a fix), `review-verdict.md`
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **#591:** the parse test, red on `origin/main`'s script and green on the branch's; the live run against a held loopback port, failing before with `workers failed to connect` and starting two workers after (through `start_cluster()` when the database answers).
- **#596:** the refusal test, red before and green after, with its `--out=x` case and the temp directory left empty; one real run into a scratch directory with #307's directory unchanged, when the database answers.
