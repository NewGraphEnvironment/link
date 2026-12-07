# Code check, round 4 (#593), closing round

## Checklist read

- code-check-python.md: in full (nothing in the diff is Python).
- code-check-r.md: by heading. Read the sections whose tools the diff uses: "`$` on a list partial-matches…", "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`", "`match()` treats NA as a matchable VALUE…", "`paste()` with a zero-length argument returns length ONE, not zero", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames…", "jsonlite writes an empty name as the element's position", "A database driver's value is not a base R type…", "Postgres row order is never fixed unless the query fixes it…", "`system2(stdout = TRUE)` warns on a non-zero exit…", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL…". The rest not read: their tools (terra, sf, readr, duckdb in-R extensions, ggplot, pagedown, testthat snapshots, …) are not on the diff's paths.
- code-check-shell.md: by heading. No shell added; read "`gh api` prints an HTTP error's body on stdout…" and "Over Tailscale SSH to a Mac, `ssh` exits 0…" (neither reached: PUBLISH's `aws` calls are local).
- code-check-spatial.md: by heading. Read "tippecanoe stamps its command line into the file and tiles past an input it cannot open" and "FWA `upstream_route_measure` misses the next segment's start".
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), most weight on "A guard that fails toward pass", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Serialization loses meaning silently", "Written data outlives the fix", "One fact derived twice".

Index, diff and changed files read from file.

Run (in a detached worktree at HEAD `a1d24c58`, since removed; `R_LIBS` pointed at a scratch library holding fresh 0.58.0; no database touched):
- `.lnk_tiles_fingerprint()` = `2df30b283b50cb8195b64802009a05fa` (v1, unmoved); `.lnk_tiles_diff_fingerprint()` = `a4127d4cdfda6cc263644ae2e9c470ec` = `.lnk_tiles_diff_fingerprint_pinned()`.
- The six offline blocks of `tests/testthat/test-lnk_tiles_diff.R` (lines 1-264, copied to a scratch test file; the two live blocks left out) under `NOT_CRAN=true`: 66 expectations, 0 failed, 0 skipped, 0 errors, including the new `list(e, e)` refusal.

## Findings

No code defect.

- **[severity: low, documentation]** RUNBOOK.md:1846-1848 — the change tiles bullet says "two configs with the same `cut` and `acc` tokens pass". They pass only when built from the same inputs and exported for the same groups: the tokens do not cover data vintage (observation records cut segments under `top_per_species`; FWA; correction and record files), which RUNBOOK §8c (line 2588-2590) and CLAUDE.md:629 say in so many words, and the round 3 fix itself now states the same-segments requirement two lines above. Two same-token builds from different observation loads cut different segments and are refused (`from_only` / `to_only` / `seg_differ`). The refusal is loud and safe; the sentence promises a pass the code does not give, and contradicts §8c. Write "two configs built together on the same groups from the same inputs, with the same `cut` and `acc` tokens, pass", or drop the clause.
  - **Rule:** writing.md "State each claim by the code's definition"

## Round 3's fixes

- **Repeated key, set side (R/lnk_tiles_diff.R:529-533).** `anyDuplicated(ks)` on the keys of the entries handed in, before the merge, refuses naming the key. It fails toward refuse, after the per-entry file check and before anything is written. Proved by the new expectation (`list(e, e)` → "one key twice"), which ran green. It covers repeats within `entries`; repeats already inside the manifest's `m$tiles_diff` (`keep`) are not checked, but only this function and `.lnk_manifest_write()` (fed from `.lnk_manifest_previous_tiles_diff()`, a filter of an earlier set-written list) ever write `tiles_diff`, nothing is published with the field yet, and no local root holds one (the untracked `data-raw/logs/tiles_tuned_593/` holds only `check.R`), so a pre-existing repeat is unreachable.
- **Repeated key, driver side (data-raw/habitat_publish.R:454).** `unique(split_csv(...))` drops exact repeats after trimming, the counterpart of `unique(names(configs))` at :444. It dedups on the raw pair text, not the key, so two spellings of one pair (none exist for a validated identifier besides whitespace inside `~`, which `.lnk_validate_identifier` refuses) would still reach the set, which refuses. The authoritative check is the set's, on the key the builder derives (`.lnk_tiles_diff_key`), so the two layers do not form a new pair of hand-kept representations: the driver's is an early exit, the set's decides. Neither reintroduces the mechanism.
- **Same-segments text (roxygen :274-275, man, YAML :5, RUNBOOK :1837-1838).** Matches the builder: every segment of the join is a feature only after `from_only`, `to_only` and `seg_differ` are zero. The YAML edit moved the fingerprint; the re-pin `a4127d4c…` is what the code computes (measured above), the pinned test literal and the mutation test's literal both moved with it, and the v1 tiles fingerprint did not move.
- `pairs` is reassigned at :454 after its `--configs` use (:415-421) and not read again: harmless.

