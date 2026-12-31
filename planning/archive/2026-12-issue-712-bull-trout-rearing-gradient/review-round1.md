## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: 16 headings read, 23 not. The 14 under `## Mechanisms` (prose, table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it".
- `code-check-r.md`: 11 headings read, 131 not. "A `data-raw/` script must load the source tree, not the installed package"; "Regenerated binaries churn git even when nothing changed"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A database driver's value is not a base R type — and it fails twice"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "A `skip_if_not()` skips only its own `test_that()` block".
- `code-check-spatial.md`: 2 headings read, 101 not. "A GeoPackage is a SQLite database, and that leaks in three ways"; "The same leak reaches R and OGR SQL, and a GeoPackage's bytes are not its content".
- `code-check-shell.md`: 0 headings read, 79 not (the diff adds no shell script).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** research/habitat_baselines.md:25 (the same claim at CLAUDE.md:24 and planning/active/task_plan.md:126) — "a test there compares its value with `default`'s" is not true of this row at the commit cited (`9abbe38e`). The register's BT `rear_gradient_max` row has `link_version` `proposed`, and `tests/testthat/test-baselines-register.R` and `.knw_baselines_check()` there both leave `proposed` rows out (`setdiff(unique(reg$link_version), "proposed")`). Only the width and MAD rows, which name a link version, are compared, and against `default` at that version's tag rather than the current one. So nothing in the register's tests sees that `default` holds 0.1349 against its 0.15, and a reader told that a test compares the two will expect it to flag the departure. Say that the row is compared only once it names a link version.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** research/default_vs_bcfishpass.md:6, :23-61 and :82 (not in the diff) — this file says it "records each departure and why", and `inst/extdata/configs/default/config.yaml`'s description names it as where `default`'s departures from bcfishpass are documented. It has no entry for the new one: `default`'s BT rearing gradient is now 0.1349 against the `bcfishpass` bundle's 0.1049, for a species both model, live on `cw`. Its line 82 also still puts `default`'s higher rearing km down to "the departures above (wetland flow and lake rearing ...)", which no longer explains bull trout: this branch's own `km.csv` measures +825.1 km (+7.8 %) from the gradient alone. A reader sent there by the manifest is told a cause that is now incomplete, and does not learn of the departure.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** research/habitat_thresholds.md:144, under the heading this diff rewrote at :135 to say `default` now holds 0.1349 "as the observations argued" — the evidence list still says "The literature agrees: ...", citing only sources on the higher side. The same branch's research/habitat_baselines.md:28-31 and configs/default/README.md:16 say published sources read both ways (Idaho's fish read as rare or absent above 10 %, a Northwest Territories occupancy curve near zero at 10 %, three areas with fewer fish in steeper reaches). The two files now tell a reader opposite things about what the literature says of one adopted cell. Limit the line to what those two sources say, or point it at the later reading.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found true

- `km.csv`: 10,593.6 to 11,418.7 km, +825.1 (+7.8 %); each group's before, after, added km and percentage in research/habitat_baselines.md; no other species, spawning or access value moves.
- `trace.csv`: 640.4, 184.4 and 0.3 km; every row is a false-to-true BT rearing flag; one edge 1050 line.
- `model_verdict.csv`, `model_bands.csv`, `model_size.csv`: 491.8 km, 38 found, 80.2 (0.47) and 36.8 (1.03) expected; 25 of 38 in UARL and 13 in the other four; PARS 8 with 15.0 and 5.9 expected; KOTL 4 with 14.3 and 6.9 expected; the lower core rates on small streams.
- `data-raw/logs/habitat_score_284/bands.csv`, recomputed: 0.60 and 0.71; 8 found against 24.8 expected; 0.49 and 0.40 without the two Babine groups.
- `config_before.csv` against `config_after.csv`: 13 bundles, tokens equal, ten hashes moved, six at 0.1349, no drift; the thresholds file's checksum matches its bytes.
- `default_before`'s thresholds file equals main's; `default_bt1349`'s differs from the file at `3eda2d94` in the one cell; no other BT cell of `default` has moved since.
- Build logs: 14 and 7 groups, 81.7 and 38.7 min; digest `d598f10f` equals #480's PARS digest.
- README example and roll-up, re-run read-only: the printed rows, row names and every km agree; `score480_default_bt1349` and `score712p_default` give the same BT spawning and rearing km.
- `pars_tuned.rds`: `default_tuned`'s km and `default`'s spawning equal the old cache's; only `default`'s rearing moved. Five BT cells differ between the two bundles, as the vignette says.
- The literature statements in research/habitat_baselines.md, against the register row and the literature file it cites.
- Private text: searched the added lines for home paths, network addresses, private repository names and tunnel details; none found.
