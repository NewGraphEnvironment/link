# Code review, round 3: the #332 branch diff, by enumeration

## Checklist read

Sections marked read were read with their `<!-- evidence -->` blocks left out.

- `code-check-python.md`: in full.
- `code-check-r.md`: 31 of 139 headings read (two of them in part), 108 not. Read: `on.exit()` at top level; a `data-raw/` script and the source tree; testthat `error` against `failed`; tests that silently do not run; `$` partial matching; a database driver's value; `nzchar(NA)`; `paste()` with a zero-length argument; `strsplit()` trailing field; `identical()` on reader results; tests under `R CMD check` (part); `sort()` / `order()` collation (part); `match()` and NA; `expect_false(identical())`; `tolerance` in testthat; Postgres row order; `sprintf("%g")` into SQL; verifying a float format; Rscript reads as it runs; `system2(stdout = TRUE)`; `c(name = x)`; `read.delim()`; duckdb and `icu`; a `function(...)` mock; `load_all()` below the floor; `sub()` with one replacement; regenerated binaries; jsonlite and an empty name; `unlist()` and a `split()` group's name; duckdb larger than memory; `Rscript -e` and `--args`.
- `code-check-shell.md`: 11 of 78 headings read, 67 not. Read: quoting; BSD against GNU sed/grep; a shadowed verification command; `aws s3 cp` and a missing key; S3 multipart ETag; macOS `sed` and an invalid byte; a variable in a sed replacement; `pipefail` and SIGPIPE; `grep -c` at zero; a Python CLI's buffered log; `aws s3` progress lines.
- `code-check-spatial.md`: 11 of 103 headings read, 92 not. Read: `st_as_binary()` returns a list; canonical geometry before hashing; ask the file about its field names; a coordinate stored as an attribute; a GDAL failure partway through `st_read()`; sf and terra link different GDALs; geoarrow is not GeoParquet; FWA `upstream_route_measure`; FWA main flow; FWA codes are not a place; range support by a 206.
- `code-check.md`: 20 of 39 headings read, 19 not. Read: the prose of all 14 headings under `## Mechanisms` (table rows skipped, the longest lines cut), and Documentation Staleness; YAML 1.1 booleans; an assertion that matches an interpolated value; "Public bucket" is not listable; Process Visibility; percent-encode a URL.
- index, diff and changed files read from file.

## Enumeration

Every added sentence, note and table row of the listed files was split out by script and numbered (341 pieces). 74 are headings, usage lines or labels with no claim; the other 267 each have a verdict and what was read or run, in the session's `claims.md`.

| file | claims | TRUE | FALSE | STATE-AT-MERGE |
|---|---:|---:|---:|---:|
| `inst/extdata/review_segment_v1.yaml` | 50 | 48 | 1 | 1 |
| `RUNBOOK.md` | 21 | 18 | 2 | 1 |
| `NEWS.md` | 7 | 4 | 1 | 2 |
| `CLAUDE.md` (2026-12-28 block) | 7 | 5 | 0 | 2 |
| `data-raw/pretest_inputs.csv` (four rows, one piece) | 1 | 1 | 0 | 0 |
| `data-raw/logs/review_segment_332/README.md` | 33 | 26 | 0 | 7 |
| `data-raw/habitat_review_publish.R` | 12 | 10 | 2 | 0 |
| `run.sh` | 2 | 2 | 0 | 0 |
| `proof.R` | 10 | 10 | 0 | 0 |
| `altered.R` | 2 | 2 | 0 | 0 |
| `mutants.py` | 8 | 8 | 0 | 0 |
| `lnk_review_build()` roxygen, `man/lnk_review_build.Rd` | 16 | 15 | 1 | 0 |
| `R/lnk_review_build.R`, comments and internal roxygen | 79 | 74 | 5 | 0 |
| #332's draft body, "What it writes" and "Decisions" | 19 | 17 | 1 | 1 |
| **total** | **267** | **240** | **13** | **14** |

The 13 false ones are five findings. Facts stated in more than one place agree in every copy (rows, segments, keys, 1,107 of 65,617 km, 64 rows, 61 MB, 1 mm, 403, the four species with no key), except that the temporary table is stated in the function's help and denied in the driver's header (finding 4).

## Findings

