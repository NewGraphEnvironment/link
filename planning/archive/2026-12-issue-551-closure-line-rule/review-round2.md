# Code-check round 2 (#551 / #546), branch at 3e3270d3 against 7e254fd8

## Checklist read

- code-check-python.md: index only. The diff has no Python, so no section applies.
- code-check.md: every H3 under `## Mechanisms` read as prose, `|` rows skipped (all 14). Under "Rules that stand alone", only headings were read; none names a shape this diff uses.
- code-check-r.md: read in full: "`strsplit()` drops a trailing empty field…", "`nzchar(NA)` is TRUE…", "`$` on a list partial-matches…", "A `data-raw/` script must load the source tree…", "Postgres row order is never fixed unless the query fixes it…", "Inside a dplyr verb…", "`paste()` with a zero-length argument…". The other ~150 headings were read only in the index.
- code-check-shell.md: read in full: "awk `==` compares version strings as numbers…", "Reading a file line-by-line drops the last line…", "`a && b || c` runs `c`…", "A `local` statement cannot read a variable it is assigning…", "`for x in $(cmd | grep … || true)` hides a failing `cmd`", "`exit` inside a loop condition…". The other ~110 headings were read only in the index.
- code-check-spatial.md: index only. The diff touches no spatial code.

I also checked these against the code in the checkout:
- the bucket append and `HOST_ARR` index mapping, the `set -e` behaviour of `$(line_added …)`, the `preflight_worker_rows` ordering, and the `recompute_one` environment for the background pool and the eval'd copies;
- the `.lnk_wsg_check_added` and `lnk_wsg_downstream_check` return fields, the `bad` reuse and the `format()` `%%` in `study_area_verify.sql`, and the compare on an empty `CMP_WSGS`;
- the prose counts against `pick.csv`, `study_area_531/closure_line_rule.csv`, `log_recompute.tsv`, `run.log` and `verify.log`.

## Findings

- **[severity: fragile]** data-raw/habitat_variants_build.R:745-755. In the variants base, the added groups get around the resume rule that every other base group must pass.
  - A closure group is reused only when its newest `log` row is at this HEAD with a clean tree (the `done` test at :767).
  - An added group is chosen by `.lnk_wsg_line_added()`, which leaves out any group holding barrier rows in the schema.
  - So re-running the base into the same `score*` schema at a new commit rebuilds the closure groups. A group added by the earlier run is now "held", drops out of `added`, and is never re-modelled.
  - The focal groups' access is then re-settled, in error mode (which passes), against that group's barriers from the old commit or a dirty tree. The resume rule (CLAUDE.md, #284) exists to refuse exactly that mix.
  - :753 also overwrites `line_added.txt` with the empty list, so the output no longer says which groups were added or when.
  - Fix: on a resume, also apply the `done` / head_sha test to groups that are in the schema and that the line rule names for the focal groups (for example, compute `added` without the held filter, then let `done` decide). Or record the added set once and re-check it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:53, a prose claim the cited artifact does not support. "BELA reads ATNA, so NECL shows both a pass and an override (`pick.csv`)" cites `pick.csv`. That file holds only the closure and added sets (NECL adds BELA), with no ATNA and no pass or override. The evidence for both halves of the sentence is `data-raw/logs/closure_line_546/log_recompute.tsv` and the run's recompute log (`run.log`, the README's "The run"). Re-point the citation.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_wsg_downstream_check.R:865-870, a roxygen claim the code contradicts. `.lnk_wsg_check_added` says it refuses a run group that "holds an unmodelled dam … the same rule as `.lnk_wsg_run_unread()`". The two rules differ:
  - `.lnk_wsg_run_unread()` deliberately drops run-group dams (`dams = collapse(setdiff(g$wsgs_missing, wsgs))`, :781), because the run will persist them.
  - `.lnk_wsg_check_added()` refuses on them (`named` includes `wsgs_missing`, :885).

  The code is right for a check made after the build. The sentence is wrong and will mislead whoever next aligns the two. Drop "the same rule as".
  - **Rule:** code-check.md "A guard that fails toward pass"

Nothing else found. Checked and clean:
- An added group can never overlap a closure bucket.
- A failed `line_added` lookup exits the driver under `set -euo pipefail`.
- `LINE_RUN` and `LINE_ADDED` are set before the scheduler and pool start; the pool runs `recompute_one` in-shell, so no export is needed.
- `--recompute-only` builds `RO_RUN_ALL` in both forms.
- With an empty `CMP_WSGS`, the compare exits 0.
- An operator's `LNK_GUARD_DOWNSTREAM_NOTE` writes a note only on a real override, because the check returns `pass` before it reads an override.

These prose counts match their artifacts:
- `pick.csv`: 241 groups, 201 adding at least one group, 3 of those touching no working schema.
- `closure_line_rule.csv`: FINA 5 adds 17, PARS+BULK 9 adds 18, 527_14 35 adds 44.
- `log_recompute.tsv`, `run.log` and `verify.log`: run rc=0 in 11.6 min, compare over 1 group, verify NOTE naming BELA, 8 mutation rows.

index, diff and changed files read from file
