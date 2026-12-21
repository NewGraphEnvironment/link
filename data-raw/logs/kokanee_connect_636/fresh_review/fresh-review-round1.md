## Checklist read
- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped); no other headings read (34 not read).
- code-check-r.md: "Postgres row order is never fixed unless the query fixes it…", "Tests that silently do not run", "A `function(...)` mock hides arguments the real callee no longer accepts", "A `skip_if_not()` skips only its own `test_that()` block" (4 read; the rest not read).
- code-check-spatial.md: "A point on a polygon edge can test outside on arm64 and inside on amd64" (1 read; the rest not read).
- code-check-shell.md: no headings read (the diff uses no shell).

## Clean
No issues found.

What was checked:

1. **The keyword changes no result.** In the INSERT's CTE chain, `spawn_upstream` and `clustered` are each referenced twice, so PostgreSQL 12+ materializes them already, with or without the new keyword; `cluster_geoms` is referenced once and stays inlined into `valid_clusters`. The only volatile/order-dependent element, `ST_ClusterDBSCAN(...) OVER ()`, lives in `clustered`, which is evaluated once in both versions, so the cluster ids that `valid_clusters` reads (through `cluster_geoms`) and the ids the final `SELECT` filters on come from the same single evaluation. Inlined `valid_clusters` re-executed per outer row could only re-read those same materialized CTEs, so its rows are the same; materializing it changes how often it runs, not what it returns. `MATERIALIZED` needs PostgreSQL 12+; the repo's images are 16/17.

2. **Fixture geometry against the assertions.** Run against a local fwapg (PostgreSQL 17.5, aarch64) by a scratch script that sources the test's own helpers: `lake_adjacent = TRUE` gives segments 2, 3, 4 = TRUE, TRUE, FALSE and `FALSE` gives TRUE, TRUE, TRUE, as asserted. Phase 1 (the downstream trace from segment 1 at measure 0) reaches none of 2–4, so only Phase 2 decides them. Each arm is load-bearing: dropping the area floor admits lake B (0 m) and keeps 4; widening the 2 m distance past 5 m admits lake C; keeping only lake-touching segments drops 2 (1,001 m from lake A). Lake B touches segment 4's end, but `ST_DWithin` is a distance test, so the arm64 edge rule for `ST_Intersects`/`ST_Covers` does not apply.

3. **Database state and collisions.** Every table the tests create is a `pg_temp` table on a per-test connection that is disconnected by `on.exit`; `.cwb_lakes()` and `.frs_connected_waterbody()` drop their tables before creating them, and `cwb_lakes` appears in no other test file. The scratch run left `git status` clean.

4. **The mocked test** fails if `MATERIALIZED` is removed (`expect_match`), and `expect_no_match` is already used across the suite under the declared `testthat (>= 3.0.0)`.

Checked but not reported: the two `valid_clusters` CTEs in `R/frs_cluster.R` are consumed through `NOT IN (SELECT …)`, which PostgreSQL runs as a hashed or materialized uncorrelated subplan rather than pulling it up to a semi-join, so they do not have the nested-loop shape this change fixes.

index, diff and changed files read from file
