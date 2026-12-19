# Code-check enumeration for #640

Round 4 found a defect inside round 3's fix: round 3 rewrote the `**Verified:**` sentence giving the causes of
the 380 source-tree skips, and left batch 61's restatement of the same number ("for a missing source file"),
which two git-checkout skips contradict (CI run 50331514001's skip report: `test-lnk_stamp.R:189`,
`test-lnk_pkg_git_state.R:175`). Fixed in `planning/backlog.md` batch 61 and in #645's filed body.

Mechanism (round 4): a list of a set's members written from memory instead of from the population it
summarises, and a fix applied to the one copy a reviewer named.

The set, by construction from that mechanism, two parts:

1. Every sentence the diff added that enumerates members of a set (causes, groups, versions, files, repos,
   issues, counts): round 4's table in `review-round4.md`, 33 rows, each checked against its population. One
   wrong (line 1319, fixed); one unverifiable from here and accepted (the `zz608_main` segment counts); the
   rest hold.
2. Every copy of the fact the fixes changed (the 380 skips), found by `grep -o '[^.]*380[^.]*'` over
   `planning/backlog.md` and the bodies of #644 and #645 after the fix:

| where | text | verdict |
|---|---|---|
| backlog.md 203-206, `**Verified:**` | 380 for a source file the test reads (`data-raw/`, `scripts/`, `R/`, `research/`, `inst/` by source path) or the git checkout | holds: 360 + 7 + 6 + 4 + 1 + 2 |
| backlog.md 1319, batch 61 | 380 for a source file or the git checkout, which the built package does not hold | holds (fixed) |
| backlog.md 1324, batch 61 | whether any of the 380 fails or still skips | a reference, no cause named |
| #645 body | 380 for a source file or the git checkout, which the built package does not hold | holds (fixed) |
| #645 body | whether any of the 380 fails or still skips | a reference, no cause named |

#644's body holds no copy. `findings.md` and `task_plan.md` keep the plan's original sentence as its record.
Nothing in either part sits above its source, so the loop ends here, after four rounds.
