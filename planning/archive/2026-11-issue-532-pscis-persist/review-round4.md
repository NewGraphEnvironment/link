# Code-check round 4: link#529 (branch at 91fd9944)

## Checklist read

- **code-check-r.md** (read by heading): "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "A `function(...)` mock hides arguments the real callee no longer accepts". Not read: every other heading in the file (about 300).
- **code-check-shell.md**: headings recalled from the index and applied without re-reading their full sections ("psql does not interpolate `:'var'` inside a dollar-quoted string", "`grep -c` prints the count AND exits 1 when it is zero"); not read in full: all (about 120).
- **code-check-spatial.md**: none read; the diff uses no spatial tool beyond SQL already present (about 100 not read).
- **code-check.md**: the prose of every H3 under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped. Not read: "Rules that stand alone", Security, Spreadsheets and PDFs.

## What was checked and held

Every sentence the diff writes in comments, roxygen, Rd, RUNBOOK, NEWS, the CLAUDE.md block and the proof README, against the code at 91fd9944, the committed evidence and read-only queries of the local database:

- Round 3's rewrites hold. Step 5's roxygen matches `sql_drop_xref_snap` (not group-filtered), the two branches' `m.watershed_group_code` / `s.watershed_group_code` filters, the INNER JOINs to the modelled table, the FWA line and the PSCIS source, and the final `sql_blkdrm_dedup`. QUES 17103605 and 17103760 are absent from `whse_fish.pscis_assessment_svw` (their modelled crossings 203174, 203177 are in ALBN). BELA 203322 and 203324 are `xref` rows in ATNA in `zz529_branch.pscis`; both lines are in ATNA and 1000400002 is absent from `fresh.modelled_stream_crossings`. The README says the scratch schemas are kept until the merge.
- `pscis_summary.csv`, `pscis_vs_working.tsv`, `digests.csv` (42 rows, all TRUE), `verify_main.txt` (NOTE, PASS), `verify_branch.txt` (judged 3, PASS), `negative_branch.txt` (6q to 6t right; 6a and 6c skip and count, 2 wrong) and `status_*.tsv` match every number the README, NEWS and CLAUDE.md quote.
- The PSCIS barrier is a copy of the placement row (`.lnk_crossings_union()` takes `p.linear_feature_id`, `p.blue_line_key`, `p.downstream_route_measure`; `lnk_barriers_unify()` copies them); in `zz529_branch` all 1,086 PSCIS barriers join a placement row.
- "No assessment in two groups": the snap pick is province-wide (no AOI filter before Step 4b), and the only path to two groups (an xref row setting both ids whose modelled crossing and line sit in different groups) does not occur in either bundle's CSV today (KITR 203838: both in KITR; ATNA 203324: modelled crossing absent). The check would flag it if it ever did, which is its job.
- `lnk_persist_write()`: the column probe runs before the first DELETE; every existing mock in the test file returns no `column_name`, so no earlier test reaches the refusal. Consolidate refuses a destination missing a core table (`consolidate_missing_persist(skipped_source_only)`) and NOTEs a source missing one, as NEWS and RUNBOOK say. `host_drop_partials` is catalog-driven. The variants harness calls `lnk_persist_init()` before re-persisting. RUNBOOK section references (§7, §8d) land in those sections.
- Negative cases: scratch `barriers` is dropped at the end of 6m to 6o before 6q creates it; 6t's positional INSERT matches `cols_pscis` order; each mutation is restored.

## Findings

- **[severity: fragile]** CLAUDE.md:23 and NEWS.md:8 (the Owed lines), with RUNBOOK.md §8d's matching sentence — "`lnk_persist_init()` on any persist schema that takes a consolidate outside a driver run (`fresh_default_minimal`, for one)" names `fresh_default_minimal` as a schema that receives consolidates outside a driver run. Nothing in the code or evidence supports that: `fresh_default_minimal` was built by a driver run (#441), and `study_area_run.sh:1866-1880` initialises the dispatcher's persist with `lnk_persist_init()` before any leg whenever there are remote hosts or the (default) early recompute, while every group's `lnk_pipeline_run()` initialises its own host's persist. The plan carried the example (`task_plan.md:64`) without a reason; findings.md only records that the table is absent there. The action is harmless, but the parenthetical is a claim about how that schema is fed. Either drop the example, or say why it is one (for instance, "a persist schema the next `default` run does not re-model, if it is ever consolidated into by hand").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No code defect found.

index, diff and changed files read from file
