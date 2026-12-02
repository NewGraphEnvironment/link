# Code-check round 4 (#551 / #546), at ee11bd37

## Checklist read

- code-check-python.md: not read in full (the diff holds no Python; no heading applies).
- code-check.md: the prose of every H3 under `## Mechanisms` was skimmed. Read closely: "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Zero-length, empty, and unset are three different things", "One fact derived twice". Of the standalone rules, "Documentation Staleness" was read; the other standalone headings were not, because none names a shape this diff uses.
- code-check-shell.md, read by heading: "Empty arrays under `set -u` on bash 3.2", "`wait` with no argument waits for every background job in the shell", "A second `trap … EXIT` replaces the first", "`a && b || c` runs `c` when any step before the `||` fails". The rest were not read.
- code-check-r.md, read by heading: "Read-back shape must match write-back shape" (line_added.tsv: header-only and with rows). The rest were not read.
- code-check-spatial.md: no heading applies; none read.

The index, the diff, round 3's fix diff and the changed files were read from file.

## Round 3's fix, checked

- **`LINE_ADDED` is set in the shell where the banner and the hint run, on every path.** It is initialised to `""` unconditionally (study_area_run.sh:712) before `--recompute-only`, `--preflight-only` or bucket resolution. Every new read uses `${LINE_ADDED:-}`. It is set from the buckets (1921) before `line_added.tsv` is written and before any spin, leg, `burn_cyphers` or `hosts_kept_report`. Those run in subshells that inherit it. Under `--recompute-only` it is read from the file (1023), and `run_calibrate_hint` returns early there because that pass's phases file has no `model` row. A failure before the buckets resolve leaves it `""`, and no host exists yet to keep.
- **The calibrator reads the file the driver writes.** `ts` is `basename(--phases)` less `_phases.tsv`, the driver's `${TS}`, and the file sits in the same `LOG_DIR` as `${TS}_line_added.tsv`.
  - Exact mode writes no file, so `file.exists` is FALSE and the run is calibrated.
  - A closure run that added nothing writes a header-only file, which `read.delim` reads as 0 rows, so the run is calibrated (tested).
  - The hint and the calibrator agree: the hint tests `LINE_ADDED` non-empty, and the calibrator tests for rows in the file.
- **The kept-host banner's remedy works.** Under `--recompute-only --wsgs=<added>`, `RO_RUN_ALL` is the union of logged ∪ run_wsgs.tsv ∪ `--wsgs`, and `LINE_RUN` adds `LINE_ADDED`. So the narrow check still sees the closure groups as run groups and does not under-report them as outside groups.

## Every consumer of the run's group set

| Consumer | Takes the wider set (closure plus added)? |
|---|---|
| `HOST_BUCKET` / `DISP_BUCKET` | Yes. Appended before any reader. |
| Model legs (B_SPACE), `host_account`, `host_release`, `hosts_kept_report` and its `check`, `preflight_worker_rows` (called after the append) | Yes |
| `run_wsgs_write` / `run_wsgs.tsv`, and through it `recompute_landed`, `recompute_ready`, `recompute_audit.R`, `recompute_readers_check.R`, coverage (`COV_RECOMPUTE`), `ALL_WSGS` | Yes |
| `RUN_ALL` and `LINE_RUN` | Yes |
| `lines_check` | Skips the added groups by design |
| Compare (`CMP_WSGS`) | Excludes them by design |
| `--recompute-only` | Reads `line_added.tsv` |
| Calibrator and plan | Refused (round 3) |
| `build_minutes_append.R` | Records the added groups' real build minutes. Correct. |

No further instance of round 3's mechanism was found.

## Findings

- **[severity: fragile]** NEWS.md:5, RUNBOOK.md:2453, RUNBOOK.md:3569, and the banner text at data-raw/study_area_hosts.sh:681-683 (with its comment at study_area_hosts.sh:678 and at study_area_finish.sh:1124): the prose says an added group's "own checks read groups outside the run by construction", and that run bare "its full check refuses it by construction".
  - This is not so by construction. The branch's own evidence has a counterexample: `planning/active/findings.md:36` and `data-raw/logs/closure_line_546/README.md:7` both say TSAY's closure adds KITL, which "reads only TSAY", so KITL's full check passes. `run_unchecked_report`'s comment (study_area_finish.sh:922-923) also allows for it: "an added group whose check passed is checked".
  - Consequences:
    - The release notes and the RUNBOOK state an unsupported quantifier as the reason for the narrow check.
    - The recovery banner gives an operator a false reason, though its advice (use `--recompute-only`) is still harmless.
    - A reader of the RUNBOOK expects every added group to show up as an override, when some pass.
  - Fix: reword to "may read groups outside the run" / "its full check can refuse it".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
