# Progress — Webmap of published habitat: PMTiles per build (#335)

## Session 2026-11-30

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `335-webmap-of-published-habitat-pmtiles-per` off origin/main
- Scaffolded PWF baseline from issue #335 with the drafted phases
- Next: parked 2026-11-30; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#335 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `335-webmap-of-published-habitat-pmtiles-per`,
parked 2026-12-01 by `/planning-init link#335 park review`, branched from origin/main at ddcbd59.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[335-webmap-of-published-habitat-pmtiles-per]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-335 335-webmap-of-published-habitat-pmtiles-per and cd there
git checkout 335-webmap-of-published-habitat-pmtiles-per   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- R/lnk_segment_lines.R R/lnk_tiles_build.R R/lnk_db_load.R R/lnk_catalog.R R/lnk_scenario_export.R R/lnk_publish.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- data-raw/habitat_publish.R inst/extdata/tiles_habitat_v1.yaml tests/testthat/test-lnk_scenario_export.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- tests/testthat/test-lnk_publish.R tests/testthat/helper-fwapg.R RUNBOOK.md NEWS.md CLAUDE.md DESCRIPTION   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/335 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-01 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-01

- Merged origin/main (0.99.0, #531) into the branch: no conflict; only Phase 5's doc files had moved.
- `.lnk_segment_lines_sql()` / `.lnk_segment_lines_refuse()` (`R/lnk_segment_lines.R`): join on `linear_feature_id`, single 2D part, `line_status` naming `no_feature`, `parts`, `not_line`, `geom` NULL on each. DB-free text tests and a live fixture test; restoring an unconditional `geom` turns both red.
- Loaded the published root's `default` (built 2026-11-14) into `zz335.fwa_v1_segment` on m1's fwapg: 20,619,892 rows from 108 parts in 12.6 min (`data-raw/logs/tiles_335/load_scratch.*`).
- BULK and MORR from it (`lines_check.*`): 470,492 rows, all `ok`, length within 2.6e-10 m of `length_metre`; 9,195 rows past their feature's upstream measure by at most 9.1e-13 m cut to one line.
- `.lnk_tiles_source_load()` returns the config's part md5s; `lnk_db_load()`'s roxygen and #332's body name the `linear_feature_id` join.
- Drafted ahead of Phase 2: the tiles contract YAML and the pivot / features SQL it exercises.

## Phase 2, 2026-12-01

- Spike on BULK+MORR and the province from the scratch table (`data-raw/logs/tiles_335/`, its README): province 5,457,601 segments, GeoJSONSeq 5.0 min / 6.6 GB, tippecanoe 12.6 min, PMTiles 1,460 MB; at z14 60 segments missing against 131 under one tile unit; largest tile 304 KB (z6), nothing thinned.
- tippecanoe is deterministic from one input when the output name is the same; it writes its command line into the metadata, so the builder runs it with relative names.
- Found: `system2()` does not quote arguments (the `-N` description split), and tippecanoe skips a missing input file with only a warning.
- Verdict: the drafted contract (zooms 5 to 14, stream-order bands z5 to z12, no dropping options) stands.

## Phases 3 and 4, 2026-12-01

- `lnk_tiles_build()` (exported) and its helpers in `R/lnk_tiles_build.R`; contract `inst/extdata/tiles_habitat_v1.yaml`. Refuses without tippecanoe 2.17+, an existing scratch table, a config with no parts, NULL lines and segment columns that differ by species; each refusal goes red when removed. `system2()` arguments are `shQuote()`d (the spike's `-N` split).
- Export: `.lnk_manifest_write(tiles =)`, `.lnk_manifest_previous_tiles()` (carry forward unnamed configs' tiles while their file and sources hold; a named config's entry and file go). `.lnk_manifest_tiles_set()`, `.lnk_manifest_tiles_stale()`, `.lnk_manifest_tiles_lost()`. `lnk_catalog()` returns `attr(, "tiles")`.
- Driver: BUILD `--tiles`; PUBLISH verifies, refuses lost tiles (past `LNK_PUBLISH_REPLACE`), refuses dirty or stale tiles (past `LNK_PUBLISH_ALLOW`), puts tiles on the pool as `application/vnd.pmtiles` unless the ETag is their md5, records their versions, keeps them from the stale delete (which now covers `tiles/`) and reads them back. Stub tests for each; the stub logs each put's content type.
- Mutation table: 6 Phase 4 guards and 4 Phase 3 refusals, each red when removed.

## Phase 5, 2026-12-01

- RUNBOOK §6d: the tree, "The tiles" (key, contract, source, build record, carry-forward, refusals, readers, Standard-IA), stale delete covers four prefixes, "Not yet" names #548 and loses the webmap. NEWS under the development heading; CLAUDE.md status block. `data-raw/pretest_inputs.csv` maps the two new R files and the contract `none`.

## Validation, 2026-12-01

- `devtools::test()` at the final code: 0 failed, 7,317 passed. `devtools::check()`: 0 errors, 0 warnings, 4 notes, none from this branch (timestamps, top-level files, `setNames` / `getFromNamespace` globals, `lnk_rollup_wsg.Rd` widths). lintr: no new lint in the R files; test-file indentation lints match the files' existing style.
- `/code-check branch`: 5 rounds, ended on an enumeration (`review-round1.md` to `review-round5.md`, `review-enumeration.md`, `review-verdict.md`). Round 1: the tiles tokens covered only the parts, and loss was judged by config. Round 2 (inside round 1's fix): the contract was judged against the running YAML only; remedies wrong; state read late. Fixed with a contract fingerprint over YAML, SQL and arguments. Round 3 (inside round 2's): the pin lived only in a test; made it a package constant. Round 4: Rd not regenerated; remedies wrong for other versions. Round 5: remedies wrong for where they print; a later version's key droppable under REPLACE. Each fix has a test that goes red when it is removed.
