# Code-check round 2 — #529 branch at df6de39b

## Checklist read

- code-check.md: the prose of every H3 under `## Mechanisms` (14 of 14: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Not read: the 24 other H3s (Rules that stand alone, Security, Spreadsheets and PDFs).
- code-check-r.md: read "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it". 129 of 134 not read.
- code-check-shell.md: read "psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0"; "A failed `cd` lets every later command run in the directory you were already in"; "Heredoc precedence in pipelines". 72 of 75 not read.
- code-check-spatial.md: none read (the diff persists no geometry and calls no spatial tool). 99 of 99 not read.

index, diff and changed files read from file

## What was checked

- **Round 1's fix (`lnk_persist_write()`):** the catalog read of the working `pscis` columns and the refusal now sit above the first DELETE, so a working table missing a placement column other than `match_source` stops the function before streams, habitat or barriers are touched. The pscis block itself can no longer refuse after a delete: its only remaining failure modes are an INSERT error, and the working table cannot hold a duplicate key (Step 4b is one row per assessment from the pick; Step 5 deletes every snap row the xref names before a `DISTINCT ON` insert), and its types match the persist DDL (read from `working_bulk.pscis` and `zz529_branch.pscis`: integer / bigint / double / text, as `cols_pscis`).
- **The probe running on every call:** a working schema with no `pscis` returns no rows, so `pscis_have` is `character(0)` and both the refusal and the copy are skipped. Every existing mocked test returns a data frame whose columns are `x` or `table_name`; `$column_name` on it is NULL (no prefix collision), so those tests take the no-pscis path unchanged. The probe is an `information_schema.columns` read and takes no table lock.
- **Callers:** `lnk_pipeline_run()` and `habitat_variants_build.R` both run `lnk_persist_init()` (which creates `pscis`) before `lnk_persist_write()`, so no path writes into a persist schema lacking the table.
- **Group of an xref placement:** Step 5 filters Branch A on the modelled crossing's group and Branch B on the line's group, and the snap pick is province-wide, so every working row carries the AOI's code; the persist INSERT's group filter drops nothing.
- **Verify checks:** a PSCIS barrier is `crossings.aggregated_crossings_id = stream_crossing_id::text` copied verbatim (line, blue line, measure) from `<working>.pscis` through `.lnk_crossings_union()` and `lnk_barriers_unify()`; nothing between them moves its position, so the line/measure check holds by construction on healthy builds and fails only on a real disagreement. Parameters reach the DO block through `set_config`, not `:'var'`. The new temp table name does not collide with the holder block's.
- **Negative cases 6q–6t:** the scratch `barriers` and `pscis` are created only after 6m–6o drops its `barriers`; each mutation is restored; 6t's positional INSERT matches `cols_pscis` order, which the scratch copy inherits.
- **Consolidate / partial drop:** `pscis` added to both core lists; a destination without it refuses before any delete (`consolidate_missing_persist`), a source without it is the owner's documented caveat; the column-intersection COPY handles it like any per-group table.

## Clean
No issues found.
