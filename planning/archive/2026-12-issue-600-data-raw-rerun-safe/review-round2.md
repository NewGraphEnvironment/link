## Checklist read
- code-check-python.md: in full (no Python in this diff).
- code-check-r.md: headings read in full for: "A `data-raw/` script must load the source tree, not the installed package", "`on.exit()` at a script's top level never fires", "`Rscript -e` supplies `--args` itself", "`system2(stdout = TRUE)` warns on a non-zero exit...", "Rscript reads a script as it runs", "A `function(...)` mock hides arguments...", "`tempfile()` lives in the session tempdir...", "Tests that silently do not run"; rest by index only (no other heading names a tool this diff touches).
- code-check-shell.md, code-check-spatial.md: index only (no shell or spatial code in the diff).
- code-check.md: Mechanisms prose read: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "Restore the bug and prove the guard fires", "A wrapper's exit is not the work", "A guard's scope, escape hatches, and remedies"; rest by index.

## Mutants
Each run in a detached worktree of HEAD, baseline `test-driver_config.R` green (1 pre-existing DB skip), file restored between runs.

| mutant | test result |
|---|---|
| a: `port =` removed from `makeCluster()` | killed (walker, line 201) |
| a2: `port = 11000L` constant | killed |
| a3: `pp <- .lnk_free_port(); makeCluster(..., port = pp)` (functionally equal) | killed (test is stricter than the property; harmless false positive) |
| a4: `do.call(parallel::makeCluster, list(n, outfile = ""))`, no port | killed, but only because it leaves zero direct hits (`expect_gte(hits, 1)`) |
| a5: alias `mk <- parallel::makeCluster; mk(n)` | killed, same reason |
| a6: original kept plus a second `parallel::makePSOCKcluster(n)` with no port | killed |
| a7: `parallel:::makeCluster(n)` no port | killed, same reason as a4 |
| a8: pipe form `n \|> makeCluster(outfile = "")` | killed |
| a9: lambda wrapper, no port | killed, same reason as a4 |
| b1: refusal removed, old default restored | killed (2 failures) |
| b2: refusal moved below `load_all()` | killed (2 failures) |
| b3: default read back (`opt("out", "data-raw/logs/habitat_thresholds_307")`) | killed (no-arg case) |
| b4: refuse only when `--out` absent (`--out=` passes) | killed |
| b5: refusal message reworded | killed |
| b6: directory created before `load_all()` | killed (empty-directory assertion, line 227) |

No mutant survived. One structural gap, not a failing mutant: the walker only sees direct `makeCluster`/`makePSOCKcluster` calls, so a port-less start added through `do.call` or an alias *beside* the existing call would pass (a4, a5 and a9 fail only because they replaced the sole call). No such start exists today: `grep` of `data-raw/*.R`, `data-raw/*.sh` and `R/*.R` finds exactly two cluster starts, `data-raw/habitat_variants_build.R:1111` (now with `port`) and `R/lnk_publish.R:156` (already `.lnk_free_port()`); the only other is `data-raw/logs/lift_rules_520/count.R`, a committed evidence script, out of scope.

## Other checks run
- Refusal parsing, run for real from the repo root with the database unreachable: no args, `--out`, `--out /x`, `--out=`, `--out=a --out=` (last wins, empty) all stop with "--out=<dir> is required" before `load_all()`; `--out= --out=<dir>` and `--species=BT --out=<dir>` pass the check, reach `load_all()` and stop at the connection timeout. Only the named scratch directory was created.
- Callers: RUNBOOK.md:2270, CLAUDE.md:1102, research/habitat_discharge.md:3 and test-lnk_config.R:481 name the script by path as a producer only; no workflow, driver, shell script or test runs it without `--out`.
- Moving `opt()` above `load_all()`: the diff is `opt()` (reads `commandArgs()` only), the `dir_out` line and refusal moved up, `suppressPackageStartupMessages(load_all; library(DBI))` moved below them, the old `dir_out <- opt("out", <committed dir>)` line deleted. Nothing between uses package code. Header text matches behaviour (usage line, "no default", output list).
- NEWS: the 0.107.1 entry does give PUBLISH's pool `.lnk_free_port()` (commit 293de0fa, tags v0.107.1 and v0.108.0); the script paths are not in `PRETEST_LINK_PATHS` (`data-raw/pretest.R`); the old-versus-new port claim matches planning/active/findings.md Phase 1; the "not run against the database" statement matches Phase 2. The `# link (development version)` heading is the form earlier releases used.
- `.lnk_free_port()` is visible to the script: it is defined in the package namespace and `load_all()` (line 107) runs before `start_cluster()` is called (line 1317).

## Clean
No issues found.
