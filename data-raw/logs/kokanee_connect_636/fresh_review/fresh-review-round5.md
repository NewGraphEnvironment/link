## Checklist read

- code-check-infra.md: in full (lines over ~220 characters read truncated in places).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); 0 of the 25 other H3s.
- code-check-r.md: "Tests that silently do not run"; "A `skip_if_not()` skips only its own `test_that()` block"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "A `function(...)` mock hides arguments the real callee no longer accepts". 132 of 136 headings not read.
- code-check-spatial.md: "A point on a polygon edge can test outside on arm64 and inside on amd64". 100 of 101 not read.
- code-check-shell.md: none read (0 of 77): the diff uses no shell.

## Findings

- **[severity: fragile]** tests/testthat/test-frs_habitat.R, the comment added in the new `test_that()` ("Inlined, the planner ran it once per row of `clustered` when it estimated spawn_upstream at one row: 28 min on KOTL's kokanee input, where the parts take seconds."). This touches the test comment an earlier round reworded ("hours" to "28 min on KOTL's kokanee input"). The comment now says the per-row re-run *happened* on KOTL ("ran", past tense, joined to KOTL's 28 min by the colon). No source shows that plan on KOTL. The only whole-statement plan is BABL kokanee's, and it exists only as prose in link's `planning/active/findings.md:38`. `plans/` holds part plans only (`kotl_default_ko_{a,b,c}_*.txt`), with no statement plan for any group. What KOTL's evidence does show: its `a_spawn_upstream` plan estimates 1 row (actual 1,327), and the old arm ran 28.355 min against 0.083 min for the new arm, with the same 379 rows (`equivalence_runs.csv`). That fits the mechanism but does not measure it. The enumeration has no row for this sentence. Row 8 lists only the R comment's "can put it", and row 10 covers only the timing. Either word it as in the R comment ("can run it once per row … ; on KOTL's kokanee input, estimated at one row, the statement took 28 min"), or commit KOTL's statement plan.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (the compression paragraph: a restatement that gains a tense change or a causal link is unsupported until the source is checked).

- **[severity: fragile]** The enumeration's sources for rows 4, 8 and 9 are not in the log directory it names. The R comment's mechanism (inner side of a nested loop over `clustered`, cluster aggregate and lake test re-run per row) and NEWS's "once per spawning segment upstream of rearing" rest on one EXPLAIN of the BABL kokanee statement. That EXPLAIN is recorded only as a sentence in findings.md:38, with no plan file in `data-raw/logs/kokanee_connect_636/plans/`. The BABL kokanee numbers in findings.md:37–39 have no row in the committed CSVs either: parts "about 4 s together" and "8.6 s", and the materialized statement at 11.5 s. `time_parts.csv` has only BABL default SK `a_spawn_upstream`, and `capture_entry.csv` stops BABL default KO at `trace_to_segments`. So the mechanism the fix rests on cannot be re-checked from committed evidence. Commit the BABL KO statement plan (EXPLAIN with and without the keyword) and the BABL KO part timings, then cite them in rows 4, 8 and 9.
  - **Rule:** none

- **[severity: fragile]** NEWS.md: the added bullet's "which took 22 to 91 min on the large-lake inputs measured" (enumeration row 5, verdict "holds"). This touches the NEWS timing an earlier round changed. The figures are right today: the low end is SHUL KO's old arm at 21.965 min, the high end BABL bcfishpass SK's capture at 90.617 min. But row 5 does not record what row 7 does: two runs are still pending. BABL default KO, link#636's own case, was never timed: `capture_entry.csv` has no `spawn_insert` row for it, and it has no `equivalence_runs.csv` row. findings.md:38 estimates it at about 1,300 re-runs of about 9 s each, roughly 3 h. Once that old arm lands it is one of "the inputs measured", and the range in NEWS goes stale. NEWS would then need the edit that row 15 already plans for fresh#382. Mark row 5 "holds until BABL default KO's and BABL bcfishpass SK's old arms land", and re-measure NEWS against them before the PR.
  - **Rule:** code-check.md "The probe is broken before the world is" ("Write the numbers last, against the final tree, and re-measure when a fix lands after the prose").

- **[severity: fragile]** tests/testthat/test-frs_habitat_connect.R, the added header comment, "spawning upstream of rearing is kept when its cluster (segments within 1 m of each other) lies within 2 m …" (enumeration row 11, verdict "holds"). `ST_ClusterDBSCAN(geom, 1, 1)` with minpoints 1 makes each cluster a connected component of the "within 1 m" graph. Members are chained through gaps of 1 m or less, not within 1 m of each other: findings.md:37 gives BABL's largest cluster as 39 segments over 46 km² of bbox. The fixture's one multi-segment cluster has two touching segments, so it cannot tell the two readings apart. Suggested: "(segments joined through gaps of 1 m or less)".
  - **Rule:** none

- **[severity: fragile]** Row 15's population is incomplete. Besides the three items the row names, fresh#382 carries these copies of facts in this change:
  - (a) Its **title**, "… re-runs its lake test once per spawning segment". This is the wording f687ce5f changed in NEWS to "upstream of rearing".
  - (b) "a database test of the lake gate on a synthetic network with real polygons". The test's polygons are `ST_MakeEnvelope` rectangles in a temp table, with `area_ha` set by hand (lake A is 499 × 200 m and labelled 300 ha).
  - (c) "the connect step 2.8 min against 31.2 (KOTL) and 1.3 against 27.4 (SHUL)". 31.2 and 27.4 appear in no CSV in `data-raw/logs/kokanee_connect_636/`: `final_check.csv` records only the fix arm's `connect_minutes_fix`, 2.817 and 1.321.

  Add all three to row 15 so the planned body edit reaches them.
  - **Rule:** code-check.md "Written data outlives the fix" ("When a derived value changes, enumerate every artifact quoting it — … issue bodies …").

- **[severity: fragile]** Row 7 cites `final_check.csv` "4 of 4 identical". Its KOTL and SHUL `default` rows stamp `fresh_git_sha` 14b34d6d. That commit is reachable from no ref in the fresh worktree: `git branch -a --contains` and `git log --all` find nothing. Its tree equals fc5c1fde's (empty `git diff 14b34d6d fc5c1fde`), so the verdict holds today. But the evidence names a commit that `git gc` can remove and that origin never held. Say in the log, or in row 7, that 14b34d6d is tree-identical to fc5c1fde.
  - **Rule:** code-check.md "A guard that fails toward pass" (Provenance, and repair).

Verified and holding:
- **Row 9:** three keys. KOTL's plan filters on `watershed_group_code` and `linear_feature_id` with an `id_segment` index condition; BABL and SHUL use `streams_lfid_idx`. Every `a_spawn_upstream` plan estimates rows=1.
- **Row 10's timings:** 28.511 captured and 28.355 re-run; parts 3 s, 0.3 s and 2 s.
- **Row 6:** `c_lake_test` takes 0.029 to 0.065 min.
- **Rows 12 and 13:** the fixture's x ranges, the 1 m, 0 m and 5 m gaps, and the floor all match `.bkt_fixture()`, which places segments on y = 0. Blue line 1 alone also satisfies `spawn_upstream`.
- **Row 2:** the only caller is `frs_habitat_connect()` (R/frs_habitat.R:1513).
- **Row 14:** the contract test's `expect_no_match(ins, "valid_clusters AS \\(")` goes red without the keyword.

index, diff and changed files read from file
