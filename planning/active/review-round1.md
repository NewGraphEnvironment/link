# Review round 1: branch diff against origin/main at 4f2d43c6

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: by heading, 33 of 136 read (103 not): "Read-back shape must match write-back shape"; "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "Base name shadowing in formal args"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "A database driver's value is not a base R type — and it fails twice"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"; "`identical()` on two reader results tests the reader, not the file"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`package_version()` errors on a pre-release version string"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test"; "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "`data.frame()` recycles a scalar against a zero-length column"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`"; "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "jsonlite writes an empty name as the element's position". Their evidence blocks were skipped.
- `code-check-shell.md`: by heading, 1 of 77 read (76 not): "Paths". The diff holds no shell code.
- `code-check-spatial.md`: by heading, 5 of 101 read (96 not): "tippecanoe stamps its command line into the file and tiles past an input it cannot open"; "FWA `upstream_route_measure` misses the next segment's start"; "`sf::gdal_utils()` does not raise when GDAL cannot open the source"; "A GDAL failure partway through `sf::st_read()` returns the rows read so far, with only a warning"; "An ogr2ogr load's column order depends on whether it was the database's first". Evidence blocks skipped.
- `code-check.md`: by heading, 21 of 39 read (18 not): the prose of all 14 headings under "## Mechanisms" (table rows skipped), and "Documentation Staleness"; "An assertion that matches an interpolated value cannot see the claim around it"; "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; "A link to a repo-hosted artifact must be *tracked*, not merely present"; "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1"; "Process Visibility"; "Credentials".

index, diff and changed files read from file

The index, the diff and the python file were read whole. Of the changed files, the new or changed code was read in the worktree with its callers; RUNBOOK.md, NEWS.md and the long test files were read at the changed passages only.

## What each guard reads

### `.lnk_tiles_fingerprints` (the hash from `.lnk_tiles_fingerprint()`)

| what decides a file's contents | in the hash? |
|---|---|
| contract YAML: version, layer, columns, bands, zooms (and its comments) | yes, the file's bytes |
| feature SQL: pivot, flag cast, line cut, rounding, null stripping, order | yes, as generated for a fixed table, config and two species |
| each column's type from crate (`.lnk_export_cols()`) | only as it changes the SQL: logical or not |
| tippecanoe's arguments | yes |
| tippecanoe's version | no; documented, recorded in the entry |
| `.lnk_tiles_barrier_check()`, which the YAML's "never lacks it" rests on | **no** (finding 4) |
| `.lnk_tiles_features_write()`: rows kept, and refused for a bad line or differing segment columns | no; predates this branch |
| `lnk_db_load()`'s NULL fill for a column the parts lack | no; that is what the barrier check is for |
| what the column means: the export's `split_part` SQL, crate's text, the bundle's token rules | no; the YAML's comment describes it, nothing compares it |

### `.lnk_tiles_barrier_check()`

| its claim | what it reads |
|---|---|
| no accessible row without a token | `access IN (1, 2)` and a NULL token, per species, over the config's whole loaded table: the rows the builder tiles. Holds |
| a part with no access code is refused | `access IS NULL`. Holds |
| the YAML's "absent where access is 0" | not read: a token on a blocked row passes. The export cannot write one today, since a blocked segment's code holds at most its first token |
| access is 0, 1 or 2 | not read: -9 passes as neither NULL nor accessible. Not expected in a part (RUNBOOK §6d) |
| the token is a barrier word | not read. All five words, and nothing else, occur on BULK and MORR in #593's `default_tuned` build |

### `measure.R`

| its claim | what it compares |
|---|---|
| both builds finished, clean, at one commit | the newest `log` row of BULK and MORR only; the other modelled groups go to `log.csv` unjudged |
| segments, access, habitat equal | every base column, `EXCEPT ALL` both ways, BULK and MORR. Holds; a species with rows only in the scenario is skipped, as the table list comes from the base |
| every other barrier equal | all columns of the non-PSCIS rows, BULK and MORR. Holds |
| "differ in anything but" | not compared: `barrier_overrides`, `barrier_override_evidence`, `pscis`, `streams_near_river`, and every table of the other modelled groups (finding 3) |
| each crossing that leaves has a reason in the rule | drop missing, at 0.5 or more, or corrected: fails. Holds |
| each crossing kept has a reason in the rule | only an uncorrected crossing with a small drop fails (finding 2) |
| a crossing that joins | not judged (finding 2) |

### `check_tiles.R`

| its claim | what it compares |
|---|---|
| every species column equals the schema, segment by segment | each cell as text, NULL-aware, with feature counts. Holds for the species the manifest entry lists |
| every accessible segment carries a token, none blocked does | the tile's own two columns, when both exist (finding 5) |
| md5 and sources | the file against its entry, and the entry's sources against the root's parts. Holds |

