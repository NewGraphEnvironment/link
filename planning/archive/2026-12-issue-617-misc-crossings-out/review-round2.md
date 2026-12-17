# Code check, round 2: branch `617-backlog-move-40-the-misc-crossings-in-th` against `51c8cac4`

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), plus "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it". The other headings not read beyond the index.
- `code-check-r.md`: the opening (up to 5,000 characters each) of ten headings: "A `data-raw/` script must load the source tree, not the installed package"; "`identical()` on two reader results tests the reader, not the file"; "`on.exit()` at a script's top level never fires"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "Regenerated binaries churn git even when nothing changed"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "A library call that dispatches on a global option is not a pure function"; "`read.delim()` quotes by default, so a `"` in a field silently swallows rows". The other headings not read beyond the index.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". The other headings not read beyond the index.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start" and "A relation between FWA watershed codes is not a place". The other headings not read beyond the index.

index, diff and changed files read from file

## Clean
No issues found.

## Checked and holding

- **The widened proof reproduces.** The bundle half of `side.R`, rerun on a clean tree of `51c8cac4` and on a copy of the branch head, writes `bundles_main.csv` and `bundles_branch.csv` byte for byte. `compare.R`, rerun on the committed CSVs, writes both compare files byte for byte. No key repeats on either side, so the merge cannot fan out.
- **It now catches what round 1 showed it missed.** With `contain_round` changed to `overlap` in `default`'s `config.yaml`, `compare.R` stops on the `pipeline` entry of `default` and its five children. With one `thresholds: false` flipped in `bcfishpass/rules.yaml`, it stops on that file.
- **The allowance for `config.yaml` is no wider than the change.** It covers the nine rows that are one of the four edited files, seen from the bundle itself or a child (the grandchild `default_minimal_mad` included). A child's own `config.yaml` must stay equal, and the parsed manifest of every bundle is compared beside it.
- **The README's counts** (198 loaded, 249 files, 517 manifest entries, 49 and 45 tables, 129 crossings) match the compare files. `R/`, `inst/`, `tests/`, `DESCRIPTION` and `NAMESPACE` are unchanged between `d28097b8`, where the proof ran, and the head.
- **The corrected statements hold.** 42 rows in 14 groups, and 26 in 11 for both older copies (one checksum). `misc_reach.txt` lists all 42 with id, kind and group, as `NEWS.md` now says. `misc_reach.R` is where `findings.md` points, and rerun (read-only) it writes `misc_reach.txt` byte for byte.
- **`crossings_parity.R`'s new comment holds:** the misc ids that equal link's placeholder dam ids (3 to 5) sit in other groups than those dams, and the script joins one group at a time.
- `test-lnk_config.R`, `test-lnk_csv_sync.R` and `test-pretest.R` pass on a copy of the head (two pretest tests skip).

Not re-run: the database half of `side.R`.
