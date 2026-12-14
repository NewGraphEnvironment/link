# Review round 3 (link#600)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check-r.md: headings "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "A `data-raw/` script must load the source tree, not the installed package", "`on.exit()` at a script's top level never fires", "`tempfile()` lives in the session tempdir...", "`system2(stdout = TRUE)` warns on a non-zero exit...", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`expect_message(regexp = ...$)`", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "A `function(...)` mock...", "`Rscript -e` supplies `--args` itself", "testthat 3e `expect_message()` returns the condition".
- code-check.md: Mechanisms prose; "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "Restore the bug and prove the guard fires", "A guard's scope, escape hatches, and remedies", "A wrapper's exit is not the work", "Do not edit files a long test run is reading".
- code-check-shell.md, code-check-spatial.md: index headings only; nothing in the diff touches them.

## What was checked

- Ran `test-driver_config.R` whole in a detached worktree of HEAD (`package = "link", load_package = "source"`, the required environment): 81 expectations pass, 1 skip (the database skip for the recompute failure-line test). Ran each new test alone by `desc =`: both pass (7 and 2 expectations). The working tree stayed clean and the working directory was restored after the width-to-MAD test (`withr::local_dir` is registered after `local_tempdir`, so the directory is left before the temp directory is removed). The `driver_path()` call comes before the `chdir`, and `normalizePath()` makes it absolute, so a relative `LNK_TEST_DRIVER_DIR` still resolves.
- Test isolation: neither new test sets an environment variable, an option or a connection; the later tests that use `testthat::test_path("..", "..")` run after the directory is restored and pass in the whole-file run.
- Under `R CMD check`: `data-raw/` is in `.Rbuildignore`, so `driver_path()` skips both new tests there (same as every other test in the file); `planning/` is also ignored. `withr`, `testthat (>= 3.0.0)` are declared; `expect_no_match` and `local_tempdir` exist in the installed versions (testthat 3.3.2, withr 3.0.3) and the file already depends on current testthat/withr behaviour.
- The `--out=x` case: ran the script by hand from an empty temp directory; it passes the check, stops at `load_all()` with "Could not find a root 'DESCRIPTION'", and writes nothing.
- Pre-run gate: `git diff --name-only origin/main...HEAD` lists NEWS.md, `data-raw/habitat_variants_build.R`, `data-raw/query_width_mad_equivalent.R`, `tests/testthat/test-driver_config.R` and `planning/active/*`. None is under `PRETEST_LINK_PATHS` (`R/`, `inst/extdata/`, `DESCRIPTION`, `data-raw/wsg_run_one.R`, `wsg_recompute_one.R`, `schema_consolidate.R`, `study_area_run.sh`, `wsg_stall_sample.R`). No gate record is voided. The builder uses no random draws, so `.lnk_free_port()`'s `sample.int()` shifts no seeded result.
- Claims: the NEWS "since 0.107.1" matches the NEWS entry and the tag that holds `.lnk_free_port`; the "2 of 2 workers failed to connect" figure matches `findings.md`; the 240 s stall is the PUBLISH entry's; "Not run: the width-to-MAD script against the database" matches the plan (box unticked, "Not run yet") and `progress.md`; no document claims it ran. The plan's unticked boxes (gate-path check, PR body, validation) are unticked, and the ticked ones named an action that ran.

## Findings

- **[severity: fragile]** NEWS.md:6 — "the old `start_cluster()` failed ... and the new call starts both workers". The old side ran `start_cluster(2L)` itself; the new side ran only `parallel::makeCluster(2L, outfile = "", port = .lnk_free_port())` because the database did not answer (`findings.md`, Phase 1, says so). The sentence is literally true of the `makeCluster` call, but a reader will take "the new call" as the branch's `start_cluster()`, and the bullet's only "Not run" statement names the other script. Say in the NEWS that the branch's `start_cluster()` itself was not run (the `makeCluster` call it makes was).
  - **Rule:** none

No bug or security finding.
