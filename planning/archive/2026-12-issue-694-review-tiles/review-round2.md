# Code check, round 2 — review map tiles (#694)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 mechanisms, evidence rows skipped; and "Fetch an expiring credential just before its first use, not at job start", "Percent-encode a URL at construction, not at consumption", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Credentials", "\"Public bucket\" ≠ listable: GetObject vs ListBucket". The other 17 headings by index line only.
- `code-check-r.md`: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "A database driver's value is not a base R type — and it fails twice", "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`utils::URLencode()` returns its input unchanged once it holds any `%xx`", "A `function(...)` mock hides arguments the real callee no longer accepts", and most of "jsonlite writes an empty name as the element's position": 9 read. The rest (over 100) by index line only.
- `code-check-shell.md`: "Quoting", "Paths", "`mktemp` template needs enough X's, and a failed `mktemp` leaves an empty var", "BSD vs GNU sed/grep portability (macOS hits this constantly)", "`aws s3 cp` cannot tell a missing key from a missing bucket", "A second `trap … EXIT` replaces the first", "Assert capabilities, not versions — a tool upgrade can remove one silently", "`grep -c` prints the count AND exits 1 when it is zero", "macOS `sed` dies on an invalid byte, and GNU sed misparses it", "A variable in a sed replacement is parsed, so its `\` and `&` are not literal", "A sed/awk range can run to EOF", "`aws s3` progress lines end in `\r`, so a line-based count of a saved log reads zero", "An Actions `run:` step with no `shell:` has no `pipefail`", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE": 14 read. The other 64 by index line only.
- `code-check-spatial.md`: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "Headless Chrome's `--screenshot` captures a MapLibre map before it draws", "Test HTTP range support by a 206, not by `Accept-Ranges`", "GeoJSON in a projected CRS is silently non-portable", "`sf::st_as_binary()` returns a LIST of raw vectors, so `is.raw()` on it is FALSE", "`st_union()` fails after `st_transform()` of a source mixing XY and XYZ rings": 6 read. The other 97 by index line only.

index, diff and changed files read from file

## What the publish guard's token covers

`.lnk_review_tiles_publish()` now compares two sha256s and the review set's `recipe_id` in the tiles' receipt with the ones in `<set>/receipt.json`.

| what the build reads | reaches | covered? |
|---|---|---|
| `segments.parquet`, `keys.parquet` | tiles, `keys.json` | yes, by sha256 |
| the set's `recipe_id` | `keys.json`, the tiles' recipe | yes, compared (round 1's fix) |
| the set's `settings` (`groups`, `tuned$config`, `default$config`) | `keys.json` | yes, through `recipe_id`: they are inside the set's recipe. crate does not recompute the id on reading, so a receipt edited by hand is not caught |
| which address is the published one | what "live" means | partly: any `s3://` address is taken, so a copy of a set at another prefix passes against itself. A local directory is refused (round 1's fix) |
| the objects beside the live receipt | nothing directly | no; the documented "run PUBLISH again" state |
| `review_tiles_v1.yaml` (columns, bands, limits, digits) | everything | no: its sha256 is in the tiles' receipt and PUBLISH does not compare it with the checkout's, only the file names. Tiles built before a contract change still publish after it, and their receipt says which contract they are |
| `review_segment_v1.yaml` (types, `crs`) | the reading, the reprojection | no; only link's commit stands for it |
| link's code | everything | no; the commit is recorded, and only a dirty tree is refused |
| tippecanoe, duckdb, PROJ | the bytes | recorded, not compared (accepted) |

Nothing in the table lets tiles of one set pass as another published set's. No finding from it.

## Findings

- **[severity: bug]** `data-raw/logs/review_tiles_694/run.sh:14` — `tidy()`'s pattern ends in an empty alternative (`…alternatives\.|)$`), which macOS's own `grep` refuses: `grep: empty (sub)expression`, exit 2. All four steps pipe through `tidy`, so none of them can run on a Mac whose `grep` is `/usr/bin/grep`, which is what a script gets here (the pattern works with GNU grep). It also takes the work down with it: with the pipe closed, Rscript stops at its first line of output. Run in a throwaway clone at this commit: `run.sh prove` exits 2 with no check printed and no `altered.log`; `run.sh build` exits 2 with nothing built. `publish` prints before its first put, so it would send nothing. The review set's `run.sh`, which this was copied from, has no empty alternative. With the end written `…alternatives\.)$|^$'`, `build` and `prove` both ran through in the clone: a clean build gave the trial's bytes for both files, 18 of 18 checks passed, and the altered set failed the three it should.
  - **Rule:** code-check-shell.md "BSD vs GNU sed/grep portability (macOS hits this constantly)"

- **[severity: fragile]** `RUNBOOK.md:2077-2079`, `data-raw/logs/review_tiles_694/proof.R:12-13` — "R's own parser is off in the last bit for about one in eight of these" (decoded measures; "about one measure in eight here" in `proof.R`) holds for one of the two measures only. Counted on the trial tiles' own text, distinct values: `upstream_route_measure` 25,455 of 160,558 misread (about one in six; by segment, about one in eight), `downstream_route_measure` 19 of 101,863. The second is the one that identifies a segment, so a reader who tests the advice on the key sees almost no misreads and may take it as wrong, then lose 19 segments in a join. `findings.md` already holds both figures (25,471 upstream measures and 19 keys). Name the upstream measure for the one in eight, and say that a few keys are misread too.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and sound

- **Round 1's four fixes** do what they say. The local-directory refusal, the `recipe_id` comparison, and the receipt guard in both builds and in the publish each have a test that reaches them; `test-lnk_review_tiles.R` gives 140 passes, no failure and no skip. An empty `receipt.json` stops the receipt guard with an error rather than passing. The trial tiles match the real set by the guard's own comparison.
- **The bands sentence:** at zooms 5, 7, 9 and 11 no segment is present below its band's stream order.
- **Signed addresses:** no path found that prints, writes or commits one.
  - They reach Chrome over chromote's socket, not a command line; chromote's time-out message names the method and not its arguments; the page's own error text is read and replaced by a fixed sentence.
  - With a marked address and no server behind it, `screens.R` stopped with "the page met an error", and the marker was in none of the output, the temporary folder or Chrome's own folders afterwards.
  - The script's `address()`, run against a file already published, gives an address that survives the escaping and answers a ranged request with an `Origin` of `null` by 206 and `allow-origin: *`, which is what a page opened from a `file://` address needs.
- **`screens.R` and `page.html`** opened from a `file://` address (the trial had used `http://`), tiles on a local server with a CORS header: 4 screens, 20,121 segments read, every one equal to the set. The two screens looked at agree with `keys.json` in status, what is drawn, the difference and the limits.
- **`altered.R`** changes one row each in three groups and three keys, and `proof.R` fails on those three checks alone.
- **Contract and RUNBOOK claims held on the real set:** 15,053 grades round to 0, the largest 0.00004999, none exactly 0; a key whose `grades` is none has no grade, `no_grade` or `stream_branch` anywhere; `access` is 0, 1 or 2; a build takes 0.6 min; duckdb and jsonlite parse every measure alike. The 12-layer failure in the RUNBOOK agrees with `findings.md`; it was not run again.
- **Private text** in the added lines: none found, searching for home paths, host names, local connection details and private repository names.
