## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), "Documentation Staleness", "Secrets in Committed Files"; 23 headings not read.
- `code-check-shell.md`: "`wait` with no argument waits for every background job in the shell", "A verification command can be shadowed by a shell function or alias", "Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned", "An `ssh` inside a remote command whose script arrives on stdin reads that script"; 73 not read.
- `code-check-r.md`: "Tests that silently do not run"; 137 not read.
- `code-check-spatial.md`: none (no heading names a tool this diff uses); 103 not read.
- index, diff and changed files read from file

## Clean

No issues found.

## The state of the earlier fixes

Read against the live issues between 19:53 and 19:58 UTC on 2026-12-26.

| passage | source read | verdict |
|---|---|---|
| the grades are uploaded and the habitat layer is next (Verified paragraph, move 25's state cell, batch 34, tracks line, the live #537) | the Outcome of knowledge#302, the member table of knowledge#301, #332's body | true in all five; no copy is left in `planning/backlog.md` that calls the grades still to come |
| #332 is a GeoParquet file and its body gives the grades' path and columns | #332 | true |
| both #577 clauses | #577's "Before it" list and its "Waits on" line | true; the first item is the one marked met, and neither clause restates the others |
| `fresh_default_tuned` is kept until batch 69's proof has run (batch 69, the live #683) | #540's archive README, "Owed" | the two agree, and the schema is on that list |
| `zz_lnk_tiles` is made by the code under test | `R/lnk_tiles_build.R:480`, `R/lnk_tiles_diff.R:342` | true |
| batch 34's Touches line, "a start, not a full list" | the live #537; searches for `blocks_species` and `barrier_kinds` | the same list in both; the readers still off it are measurement scripts, a doc comment, research files and `default`'s own lift table |
| #502's opening | its later sentence on move 52, the Moves rows | they agree |
| `progress.md` | the added lines | the removed sentence is gone, and the added bullet is true |

A place the two tables did not list: `CLAUDE.md`'s "Owed" for #540 still names the drop with no hold. It is outside this diff, it needs the owner's word, and batch 69 and #683 now carry the hold, so it is not counted.

## Checked, with no finding

- Batch 69: `.lnk_export_rows()` joins `.lnk_discharge_sql()` inline, and its one caller loops species, then drainage, then group; the build and the coverage count read an analyzed temp table; `data-raw/pretest_inputs.csv` maps `R/lnk_discharge.R` to `segments` and `R/lnk_scenario_export.R` to `none`; `random_page_cost` is in `CLAUDE.md`.
- Batch 70: every live test file was read for how it names a schema. Sixteen hold a fixed name, ten in #676's table and six not, and `test-lnk_load.R` writes fixed tables into `working`; the Touches line has all seventeen.
- Batch 71: the drops are judged by `wait` on each pid, step 5 by one bare `wait` with its local leg included; the tests' `ssh` stub prints nothing and exits 0, and `docker` is not stubbed; `remote_run` returns 255 when no status is printed.
- Paths: every path on the Touches lines of batches 34, 69, 70 and 71 exists, and the three marked "a new" do not.
- Umbrella #683 agrees with batches 69 to 71.
- Outside facts: PRs #679 and #680 are merged on the dates given; crate#66 and fwapg#36 are open; fresh's latest release is v0.66.0 and link pins v0.62.0; no pull request is open here. The local database and the published root's manifest were not read in this round.
- Parser: `list`, `next` and `free` name #683; `members` gives #678 for batch 34 and #681, #676 and #677 for the new batches; `lanes` prints the three known pairs; `unplaced` over the 23 frozen numbers prints only #682; all four open moves tick on a copy; every move in move 17's `waits on` is ticked; no `#990` is left in `planning/backlog.md`.
- Private text: the added lines were searched for home paths, addresses, host names, credentials and private repository names, with nothing beyond the resume prompt the brief accepts. The six repositories checked (link, knowledge, fresh, crate, fwapg, floodplains) are public.
