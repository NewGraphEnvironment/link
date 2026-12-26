## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), "Documentation Staleness", "Secrets in Committed Files"; 23 headings not read.
- `code-check-shell.md`: "`wait` with no argument waits for every background job in the shell", "A verification command can be shadowed by a shell function or alias", "Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned", "An `ssh` inside a remote command whose script arrives on stdin reads that script"; 73 not read.
- `code-check-r.md`: "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; 134 not read.
- `code-check-spatial.md`: none (no heading names a tool this diff uses); 103 not read.
- index, diff and changed files read from file

## Findings

- **[severity: security]** planning/active/progress.md:99 — private text by kind: infrastructure identity. Verified by reading the added lines.
  - **Rule:** code-check.md "Secrets in Committed Files"

- **[severity: fragile]** planning/backlog.md:946 (Touches at :942) — "The files above are the ones its phases reach, and its plan narrows them" is false for two scripts that run SQL on `barriers.blocks_species`, the column the same paragraph says #678's first question may drop. `data-raw/wsg_species_presence_check.R:268` filters on `o.species_code = ANY (b.blocks_species)` from `fresh_default.barriers`, and `data-raw/study_area_verify_negative.sh:750` selects and inserts `blocks_species` in its case 6n. Neither is on the Touches line. A plan told only to narrow the list would drop the column and leave both failing; `RUNBOOK.md` tells people to run both (:860, :1499), and no test names the first one, so the suite would not show it. The same list is in the live #537. Two test fixtures that build a `barrier_kinds` row are missing too, with less at stake: `tests/testthat/test-lnk_vocabulary.R:607` and `tests/testthat/test-dictionaries.R:427`. Verified with `grep -rln blocks_species` and `grep -rln barrier_kinds` over `R inst tests data-raw research`, compared with the Touches line. The other `data-raw` readers (`access_disagree_349.R`, `breaks_diff.R`, `rb_st_records_check.R`) look like one-off measurements and are not counted here.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/active/findings.md:31 and :33, as applied to the live #502 — the two edits contradict each other. The first makes the opening read "Every move named below had merged by 2026-12-25"; the second adds, below it, move 52 (#683), which is open. Someone starting move 17 from its umbrella reads that nothing is left to order, while the later sentence says move 52 has to land before the pre-run gate or after the runs if it edits `R/lnk_discharge.R`. `planning/backlog.md` batch 25 states it correctly. Verified by reading the live body of #502 and the state of #683. The opening needs to except move 52.
  - **Rule:** code-check.md "One fact derived twice"

## Checked, with no finding

- Batch 69: `.lnk_export_rows()` joins `.lnk_discharge_sql()` inline; its one caller in `R/` loops species, then drainage, then group; the join and the coverage count each read an analyzed temp table first; `R/lnk_discharge.R` maps to `segments` and `R/lnk_scenario_export.R` to `none` in `data-raw/pretest_inputs.csv`; `random_page_cost` is in `CLAUDE.md` and not in `RUNBOOK.md`. A read-only query on the local database gives 49 groups in `fresh_default_tuned`, CHWK at 8,660 segments, every group logged as filled on wet's discharge.
- Batch 70: listing the names each live test file creates gives sixteen files with a fixed schema name, ten of them in #676's table, and `test-lnk_load.R`'s fixed tables in `working`. All seventeen are on the Touches line. The other live files name by process id or at random, use temp tables, or only read.
- Batch 71: the drops are judged by `wait` on each `ssh` pid, step 5 by one bare `wait`, its local leg included; the stub `ssh` prints nothing and exits 0, and `docker` is not stubbed; `snapshot_bcfp.sh` puts its own directories first on `PATH`; `remote_run` returns 255 when no status is printed.
- Paths: every path on the Touches lines of batches 34, 69, 70 and 71 exists, and each one marked "a new" does not.
- Umbrella #683 agrees with batches 69 to 71. The edits to #537, #577 and #332 say what the file says.
- Outside facts: #540, #201 and #83 are closed on the dates given; PRs #679 and #680 are merged; the crate, fwapg and knowledge issues named are open; fresh's latest release is v0.66.0 and link pins v0.62.0; no pull request is open. The published root's manifest was not read here, so the 2026-12-25 export carrying `access` rests on the repository's own record.
- Parser: `list` reads move 52 as open with seven cells and prints no warning; `members` gives #681, #676, #677 and, for batch 34, #678 alone; `next` names #683; `unplaced` over the 23 frozen numbers prints only #682; every open move ticks on a copy; no `#990` is left in `planning/backlog.md`.
- Private text: the added lines were searched for home paths, addresses, host names, sizes, credentials and private repository names. Beyond the first finding, only the resume prompt the brief accepts. The five linked repositories are public.
