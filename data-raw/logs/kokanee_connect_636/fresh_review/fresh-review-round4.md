## Checklist read

- code-check-infra.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (the `|` table rows skipped); no other sections.
- code-check-r.md: 4 headings read ("Tests that silently do not run"; "A `skip_if_not()` skips only its own `test_that()` block"; "Postgres row order is never fixed unless the query fixes it…"; "A `function(...)` mock hides arguments the real callee no longer accepts"); 132 not read.
- code-check-shell.md: 0 headings read (the diff has no shell, git or `gh` code); 77 not read.
- code-check-spatial.md: 1 heading read ("A point on a polygon edge can test outside on arm64 and inside on amd64", for the fixture's 0 m, 1 m and 5 m polygon distances); 100 not read.

## Mechanism behind the earlier rounds' timing findings

An estimate, or a time for a different quantity, was written as if it were a measured statement time. The source is link's `planning/active/findings.md` ("Phase 1"), which says BABL's kokanee statement repeats its lake test "about 1,300 times at about 9 s each", so roughly 3 h. That is an estimate: nobody timed that statement to the end. `capture_entry.csv` has no `spawn_insert` row for BABL `default` KO, and the issue's table says "hours (measuring)". The other source is link's "BABL under `default` takes about two hours", which is a whole-build time. The statement was not timed on its own. Every statement time that was measured to the end falls between 21.965 min (SHUL KO, old arm re-run in `equivalence_runs.csv`) and 90.617 min (BABL bcfishpass SK, captured in `capture_entry.csv`).

I checked every number and quantifier the diff writes:
- NEWS: "22 to 91 min on the large-lake inputs measured" covers every finished time of the old statement: the captures 25.874, 28.511, 32.975 and 90.617, and the re-runs 21.965, 28.355 and 30.661. The low end is a snapshot re-run and the high end is an in-build capture, but every observation lies inside the range. Supported.
- NEWS: "where the test itself takes seconds" is supported by `time_parts.csv`: the lake test takes 0.029–0.065 min, and the parts add up to at most about 5.5 s.
- NEWS: "that sockeye and kokanee take" is supported. Only SK and KO carry a spawn `requires_connected` rule in fresh's bundled rules and in link's five bundles.
- NEWS: "Its output does not change" is supported by `equivalence.csv` (3 of 3 identical) and `final_check.csv` (4 of 4 identical).
- R comment: "On KOTL's kokanee input the statement took 28 min where its parts take seconds" is supported (28.511 captured, 28.355 re-run; parts 3 s, 0.3 s and 2 s).

## Findings

- **[severity: fragile]** tests/testthat/test-frs_habitat.R:541-542 (the new test's comment): "Inlined, the planner ran it once per row of `clustered` when it estimated spawn_upstream at one row: hours where the parts take seconds." Nothing measured supports "hours". The slowest finished time of the old statement is 90.6 min (BABL bcfishpass SK). "Hours" comes from the BABL estimate described above (about 1,300 × about 9 s). This is the same claim that rounds 2 and 3 fixed in NEWS ("25 min to hours" → "22 to 91 min…") and in the R/frs_habitat.R comment ("took hours" → KOTL's 28 min). This test comment is a third copy, and those rounds did not touch it. Fix: write the measured case, e.g. "28 min on KOTL's kokanee input where the parts take seconds", or drop the duration.
  - **Rule:** code-check.md "Written data outlives the fix" (when a value changes, enumerate every artifact that quotes it)

- **[severity: fragile]** R/frs_habitat.R:2138-2139 (the new comment): "it does when it estimates `spawn_upstream` at one row, which the join of habitat to streams on two keys gives." Every plan captured in link's `data-raw/logs/kokanee_connect_636/plans/*_a_spawn_upstream.txt` shows the habitat-to-streams join on three keys: `id_segment` in the index condition, plus `watershed_group_code` and `linear_feature_id` in the filter (KOTL, SHUL and BABL, under both bundles). That is `.frs_key_match()` with `lfid = TRUE`, and all of them are estimated at `rows=1`. "Two keys" was copied from link's findings, which name only `(linear_feature_id, id_segment)`. In fresh, `.frs_key_match()` joins on exactly two keys only when `lfid` is FALSE: `(id_segment, watershed_group_code)`. That is a different pair. No plan was captured for it, and in a one-group table `watershed_group_code` barely narrows the join. So, read against the code, the comment says the two-key path produces the one-row estimate, and that was never measured. The measured join was the three-key join, where the redundant `linear_feature_id` equality collapses the estimate. Fix: say "the join of habitat to streams on `id_segment`, `watershed_group_code` and `linear_feature_id`", or "on its keys" without a count.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restated claim changed in compression and executed against nothing; "Compression runs both ways")

## Outside the diff (for the PR body, not a code finding)

fresh#382's issue body says "runs for tens of minutes to hours" and lists BABL KO as "hours (measuring)". That number is still unmeasured. The NEWS bullet links this issue, so whatever wording the PR settles on should match it.

No bug or security issue found in the code change itself (`valid_clusters AS MATERIALIZED`), in the contract test, or in the database fixture. I checked the fixture's geometry: lake A at 1 m, lake B at 0 m but 100 ha (below the 200 ha floor), lake C at 5 m, `ST_ClusterDBSCAN` eps 1 joining segments 2 and 3, and the flag names "2", "3" and "4" coming from `.bkt_flags()`.

index, diff and changed files read from file
