# Plan review for #637 (Plan agent, 2026-12-18)

Blockers raised: 0
Owner forks: 0

The reviewer also found the matching expression changes no answer but case for NA, factor, NULL,
numeric, duplicate or unnamed members, repeated group names, duplicate columns and zero species
columns; a list-valued member, an error before, now works.

## 1. Gap: no NEWS line was drafted, and the PR body was not specified

The plan spoke of a drafted line that was nowhere. **Folded:** `## PR body` in `task_plan.md`, with
both closing lines and the NEWS text.

## 2. Ordering: the test and lint baselines had no way to be taken after the edits

**Folded:** a baseline step before the tests are written. Probing it showed the environment alone
does not keep tests off a database (`setup.R` tries `localhost:5432` first), and the step says so.

## 3. Assumption: "no persisted output moves" was shown for the shipped bundles only

Probed: `.lnk_presence_groups()` returns the default before its column check, `default_extrabreaks`
declares no `presence_groups`, and the loader keeps the column names. **Folded** into "Decided at the
gate" and the PR body wording; no code change.

## 4. Scope: the before-and-after sweep over every bundle and watershed group can go

`tolower(x) %in% tolower(y)` equals `x %in% y` on lower-case input, and every shipped input is lower
case. **Folded:** both sweep steps removed.

## Files the plan names

```
R/lnk_presence.R
tests/testthat/test-lnk_presence.R
man/lnk_presence.Rd
inst/extdata/configs/dictionary_presence_groups.csv
inst/extdata/configs/README.md
data-raw/dictionary_readme_build.R
tests/testthat/test-dictionaries.R
tests/testthat/setup.R
R/lnk_pipeline_prepare.R
data-raw/pretest_inputs.csv
DESCRIPTION
```
