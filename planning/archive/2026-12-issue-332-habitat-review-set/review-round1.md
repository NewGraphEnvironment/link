# Code review, round 1: the #332 branch diff

## Checklist read

Sections marked read were read with their `<!-- evidence -->` blocks left out.

- `code-check-python.md`: in full.
- `code-check-r.md`: 22 of 139 headings read, 117 not. Read: `data-raw/` scripts and the source tree; `on.exit()` at top level; `$` partial matching; a database driver's value; `paste()` with a zero-length argument; `strsplit()` trailing field; `nzchar(NA)`; `identical()` on reader results; tests under `R CMD check`; `sort()` / `order()` collation; `tempfile()` in the session tempdir; `yaml` mixed sequences; Postgres row order; `sprintf("%g")` into SQL; verifying a float format; `system2(stdout = TRUE)`; `sub()` with one replacement; a `function(...)` mock; regenerated binaries; duckdb and `icu`; duckdb larger-than-memory; testthat `error` against `failed` (first part).
- `code-check-shell.md`: 7 of 78 headings read, 71 not. Read: `aws s3 cp` and a missing key; S3 multipart ETag; BSD against GNU sed/grep; `pipefail` and SIGPIPE; `GIT_SSH_COMMAND`; a variable in a sed replacement; a failed `cd` (first part).
- `code-check-spatial.md`: 8 of 103 headings read, 95 not. Read: geoarrow is not GeoParquet; FWA `upstream_route_measure`; a GDAL failure partway through `st_read()`; GDAL caches a failed open; a coordinate stored as an attribute; `pdist`; sf and terra link different GDALs; FWA codes are not a place.
- `code-check.md`: 22 of 39 headings read, 17 not. Read: the prose of all 14 headings under `## Mechanisms`, table rows skipped; and Documentation Staleness; YAML 1.1 booleans; percent-encode a URL; a preview flag; the cold path; an assertion that matches an interpolated value; Process Visibility; "Public bucket" is not listable.
- index, diff and changed files read from file.

## What each token covers

| token, and where it is trusted | computed from | what the guarded code also reads, not covered | matters? |
|---|---|---|---|
| grades' file `sha256` (`.lnk_review_fetch()`) | the file's bytes, from the manifest read in the same run | nothing | no |
| grades' `recipe_id` (receipt input) | the grades' code, config and inputs | not their bytes: held by comparing every part's sha256 with the manifest's. The `dirty` flag in the grades' own receipt is not looked at: grades from a dirty tree build (reproduced on fixtures) | today's receipt says `dirty: false`, so no |
| `link_run_uid` (grades against export) | one id per dispatch | a group re-modelled later under the same `run_uid`, and a recompute. The cuts, position, `accessible` and length are held row by row; the gradient and size a grade was read from are not | only for a re-model that keeps every cut and moves gradient or flow; no such run here (all four groups share one `link_sha`) |
| `link_config_hash` | the bundle's files | the parent network's bundle; covered by the row checks and `run_uid` | no |
| the `default` config's `run_uid` and hash | as above | never compared with anything, recorded only | see finding 5 |
| parts' `md5` (receipt `version_id`) | the parts' bytes | nothing | no |
| link's `commit` and `dirty` | `git status` and HEAD, both read once at the start; HEAD alone is read again at the end | `dirty` is not re-read, so an edit to the contract file during the ten-second build is hashed at the end under `dirty: false`; ignored files and `data-raw/logs/` are left out on purpose; where the output directory is | see finding 4 for the last; the rest no |
| the atlas (`none`) | nothing; each line is held to its stream, 1 mm of length, one part and the CRS | a feature redrawn at the same length | said in the receipt |
| the set's own receipt (`.lnk_review_publish_check()`) | sha256 of both Parquet files | whether the grades or the export have moved since the build | by design (PUBLISH rebuilds nothing) |

## Findings

1. **[severity: fragile]** `inst/extdata/review_segment_v1.yaml:79-86` — the contract gives `accessible` as "No natural barrier to the species below" and `access` 1 as "accessible", and says nothing of the rows where the two disagree. In the trial set 64 rows (32 segments counted once per species: BT 7, CH 5, CO 5, GR 5, SK 5, ST 5) have `access = 1` and `accessible = FALSE`; none has the reverse. RUNBOOK §3 says `access` is the authoritative one and that `accessible` can stay FALSE after a barrier is lifted, so on those rows the `accessible` note is false, the habitat flags are FALSE, and a graded key's row says `no_grade = not_accessible` for a segment `access` calls accessible. A map that colours by one and explains by the other contradicts itself. The build compares each column between the configs and never the two columns with each other, so nothing reports the rows. The note needs to say which column decides and that the other can lag. Ran: `SELECT access, accessible, count(*) ... GROUP BY ALL` on the trial `segments.parquet` (0/FALSE 1,203,892; 1/FALSE 64; 1/TRUE 451,828; 2/TRUE 55,444).
   - **Rule:** code-check.md "One fact derived twice"

