# Code-check round 3 (#585)

## Checklist read

- code-check-python.md: in full (index headings against the listener helper; none applies: the helper is a five-line script run by path under a non-stdlib name, no pytest, no `re`, no `urllib`).
- code-check-r.md, by heading (8 read): "`expect_gt()` and friends take no `info` argument", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". The other headings name no tool or shape this diff uses; not read.
- code-check-shell.md, by heading (2 read): "A `pgrep -f` waiter matches a waiter's command line, so it never exits" (not used), and the background-`&` rule as it reaches `system2()` (stdout is inherited, not captured, so the backgrounded python does not hold a reader). Others not read.
- code-check-spatial.md: none (no spatial code).
- code-check.md: the prose of every H3 under `## Mechanisms`; applied most: "A proxy is not the property", "A fixture that cannot reach the failure mode", "Restore the bug and prove the guard fires", "A guard that fails toward pass". Security and standalone rules name nothing this diff touches.

Index, diff and changed files read from file.

## The mechanism behind rounds 1 and 2's findings

Both round-1 findings are one assumption: **a statement true where the author stood is written as true in general, without checking it against the source or the other places it must hold.** In (a) a sentence was rewritten from memory of its meaning rather than from the source sentence; in (b) a port drawn at random was assumed free because it was free on the author's host. So the enumeration is every rewritten sentence against its source, and every assumption the code, tests and prose make about the host.

## Enumeration (b): host state

| assumption | where | checked | verdict |
|---|---|---|---|
| A wildcard `serverSocket(p)` succeeds beside a listener on `127.0.0.1:p` | roxygen of `.lnk_free_port()`, NEWS bullet | python, `SO_REUSEADDR` on both sockets (the permissive case): macOS OK; Linux (ubuntu container) `EADDRINUSE` | **macOS only** (finding 1); the code is right on both (a failed bind skips the port) |
| A second bind on a port this session holds fails | `local_held_port()`, `.lnk_free_port()` | `serverSocket(11777)` twice on macOS: "cannot be opened"; Linux refuses a bind beside a listening socket | holds |
| Workers connect to `localhost`, the host the probe tests | probe | `parallel:::workerCommand`: `master <- if (machine == "localhost") "localhost"`; `makePSOCKcluster` local path binds with `serverSocket(port)`, the same call as the bind test | holds; probe and pool use the same calls |
| IPv4 vs IPv6 | probe | R's `socketConnection` and the worker use the same resolver, so a listener on `::1` alone is reached by neither | consistent |
| `localhost` resolves | probe | if it does not, the probe errors, the port is taken, and the workers fail as they did before | not worse than before |
| A refused connection returns at once | probe `timeout = 2` | loopback refuses immediately | holds |
| Race between the probe's close and the pool's bind | `.lnk_free_port()` | accepted tradeoff | not worse than before (before, no check at all) |
| A seed set by a caller would make every PUBLISH draw the same candidates | `sample.int` default | no `set.seed` / `RNGkind` in `data-raw/habitat_publish.R` or `R/lnk_publish.R`; the bind test still separates concurrent pools | holds |
| `R_PARALLEL_PORT` pinned by a host | `.lnk_publish_run()` now overrides it | not set anywhere in the repo outside `planning/` | no consumer |
| python3 on PATH and runnable, starting within 5 s | `local_loopback_listener()` | same guard `stub_aws()` already uses; CI is ubuntu-24.04 only (flows `r-cmd-check.yaml@v1`) | pre-existing precondition |
| The listener's OS-chosen port is outside 11000 to 11999 | both new tests | the tests pass ports explicitly or pin parallel's default to it, so the range does not matter | holds |
| A free test port exists in the range | first #575 test | re-checked by `open_now()`, skips on none | holds (microsecond race accepted) |
| On Linux, the second #575 test without the fix | second test | the pinned default port's bind would fail at once instead of stalling; the test still fails without the fix | holds |

## Enumeration (a): every rewritten sentence of `research/species_presence.md`

