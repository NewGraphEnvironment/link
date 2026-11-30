# Findings — Backlog move 22: How vocabulary rows name a version, and kokanee and six presence cells in default (#534)

## Issue context

**If we do it:** token releases follow the rule that the merge cuts the version, then `default` models kokanee again and the presence review's last cells are decided, under one `acc` row. **If we never do:** every token release keeps bumping in its PR and two parallel ones collide on the version; kokanee stays paused with 138 review rows pending, and six cells stay as written.

Move 22 of link's backlog, `planning/backlog.md`. Waits on nothing. Batch 30 goes first: it decides how batch 31's `acc` row, and move 23's, are written. It lands before move 17, so its `acc` row does not make the provincial builds stale.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 22, and places it nowhere in the backlog file.

### Batch 30: How vocabulary rows name a version

**Touches:** `inst/extdata/vocabulary.csv`, `R/lnk_vocabulary.R`, `CLAUDE.md`. **Decided at the gate:** #523's three options. Member: #523.

### Batch 31: Kokanee and six presence cells

**Touches:** `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/species_modelled.csv`, `inst/extdata/configs/default/species_pooling.csv`, `inst/extdata/vocabulary.csv`. **Decided at the gate:** which records count as kokanee; each of the six cells from the native-range literature. Members: #516, #515.

## Exploration (2026-11-29, at 67e164ae)

- `vocabulary.csv`: 31 rows; live tokens `cut-full-top-5`, `cut-full-ssf-all-4`, `cut-min-2`, `acc-v8`, `acc-bcfp-6`, `grad-seg`, `grad-fwa`, `grad-parent-2`, `q-fwapg`, `q-wet-fill`.
- `/gh-pr-merge` has no repo hook for files beyond `NEWS.md` and `DESCRIPTION`; step 8 stages those and any prose hit.
- Review tracker: 144 pending rows, 138 KO (#516: 137 `absent_recorded`, CARP `present_unsupported`) and six on #515.
- KO measures (`presence_check_501`): of 137 `absent_recorded` groups, 123 have a lake record, 37 a record in a known sockeye lake, 15 a record above a barrier with no lake above; 86 have five or more sites. Region: Fraser 63, Columbia 15, Mackenzie 12, Skeena 10, the rest coastal and northern.
- The overlay already carries `ko` `t` for CARP, KOTL, NATR, PARS (#106).
