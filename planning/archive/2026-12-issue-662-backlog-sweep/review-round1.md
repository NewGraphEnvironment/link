# Code check, round 1: #662's backlog sweep

Reviewed at f1b4bcee against origin/main 750690a8.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped), plus "Documentation Staleness", "Do not edit files a long test run is reading", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", and the first part of "A link to a repo-hosted artifact must be *tracked*, not merely present"; the other 21 not read past the index.
- `code-check-shell.md`: "`gh` CLI" (its rules; its evidence block in part); 76 not read past the index.
- `code-check-r.md`: "`R CMD build` ships every top-level directory not in `.Rbuildignore`" and "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; 135 not read past the index.
- `code-check-spatial.md`: "An ogr2ogr load's column order depends on whether it was the database's first"; 100 not read past the index.
- The diff was read in full. Of `planning/backlog.md`, the changed parts, the sections beside them and every mention of the issues and moves involved were read, not the whole file.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1486 (batch 66's Touches and its item (b)) — the batch corrects "`fresh_default` is not settled" and the pointer to the closed tolerance issue in `research/access_columns.md` and `RUNBOOK.md` §3, but `CLAUDE.md` on origin/main says both as well, at lines 974 ("`fresh_default` is not settled, and its verify now fails", with the settling order as an operator's call) and 979 (the tolerance in fresh, given as not done yet). Every session in the repository loads that file, so a session that finishes batch 66 as written meets its Done when and leaves the most-read copy telling later sessions that the schema needs settling. `CLAUDE.md` is not on the Touches line, nor in #664's body. Adding it there makes a clash with move 17 on `CLAUDE.md`, which the parser would print as `UNORDERED`; that is no wait. The item's own caveat still applies: whether the 2026-12-16 run wrote to the schema is checked before either file calls it settled.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, nothing wrong

- **#661 and PR #663.** On main `cabd_load()` keeps GDAL's `ogc_fid`, and `.lnk_table_content_md5()` hashes the whole row. The PR is open, its three checks passed, it numbers the rows by `cabd_id`, and GitHub lists #661 as what it closes. One request for the script's URL today returned 2,593 dams, `cabd_id` unique and none missing; the two orders were not reproduced here. The 2026-12-22 pre-flight stop and the hold on dispatches are recorded in the run's own open issue.
- **#660.** 7,396,008 bytes at the root since 01686c904, no tracked file on main names it, `.gitignore` has no pattern for it, and R's build code leaves out `<package>_<version>.tar.gz` files.
- **#658.** All four stale statements are in the file; `default` holds 2 records for grayling and kokanee; the overlay has 129 kokanee rows, all present; the tolerance issue was closed as not planned on 2026-12-03 and `RUNBOOK.md` §3 points at it; the research check flags the two files named, for the reasons named.
- **fresh.** The NAMESPACE at v0.62.0 exports `frs_habitat_models()`, `frs_near_river_specs()` and `frs_sql_num()`; v0.61.3's does not, and v0.63.0's still does. Move 49 is open.
- **Outside waits.** crate#66, fwapg#36 and fresh's `id_segment` move are open; #656 carries the in-flight label and its parked branch is on origin.
- **GitHub bodies.** #664, #502, #510, #654 and #657 agree with the file on move and batch numbers, members, touches, waits and done-when.
- **Cross-references.** Move 50, batches 65 and 66, #664, #660 and #658 agree across Moves, Order, the carry lines and the Members lines.
- **Parser.** `list` reads move 50 with batches 65 and 66 and no warning; `next` gives #656; `free` gives #656, #657 and #664; `lanes` prints three `UNORDERED` clashes on `RUNBOOK.md` (48, 49, 50) and no `UNKNOWN`; every open and waiting move ticks on a copy; of the frozen 29, only #662, the pass's own, is unplaced; the open list today is those 29 and #664.
- **Private text.** The added lines were searched for addresses, home paths, remote-login commands, email addresses and credentials: none found.

## Outside this diff

- planning/backlog.md:795 (unchanged by this branch) says knowledge#220 waits on move 17; that issue was closed as not planned on 2026-11-29.
