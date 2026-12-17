## Checklist read

- code-check-python.md: in full.
- code-check-r.md: 2 headings read: "Cross-function consistency for label/string normalization", "`load_all()` refuses an installed dependency below the `Imports:` floor". 134 not read.
- code-check-shell.md: none of 77 read (the diff changes no script).
- code-check-spatial.md: none of 101 read (the diff touches no spatial code).
- code-check.md: 16 headings read (the prose of the 14 H3s under "## Mechanisms", table rows skipped, "Documentation Staleness", and "An assertion that matches an interpolated value cannot see the claim around it"). 23 not read.
- index, diff and changed files read from file.

## Clean

No issues found in the diff.

Checked against the artifacts, for the sentences the last three commits changed:

- Four `is_present()` calls in scripts under `data-raw/logs/`: three `tolower(...)`, one the literal `"ko"`. Holds (grep).
- `has_barriers_<sp>_dnstr` and `spawning_<sp>` are built at `R/lnk_pipeline_mapping_code.R` lines 186 and 201-202 on this branch. Holds.
- `lnk_pipeline_mapping_code(species_resident = "BT")` reads `ACCESS` on the blocked fixture segment, with `presence = NULL` and with an `lnk_presence` object. Holds (run on the test fixture).
- `lnk_pipeline_access()` with upper-case names and the same `presence` argument behaves as with lower-case names. Holds by reading the code.
- task_plan.md Phase 1 test box: the assertions listed as failing on the unfolded function and those listed as pins are sorted correctly (by reading the tests against the old line).
- progress.md: the lint count of 37 and the file count of the first test run were not re-measured here.
- link#626 is open and describes the `groups` gap as findings.md says.

## Outside the diff (pre-existing, not a finding on this change)

`R/lnk_pipeline_mapping_code.R:186` (the same line is on `origin/main`): when `access` has no `has_barriers_<sp>_dnstr` column, `has_barriers_raw` is a length-1 `FALSE`, so `accessible` is length 1 and `token2 <- ifelse(accessible, mc_barrier, NA_character_)` returns one element. Only the first segment gets its barrier token; every later one silently loses it. Reproduced with a lower-case species (`bt`, three segments, no `has_barriers_bt_dnstr` column): `ACCESS;NONE`, `ACCESS`, `ACCESS`, where segments 2 and 3 have an anthropogenic barrier downstream. This is why the upper-case probe in findings.md reads a bare `ACCESS` on most rows. I did not check whether any persisted build reaches it.
