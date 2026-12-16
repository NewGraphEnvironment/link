# Findings — Backlog move 41: Upper-case species codes in `lnk_presence()` (#622)

## Issue context

`lnk_presence()`'s `is_present(sp)` is `sp %in% present`; `present` is `names(raw_present)[raw_present]`, the presence table's column names, lower case in every bundled table. Given `"BT"` it returns `FALSE` with no warning (#615). The issue's two options: fold case, or refuse a non-lower-case code.

## What reads `is_present`

- `R/lnk_pipeline_access.R:175`, `:218`, `:239`: `isTRUE(presence$is_present(s))` over `names(barriers_per_sp)`, lower case from the pipeline.
- `R/lnk_pipeline_mapping_code.R:269-272`: `.lnk_presence_fn()` returns `presence$is_present` for an `lnk_presence` object; its named-logical branch already folds (`tolower(names(presence))`, `tolower(sp)`), from #351.
- `tests/testthat/test-lnk_pipeline_access.R:541` passes a hand-made `list(is_present = function(sp) sp != "sk")`, which the change does not touch.
- The four `is_present()` calls in scripts under `data-raw/logs/` pass lower-case codes (three `tolower(...)`, one the literal `"ko"`); none depends on the unfolded behaviour.

## Plan review (2026-12-15)

No blockers. Folded in: fold both sides of `is_present` (a table with an upper-case column kept answering `TRUE`; Gap 2, probed: `.lnk_presence_species_cols` does not lower-case names); the two mapping-code functions keep lower-case species arguments and say so (Gap 1, probed: `lnk_pipeline_mapping_code.R` (lines 186 and 201-202 on this branch) builds `has_barriers_<sp>_dnstr` and `spawning_<sp>` from `sp` as given, so an upper-case set reads `ACCESS` on a missing column once `is_present` stops answering `FALSE`); only the upper-case and mixed assertions fail on the unfolded function, the rest are pins (Ordering); the `groups` gap goes to the owner as an open decision (Gap 3). Fold over refuse: agreed. Inputs `NULL`, `NA`, `character(0)`, factor and numeric behave as before.

## Issue for the `groups` gap (filed as link#626, 2026-12-16)

Title: `lnk_presence(groups =)` ignores upper-case species codes silently. Body: `lnk_presence()` matches `groups` members to the presence table's columns with `intersect(groups[[g]], species_cols)`, so `groups = list(salmon = c("CH", "CM"))` promotes nothing and raises nothing; the bundle path (`.lnk_presence_groups()`) lower-cases first and is not affected. Same family as #615 (`is_present()` and upper-case codes), found while planning move 41. Options: fold case (`tolower(groups[[g]])`), or refuse a non-lower-case member. Done when a hand-built upper-case group promotes or errors, a test pins it, and the roxygen `groups` bullet says which.

## Not changed here (link#626)

`lnk_presence(groups = )` matches species lower case: an upper-case group member (`groups = list(salmon = c("CH", ...))`) is dropped by `intersect(groups[[g]], species_cols)` and promotes nothing, silently. The bundles' own `.lnk_presence_groups()` lower-cases its input, so only a hand-built `groups` argument reaches it. A different argument from #615's; the owner chose its own issue (plan gate, 2026-12-16), link#626.

## Measured at Phase 1 (2026-12-16): upper-case species in the mapping-code functions

On the test fixture's blocked segment (`has_barriers_bt_dnstr` TRUE), `lnk_pipeline_mapping_code(species_resident = "BT")` gives `ACCESS` with `presence = NULL` (also before this change) and, after the fold, with an `lnk_presence` object (it gave `""` before, as for every segment). The plan's limit (Gap 1), documented in the `@param` text, not changed. `lnk_pipeline_access()` has no analogue: its output columns take the caller's names and its observation match upper-cases, so upper-case names behave as lower-case names do with the same `presence` argument (with an `lnk_presence` object an absent species reads -9, as its lower-case name does).

## Found in code-check round 4, not changed here (on `origin/main` too)

In `lnk_pipeline_mapping_code()`, when `access` has no `has_barriers_<sp>_dnstr` column, `has_barriers_raw` is a length-1 `FALSE`, so `accessible` and `token2` are length 1 and only the first segment keeps its barrier token. Reproduced with `species_resident = "bt"` on three segments, each with an anthropogenic barrier downstream and no `has_barriers_bt_dnstr` column: `ACCESS;MODELLED`, `ACCESS`, `ACCESS`. Whether any persisted build reaches it was not checked. The upper-case case in the section above reaches the same line.

Draft issue, not filed (needs the owner's word). Title: `lnk_pipeline_mapping_code()` keeps the barrier token on the first segment only when a species has no `has_barriers` column. Body: when `access` has no `has_barriers_<sp>_dnstr` column, the function uses a single `FALSE` in its place, so `token2` has length 1 and every segment after the first loses its barrier token, with no error. Three accessible segments with an anthropogenic barrier downstream give `ACCESS;MODELLED`, `ACCESS`, `ACCESS`. Options: repeat the `FALSE` over the segments, or refuse an `access` without the column. Done when a test with more than one segment pins it.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Heading-anchored slice of `task_plan.md` matched `## Open decisions` inside a checkbox and cut both phases | restored the file; match headings as whole lines |