1. **[severity: fragile]** `inst/extdata/review_segment_v1.yaml:82-84` — `accessible` is "No natural barrier to the species below, as the model's habitat step read it". For many segments the stored value is not what the habitat step read. The habitat gate (RUNBOOK §3) sets `accessible` to FALSE wherever `access` is 0, after that step, exactly where the step read no barrier. Its log for the tuned build counts 7,526 settled segments over the four groups (all modelled species). For bull trout alone, 922 segments (BULK 59, MORR 128, PINE 219, SETN 516) open a blocked stretch, directly above an accessible one, with every blocking barrier on the stream rounded to a metre above their start. That is the case RUNBOOK §3 says the habitat step misses, and all 922 are stored FALSE. So the clause is right only for the 64 rows it was written about. Ran: read-only queries on the tuned build's `log_recompute`, `streams_access`, `streams_habitat_bt` and `barriers`. The sentence is true without the clause: "The model's flag for no natural barrier to the species below. Where it and access disagree, access is right." This hits an item both earlier rounds changed (the `accessible` note).
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: fragile]** `RUNBOOK.md:2027`, `NEWS.md:5`, `R/lnk_review_build.R:863` (and `man/lnk_review_build.Rd:59`), `R/lnk_review_build.R:5` — all say every refusal comes with a count ("with a count for each cause", "naming each cause and a count", "naming each cause with a count", "every refusal names its cause and a count"), and three of them give grades of another build as the first example. That refusal has no count. Ran `.lnk_review_check_build()` on a mismatch: "the grades were made from link_run_uid OLD, the export's is NEW". The refusals for a key's groups, a config with no build, a receipt of other files, a file's columns and the atlas's CRS have none either; only the row checks count. "Names each cause, with a count where rows are at fault" would hold in all four places.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** #332's draft body, "What it writes", the "Rows" bullet; `RUNBOOK.md:2017-2018` — "one per segment × each of the 12 species and stages whose key names groups" gives 199,189 × 12 = 2,390,268 rows, not the 1,711,228 in the same sentence. A segment has a row only for the keys that name its own group: the 46,777 segments in PINE have four rows each (bull trout and grayling), the other 152,412 have ten, and none has twelve. The RUNBOOK's "one per segment, species and stage for every key that names groups" reads the same way. Someone looking for a chinook row on a PINE segment would take its absence for a fault. The contract has it right ("every segment of the groups a key names"). Ran: keys per group in the built file.
   - **Rule:** code-check.md "One fact derived twice"

4. **[severity: fragile]** `data-raw/habitat_review_publish.R:6-7` and `:28-29` — two statements in the driver's header are false.
   - BUILD "writes only files". It also writes a temporary table in the database (`.lnk_review_lines()`) and drops it, as the function's own help says.
   - "one inside it is itself an untracked file, so the next build would be refused". No build is refused for a dirty tree. The trial set was built with `dirty` true in its receipt, and the driver prints a warning and carries on. PUBLISH refuses that next set. This hits an item round 1's fix rewrote (the header's last paragraph).
   - **Rule:** code-check.md "Documentation Staleness"

5. **[severity: fragile]** `R/lnk_review_build.R:240`, `:243-245`, `:687`, `:1037` — four internal comments do not match the code beside them. No behaviour is wrong.
   - `.lnk_review_grades()` reads "only the files it lists": it also reads `receipt.json`, which the manifest does not list.
   - Its `@return` leaves out `keys_sha256`, which `lnk_review_build()` uses to check the copied key table.
   - "duckdb takes a plain list of raw vectors as BLOB, not RPostgres' class": duckdb 1.5.6 registers RPostgres' `blob` column as BLOB with the bytes unchanged (50 atlas lines, read back and written to Parquet). The unclassing is harmless.
   - `.lnk_review_publish_check()` returns "a list per file: `file`, `sha256`": it returns a list of sha256 strings named by file.
   - **Rule:** code-check.md "Documentation Staleness"

## Checked, nothing found

- **Round 2's fixes as code.** The row test pins every scalar column against values written out from the fixture. Each of the 25 column mutants was run again with its failure messages read: every one fails the expectation that compares that column's own value, none by an error in the build or the read-back. The others that also fail (`blue_line_key`, `species_code`, `stage` and so on) are extra. In the fixture, spawning and rearing differ for both species on blue line 20, in opposite directions, so a swapped flag is seen.
- `mutants.py` from the repo root: 82 of 82 as expected, its csv identical to the committed one. `altered.R`: its csv identical to the committed one.
- A build at HEAD through the driver, from the published inputs and a clean tree: 0.2 min, `dirty` false, both Parquet files byte-identical to the trial set. `proof.R` on it: 19 of 19.
- Tests: review build 25 blocks, publish 26, segment lines 4, pre-run gate 37; 0 failed, 0 errors, one skip in each of the first and last. All 20 SQL causes are switched off by a test.
- The contract against the file: value sets, blanks by key, the order, gaps to the next segment (at most 5.3 mm), edge type 1450's habitat rows in lakes, rivers and seven reservoir segments, and bull trout spawning's grades higher off the drawn lines in each of the four groups.
- The atlas: all 8,789 features with no local watershed code (1,106.9 km) have no segment, and all 154,348 others have one.
- An unsigned HEAD under `habitat/review_grade/` and `habitat/fwa/v1/` answers 403.
- Private text in the added lines: searched for home paths, network addresses, access key ids and private keys; none found.
