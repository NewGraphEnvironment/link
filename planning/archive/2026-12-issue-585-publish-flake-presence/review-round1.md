# Code-check round 1 (#585 branch: #575 port fix, #582 research consolidation)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: read by heading: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "`expect_gt()` and friends take no `info` argument", "A `skip_if_not()` skips only its own `test_that()` block", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight" (9 read; the rest not read, about 160).
- code-check-shell.md: no heading names a tool or shape this diff uses beyond what the R sections cover (the test's `sh -c '... & echo $!'` was checked against CLAUDE.md's background-process note instead); 0 read.
- code-check-spatial.md: "GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master" (1 read; the rest not read).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped.

Index, diff and changed files read from file.

## What was run

- `test-lnk_publish.R` on the branch: 0 failed, 0 error, 0 skipped (30 s).
- In a throwaway worktree, two mutations: dropping the `localhost` connect probe in `.lnk_free_port()` reddens "the pool's port is one no other listener holds" (2 failures, macOS); dropping `port = .lnk_free_port()` from `makePSOCKcluster()` makes "the pool starts where parallel's own port is taken by a loopback listener" error. Both guards fire.
- Research numbers re-derived: tracker 356 rows = 121 add, 86 keep, 138 pending, 11 remove; overlay 136 = 119 `t` adds + 11 removes + LARL GR + UTRE CH + 4 `ko` (QUES ST and VICT DV are the two adds with no row, both `t` in the copy); the 2026-12-04 check (`presence_check_542/disagreements.csv`) flags 223 = 79 `#402` keep + 6 `#515` keep + 138 `#516` pending, MESI SK the one keep it no longer flags; the 20 Columbia/Mackenzie/Yukon cells and the 11 named for #590 match `presence_check_402/disagreements.csv` and the tracker stories ("left unmarked until the literature review", "the literature review may revise it"); #590 exists and is about those eleven; DUNC WCT 9 → 10 matches `presence_check_501/after/cells.csv` against `presence_check_542/cells.csv`. No citation of a removed heading remains outside `planning/archive/`; every heading cited by CLAUDE.md and the data-raw files resolves.

## Findings

- **[severity: bug]** research/species_presence.md:71 — "(Kootenay Lake, reached above Bonnington Falls after the last ice age, is the counter-example)" reverses its source. The operator's statement, as recorded in `planning/archive/2026-10-issue-402-presence-screen/task_plan.md:7` and `findings.md:93`, and in the old file's text, is that fish reached above Bonnington Falls **before the end** of the last ice age. The rewording changed the timing, which is the point of the counter-example (access before the falls became a barrier). Restore "before the end of the last ice age".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-lnk_publish.R:313 — `free <- setdiff(11000L + sample.int(1000L, 50L) - 1L, c(lo, held))[1]` assumes the drawn port is free on the host, and the test then asserts `.lnk_free_port(c(lo, held, free))` returns it. On the host this branch was measured on, a program listens on `127.0.0.1:11434`, inside the range; when `free` lands on it (about 1 run in 1,000, more with any other listener or a concurrent pool in the range) `.lnk_free_port()` correctly rejects all three and the test fails with "no free port for the aws pool among 3 tried". That is a new intermittent failure in the file whose flake this branch removes. Choose `free` by the same two tests the function applies (bind, then refused connect) before using it, or skip when it is taken.
  - **Rule:** none
