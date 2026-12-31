# Plan review of #730 (2026-12-31)

A fresh reader's review of the drafted plan against the issue, the precedents and the code. Each finding was checked before it was folded in or declined.

Blockers raised: 2
Owner forks: 0

| finding | verdict |
|---|---|
| Blocker: the gate's pick for `default_mad` is refused, its builds being stamped from a changed tree | Confirmed by running it both ways. Folded: Phase 3 names a schema with no builds, which borrows `default`'s history and passes |
| Blocker: the wet step would run the installed wet, not the pinned one; a schema name with digits is refused; renaming every row would load the whole scenario | Confirmed (0.17.3 installed; the loader's name pattern read). Folded: wet v0.4.7 in a scratch library, one named part, a letters-only schema |
| Ordering: "before the after arm starts" never happens when a lane runs before and after back to back | Confirmed. Folded: the input check moved into `compare.R`, with the columns named |
| Ordering: the wait for a quiet database must run once | Confirmed from the precedent. Folded |
| Gap: `run.sh`'s arguments and each build's settings | Folded |
| Gap: nothing sets the statement bound | Confirmed in `wsg_run_one.R`. Folded: both settings named |
| Gap: a failed build leaves its working schema | Confirmed. Folded |
| Gap: how the scratch libraries are installed | Folded, with crate beside fresh |
| Gap: "take the commit out" is ambiguous | Folded: `git revert` |
| Gap: how the suite runs six files at once | Folded |
| Gap: `CLAUDE.md` still names fresh 0.62.0 as owed | Confirmed. Folded into Phase 4 |
| Acceptance: a planted change on another connection is not seen | Confirmed: the precedent's digest opens its own. Folded |
| Acceptance: the exercised checks miss the known-spawning trigger, and three are weak | Order-1 confirmed on the build held (13 segments, 8 by the exception). Folded: one count per path, each defined |
| Acceptance: a table with no group column is skipped silently | Confirmed. Folded: it stops |
| Assumption: three statements in `findings.md` | Corrected |
| Assumption: the shared library's crate is 0.26.0 | Confirmed. Folded |
| Scope: no build runs the validator's use of `frs_habitat_predicates()` | Run at the plan: 572 cases identical. Folded into Phase 3 |
| Scope: the pick's output names machines | Folded: left out, and the evidence is searched before it is committed |
| Raised as the owner's: crate into the shared library, or into scratch libraries only | Mechanism, decided here: scratch libraries only. Nothing other sessions use changes, and #510 already carries the host step |

## Files the plan names

```
DESCRIPTION
NEWS.md
RUNBOOK.md
CLAUDE.md
R/lnk_preflight_fresh.R
R/lnk_pipeline_classify.R
R/lnk_pipeline_connect.R
R/lnk_persist_write.R
R/lnk_habitat_validate.R
R/lnk_log.R
data-raw/wsg_run_one.R
data-raw/pretest_inputs.csv
data-raw/pretest_run.sh
data-raw/pretest_pick.R
data-raw/pretest.R
data-raw/pretest_reach_fresh.R
data-raw/logs/fresh_pin_564/run.sh
data-raw/logs/fresh_pin_564/digest.R
data-raw/logs/fresh_pin_564/compare.R
inst/extdata/configs
tests/testthat/test-lnk_preflight_fresh.R
```
