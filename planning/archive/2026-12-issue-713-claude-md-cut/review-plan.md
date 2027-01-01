# Plan review for #713 (backlog move 54), 2026-12-30

Blockers raised: 2
Owner forks: 0

One reviewer read the plan, the three issues and the files they name. Each finding was checked before it was
folded in or declined.

## Findings

1. **Blocker: a fact wrongly called recorded could vanish.** Folded. Checked: a sample of 20 of 119 sections
   misses five bad ones 39 % of the time. The ledger now has a row per fact with a string copied from its new
   home, and a script finds every string.
2. **Blocker: the plan posted notes to other repositories, and filed an issue, without the owner.** Folded for
   the notes: the sections at lines 166, 176, 200, 234 and 247 tie drafts to the owner's word, so notes are
   drafted and listed. Kept for the one new issue: #713 asks for "an issue of its own", which is the explicit
   ask the repository's rule allows; its body is committed first.
3. **Gap: ask the owner three questions.** Declined. With notes drafted, nothing deleted and the one issue
   already asked for, nothing is left that needs an answer before the build.
4. **Gap: the search for owed steps looked only for "Owed".** Folded. Checked: no "Owed" line falls after line
   1034, and 19 lines there match the wider search.
5. **Gap: "still holds" had no test.** Folded: newest first, and a fact is checked against later sections, NEWS
   and the code. Checked: the load no longer reads `crossings.csv`; #341, #520, #225, #227, #244 and #274 are closed.
6. **Gap: an archive is a poor home for a live trap.** Folded.
7. **Gap: the machine-notes step could not be finished.** Folded: this machine is checked, another gets a list,
   and bucket objects go to an issue.
8. **Gap: the privacy rule missed the ledger, the issue edits and the R&D section.** Folded.
9. **Gap: nothing checked the shortened Working Conventions.** Folded: every one is compared.
10. **Gap: the builder lacks locations.** Folded for the export's path and run ids. The checks are named in
    words here, since this file is published; the skills that run them give the commands.
11. **Assumption: two totals do not size the copies.** Folded. Checked: `research/barrier_rules.md` line 13 has
    1,864 rows.
12. **Assumption: the seven-run table needed a config column and fuller limits.** Folded.
13. **Assumption: wrong home for the fresh 0.37.0 section.** Folded. Checked: it is in `RUNBOOK.md`, about line 2524.
14. **Ordering: move 53's plan adds a Status section.** Folded. Checked: its plan, line 122. If this branch
    merges first, that branch meets the new rule when it merges `main`.
15. **Scope: `planning/backlog.md` line 5 also names the Status sections.** Declined as an edit: it says what one
    past sweep read. The plan records that. The schedule script's new target is folded.

The three later runs' minutes and the 7,245,550 count were outside the review; Phase 1 measures them again.

## Files the plan names

```
CLAUDE.md
RUNBOOK.md
NEWS.md
R/lnk_pipeline_access.R
R/lnk_access.R
R/lnk_barriers_views.R
data-raw/wsg_recompute_one.R
data-raw/cypher_prep.sh
data-raw/recompute_schedule_sim.R
planning/backlog.md
research/README.md
research/recompute_cost.md
research/study_area_run.md
research/barrier_rules.md
research/habitat_thresholds.md
research/species_presence.md
research/observation_breaks.md
research/provincial_run_runbook.md
research/recompute_parallel_2026_09_01.md
research/upstream_input_provenance.md
```
