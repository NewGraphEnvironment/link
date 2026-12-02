# Code-check round 1 (link#546 / #551): closure runs add one level of the line rule

## Checklist read

- code-check.md: the `## Mechanisms` intro and the full prose of "A guard that fails toward pass" (table rows skipped). The other 13 mechanism H3s and every stand-alone rule were not read in full; I worked from their index lines.
- code-check-shell.md: no section read in full (0 of its headings). Its index lines were applied to the shell changes, among them `a && b || c`, a failed `cd`, `grep -c`, `set -u` empty arrays, `wait`, `$(...)` exit in a function, and macOS `sed` on invalid bytes.
- code-check-r.md: no section read in full (0 of its headings). Its index lines were applied, among them `on.exit()` at top level, `getFromNamespace` against `link:::` under load_all, `strsplit` on empty strings, `sprintf` and SQL literals, and testthat skips.
- code-check-spatial.md: not applicable (no spatial code in the diff); 0 headings read.
- code-check-python.md: not read (no Python in the diff).

Read budget was limited, so the reading above is partial. The review rests mainly on tracing the changed code paths in the checkout.

## Clean

No issues found.

What was traced in the checkout to reach this verdict:
- `wsg_recompute_one.R`: `recompute_wsg()` ends with the post-condition at function level, so `g` is always returned. The narrow check runs only with no operator note and the group in `LNK_LINE_ADDED`. `.rc_note` reaches `.lnk_log_recompute_finish(notes=)`, which appends it in the same `UPDATE` as `date_end`. The note is passed to `sprintf` as an argument, not as the format string, so a `%` in it is safe.
- `.lnk_wsg_check_added()`: in warn mode the check returns `dams = missing_dams`, `wsgs_*` and `elapsed_s`, so the override note and the `downstream check ... in ... s` line are both built.
- `study_area_run.sh`: added groups are appended at lines 1906-1922. That comes after the DUP check and before `RUN_ALL`, `print_decisions`, `preflight_worker_rows` (1951), `run_wsgs_write` and the recompute scheduler start (2368), so every consumer of the buckets sees the added groups. `LINE_RUN` is also set before the scheduler subshell forks. The `exit 1` in `line_added()` runs inside `$(...)`, but the plain assignment that captures it propagates the failure under `set -e`.
- `recompute_ready` blocks a group only on dependencies inside the run, so an added group whose dependencies lie outside the run is not stalled.
- `run_expected_recompute_only` sets `RO_RUN_ALL` before its early return under `--wsgs=`. `.hosts_union` is variadic.
- `run_unchecked_report` reads `<TS>_recompute.log`, which `run_finish_recompute` assembles in both pool and early modes. Its sed pattern matches the recompute's printed line.
- `study_area_verify.sql`: `bad` is declared `text`, the three `%` placeholders in `RAISE` match three arguments, and `%%` inside `format()` is escaped.
- `habitat_variants_build.R` calls `pkgload::load_all()` unconditionally, so the bare `.lnk_wsg_line_added()` call resolves. The error-mode re-settle of the focal groups runs after the loop over `c(closure, added)`.
- `recompute_parity.sh` and `recompute_sweep.sh`, which eval `recompute_one` under `set -u`, get the `${LINE_ADDED:-}` and `${LINE_RUN:-}` defaults.

index, diff and changed files read from file