## Findings

- **[severity: bug]** NEWS.md:8, R/lnk_tiles_build.R:382 (and man/lnk_tiles_build.Rd:51), RUNBOOK.md:1809 — **1. The text says version 1 tiles stay where they were published; publishing version 2 to the same root deletes them.** An export drops the `tiles[]` entries of the configs it names, and BUILD makes only v2 keys, so the new manifest lists no v1 key. PUBLISH then refuses (`.lnk_manifest_tiles_lost()`) until `LNK_PUBLISH_REPLACE=1`, and with that set its stale step lists everything under `tiles/` and deletes every key the manifest does not name (`data-raw/habitat_publish.R:362-377`), the v1 file included. So v1 survives only in a root nobody republishes. RUNBOOK says the opposite of itself about 50 lines later ("lets the stale delete remove the old key"). It matters because a map owner reading NEWS or the help page would leave a map on the v1 key and lose it at the first v2 publish. Confirmed by reading the publish path end to end; not run against a bucket. The new trial prefix (decision 7) is not affected.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** data-raw/logs/crossing_rule_630/measure.R:143-154 — **2. The crossing check passes when the scenario ignores a reviewer's correction to passable, which is decision 10.** Any barrier with a correction is labelled `status_corrected` whatever the correction says, and crossings that join are never judged. Confirmed by running the script on a scratch copy of #593's `default_tuned` build standing in for the scenario: with the rule applied correctly it reported 870 leaving and exited 0; with 3067 and 197962 (drop 0.5 m, both corrected to `PASSABLE`) wrongly added as barriers, it wrote both as `joins`, counted them as `status_corrected`, printed "OK" and again exited 0. Those are the two crossings the plan names as the test of this decision. Two more gaps of the same kind, from reading: a remediated crossing with an old drop of 0.5 m or more kept as a barrier is labelled `outlet_drop` and passes, and a crossing that should join and does not is never looked for. Comparing the scenario's barriers with the set worked out from the drop, the status and the correction's value would cover all of these.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** data-raw/logs/crossing_rule_630/measure.R:17 and :37 — **3. Two header claims are wider than the checks.** "Exits 1 when the two builds differ in anything but PSCIS barriers, the marks they set and the mapping code's second token" leaves out four persisted tables and every group but BULK and MORR, and "both builds are finished, clean and at one commit" reads only those two groups. The marks on BULK and MORR are set by barriers in the groups below them, so a downstream group built at another commit, or left unfinished, in one schema would move marks and tokens that the script then reports as the rule's effect. Confirmed by reading: `w2` filters every comparison, and `l2` filters the log check.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** inst/extdata/tiles_habitat_v2.yaml:17 with R/lnk_tiles_build.R:71-92 and :477 — **4. The contract promises that a file at a v2 key never lacks the token, and the fingerprint that stands for the contract does not cover the check that makes it true.** With `.lnk_tiles_barrier_check()` replaced by a function that does nothing, `.lnk_tiles_fingerprint()` still equals the pinned v2 value. A later link that loosened or dropped the check would therefore build, carry forward and publish tokenless tiles as v2, and neither `.lnk_manifest_tiles_contract_stale()` nor `.lnk_manifest_tiles_redefined()` would object. Today's code does make the check, and the live refusal test would go red if it were removed, so nothing is wrong in a file built now.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/logs/crossing_rule_630/check_tiles.R:81-83 — **5. "Accessible with no token" reads 0 when a species' token column is missing from the tiles altogether.** `t[["bt_mapping_code_barrier"]]` is then NULL, `is.na(NULL)` is `logical(0)`, and the sum is 0 (run: access 1, 2, 0 with no token column gives 0). The cell comparison catches this only when the schema holds tokens. If the schema has none for that species either, NULL agrees with NULL, the `seen` test passes on the other species' tokens, and the file is reported clean against the header's "every segment with access 1 or 2 carries a token". The builder refuses such parts today, so this is the read-back failing to be an independent check, not a wrong file.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

## Checked and sound

- Tests run one at a time from a worktree of the branch head, with no failures, errors or skips: barrier_rules, tiles_build, scenario_export, db_load, config, publish, dictionaries.
- The bundle's rule file matches its checksum in `config.yaml`, and the bundle resolves wet's discharge and the 1,387 corrections.
- In #593's `default_tuned` build on BULK and MORR, every accessible segment of every modelled species has one of the five tokens in second place, and no blocked segment has any.
- No correction is filed under another group than the one its crossing was placed in, over the 5 groups with placements in that build.
- The scratch schema and the worktree are removed. Nothing was written to the running build's schemas or worktree.
