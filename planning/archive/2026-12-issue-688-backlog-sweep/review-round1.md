## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms (table rows skipped), and "Documentation Staleness"; 24 other headings not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS…", "A failed `git fetch` leaves the comparison…", "`gh api` prints an HTTP error's body on stdout…", "`gh` CLI" (first part), "A `git push` can land and still report failure…"; 73 other headings not read.
- `code-check-r.md`: "Postgres row order is never fixed…" (first part), "Rscript reads a script as it runs…"; 137 other headings not read.
- `code-check-spatial.md`: none of its 103 headings; the diff uses no spatial tool.
- `planning/backlog.md` read in part, from the worktree: the last four `**Verified:**` blocks, the table, batch 25 and every line the diff changes. The other changed files are new and were read whole in the diff.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** `planning/backlog.md`, batch 25's #687 passage (and its source `planning/active/backlog_edits.py:29-31`; copied into #502's body) — "nothing in a run warns that the load is old" is false for a run with cloud hosts, and it disagrees with the same passage's later sentence that a cloud host "stops if the published build is not the dispatcher's".
  - What the code does: `data-raw/cypher_prep.sh` runs `discharge_wet_load.R --expect-load=<the dispatcher's load>`. A fresh host loads what is published now, finds it is not the dispatcher's load, and exits 1. The prep then ends in `FATAL`.
  - Since the 2026-12-27 upload, any wet-reading run with cloud hosts from a dispatcher on the old load is therefore stopped, and only after the hosts are spun. A dispatcher, or a dispatcher and worker, on the same old load runs with no message.
  - Why it matters: a later session reads the reload as a quality step it may skip. For a province-wide `default_mad` run it is a hard precondition, and skipping it costs a spin. The failure message also tells the reader to reload with `wet_db_load()`, which refuses until the table is dropped.
  - Fix: say that a run on the dispatcher and workers alone gives no warning, and that a run with cloud hosts stops at their prep, after they are spun. Rewrite #502's section from the file afterwards.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/findings.md:69` (the research issue, filed as #689 with the same sentence) — "Two have run since" is a wrong count. At least two more province-wide `default` runs came after 2026-10-29.
  - `CLAUDE.md` records a scheduled run of 241 groups exported 2026-11-14 (link 0.82.0). It also records the live root's `default` export of 2026-12-25 (241 groups, link 0.115.3, `acc-v10`).
  - The live habitat manifest names that second build as run `20261225_090537-5117538f`, 241 groups.
  - `RUNBOOK.md` §8d also names a provincial `default` run of 2026-12-16 that lost groups.
  - The two runs the issue gives (2026-11-02 and 2026-11-03) are only the ones `research/study_area_run.md` has rows for.
  - Why it matters: both named runs (link 0.78) predate 0.93.0, the release the issue says changed the barrier rows, and the 2026-12-25 build does not. A session working #689 would write the 0.78-era minutes as the current provincial cost and never look for the recompute log of the 2026-12-25 build.
  - Fix: "`research/study_area_run.md` records two since", and name the 2026-11-14 and 2026-12-25 builds as later ones whose recompute minutes are to be read. Edit #689's body and `findings.md` together.
  - **Rule:** code-check.md "One fact derived twice"

No other issue found. `backlog_edits.py`: run on a copy of origin's file it gives the committed `planning/backlog.md` byte for byte; run again it refuses, exits 1 and writes nothing. Private text: searched the added lines for addresses, ssh targets, tunnels, home paths and private-repository names, with a positive control; none found.

## Claims checked