2. **[severity: fragile]** `data-raw/logs/review_segment_332/run.sh:10` — `tidy()` drops every line that contains `duckdb`, from the terminal and from the committed log alike, to hide the package's start-up notice. The builder's own refusal ("lnk_review_build() needs the duckdb package") and any driver error whose line names duckdb go with it, so a failed build ends non-zero with its cause missing, and the log kept as evidence does not hold it. Ran: that message and an "Error in duckdb_result: ..." line through the same `grep -v`; only the unrelated line came out. `duckdb::duckdb(shared_home = FALSE)` silences the notice at its source, or the filter can match the notice's own whole lines.
   - **Rule:** code-check.md "A wrapper's exit is not the work"

3. **[severity: fragile]** `data-raw/habitat_review_publish.R:21-22` — the header says the receipt goes last "so a failed upload leaves no receipt that names files which are not there". True only of a first upload. Each build overwrites the same three keys, so when a put fails on a republish the previous receipt is still there and names bytes that have been replaced. Ran against the stub `aws`: publish one set, then publish a second with `keys.parquet` failing; the stored receipt's sha256 for `segments.parquet` no longer matches the stored file. `.lnk_review_publish()`'s own comment states this correctly; the driver's header, which an operator reads after a failure, says the opposite.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** `data-raw/habitat_review_publish.R:25-27` — "Build from a commit with nothing uncommitted ... and into a directory outside the checkout; PUBLISH refuses the set otherwise" is false for the directory. `lnk_review_build()` reads the tree's state before it writes anything (deliberately, `R/lnk_review_build.R`, "read before anything is written"), so a first build into a directory inside a clean checkout records `dirty: false` and PUBLISH accepts it. Ran in a clone with the real git state: built into `<checkout>/setdir`, the receipt recorded `dirty` FALSE, the tree then read dirty, and `.lnk_review_publish_check()` passed. The set itself is sound; the claim about the guard is what is wrong. Only a second build there would be refused.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** `CLAUDE.md:29` — "A new export of either config, or new grades, stops the next build unless both agree on the run, the hash, the groups and the segments" is false for `default`. The run and the hash are compared for the config the grades were made from only (`.lnk_review_check_build(gr, tuned)`); `default`'s are recorded and never checked. Ran on the fixtures: `default`'s runs given a new `run_uid` and `config_hash`, same segments; it built. RUNBOOK §6d has it right ("exporting `default` again at other cuts stops it").
   - **Rule:** code-check.md "Documentation Staleness"

6. **[severity: fragile]** `inst/extdata/review_segment_v1.yaml:18`, `RUNBOOK.md:2040`, `CLAUDE.md` (the "Some atlas lines have no segment" line), `planning/active/progress.md:104` — "1,106 of 65,616 km" is cut, not rounded. The atlas gives 1,106.891 km of lines with no local watershed code out of 65,617.02 km in the four groups, so 1,107 of 65,617. The claim itself holds: all 8,789 such features have no segment, and all 154,348 others have one. Ran: sums of `length_metre` over `whse_basemapping.fwa_stream_networks_sp` for the four groups, matched on `linear_feature_id` to the trial set.
   - **Rule:** none

## Checked, nothing found

- The review-build tests: 25 blocks, 0 failed, 0 errors, 1 skip (this sf's GDAL has no Parquet driver).
- Trial set against the contract: column types, `geo` CRS and covering, `no_grade` and `grade_class` values, status and `drawn` values, segment gaps on a line (at most 5.3 mm), and bull trout spawning's grades higher off the drawn lines (mean 0.65 against 0.58).
- CM, KO, PK and RB are the species both configs model in these groups that have no key; read from the published habitat manifest.
- An unsigned HEAD for a private object under the same prefix answers 403 with no redirect, so the privacy check reads what it means to.
- A `--dir` that starts with `~` lands where R expands it. `man/` matches a fresh `devtools::document()`.
- Private text in the added lines: searched for home paths, host names, network addresses, key ids and private repository names; none found.
