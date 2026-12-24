## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (table rows skipped), and `Documentation Staleness`. The other headings were not read in full.
- `code-check-r.md`: `A database driver's value is not a base R type` (first part), `A data-raw/ script must load the source tree` (first part), `Postgres row order is never fixed` (first part), `An information_schema lookup by the literal table name`. The other headings were not read.
- `code-check-shell.md`, `code-check-spatial.md`: no full sections; the diff uses none of their tools or shapes.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** research/access_columns.md:181 — The bullet on the seven groups with no gate count says "only paused species **are** present there". No species is paused now: `inst/extdata/configs/default/species_modelled.csv` has `modelled = t` for every row, RB included, and BRID, GRNL, LEUT, LNRS, MURT, PITR and UISR all mark `rb`. CLAUDE.md:360 says so directly ("No group holds only paused species now; the seven that did ... all mark RB"). It was true only of the 0.78.2 / 0.78.1 builds, when KO and RB were paused, so it should read "were present there when those builds ran". A reader would take these seven groups to be still unmodelled, when a re-model today gives them RB habitat. The sentence was written by the last commit (a round 1 fix). The rest of the bullet holds: the database has 234 of 241 groups with a gate count in both schemas, the same seven without one, and no habitat rows for them in `fresh_default`.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** CLAUDE.md:974 (the bullet round 1 already changed once) — "`fresh_default` was rebuilt since (0.78.2), with `streams_near_river`, `log.near_river` and logged thresholds in all 241 groups". The last two hold for all 241. `streams_near_river` does not: a read-only count of `fresh_default` finds rows for 136 groups and none for 105 of the 241 in `fresh_default.streams`. The cited `settled.txt` only records that the table exists (`streams_near_river table: TRUE`) and never counts its groups. Say the table exists, and keep "in all 241 groups" for the two log facts.
  - **Rule:** code-check.md "A proxy is not the property"
