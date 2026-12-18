## Outcome

Backlog move 43 (batch 57, #637; closes #626). `lnk_presence(groups =)` now matches a group's codes
to the presence table's columns whatever their case (`tolower(species_cols) %in%
tolower(groups[[grp]])`), so `list(salmon = c("CH", "CM"))` promotes as `c("ch", "cm")` does, as
`is_present()` has since 0.112.1; `present` and `absent` keep the table's spelling. Folding was chosen
over refusing (a mechanism; an outside caller gets promotion where it got a silent no-op). The roxygen
`groups` paragraph, `man/lnk_presence.Rd`, the two `consumed_by` line numbers in
`dictionary_presence_groups.csv` (161/162 to 164/165) and the README rendered from it moved with it.
Left as found, named in the PR body: an unnamed `groups` entry is skipped and a repeated group name is
ignored. No shipped bundle's output or token moves. A table holding both `ch` and `CH` columns now
promotes both (main promoted only the exact-case one); no shipped table has such columns.

## Measurement

Full suite on fresh 0.60.1: main 8191 passed, 1 error (`test-pretest.R`, did not recur), 10 skipped;
branch 8201 passed, 0 failed, 0 errors, 11 skipped (the extra skip was not traced). The two new tests
failed on the unchanged function (6 and 2 expectations). `/code-check branch`, 3 rounds, all Clean, no
defect inside a fix; round 2 compared the branch with main on 984 present/absent comparisons per
shipped bundle (9 bundles, every group, 4 group sets): 0 differences. Lints: the same 5
`indentation_linter` hits as on main, at shifted lines.

## Owed

- The pre-run gate runs again before the next provincial run (`R/lnk_presence.R` maps to `any` in `data-raw/pretest_inputs.csv`).

Closed by: the pull request for branch 637-backlog-move-43-upper-case-codes-in-lnk
