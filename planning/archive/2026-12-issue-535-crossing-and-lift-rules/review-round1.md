# Code-check round 1: #535 (branch `535-backlog-move-23-which-crossing-and-lift`, base `153f6154`)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); 25 other headings not read.
- code-check-r.md: "`on.exit()` at a script's top level never fires", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; 130 not read.
- code-check-shell.md: "psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0"; 75 not read.
- code-check-spatial.md: "GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master", "FWA `upstream_route_measure` misses the next segment's start"; 97 not read.

## Findings

- **[severity: bug]** NEWS.md:5 — "Steelhead are left out: most of the steelhead records under the rest are juveniles (681 of 800)." The 800 and 681 are the steelhead records under all 123 lifts, not "the rest". From `run/count2_lifts.csv` (`opens_bt_water` TRUE): the 102 salmon-resting lifts hold 731 of the 800 (650 juvenile). The 21 lifts that do not rest on salmon hold 69 steelhead records: 31 juvenile, 12 adult or spawning and 26 unstaged. That is under half, so "most" is false for the set the sentence names. `research/barrier_rules.md` states it correctly ("Of the 800 steelhead records under the 123"). The NEWS compression changed the population.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** inst/extdata/vocabulary.csv (the `acc-v9` row) and inst/extdata/configs/default/parameters_barrier_lifts.csv (`notes`) — The vocabulary row says "it lifts 102 BT-blocking positions that open 1,402 km", and the CSV says "102 lifts at BT-blocking positions opening 1,402 km". The salmon rule lifts 253 BT-blocking positions: `run/only_salmon.csv` holds the 253 count-2 lifts resting on two or more salmon records. 102 of those open BT-present stream that nothing else blocks (`run/subset_salmon/candidate_totals.csv`: count3 102, 1,401.945 km). Read plainly, both sentences give 102 as the number of BT-blocking positions lifted. The vocabulary is append-only once released, so its definition keeps this wording. Say "lifts 253 BT-blocking positions, 102 of which open 1,402 km of BT-present stream line nothing else blocks", or name the 102 as the lifts that open stream.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** data-raw/logs/lift_rules_520/README.md:12 — "78 to 88 s a group at `--jobs=4`". The committed `run/count_seconds.csv` (241 rows) runs from 69.0 to 125.2 s: median 84.9, interquartile range 79.7 to 92.2, and 10th to 90th percentile 76.5 to 96.6. The stated range does not match the file it cites.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/lift_rules_520/count.R:209 — `on.exit(parallel::stopCluster(cl), add = TRUE)` is at the script's top level (inside `if` braces, which create no frame), so it never runs and the PSOCK cluster is never stopped. On a normal exit the workers see their sockets close and leave. If the master is killed or stalls, the four `load_all()`ed workers stay behind (detached, PPID 1) holding database connections. Use `withr::defer(parallel::stopCluster(cl), envir = globalenv())`, or call `stopCluster(cl)` after `clusterApplyLB()`.
  - **Rule:** code-check-r.md "`on.exit()` at a script's top level never fires" ; code-check-spatial.md "GDAL reserves 3,276 MB per process before reading a cell, and PSOCK workers outlive their master"

## Checked and clean (not findings)

- **Is the salmon-only subset what a salmon-only rule would lift? It is, on this count.**
  - The adopted rule's fields equal the candidate's apart from ST: CH;CM;CO;PK;SK, threshold 2, floor 1990-01-01, 20 m, control applied. The counting is therefore monotone, and every position the salmon-only rule lifts is one the ST candidate lifts too.
  - `records.R` counts salmon from the candidate's own evidence rows (`ev_cand`, `lift_rule = 'salmon'`, `species_code_recorded`). Salmon carry no alias codes in `default`'s pooling, so the 253 lifts with two or more salmon records are the salmon-only rule's lifts at BT-blocking positions.
  - Every `downstream_route_measure` in `only_salmon.csv` is an integer, so `--only`'s exact-equality match kept all 253.
  - Removing fewer lifts can only open less, so the subset's count3 is a subset of the salmon-resting count3. Both are 102, so they are the same set, and the 1,402 km is measured with only the salmon lifts removed.
- `README.md` (lift_rules_520), `research/barrier_rules.md` and the NEWS figures were rederived from `run/`. They match: 963, 334, 123, 20 groups, 1,626.235 km, 102 / 109 / 123 lifts, 1,401.945 / 1,518.567 km, 105, 22, 36 falls (13 on two records, 12 of them on two salmon), 800 / 16 / 681 / 103, 17,309 / 1,918 / 11,033, 35 / 20, and per-group km LNIC 351, JERV 333, PARK 220, SQAM 218, COWN 173, BRKS 102, KITR 92 with 13 more under 42. The 629 non-blocking lifts are all GRADIENT 1500 or 2000, and ADMS's two added lifts are 1500 and 2000. Validation is −0.091 %.
- `barrier_rules_535/README.md`, research and NEWS figures were checked against `province.out` and `protocol.out`. They match: 12,948 of 12,949; 1,792 of 11,963; 2; 9,429 (7,772 + 1,657) leave and 41 join; 41; 1,667; 90 and 87; 5,320.
- `lnk_vocabulary_resolve()` gives `acc-v9` for `default`, `default_tuned`, `default_parent` and `default_minimal`, and `acc-bcfp-6` for `bcfishpass`.
- `lnk_config_verify()` shows no byte or shape drift for `parameters_barrier_lifts.csv` in the default family, and the sha256 matches `config.yaml`.
- No hard-coded `acc-v8` remains in `R/`, `data-raw/*.R`, `data-raw/*.sh` or the tests.

index, diff and changed files read from file
