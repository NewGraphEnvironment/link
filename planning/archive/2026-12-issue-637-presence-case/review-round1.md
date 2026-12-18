## Checklist read
- code-check-r.md: headings read: "`nzchar(NA)` is TRUE", "`match()` treats NA as a matchable VALUE", "`$` on a list partial-matches", "`paste()` with a zero-length argument" (from index; none applies on inspection); remainder not read.
- code-check.md: Mechanisms H3 prose (skimmed against this change); remainder not read.
- code-check-shell.md, code-check-spatial.md, code-check-python.md: not relevant to an R-only logic change; not read.

## Findings
## Clean
No issues found.

Checked: `tolower(species_cols) %in% tolower(groups[[grp_name]])` gives a logical index with no NA (species_cols are character names; `%in%` never returns NA). Zero-length cases are safe: an empty group or no species columns yields an all-FALSE or empty index, `any()` is FALSE, and no assignment runs. `raw_present[in_grp] <- TRUE` keeps the table's spelling in `names(raw_present)`, so `present`/`absent` are unchanged in spelling. `is_present()` already lowercases both sides. The dictionary line numbers (164 and 165 in R/lnk_presence.R) match the current positions of `group_code` and `species_code` in `.lnk_presence_groups()`. The README rows match the CSV. The Rd matches the roxygen paragraph.

index, diff and changed files read from file
