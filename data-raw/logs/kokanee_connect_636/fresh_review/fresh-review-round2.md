## Checklist read
- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Rules that stand alone, Security and Spreadsheets: 0 headings read (none touch this diff).
- code-check-r.md: 5 headings read ("Tests that silently do not run"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "Postgres row order is never fixed unless the query fixes it…"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "testthat counts an uncaught error under `error`, not `failed`"); 131 not read.
- code-check-spatial.md: 1 heading read ("A point on a polygon edge can test outside on arm64 and inside on amd64"); 100 not read.
- code-check-shell.md: 0 headings read (the diff has no shell); 77 not read.

## Findings
- **[severity: fragile]** NEWS.md:3 and R/frs_habitat.R:2140 — the timing claims are wider than what was measured. NEWS says the old statement "took 25 min to hours". The committed measurements in link's `data-raw/logs/kokanee_connect_636/` give 22.0 to 90.6 min: `equivalence_runs.csv` has SHUL KO (old arm) at 21.965 min, under the stated 25 min floor. The 25.9 min in fresh#382's table is a second run of the same statement in `capture_entry.csv`, at load1 64 against 32. The longest completed measurement is BABL SK under `bcfishpass`, 90.6 min. The code comment says "On BABL's kokanee input that took hours" as if measured, but no BABL kokanee old-statement timing finished: fresh#382's table says "hours (measuring)", and `findings.md` estimates it as about 1,300 rescans × about 9 s. The roughly two-hour figure is BABL's whole build at 0.111.0, not this statement timed alone. This changes no code behaviour, but a release note and comment quote a number the evidence does not support. Fix: give the measured range ("22 to 90 min where the statement's parts take seconds") or say the BABL figure is an estimate.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (its paragraph on a justification never measured, and executing each restated claim against its source)

Checked and found sound:
- Only `frs_habitat_connect()` (R/frs_habitat.R:1513) calls `.frs_connected_waterbody()`. Only species with `cluster_spawning` TRUE plus a rear L/W rule reach it: SK and KO in fresh's `parameters_fresh.csv` and in link's `default*` bundles. So "sockeye and kokanee" holds for shipped configs.
- "Once per spawning segment" matches the plan: there is one rescan per row of `clustered`, and `clustered` is the spawning segments upstream of rearing.
- No other statement has the same shape. R/frs_habitat.R:1712 (`.frs_bucket_connected`) has no `valid_clusters`. R/frs_cluster.R's use is `NOT IN`, accepted in round 1.
- The mocked helper `.run_connected_waterbody(TRUE)` still takes the TRUE branch: it passes `lake_adjacent = TRUE`, and the existing test at :482 already asserts that branch's INSERT. Exactly one captured statement contains `valid_clusters`, and removing the keyword reddens the new test.
- The database test's helpers resolve: `.bkt_seg` and `.bkt_flags` are in `tests/testthat/helper-synthetic.R`, `.hc_fixture` is in the same file (test-frs_habitat_connect.R:23), and `skip_if_no_conn` is in helper-db.R. Each distance in the fixture sits well clear of the 2 m threshold (1 m, 5 m, and 0 m to a sub-floor lake), so it hits no edge case.
- `MATERIALIZED` needs PostgreSQL 12 or later; fresh's image is 17.

index, diff and changed files read from file
