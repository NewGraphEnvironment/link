# Code check, round 3 (#593)

## Checklist read

- code-check-python.md: in full (nothing in the diff is Python).
- code-check-r.md: by heading. Read: "A database driver's value is not a base R type — and it fails twice", "Postgres row order is never fixed unless the query fixes it…", "`paste()` with a zero-length argument returns length ONE, not zero", "`$` on a list partial-matches…", "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words…", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "`tryCatch()` nests its handlers…", "`system2(stdout = TRUE)` warns on a non-zero exit…", "`match()` treats NA as a matchable VALUE…", "jsonlite writes an empty name as the element's position", "Zero-length…" family rows that touch `vapply`/`mapply`. The rest not read (about 190 headings): their tools (terra, sf, testthat snapshot, readr, duckdb, ggplot, pagedown, …) are not used by the diff or are not on its paths.
- code-check-shell.md: by heading. Read: "Over Tailscale SSH to a Mac, `ssh` exits 0…" (not reached: PUBLISH's `aws` calls are local), "`gh api` prints an HTTP error's body on stdout…" (n/a). The rest not read (about 110): no shell is added by the diff.
- code-check-spatial.md: by heading. Read: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "FWA `upstream_route_measure` misses the next segment's start". The rest not read (about 120): no raster/sf code in the diff.
- code-check.md: prose of every H3 under `## Mechanisms` (table rows skipped), with the most weight on "A guard that fails toward pass", "A proxy is not the property", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Zero-length, empty, and unset are three different things", "Written data outlives the fix", "One fact derived twice".

Index, diff and changed files read from file.

Also run (in a detached worktree at HEAD, since removed; R_LIBS pointed at a scratch library holding fresh >= 0.58.0): `.lnk_tiles_fingerprint()` = `2df30b283b50cb8195b64802009a05fa`, `.lnk_tiles_diff_fingerprint()` = `69879ee38c95a18cd3238d6808c057fa`, both the pinned values; `testthat::test_file("tests/testthat/test-lnk_tiles_diff.R")` with `NOT_CRAN=true`: 101 passed, 0 failed, 0 skipped, 0 errors. Disclosure: that test file loads into its own scratch schema `zz_lnk_tiles_test` on the local fwapg (which already existed, from earlier runs of the same test); nothing else was written.

## Findings

- **[severity: fragile]** data-raw/habitat_publish.R:454-472 with R/lnk_tiles_diff.R:519-540 — the m$tiles step and its m$tiles_diff counterpart differ in one guard: `--tiles` builds `unique(names(configs))`, so `.lnk_manifest_tiles_set()` never sees two entries for one key, while `--tiles-diff` builds every listed pair as given (`pairs <- split_csv(opt("tiles-diff"))`, no `unique()`), and `.lnk_manifest_tiles_diff_set()` keeps both entries (`keep` filters only the old ones; `new` holds both; nothing refuses a repeated key). So `--tiles-diff=default_tuned~default,default_tuned~default` (a repeat, or `a~b, a~b` after trimming) writes the key twice into `tiles_diff[]`. At PUBLISH, `td_same` is FALSE for both on a first publish, so `calls` holds two concurrent puts of the same key on the pool; `names(put_version)` is duplicated and `version()` takes `put_version[[k]]`, the first one, which is not necessarily the put that finished last. The manifest can then pin a version that is already noncurrent, under a prefix whose noncurrent versions expire (CLAUDE.md, #566: `habitat/` has a noncurrent-expiry rule); the read-back compares `key md5` only, so it passes, and a reader pinning `version_id` later gets nothing. Fix in one place: refuse a repeated key in `.lnk_manifest_tiles_diff_set()` (or `unique(pairs)` in the driver, the counterpart of `unique(names(configs))`).
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/lnk_tiles_diff.R:274-275 (roxygen, and man/lnk_tiles_diff_build.Rd), inst/extdata/tiles_habitat_diff_v1.yaml:5, RUNBOOK.md (the #593 bullet) — the contract says the file holds "one feature per segment of the groups both configs hold", which reads as the intersection of the two configs' groups; the builder refuses any segment held by one config only (`from_only`, `to_only` in `.lnk_tiles_diff_refusals`), so two configs exported for different groups never tile at all, they refuse. The behaviour is loud and safe; the published contract text describes a scope the code does not have, and an operator scoping a tuned trial to fewer groups than the seeded `from` config will hit a refusal the contract told them not to expect. Write "the two configs must hold the same groups; every segment is a feature" (or tile the intersection, which would be a contract change).
  - **Rule:** writing.md "State each claim by the code's definition"

## The mechanism

Every defect in rounds 1 and 2 is one shape: **one fact kept in two hand-written representations whose agreement nothing derives, with the guard between them comparing only what both representations hold, so a member absent from one side, or present twice, passes.**

- R1 same-access guard: `a.access <> b.access` compares only values non-NULL on both sides; NULL on both was "agreement".
- R1 later-version key: the m$tiles PUBLISH step had a `later` refusal; its m$tiles_diff copy did not, so the second representation lacked a member the first held.
- R1 fingerprint: the refusal list lived beside the check SQL, outside what the fingerprint hashed.
- R2 sprintf: the cause texts and the format positions were two representations of "which config goes where"; texts with no placeholder were a missing member, and sprintf warned.
- R2 `rep(each =)`: `same_cells` (from `outer(sp, same)`, species fastest) and `first` were two vectors paired by position into SQL whose orders were built by different code.

This round's first finding is the same shape again (a step on m$tiles carries a guard, its m$tiles_diff counterpart lacks it).

## Enumeration

### 1. Vectors paired by position into SQL text (R/lnk_tiles_diff.R, R/lnk_tiles_build.R)

| Place | Pairing | Holds? | Evidence |
|---|---|---|---|
| join_sql:133 `sel_key` | `key` repeated 3× | holds | one vector, every slot |
| join_sql:134 `sel_seg` | `seg` ×3 | holds | one vector |
| join_sql:138-140 `seg_differ` | `seg` ×2 | holds | one vector |
| join_sql:142-144 `sel_cell` | `cells` ×5 | holds | one vector |
| join_sql:145-146 `one` | `c(cells, same_cells)` ×2 | holds | the same expression twice |
| join_sql:147-149 `diff_same` | `same_cells` ×4 | holds | one vector |
| join_sql:152-155 `absent` | `first` ×2 with `same_cells` ×2 | holds (since R2) | `same_cells <- as.vector(outer(sp, same))` is species-fastest (bt_access, ch_access, bt_lake, ch_lake); `first <- rep(sp, times = length(same))` gives bt, ch, bt, ch; the R2 test builds two same columns and checks `ch_spawning` pairs with `ch_lake_rearing` and no `bt_spawning` pairs with a `ch_` cell |
| join_sql:156-157 `gained` / `lost` | `cells` ×2 | holds | one vector |
| `.lnk_tiles_diff_species_cols` (`t(outer(...))`, species-major) vs `cells` (`outer`, species-fastest) | two orders of one set | holds | only ever referenced by name (`q.<col>` in the feature SQL, `a.<col>` / `b.<col>` in the join), never paired by position |
| `.lnk_tiles_pivot_sql` `sp_sel` | `(sp, col)` built in one lambda, named `tolower(sp)_col` | holds | the join's `cells` / `same_cells` use the same `tolower(sp)_col` spelling |
| features_sql `minzoom` | each band's `order_min` with its own `minzoom` | holds | one `vapply` per band |
| `.lnk_tiles_diff_refuse` | `format(n[n > 0])` with `why[n > 0]`; `n` named by `names(why)` | holds | same logical index; `why` gets its names back from the same vector after `gsub` (which keeps order) |
| `.lnk_tiles_diff_fingerprint` `causes` | `paste(names(x), x)` | holds | one vector |
| `.lnk_manifest_tiles_diff_lost` `attr(, "later")` | `c(per lost, FALSE per redef)` against `out <- c(lost lines, redef lines)` | holds | `lost` empty gives `v` integer(0) and `logical(0)`, so lengths agree in all four cases (none, lost only, redef only, both) |
| `.lnk_tiles_diff_unlink` | `f`, `pair`, `hit` | holds | one index |
| habitat_publish.R `put_version` names from `calls` labels, results from `.lnk_publish_run(calls)` | by position | holds for distinct keys; **breaks for a repeated key** | Finding 1 |
| `.lnk_tiles_diff_refusals` (R) vs check SQL column names | by name | holds one way | `miss` refuses a refusal name the check lacks; a new check column not listed is deliberately not a cause (`segments`, `changed`); both sides are in the fingerprint |

### 2. NULL-tolerant comparisons

| Place | Comparison | Holds? | Evidence |
|---|---|---|---|
| join `seg_differ` | `IS DISTINCT FROM` | holds | NULL-safe; counted only for `side = 'both'` |
| join `diff_same` | `a <> b`, both non-NULL | holds | one-sided NULL is in `one` (same_cells included); NULL on both is `absent` |
| join `absent` | species "modelled" read as first compared flag non-NULL on both sides | holds | a proxy, but equivalent here: `.lnk_export_conform()` (R/lnk_scenario_export.R:104-110) refuses NA in every logical export column, and the contract checks compare_cols are logical; the pivot's `max(...) FILTER (WHERE species = X)` is NULL exactly when the species has no row |
| join `sel_cell` | both non-NULL, else NULL | holds | the one-sided case is refused by `one_sided` before features are written |
| join `gained` / `lost` | `COALESCE(..., 0)` | holds | NULL (not modelled) counts as no change |
| join `n_variants` | `GREATEST` ignores NULL | holds | one-sided rows are refused first |
| `.lnk_tiles_diff_refuse` | `as.numeric(chk[[k]])`, `n > 0` | holds | `count(*)` is never NULL; integer64 converts under RPostgres's bit64 |
| `.lnk_manifest_tiles_diff_contract_stale` | `fingerprint %||% NA` vs pinned | holds | missing reads stale (fails toward refuse) |
| `.lnk_manifest_tiles_diff_lost` redefined | `mapply(identical, o, n)` | holds | NA vs NA reads "same", but every entry the builder writes carries a fingerprint and `contract_stale` refuses a missing one at the current version; an earlier-version key cannot be newly built. Empty `both` returns `logical(0)` (checked in R) |
| `.lnk_manifest_tiles_diff_stale` | sorted `key md5` sets | holds | empty-vs-empty would pass only for an entry with no sources whose configs have no parts; the builder refuses a config with no parts (`.lnk_tiles_source_load`) |
| `.lnk_publish_refusals` dirty | `flag()`: NULL or NA refuses | holds | fails toward refuse |
| PUBLISH `td_same` | `identical(have(key), md5)` | holds | NA (absent) puts |
| PUBLISH `later` | `attr %||% logical(0)` | holds | |
| PUBLISH read-back `td_keys` | `paste(key, md5)` both sides | holds | same file on both sides |

### 3. Every m$tiles step and its m$tiles_diff counterpart

| Step | m$tiles | m$tiles_diff | Holds? |
|---|---|---|---|
| manifest write | scenario_export.R:772 | :774 | holds |
| previous-manifest empty | :1462 | :1462 | holds |
| carried forward on re-export | `.lnk_manifest_previous_tiles` (file, md5, stale, contract_stale) | `.lnk_manifest_previous_tiles_diff` (same four, filter on either config) | holds; `prev` is computed (:990) before the unlink loop (:1184), and both unlink exactly what `keep` drops |
| file removed on re-export | `unlink(tiles/v*/config=<cf>)` | `.lnk_tiles_diff_unlink(root, cf)` (`tiles/diff/v*/`) | holds; both remove later-version files too, which PUBLISH then refuses to drop |
| set into the manifest | `.lnk_manifest_tiles_set` (by config, stale) | `.lnk_manifest_tiles_diff_set` (by key, stale and contract_stale) | holds, except duplicate keys (Finding 1) |
| BUILD loop | `unique(names(configs))` | pairs as given | **does not hold** (Finding 1) |
| catalog attribute | lnk_catalog.R:82 | :83 | holds |
| PUBLISH refusals: dirty | publish.R:57 | :65 | holds |
| PUBLISH refusals: stale sources | `.lnk_manifest_tiles_stale` | `.lnk_manifest_tiles_diff_stale` | holds |
| PUBLISH refusals: contract | `.lnk_manifest_tiles_contract_stale(m$tiles)` | `..._diff_contract_stale(m$tiles_diff)` | holds |
| verify_tree | habitat_publish.R:114 | :114 | holds |
| lost / redefined | `.lnk_manifest_tiles_lost` (live configs only) + `_redefined` | `.lnk_manifest_tiles_diff_lost` (lost and redefined, every key) | holds (stricter: no config filter) |
| later-version refusal past REPLACE | :210 | :211 | holds (R1 fix) |
| unchanged check | `tl_same` | `td_same` | holds |
| puts | :282 | :282 | holds for distinct keys |
| version listing of unchanged | `dirs` from keys | same; top dir `tiles` for both, and `list-object-versions --prefix <prefix>/tiles/` is recursive, so `tiles/diff/v1/` is covered | holds |
| version_id assignment | :328 | :331 | holds |
| stale deletion | `named` includes m$tiles; dir `tiles` | `named` includes m$tiles_diff; same `tiles/` listing covers `tiles/diff/` | holds |
| read back | `tl_keys` | `td_keys` | holds |
| tiles key version / remedy / later | `.lnk_tiles_key_version` (`^tiles/v[0-9]+/`) | `.lnk_tiles_diff_key_version` (`^tiles/diff/v[0-9]+/`) | holds; neither pattern matches the other's keys |
| fingerprint pinned, checked before and after the build | tiles_build | tiles_diff_build:325-331, 376-380 | holds; v1 fingerprint unmoved (`2df30b28…`, measured) |
| progress / count messages (habitat_publish.R:256, 293, 347, 404, 483) | count tiles | change tiles not counted (one extra line at :257-260 only) | cosmetic, not a finding |

### 4. Not reachable in v1, noted

- A contract with empty `same_cols` gives `() AS n_same_absent` (empty `paste`), a SQL syntax error: loud, and v1 has `access`.
- A bare `--tiles-diff` (no `=`) is ignored like every other `opt()` option in the driver; PUBLISH then refuses to drop a live change tiles key, so it fails loud later.
