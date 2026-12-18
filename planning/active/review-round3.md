## Checklist read

- code-check.md: Mechanisms H3 prose read for "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "Zero-length, empty, and unset are three different things"; other headings by index only.
- code-check-r.md: index read; headings applied: "`$` on a list partial-matches...", "`match()` treats NA as a matchable VALUE...", "`paste()` with a zero-length argument...", "Documentation Staleness" (via code-check.md). None apply to the diff.
- code-check-shell.md, code-check-spatial.md, code-check-python.md: index only, no heading applies.

## Clean

No issues found. What was checked:

1. Claims. The `consumed_by` lines `R/lnk_presence.R:164` (group_code) and `:165` (species_code) are the `grp <-` and `sp <-` lines of `.lnk_presence_groups()` on the branch. The README rows rendered from the dictionary carry the same numbers. The roxygen and Rd paragraph match each other, and "raises nothing" is true of main, since `intersect()` on a case mismatch is empty and takes `next`. Both bundled presence tables have lower-case columns, so "lower case in every bundled table" holds. The plan's claim that `R/lnk_pipeline_prepare.R` has `!tolower(sp) %in% pres$present` is true (line 745), and `present` keeps the table's spelling, so it is already so on main. "No shipped bundle's output or token moves" holds. With lower-case groups and lower-case columns, the new logical index equals the old `intersect()` index. A group naming a column the table lacks gives an all-FALSE index, and `any(logical(0))` is FALSE, as the old `next` did. An unnamed group gives `groups[[""]]` = NULL, which is the same as before.
2. Tests, probed against `git show origin/main:R/lnk_presence.R` sourced over the branch's function. Both new #626 tests pass on the branch and both fail on main. The group test fails with `present` "ch" against "ch" "cm". The upper-case-column test fails with `present` "CH" against "CH" "cm". Neither is vacuous: `lower$present` is non-empty, and the loop runs over a three-element list. The "blank row adds none" assertion also passes on main (a negative control, not a discriminating check), which is harmless.
3. `test-dictionaries.R` ("species_pooling / species_groups consumed_by refs land on their column") loops over `presence_groups` and requires the cited line to contain the whole token `group_code` or `species_code`. Left at 161 and 162, it would have failed, because those lines are now different code. It checks the moved numbers.
4. Callers. `lnk_pipeline_run.R:316`, `lnk_pipeline_prepare.R:741`, `lnk_presence_check.R:226`, `data-raw/wsg_recompute_one.R:80` and `habitat_variants_build.R:911` pass bundle groups, which `.lnk_presence_groups()` already lower-cases, against lower-case columns. Their behaviour is unchanged for lower-case input. `lnk_presence_check.R` upper-cases the result, so it is unaffected.

index, diff and changed files read from file
