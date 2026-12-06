# Code-check round 4 (#585)

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: headings read: "`expect_gt()` and friends take no `info` argument", "`tryCatch()` nests its handlers…", "`clusterApply()` returns `NULL` for no tasks…", "`tryCatch(warning = )` DISCARDS the value…", "Tests that silently do not run", "`system2(stdout = TRUE)` warns on a non-zero exit…" (6 of 136; 130 not read, no tool, shape or pattern of theirs in the diff).
- `code-check-shell.md`: headings read: "`&` binds to the whole `&&` list…", "`wait` with no argument…" (2 of 77; 75 not read).
- `code-check-spatial.md`: no heading read (0 of 101; the diff touches no spatial tool).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (tables and evidence blocks skipped); no other heading read.
- Index, diff and changed files read from file.

## What was checked

- NEWS.md line 3 and the roxygen above `.lnk_free_port()` against `parallel:::initDefaultClusterOptions` and `makePSOCKcluster` (R 4.5.2): the port is `11000 + 1000 * ((ran1 + time/300) %% 1)`, set once per session, never checked; the stall is two `socketSelect(timeout = setup_timeout)` waits before the `setup_timeout + 5` check, so 240 s whatever the worker count (holds for PUBLISH's default 8 jobs, not only the tests' 2). The macOS / Linux split matches `findings.md` Batch 45 and round 3's container check. "Ollama's 11434 is in the range", "first of 50 random ports in that range", "Either stopped PUBLISH before its manifest" and "both failures occurred unforced within ten runs" (A1 run 3, A2 run 5) hold.
- `.lnk_free_port()`: bind first, then a `localhost` connect, both with base R sockets as the workers use; a bind failure and a refused connect each take the expected branch. `test-lnk_publish.R` run: 20 tests, 0 failed, 0 error, 0 skipped. `info = r$out` is a single pasted string; `expect_equal()` / `expect_false()` accept `info`.
- `research/species_presence.md` against the old file and its sources: tracker 121 add / 86 keep / 138 pending / 11 remove; the 2026-12-04 check flags 223 cells, 85 `keep` (79 `#402`, 6 `#515`) and 138 `#516`, the one unflagged keep being MESI SK; overlay 136 = 123 `t` (119 adds + 4 `ko`) + 13 blanks (11 removals + LARL GR + UTRE CH, both `t` in the copy); QUES ST and VICT DV are the two adds with no overlay row; the eleven #590 cells match #590's table and are `keep` rows in the tracker; the 20 Columbia / Mackenzie / Yukon cells are 11 + 5 + 4 (MESI SK and TURN ST sit in "no records left"); the 24 present-without-record cells tally to 24 across the paragraphs; 35 Liard groups, 15 marked RB in the copy; DUNC WCT 9 to 10 counting records (`presence_check_542/cells.csv`); the three exclusions are in `observation_exclusions_link.csv`. Every quoted heading cited from CLAUDE.md, `data-raw/` and the 515 README resolves.

## Findings

- **[severity: fragile]** tests/testthat/test-lnk_publish.R:240-241 — The comment says a pool on parallel's default port, taken by the loopback listener, "would stall setup_timeout and then fail with 'workers failed to connect'". That is the macOS behaviour only. On Linux (the CI runner is ubuntu) the wildcard bind beside the listening `127.0.0.1` socket fails at once with "port … cannot be opened", the case the round-3 fix now states in NEWS and the roxygen. The test is right on both platforms (without the fix it fails either way, round 3 row 33), but its comment is the same one-host-as-every-host statement round 3 fixed two files away. Fix: "on macOS a pool on it would stall `setup_timeout` and then fail with 'workers failed to connect'; on Linux its bind fails at once".
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a claim true where the author stood, written as general)

- **[severity: fragile]** research/species_presence.md:117 — "The kokanee cells wait for the species' return (#516)" closes the paragraph on the 24 cells marked present without a counting record, but only one of the 24 is a kokanee cell (CARP KO; tracker `present_unsupported` rows, and the 402 stamp's 24). The old text's plural covered kokanee and rainbow together ("the kokanee and rainbow cells"); with rainbow moved out, the plural now overstates a count of one. Fix: "CARP's kokanee cell waits for the species' return (#516)".
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (compression adds a claim: a plural that no longer holds for its set)