Read against `git show ea11aec8:research/species_presence.md`, the overlay, the copy, `presence_check_402/decision_session/decisions.md`, and the #402 review archive. Each sentence below keeps its source's meaning unless noted.

- Header: dates of the three checks; 121 / 11 / 86 / 138; 223 = 85 kept + 138 kokanee (round 2 counted).
- Overlay: 136 rows; LARL GR and UTRE CH are `t` in the copy (`wsg_species_presence.csv`) and blank in the overlay, so "kept absent where the copy marks them" is right.
- The rule: release counts 74,495 by source and 75,739 with `source_ref`: unchanged figures.
- Present with no record: 12 none (UDEN six, KTSU CH and ST among them), 12 on releases (8) or undated (4): unchanged.
- Absent with records: kokanee 92 of 156; "recorded in 137 groups" (was "137 more", beyond the four marked): within this paragraph about absent cells it reads correctly.
- Promotion and steelhead: unchanged meaning.
- Measures: Bonnington fixed in round 1 and still right ("reached ... before the end of the last ice age"); UTMs, elevation, gradients: the operator's list, softened, not reversed.
- Range sources: McPhail and Carveth (1993) and the generalized layer read for six cells; McPhail (2007) not in the library; the Watersheds layer not read; "neither range layer is independent of the records" matches the #515 status ("Neither the layer nor its watersheds version is independent of the records").
- Barriers: "50 records count past a thin falls further down" drops the old "whose nearest is a gradient barrier". The source (`2026-11-issue-402-review-code-check/review-round3.md` row 7) counted "nearest is gradient with a thin falls further down". The two sets are the same: a record whose nearest blocking barrier is a falls with two or more other records above sits above the lower falls too, so that falls cannot be thin. Holds.
- Elevation: 19 = 16 Sustut + the three exclusion records: matches `decisions.md` and `observation_exclusions_link.csv`.
- Salmon tiers: 39 + 55 + 50 + 20 + 4 = 168; 20 literature = 9 Columbia cut off + 11 on #590 (2 Columbia steelhead, 4 Yukon, 5 Mackenzie); MESI SK and TURN ST are the other two Mackenzie cells, in "no records left".
- Resident cells, second review, #515, Duncan: same decisions and reasons as the removed sections; VICT DV's removal and re-add stated once.
- Tracker: "(QUES ST and VICT DV)" names the two adds that agree with the copy; in its sentence, after "a decision to add or remove", it reads as those.

`research/README.md` row, the three citation edits (CLAUDE.md, `wsg_species_presence_map.R`, `presence_range_515/README.md`): each now names a heading that exists.

NEWS bullet and roxygen against `findings.md` (Batch 45): 240 s = two 120 s `setup_timeout`s (verified in `parallel:::initDefaultClusterOptions` and `makePSOCKcluster`'s `setup_timeout + 5` check); "a second pool on the same port failed at once" is A2 run 5; "both failures within ten runs" is A1 run 3 and A2 run 5; "before its manifest" holds for all four. The one claim that does not hold everywhere is finding 1.

## Findings

- **[severity: fragile]** NEWS.md:3 and R/lnk_publish.R:183-189 — Both say, without qualification, that on a host where another program listens on the port on `127.0.0.1` alone, the master's wildcard bind succeeds, the workers reach that program and PUBLISH stalls four minutes. That was measured on a Mac only (`findings.md`, Batch 45, m4). On Linux the wildcard bind beside a listening `127.0.0.1` socket fails with `EADDRINUSE` (checked in an ubuntu container with `SO_REUSEADDR` on both sockets, the permissive case; the same script on macOS binds), so there PUBLISH fails at once with "port ... cannot be opened", as the second-pool case does, not after a four-minute stall. The code is right on both (a failed bind skips the port), and the tests pass on both, but the NEWS bullet a reader of a cloud (Linux) PUBLISH would read describes a failure that host cannot have. Fix: say "on macOS" for the stall, and that on Linux the same port fails the bind at once. Same mechanism as round 1 (b): one host's behaviour written as every host's.
  - **Rule:** code-check.md, "A proxy is not the property"