| sentence | source | verdict |
|---|---|---|
| 21 open issues; #687 the one unplaced, no comments | GitHub: 22 open now, #689 being the later one; #687 has 0 comments | held |
| Five bundles read wet's flow | the `config.yaml` files: three set `discharge_source: wet`, two extend `default_tuned` | held |
| The load script exits where any load is present | `discharge_wet_load.R`, `lnk_preflight_discharge()`: `ok` means exists and valued (`--expect-load` aside) | held |
| wet's loader refuses a table without `area_source`, `--force` included | `wet_db_load()` at v0.4.7 and on main: `setequal()` of columns, before the delete | held |
| v0.4.7 reads the new manifest; 512 parts, 43 monthly | v0.4.7's `wet_catalog()` run on the live manifest; the smallest monthly part holds one `_feature_id` column and `area_source`, so v0.4.7 can create the table | held |
| Two other repositories have the same reload of this table open; a third reads the published parts | bodies of the three twin issues | held |
| The knowledge repository's retune waits on a province-wide `default_minimal_mad` build | knowledge#348, knowledge#491 | held |
| That run is owed since #601, and no open issue here named it | the #601 archive README, `CLAUDE.md`; the open-issue search finds only #502, edited by this pass | held |
| crate#66, fwapg#36 and the review map still open | GitHub | held |
| fresh's latest is v0.67.0, link's pin v0.62.0 | GitHub releases, `DESCRIPTION` | held |
| Every move in move 17's `waits on` is ticked | parsed from the table: 21 of 21 | held |
| No pull request open; #332 claimed, planned, not built | GitHub; the branch tip is its planning baseline | held |
| Move 17 has 3 issues; batch 25's members #490, #510, #687 | the row, the Order row, `Members:` and #502 agree | held |
| Move 52 merged 2026-12-26, PR #685 | `CLAUDE.md`, the move's row | held |
| The `default_mad` run reads wet, so the reload comes before its gate | `default_mad/config.yaml` | held |
| Nothing in a run warns that the load is old | `cypher_prep.sh`, `discharge_wet_load.R` | **false with cloud hosts** (finding 1) |
| Build uploaded 2026-12-27; 20,497 default-flow segments | live manifest (built 2026-12-27T06:10Z), wet's NEWS and comparison report | held |
| The table's comment names the load | `wet_db_load()`'s `COMMENT ON TABLE` | held |
| The annual pick's predicate, about 4.5 M rows | `.lnk_discharge_sources()`; wet's count 4,532,843 | held |
| wet replaces its published parts in place | `wet_catalog()` documentation | held |
| A load that fails after the drop leaves no table | create and load share one transaction | held |
| `; subset` marks a partial load; the script restores the annual pick; only the full call restores every month and source | `wet_db_load()`, both versions; `discharge_wet_load.R` | held |
| A worker's prep only checks its load | `worker_prep.sh` | held |
| A cloud host loads at prep and stops on another build | `cypher_prep.sh` | held |
| An export takes flow from the table as it is now; `wet_load.matches` reads false | `.lnk_export_wet_load()`, `.lnk_export_rows()` | held |
| The December builds read the 2026-10-24 load | `log_input` not re-run; the live manifest's `wet_load.logged` agrees for `default_tuned_parent` | held for that one; the other two not contradicted |
| Blended balance live 2026-12-15; two changes between the loads | wet's NEWS and publish record: the 2026-11 rebuild was byte-identical, then the blended build, then this one | held |
| Any change to `pretest_inputs.csv` voids a gate record; #332 plans rows there | `PRETEST_RULES` and the record check in `data-raw/pretest.R`; #332's plan | held |
| `findings.md`, "The checks" table | each row above; the database counts not re-run | held |
| #502's and #687's bodies and the #332 comment agree with the file | read on GitHub | held (#502 carries finding 1's sentence) |
| Research issue: "not measured here", observation walk, chinook row count | `research/recompute_cost.md`, `R/lnk_pipeline_access.R` | held |
| Research issue: 156.2, 126.8 and 839 min; 5.55 M against 11.39 M | `research/study_area_run.md` | held |
| Research issue: two province-wide runs since | `CLAUDE.md`, `RUNBOOK.md` §8d, the live habitat manifest | **false** (finding 2) |