## Re-walk of round 3's enumeration at HEAD

### 1. Vectors paired by position into SQL text

| Place (HEAD) | Holds? | Evidence |
|---|---|---|
| join_sql:133 `sel_key`, :134 `sel_seg`, :138-140 `seg_differ` | holds | each one vector repeated in every slot |
| :142-144 `sel_cell` | holds | `cells` ×5 |
| :145-146 `one` | holds | the same `c(cells, same_cells)` twice |
| :147-149 `diff_same` | holds | `same_cells` ×4 |
| :152-155 `absent` (`first` with `same_cells`) | holds | `same_cells <- as.vector(outer(sp, same))` is species-fastest; `first <- rep(sp, times = length(same))` is species-fastest: element i of both names species `sp[(i-1) %% length(sp) + 1]`; the R2 test (block 3) ran green |
| :156-157 `gained` / `lost` | holds | `cells` ×2 |
| `.lnk_tiles_diff_species_cols` (species-major) vs `cells` (species-fastest) | holds | only referenced by name (`q.<col>`, `a.<col>`), never by position |
| `.lnk_tiles_pivot_sql` `sp_sel` spelling | holds | `tolower(sp)_col` in one lambda, the join's `cells` use the same spelling; `stopifnot(!anyDuplicated(species))` and the upper-case check guard the input |
| features_sql `minzoom` per band | holds | one `vapply` over `bands` |
| `.lnk_tiles_diff_refuse` :212-225 | holds | `n <- vapply(names(why), …)` named by `names(why)`; `n[n > 0]` and `why[n > 0]` use one index; `why` regains its names from the same vector after `gsub` (order kept) |
| fingerprint `causes` :89 | holds | one vector |
| `.lnk_manifest_tiles_diff_lost` `attr(, "later")` :507-509 | holds | `c(per lost, FALSE per redef)` against `out = c(lost lines, redef lines)`; `lost` empty gives `integer(0)` / `logical(0)` |
| `.lnk_tiles_diff_unlink` :592-596 | holds | `f`, `pair`, `hit` on one index |
| PUBLISH `put_version` names from `calls` labels (:287-290) | **now holds** | keys are unique: the set refuses a repeat (:530) and the driver dedups (:454); `m$tiles` keys are one per config and live under `tiles/v*/`, change tiles under `tiles/diff/v*/` |
| `.lnk_tiles_diff_refusals` vs check SQL columns | holds | `miss` (:215-219) refuses a refusal the check lacks; both lists inside the fingerprint |

### 2. NULL-tolerant comparisons

| Place | Holds? | Evidence |
|---|---|---|
| join `seg_differ` (`IS DISTINCT FROM`) | holds | NULL-safe; counted for `side = 'both'` only (check :182) |
| join `diff_same` | holds | one-sided NULL is in `one`; NULL on both is `absent` |
| join `absent` (species "modelled" read as first compare flag non-NULL both sides) | holds | `.lnk_export_conform()` (R/lnk_scenario_export.R:104-110) refuses NA in `spawning` and `rearing`, so a modelled species never has a NULL first flag; a tree without `access` loads it NULL (`lnk_db_load` adds the column) and is refused here |
| join `sel_cell`, `gained`/`lost` COALESCE, `n_variants` GREATEST | holds | one-sided rows refused before features |
| `.lnk_tiles_diff_refuse` `as.numeric(chk[[k]])` | holds | `count(*)` never NULL |
| `.lnk_manifest_tiles_diff_contract_stale` `%||% NA` | holds | missing reads stale (refuse) |
| `.lnk_manifest_tiles_diff_lost` redefined `mapply(identical, …)` | holds | accepted NA-vs-NA case; `intersect` dedups names |
| `.lnk_manifest_tiles_diff_stale` sorted `key md5` sets | holds | `identical` on sorted vectors fails on a repeat or an absence on either side |
| `.lnk_publish_refusals` dirty `flag()` | holds | NULL/NA refuses |
| PUBLISH `td_same`, `later` `%||% logical(0)`, read-back `td_keys` | holds | NA ETag puts; same file on both sides of the read-back |

### 3. Each m$tiles step and its m$tiles_diff counterpart

