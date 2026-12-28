## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms (table rows skipped), and "Documentation Staleness"; 24 other headings not read.
- `code-check-shell.md`: "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A `git push` can land and still report failure, so confirm the ref rather than the exit code"; 75 other headings not read.
- `code-check-r.md`: "Postgres row order is never fixed unless the query fixes it…" (first part), "A database driver's value is not a base R type — and it fails twice" (first part); 137 other headings not read.
- `code-check-spatial.md`: none of its 103 headings; the diff uses no spatial tool.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** `planning/backlog.md:864-867` and `:879-881` (source `planning/active/backlog_edits.py`; the same text is in #502's body) — the procedure has no branch for the case its own step (1) raises, and in that case #687's count cannot be made the way the batch defines it.
  - Step (1) says two other repositories have the same reload open, "so one of them may have done it". Step (2) copies the old pick only "where it is older". The count is then defined "between the copied pick and the new one". If another session reloaded first, step (2) is skipped, no copied pick exists, and nothing says what to do.
  - It is a likely order, not a remote one. Move 17 waits on the operator's word. The two other issues (fresh#420, knowledge#541) say to drop and reload and say nothing about copying the old pick first; knowledge#348 also says to reload the flow load before it runs. `task_plan.md`'s "For the owner to know" states that whichever session goes first should copy the pick, but the pass put that in neither issue, though it did put its ordering note on #332.
  - Why it matters: the old flow on that database is lost at someone else's drop, and #687's second box is then left without its input. The later session finds that out only when it starts the count.
  - Fix: add to step (1) what to do when the table is already new: take the old pick from a side table that session left, or from a host not yet reloaded (a persistent worker), else say in #687 that the count needs the earlier parts. Also put "copy the old annual pick to a side table before the drop" on fresh#420 and knowledge#541, as was done for #332. Rewrite #502's section from the file afterwards.
  - Not one of the two passages round 1 changed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other issue found. Both passages reworded after round 1 hold (first rows below). `backlog_edits.py` run on a copy of origin's file gives the committed `planning/backlog.md` byte for byte, and a second run refuses with exit 1. #502's copy of the #687 passage equals the file's. Private text: searched the added lines for addresses, home paths, ssh and tunnel use, and credentials; none found.

## Claims checked

| sentence | source | verdict |
|---|---|---|
| Reworded 1: a run on the dispatcher and persistent workers gives no warning that the load is old | `study_area_run.sh` (resolve step and discharge gate), `lnk_preflight_discharge()`: `ok` is exists and valued; the gate prints the table's comment, build time included, and judges nothing. `worker_prep.sh` compares the worker with the dispatcher only. RUNBOOK §7: wet's table is not a vintage-gate primitive | held |
| Reworded 1: a run with cloud hosts stops at their prep, once they are running | `cypher_prep.sh` loads what is published with `--expect-load`; `discharge_wet_load.R` exits 1 on another build; the driver exits on a prep with no `=== READY`, after the spin | held |
| Reworded 2: `research/study_area_run.md` records two runs since, 156.2 and 126.8 min summed against 839 | that file, the 2026-11-03, 2026-11-02 and 2026-10-23 sections | held |
| Reworded 2: later 241-group `default` builds exported 2026-11-14 and 2026-12-25, no row for either | `CLAUDE.md` (link 0.82.0; link 0.115.3, `acc-v10`); no such date in `research/study_area_run.md` | held |
| Reworded 2: the second is the one after 0.93.0 | 0.82.0 is before it; `acc-v10` came after it, so that build did too | held |
| #689's body equals `findings.md`'s text | GitHub | held |
| Step (1): the comment names the load | `wet_db_load()` at v0.4.7 and main, same wording, so hosts on either version give one load id | held |
| Step (2): the predicate picks the annual default | `.lnk_discharge_rel("wet")` | held |
| wet replaces its published parts in place | `wet_catalog()` documentation | held |
| Step (3): the script alone does not reload; `--force` is refused on the old table | `discharge_wet_load.R`; the column check in `wet_db_load()`, before its delete | held |
| Step (3): a load that fails after the drop leaves no table | create and load are one transaction | held |
| Step (4): after the drop the script loads the annual pick | with the table gone the preflight is not `ok`, so it loads with `months = 0, pick_only = TRUE` | held |
| Step (4): the plain call restores every month and source | loads `historical` alone, and the live manifest (built 2026-12-27T06:10:50Z) has no other scenario | held |
| The live manifest: 512 parts, 43 of the monthly segment table | read live | held |
| 20,497 segments; earlier flow read further down the river | wet's NEWS 0.16.0 and comparison report | held |
| Two others have the same reload open; a third reads the published parts | the three issue bodies | held |
| A cloud host stops on another build than the dispatcher's; a worker's prep only checks | both prep scripts | held |
| An export after the reload takes the new flow; `matches` reads false | `.lnk_export_wet_load()` | held |
| The December builds read the 2026-10-24 load | not re-run; `data-raw/logs/minimal_wet_598/wet_load.csv` shows that load in use in December | not contradicted |
| Blended balance live 2026-12-15 | wet's NEWS; knowledge#348 | held |
| The `default_minimal_mad` run is owed since #601; the retune waits on it | #601's archive README; knowledge#348 | held |
| A change to `pretest_inputs.csv` voids a gate record | `PRETEST_RULES` and `pretest_record_check()` in `data-raw/pretest.R` | held |
| Every move in move 17's `waits on` is ticked; move 52 too | the table | held |
| fresh's latest is v0.67.0, link's pin v0.62.0 | GitHub, `DESCRIPTION` | held |
| Research issue: the observation walk asks for distinct species; the row count is from the old build | `R/lnk_pipeline_access.R`, `research/recompute_cost.md` | held |
| #687's and #332's edits match `findings.md` | GitHub | held |
