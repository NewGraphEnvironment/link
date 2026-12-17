# Code check, round 1: branch `617-backlog-move-40-the-misc-crossings-in-th` against `51c8cac4`

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), plus "Do not edit files a long test run is reading", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it" and "A link to a repo-hosted artifact must be *tracked*, not merely present". The other 21 headings not read beyond the index.
- `code-check-r.md`: the opening (up to 2,600 characters each) of nine headings: "A `data-raw/` script must load the source tree, not the installed package"; "`identical()` on two reader results tests the reader, not the file"; "`on.exit()` at a script's top level never fires"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "A database driver's value is not a base R type — and it fails twice"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "Regenerated binaries churn git even when nothing changed". The other 127 not read beyond the index.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". The other 76 not read beyond the index.
- `code-check-spatial.md`: the opening of "FWA `upstream_route_measure` misses the next segment's start", and "A relation between FWA watershed codes is not a place". The other 99 not read beyond the index.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** data-raw/logs/crossings_misc_611/compare.R:17 (with side.R:26-39) — the bundle comparison can miss a real change and still print "only the misc file went and config_hash moved". `side.R` records the four token specs, the tokens, `config_hash` and the tables in `loaded`. It records neither `rules.yaml` nor the `pipeline:` settings, and `config_hash`, the one value that covers them, is expected to move. Reproduced in a detached copy: with `habitat_range_mode` changed from `contain_round` to `overlap` in `default` and a `thresholds: false` flipped in `bcfishpass/rules.yaml`, the bundle half of `side.R` followed by `compare.R` (with the committed table digests) gave 198 / 36 / 9 equal and exit 0. The README's argument for not running the later steps ("they read these tables, the loaded files above and the same database", README.md:14) leaves out the same two inputs, which classify and connect read. **The branch itself is fine:** comparing the whole `lnk_config()` object of main and branch, less the misc file's two entries and the tree path, is equal for all nine bundles. So the conclusion holds and the committed evidence does not show it. Fix: add the rules and dimensions files' md5 and a digest of `cfg$pipeline` and `cfg$species` as rows in `side.R`, and name them in the README sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:6 — "`research/bcfp_table_map.md` says where" is false. The sentence before it speaks of 42 crossings in 14 watershed groups, and the table map gives the count, the kinds and the km, names USKE only, and lists neither the groups nor the rows. The per-row list (id, kind, group) is `data-raw/logs/crossings_misc_611/misc_reach.txt`. Point there, as RUNBOOK §2a does, or say "says how much stream lies above them".
  - **Rule:** none

- **[severity: fragile]** CLAUDE.md:22 — "`overrides/user_crossings_misc.csv` (42 rows, 14 groups) is out of the four bundles that declared it" holds for two of the four. At `51c8cac4` the `default_extrabreaks` and `default_rearbreaks` copies had 26 rows in 11 groups, one of them (LNIC) not among the 14. `task_plan.md` says so ("their older 26-row copies"). Say the 42 rows are the `bcfishpass` and `default` copies'.
  - **Rule:** none

- **[severity: fragile]** planning/active/findings.md:5 — "Producer: `misc_reach.R` in this directory" is stale: the script moved to `data-raw/logs/crossings_misc_611/`, and no such file is in `planning/active/`. The archive would carry a pointer to nothing for every number in that section.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and holding

- No reader of the file or its key is left in `R/`, `data-raw/` (dated logs aside), `tests/`, the bundles' READMEs or the workflows. The sync takes its targets from each bundle's `provenance:`, so it does not fetch the file again. Of the sibling checkouts on this machine, the bcfishpass fork and `db_newgraph`'s dump job still name it at its source, and neither reads it from link.
- The gate lists changed files with `git diff --name-only`, which includes deletions, so the kept `none` row is needed.
- `compare_bundles.csv`: 198 loaded equal, 9 gone, 36 specs and 9 tokens equal, 9 `config_hash` moved. `compare_tables.csv`: 49 and 45 equal, 129 crossings each. Recounted from the per-side CSVs.
- `default_extrabreaks` and `default_rearbreaks` are refused for want of a vocabulary row, not for another error hidden by `side.R`'s `tryCatch`.
- 31 culverts, 7 beaver dams, 2 log jams, 1 sediment plug, 1 weir; 26 `POTENTIAL`, 16 `BARRIER`; 14 groups; USKE and MSKE 22. The README's km equal `misc_reach.txt`. Crossings 12600461 and 20000182 are `NONE` in both bundles.
- `2c34747e` is an ancestor of the branch and holds the plan `CLAUDE.md` points to.
- `test-lnk_config.R`, `test-lnk_csv_sync.R` and `test-pretest.R` pass on a copy of HEAD (two pretest tests skip there, for want of a fresh checkout beside it and of a `.git` directory).

Not re-run: `misc_reach.R` and the database half of `side.R`.
