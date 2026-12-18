## Checklist read

Index read in full from file (code-check-r.md, code-check.md, code-check-shell.md, code-check-spatial.md, code-check-python.md indexes). Full text read by heading: none applicable beyond the index. R-package headings that bear on this diff (`%in%`/`intersect` matching, `match()` and NA, `paste()` zero-length, `strsplit`, roxygen/Rd drift) checked by probe, not prose.

## Probes run

Main's `lnk_presence()` (from origin/main, sourced beside) against the branch's, on `aoi`, `present`, `absent`:

- Every shipped bundle with a presence table (bcfishpass, default, default_extrabreaks, default_mad, default_minimal, default_minimal_mad, default_parent, default_rearbreaks, default_tuned): every watershed group x four group sets (default, the bundle's `.lnk_presence_groups()`, `list()`, a lower-case salmon-only list) = 984 comparisons per bundle, 0 differences, no new errors.
- Edge members: factor, NA, NULL, numeric, empty character, species named twice in a group, two groups overlapping, unnamed entry, repeated group name, group matching no column: identical to main.
- A list member (`list("ch","cm")`) errored on main ("invalid subscript type 'list'"); the branch accepts it. Not a regression.
- Zero species columns and logical-typed table: identical.
- Table with both `ch` and `CH` columns: the branch promotes both (main promoted only the exact-case match). This follows the decided scope (fold case) and no shipped table has such columns; not a finding.
- tests: test-lnk_presence.R 167 pass, 0 fail/error/skip; test-dictionaries.R 464 pass, 0 fail (consumed_by lines 164/165 are the `group_code`/`species_code` reads in `.lnk_presence_groups()`).

## Clean

No issues found.

index, diff and changed files read from file
