# Code check, round 2: the run and proof scripts, and round 1's fixes (#540)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14), table rows skipped, plus "Documentation Staleness", "Test the cold/create path of idempotent code, not just the warm no-op", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it". 18 of 39 headings read, 21 not.
- `code-check-r.md`: the sections on `system2(stdout = TRUE)`, Postgres row order, `sprintf("%g")` in SQL, `on.exit()` at a script's top level, `data-raw/` scripts loading the source tree, Rscript reading a script as it runs, `$` partial matching, driver values, `match()` and NA, testthat errors against failures, `skip_if_not()`, `trace(exit =)`, `sort()` collation. 13 of 138 read (the longest cut short by my output limit), 125 not.
- `code-check-shell.md`: the sections on bare `wait`, `if ! cmd`, a failed `cd`, `a && b || c`, psql interpolation, `local` in one statement, pathspec excludes, Paths, Quoting, bash 3.2 traps, a destructive setup and its undo, `for x in $(cmd | grep … || true)`. 12 of 77 read (Paths and Quoting cut short), 65 not.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start". 1 of 103 read, 102 not.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** `data-raw/logs/tuned_parent_540/run.sh:59` (used by `proof.R:319`) — the kept minimal streams tables have no index, so the near-river walks would take hours each.
  - `CREATE TABLE zz540_minimal.<wsg> AS SELECT * FROM working_<wsg>.streams` copies rows only. `fresh::frs_near_river()` (0.62.0) adds just a GiST on `geom`. Its walk then runs a correlated `LIMIT 1` lookup for every origin and main-stem pair, on `blue_line_key` and `downstream_route_measure`. fresh's own working tables carry `streams_blk_drm_idx` on those two columns.
  - Measured read-only on an indexed working table for MORR (28,868 rows): the plan answers that lookup from `streams_blk_drm_idx`. With index scans off, one lookup took 18 ms warm. A sample of origins scales to about 0.8 to 1.1 million pairs per walk there, so about 4 to 5 hours for one walk. The proof makes 16 (4 pairs by 4 groups), on a connection with no statement timeout. The hours are an estimate from the lookup time and pair count; no walk was run.
  - The near-river section is second to last, so `verdict.csv` is never written while it runs.
  - Fix: after the copy, create an index on `(blue_line_key, downstream_route_measure)` and one on `id_segment`, then `ANALYZE`. If the builds have already run, the indexes can be added to the kept tables without rebuilding.
  - **Rule:** none

- **[severity: bug]** `data-raw/logs/tuned_parent_540/proof.R:312-314, 336` — bull trout's spawning pair is counted on lines the rule never reads, so its km in `near_river.csv` are overstated.
  - The population is chosen by edge type alone. In `default_tuned/rules.yaml`, BT's spawning stream rule also has `in_waterbody: false`, which fresh compiles to `waterbody_key IS NULL`. Its other spawning rule, on river polygons, is stamped `near_river: false`. So a 1000, 1100, 2000 or 2300 line inside a waterbody never takes the pair, but the proof counts it. The header says "on the lines its rules read".
  - Size in `fresh_default`, on accessible BT lines of those edge types within the 0.0549 gradient, before the discharge filter: BULK 125.7 of 3,139.8 km, MORR 129.7 of 1,578.8, PINE 59.4 of 1,933.4, SETN 33.5 of 764.6. The other three pairs (CH, CO and ST rearing) have no such condition and are not affected.
  - Fix: carry `waterbody_key` into `pg_temp.k_*` and `pg_temp.s`, and add `waterbody_key IS NULL` where the stage's rules set `in_waterbody: false`.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/logs/tuned_parent_540/run.sh:87` — interrupting `run.sh` leaves the driver building.
  - Each step runs in the background (`( … ) & wait $!`) with no trap. A non-interactive shell starts such a child with SIGINT ignored, and bash cannot trap a signal that was ignored on entry, so the driver never sees Ctrl-C.
  - Probed with a stub driver of three `Rscript` groups. SIGINT to the process group ended `run.sh` and the group then running. The stub went on to the next two groups and finished after `run.sh` had exited. No `steps.tsv` row was written. A plain `kill` of `run.sh` leaves the child too, since nothing forwards the signal.
  - Why it matters: the operator believes the run stopped and starts the step again. Two builds then share `working_<wsg>`, which the script's own header forbids. Neither the script nor `study_area_run.sh` holds a lock that would refuse the second.
  - Fix: keep the child's PID and trap INT and TERM to stop its whole process tree before exiting, or run the step in the foreground without `&`.
  - **Rule:** code-check.md "A wrapper's exit is not the work"

## Checked and found sound

Run in a detached worktree with `Rscript`, `psql` and the driver stubbed; the worktree is removed.

- **Flags and environment.** Every flag `run.sh` passes exists in its driver and means what is assumed. The downstream-check note reaches only `minimal`; a note or schema left in the caller's environment is cleared for every step.
- **Failures.** A failing driver, a failing parent build and a failing `--verify` each stop the script with a non-zero exit, and later steps do not run.
- **Order and reruns.** `keep` after `tuned` fails loudly, because `tuned` drops the working schemas. By reading, `seed` can be rerun over rows an earlier seed loaded. `parents` rerun with the same `LNK540_OUT` is refused by the builder because its record exists: loud, and a new directory clears it.
- **Seed list.** It equals the groups the line rule names for the four, less the four (27), against a committed dependency map.
- **`proof.R`.** Eight of its queries (build, recompute, segment, gradient, access, two habitat, near-river) were planned with `EXPLAIN` against existing tables of the same shape; the temp-table builds were only read. The notes string matches what the build writes. Missing rows, NULL tokens and zero segments fail rather than pass. `cfg$rules` and the thresholds path resolve to `default_tuned`'s files.
- **Round 1's five corrected statements.** Each agrees with the code. The vocabulary retires `cut-min` and `grad-parent` at 0.93.0 and introduces `cut-min-2` and `grad-parent-2` there.
- **Private text.** Searched the added lines for home paths, host names, addresses, email addresses and credentials; none found.
