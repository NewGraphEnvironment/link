# Code-check round 1: #529 (persist the PSCIS placement)

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), with
  "A guard that fails toward pass", "A guard's scope, escape hatches, and remedies",
  "A fix lands in one of two callers that share a harness", "Written data outlives the fix"
  and "Zero-length, empty, and unset are three different things" read closely; no
  `## Rules that stand alone` section read in full (index lines only).
- code-check-r.md: "An `information_schema` lookup by the literal table name misses what
  Postgres resolves"; the rest (about 190 headings) by index line only.
- code-check-shell.md: "psql does not interpolate `:'var'` inside a dollar-quoted string,
  and `\quit N` exits 0"; the rest by index line only.
- code-check-spatial.md: none read past the index (the diff touches no spatial tool).

Also checked by read-only SQL against the local fwapg: the working and proof `pscis`
column types match `cols_pscis`; no schema already holds a `pscis` table or a
`pscis_*` index that `CREATE TABLE IF NOT EXISTS` / `pscis_wsg_idx` could collide with;
`barriers.id_barrier` is text and PSCIS rows carry `barrier_source = 'PSCIS'`.

## Findings

- **[severity: fragile]** R/lnk_persist_write.R:130-135 (with the claims at :121 and
  RUNBOOK.md:2281) — the missing-column refusal for the working `pscis` table runs after
  `streams` (:61-68), every `streams_habitat_<sp>` and `barriers` (:87-112) have already
  been deleted and re-inserted for the group, and there is no transaction around
  `lnk_persist_write()` (none in it, in `lnk_pipeline_run()` or in
  `habitat_variants_build.R`'s pass). So when it fires (the case it exists for: a kept
  variants base re-persisted by `habitat_variants_build.R`), the persist schema is left
  with the group's new streams, habitat and barriers beside its old `pscis`,
  `barrier_overrides`, evidence, `streams_access`, `streams_mapping_code` and
  `streams_near_river` rows. The code comment ("refused before anything is deleted") and
  the RUNBOOK bullet ("refused before the group's rows are deleted") state the opposite.
  Moving the catalog read and the `pscis_missing` check to the top of the function,
  before the streams DELETE, makes the claim true.
  - **Rule:** code-check.md "A guard that fails toward pass"

index, diff and changed files read from file
