# Code-check round 2 (#585)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading (7 read): "`expect_gt()` and friends take no `info` argument", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". The other headings in the index name no tool or shape this diff uses; not read.
- code-check-shell.md: no section read in full; the index lines for background `&`, `system2` capture and `pgrep` were checked against the listener helper and none applies (its `sh -c '... &'` runs under `system2()` with inherited stdout, not captured).
- code-check-spatial.md: none (no spatial code in the diff).
- code-check.md: the Mechanisms headings from the index, applied to the port guard and its tests ("Restore the bug and prove the guard fires", "A fixture that cannot reach the failure mode", "A guard that fails toward pass"); the security and standalone rules name nothing this diff touches.

Index, diff and changed files read from file.

## What was checked

- **Round 1's Bonnington fix:** the new sentence keeps the old meaning (fish reached above Bonnington Falls *before* the end of the last ice age; Kootenay Lake the counter-example).
- **Round 1's port-test fix:** `open_now()` binds, closes, then probes `localhost`; `Filter(...)[1]` on no match is `NA_integer_` and skips. Ran `test-lnk_publish.R` at HEAD: 20 tests, 0 failed, 0 errors, 0 skipped. Mutation in a throwaway worktree (connect probe removed from `.lnk_free_port()`, so every bindable port is accepted): the first #575 test fails with 2 failures, so on this Mac the loopback listener's port passes the bind and only the connect probe rejects it. The worktree is removed.
- **`info =`** is passed only to `expect_equal()` and `expect_false()`, which take it.
- **Test dependencies:** `withr` is in Suggests, `parallel` in Imports; `serverSocket()` is base R from 4.0, under `Depends: R (>= 4.1)`. Two workers per pool, inside the `_R_CHECK_LIMIT_CORES_` cap.
- **Seeded RNG:** `.lnk_free_port()` draws with `sample.int()`; no caller of `.lnk_publish_run()` sets a seed.
- **Prose, against sources:**
  - Overlay: 136 rows = 119 `t` outside `ko` + 11 removes + LARL GR and UTRE CH + 4 `ko` (counted from the overlay CSV).
  - Tracker: 121 add, 86 keep, 138 pending, 11 remove = 356; 121 adds less 119 overlay adds is QUES ST and VICT DV, both `add` rows that agree with the copy.
  - The 2026-12-04 check (`presence_check_542/disagreements.csv`) flags 223 cells: 79 `keep` from #402, 6 from #515, 138 `#516` pending. That is the same as `presence_check_501/after/`. The one `keep` not flagged is MESI SK, whose record is now excluded.
  - The eleven cells said to wait on #590 match #590's table and their tracker stories.
  - The six #515 cells' reasons (TURN: steelhead do not reach the Mackenzie; UFRT the lower Liard; TUTR no rainbow in the BC Yukon) match their tracker stories and `presence_range_515/README.md`. So do "Watersheds is a custom download, not read" and "neither range layer is independent of the records".
  - The three high-elevation records are the three rows of `observation_exclusions_link.csv`.
  - First-review removals: 6 UDEN + CT THOM, CT LNTH, GR BULL = the 9 `#402` removes. VICT DV is now an add.
  - Every repo citation of a removed heading outside `planning/` now names "The decisions in force".

## Clean

No issues found.