| Step | Holds? | Evidence (HEAD) |
|---|---|---|
| manifest write | holds | R/lnk_scenario_export.R:771 / :774 |
| previous-manifest empty | holds | :1462 lists both |
| carried forward on re-export | holds | `.lnk_manifest_previous_tiles_diff` (file, md5, stale, contract stale); `prev` computed at :990, before the unlink loop (:1184-1187) |
| file removed on re-export | holds | `.lnk_tiles_diff_unlink(root, cf)` uses the same predicate as the keep filter (`any(c(from, to) %in% configs)`), from the filename the builder derives from `from`/`to` |
| set into the manifest | **now holds** | by key, stale and contract stale, repeated key refused (:530) |
| BUILD loop | **now holds** | `unique(...)` at :454, counterpart of :444 |
| catalog attribute | holds | R/lnk_catalog.R:82 / :83 |
| PUBLISH refusals: dirty, stale, contract | holds | R/lnk_publish.R:57 / :65, :74-76 |
| verify_tree | holds | habitat_publish.R:114 |
| lost / redefined / later past REPLACE | holds | :204-215 |
| unchanged check, puts | holds | :249-252, :282 |
| version listing of unchanged | holds | `dirs` takes the top segment `tiles` for both; `list-object-versions --prefix <prefix>/tiles/` is recursive and keeps `IsLatest` only (R/lnk_publish.R:273-275) |
| version_id assignment | holds | :328-333 |
| stale deletion | holds | `named` includes `m$tiles_diff` (:354-356); the `tiles` listing covers `tiles/diff/` |
| read back | holds | `tl_keys` / `td_keys` (:388-401) |
| key version / remedy | holds | `^tiles/v[0-9]+/` and `^tiles/diff/v[0-9]+/` cannot match each other's keys; `.lnk_manifest_tiles_contract_stale`'s prefix `tiles/v1/` does not match `tiles/diff/v1/` |
| fingerprint pinned, checked before and after the build | holds | :325-331, :376-380; values measured above |
| progress counts | cosmetic | accepted |

### 4. Not reachable in v1 (round 3's notes)

Both still hold: an empty `same_cols` would be a SQL syntax error (loud, and v1 has `access`, pinned by the fingerprint); a bare `--tiles-diff` is ignored like every `opt()` option and a dropped live key is refused at PUBLISH.

## The further class: lists of keys or names compared or merged

| Place | Repeat on one side | Absence on one side | Holds? |
|---|---|---|---|
| `.lnk_manifest_tiles_diff_stale` `have` vs `built` | `identical` of sorted vectors: refuse | refuse | holds |
| `.lnk_manifest_tiles_diff_set` `keep` + `new` | repeats in `entries` refused; repeats in `keep` unreachable (above) | `keep` filters by `%in% ks` | holds |
| `.lnk_manifest_tiles_diff_lost` `setdiff` / `intersect` | both dedup; neither manifest can hold a repeat | a key absent from new is `lost` | holds |
| PUBLISH `put_version` names / `version()` | unique (above) | an absent key stops ("has no VersionId") | holds |
| PUBLISH `latest` (versions listing) | `Versions[?IsLatest]`: one per key | absent stops | holds (pre-existing helper) |
| PUBLISH `named` vs listed keys (stale deletion) | `setdiff` | a listed key not named is deleted, after the lost/redefined refusals | holds |
| PUBLISH read-back `td_keys` | ordered `identical` of the same file | refuse | holds |
| `verify_tree` `ent` | each entry checked; repeats harmless | a missing file reported | holds |
| `.lnk_tiles_diff_refuse` `names(chk)` vs `names(why)` | refusal names unique and fingerprinted | `miss` refuses | holds |
| contract `need` / `named` vs export columns | a repeat in a contract list gives a duplicate SQL alias (loud) and the YAML is fingerprinted | refused (:15-27) | holds |
| `.lnk_tiles_diff_fingerprints` by version | one row; `%in%` before `[[` | refused (:65-68) | holds |
| pivot `species` | `stopifnot(!anyDuplicated(species))`; the builder passes `sort(unique(src$species))` | a species in one config only is `one_sided`, refused | holds |
| `src` (both configs' parts into one table) | `lnk_db_load` creates the table with a primary key `(config, species, blue_line_key, downstream_route_measure)` and deletes the config's rows before loading | a config with no parts refused (`.lnk_tiles_source_load`) | holds |
| `.lnk_manifest_previous_tiles_diff` keep (entry fields) vs `.lnk_tiles_diff_unlink` (filename) | n/a | same predicate; the filename is derived from `from`/`to` by `.lnk_tiles_diff_key` | holds |
| driver `opt("tiles-diff")` | takes the last `--tiles-diff=` flag, so a repeated flag drops the earlier pairs, as for every option in the driver | a dropped live key is refused at PUBLISH; a new pair is simply not built and not stamped | not a defect (shared convention, no loss) |
| `.lnk_publish_refusals` | `unique(out)` | n/a | holds |
