## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), "Documentation Staleness", "Secrets in Committed Files"; 23 headings not read.
- `code-check-shell.md`: "`wait` with no argument waits for every background job in the shell", "A verification command can be shadowed by a shell function or alias", "Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned", "An `ssh` inside a remote command whose script arrives on stdin reads that script"; 73 not read.
- `code-check-r.md`: "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; 135 not read.
- `code-check-spatial.md`: none (no heading names a tool this diff uses); 103 not read.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:315-316 (Verified) and :397 (tracks line) — what is left before #577 is short by two of the preconditions #577 itself lists. The file says "of what #577 waited on, the lifecycle exclusion for its tiles and the operator's word are left", and the tracks line says #577 "waits on a lifecycle exclusion for its tiles and on the operator's word". The live #577, under "Before it", also asks for tippecanoe on the host that builds, and says a host whose builds are older than the published root's cannot BUILD `--tiles` into it. This pass edited that same bullet to say a host whose `fresh_default` is the 2026-11-03 run "is such a host for the published `default` (2026-12-25)". The bullet goes on that the driver has no mode that adds tiles without exporting, "so that route needs one". So with the exclusion made and the word given, that host's build is still refused, short of `--replace`, which would put the older builds in place of the newer ones; and `CLAUDE.md:236` still lists tippecanoe in the cloud image as owed. The owner would read the PUBLISH as ready when it also needs a newer build on a host with tippecanoe, or a driver change.
  - Verified: the live body of #577; `data-raw/habitat_publish.R`'s header (:15-19, `--tiles` runs only after the export); `.lnk_manifest_regressions()`, by which the export refuses a build older than the root's unless told to replace; `CLAUDE.md` for the 2026-11-03 build of `fresh_default` and the 2026-12-25 export. Whether another host holds a newer build was not checked.
  - Fix: name the build host in both places (a build at least as new as the published one, with tippecanoe, or a driver mode that adds tiles without exporting), or point at #577's "Before it" list instead of restating part of it. The parked report in `task_plan.md` has the same clause and is a record. Not one of the passages changed in round 1.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

## The mechanism, and where it reaches

The three earlier findings, and this one, share a shape: a sentence restates a set held somewhere else (the readers of a column, the moves a body names, an issue's preconditions) from the members the writer had in hand, and nothing compares it with the source. An edit was checked against the string it replaced, not against the rest of the passage. Each place that shape reaches in this diff:

| claim | source read | verdict |
|---|---|---|
| batch 34's files, "a start, not a full list" | search for `blocks_species` and `barrier_kinds` over `R`, `inst`, `tests`, `data-raw`, `RUNBOOK.md` | true; still off the list: a doc comment in `R/lnk_pipeline_run.R`, `default`'s own lift table, one-off measurement scripts |
| #537's Touches equals batch 34's | the two lists compared | same |
| #502: "Every move named below but move 52 had merged by 2026-12-25" | the Moves rows, PR #679 | true |
| #502 and batch 25: move 52 sits before the gate or after the runs if `R/lnk_discharge.R` moves | `data-raw/pretest_inputs.csv`, `PRETEST_LINK_PATHS` | true; `R/lnk_scenario_export.R` maps to `none`, tests and `state_clean.sh` are not watched |
| "every move in move 17's `waits on` is ticked" | the row against the ticks | true |
| sixteen live files with a fixed schema name, six more than #676's table, `test-lnk_load.R` one more; seventeen in all | every connection-using test file, by how it names what it creates | true; the rest name by process id or at random, use temp tables, or only read |
| batch 69: once per species and group; species first, then groups; two bundles can differ in source and fill | the loop in `lnk_scenario_export()`, the bundles' `config.yaml` | true |
| both other readers use an analyzed temp table | `R/lnk_discharge.R` | true; only the build's is indexed as well |
| batch 71: each drop judged by `ssh`'s status, step 5 by one bare `wait`, its local leg included | `data-raw/state_clean.sh` | true |
| #577: what is left | live #577 | short, the finding above |
| tracks: the other members here are #480 and #490, in their moves | Moves rows, batch 25 | true |
| #332: GeoParquet, waits on knowledge#302 | live #332; both knowledge issues open | true |
| 23 issues, 18 placed, none left out | the open list, the frozen set, `unplaced` | true; #683 was filed after the freeze |
| "no pull request is open" | the open list | true |
| the closures of #540, #201 and #83 | each issue's state and date | true |

## Checked, with no finding

- Paths: every path on the Touches lines of batches 34, 69, 70 and 71 exists, and the three marked "a new" do not.
- Umbrella #683 agrees with batches 69 to 71, and #332 and #537 say what the file says.
- Parser: move 52 reads as open, `next` names #683, `members` gives #678 for batch 34 and #681, #676 and #677 for the new ones, `lanes` prints the three known pairs, and all four open moves tick on a copy.
- One thing batch 70's plan may want, not counted as a finding because no failure was reproduced: three tests in `test-lnk_tiles_build.R` call `lnk_tiles_build()` with no `table`, so the code under test creates the fixed schema `zz_lnk_tiles` (`R/lnk_tiles_build.R:480`, `R/lnk_db_load.R:99`). The table in it is named per process and the schema is not dropped by the tests, so two runs could meet only the first time on a database, as with `working`. A test that reads the tests' source would not see it. The file is already on the Touches line.
- The published root's manifest was not read; the export date, version and group count agree with the record of #540.
- Private text: the added lines were searched for home paths, addresses, host names, credentials and private repository names; nothing beyond the resume prompt the brief accepts. The five other repositories linked are public.
