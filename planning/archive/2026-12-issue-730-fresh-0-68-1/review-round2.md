# Code-check round 2 of #730

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped, lines over 700 characters cut), and "Documentation Staleness", "Secrets in Committed Files", "Credentials". The other headings not read.
- `code-check-r.md`: 10 headings, the longer ones to their first 15 to 45 lines: "A database driver's value is not a base R type", "A value compared as `::text` in SQL", "Postgres row order is never fixed", "Under `R CMD check`, tests run from a temp dir", "`on.exit()` at a script's top level", "`identical()` on two reader results", "`load_all()` refuses an installed dependency", "`read.delim()` quotes by default", "`match()` treats NA", "Two repos pinning the same remote". The rest not read.
- `code-check-shell.md`: 7 headings: "Two bash 3.2 traps", "Quoting" (first 15 lines), "Parallel writers", "A failed `cd`", "`a && b || c`", "`pipefail` fails", "`wait` with no argument". The rest not read.
- `code-check-spatial.md`: 2 headings: "Canonicalize geometry before hashing it" (first 25 lines) and "FWA `upstream_route_measure` misses the next segment's start". The rest not read.

index, diff and changed files read from file (the scripts, texts and CSVs in the repo itself; the 14 build logs by one tail and a search for errors and warnings).

## Findings

- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md, the `exercised.csv` paragraph (and compare.R:164-193) — the paragraph says the file counts what the changed paths did, and that for two more it shows only that the path had work to do. Two of the paths left in the first list are also not shown to have acted.
  - Known habitat: the count is of segments that are TRUE inside a known range, whoever set them. In ADMS, of the 647 only 25 are steeper than the species' own gradient limit (spawning, or rearing outside a waterbody); most of the rest could be the model's own. With the overlay switched off the count would stay above 0 and `compare.R` would still pass.
  - Connected spawning: the count is of sockeye and kokanee spawning segments. The connection check removes spawning, so a check that did nothing would give a count at least as high.
  - The digests still compare both paths' output, and the overlay did act: 25, 100 and 18 in-range segments in ADMS, BABL and BULK are past the gradient limit. Only the sentence, and the guard's reading of these rows, claim too much. This is in the paragraph round 1 changed: that fix moved two paths to the weaker claim and left these two. Say it of all four, or count what only the path can produce (for known habitat, in-range segments past the species' limit).
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** R/lnk_preflight_fresh.R:186-187 — the comment says the 0.68.1 floor "keeps every host of a run on the one fresh the pin installs". A floor refuses only an older fresh: `lnk_preflight_fresh()` tests `compareVersion(version, min_version) >= 0`, so a host with a newer fresh passes it. What holds hosts to one fresh is the `fresh_sha` comparison of `lnk_preflight_parity()` and the worker's prep. The next reader could take the floor for that guard. Say that it refuses a host still on an older fresh.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/digest.R:12-13 — the header says `log` and `log_input` are left to `compare.R` "column by column". That is true of `log`. For `log_input`, `compare.R` reads a typed list of 9 of its 18 columns, so `size_bytes`, `row_count_estimated`, `last_analyze`, `artifact_kind` and the load stamps are compared nowhere, and a column added later would not be either. NEWS.md's "identical in every persisted table" rests on this for `log_input`. No difference is hidden: I compared the 17 columns other than `run_id` for the seven pairs and they are equal. The header is from round 1's fix. Compare every column but `run_id`, or name the nine in the header.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found true

- **The digests would halt on a real difference.** `digest_tables()` re-run on both `default_minimal` ADMS schemas gives the 25 committed digests and shapes, and the two arms are identical. Row text keeps NULL apart from an empty string, doubles print in full and geometry as hex. `streams_md5` in the log agrees between arms. An NA in `same` stops the script rather than passing. A failed attempt's log row is left out by `date_end`, and `log_recompute` is empty.
- **Counts:** 172 digests, 134 with rows; 31 log columns compared and 14 left out, of 45; 13 groups for each config in `pick.csv`; five groups, five configs, seven builds an arm; 564 cases, 44 refused, 13 bundles.
- **The stalls:** six failures, three on each fresh, loads 3.18 to 19.18 at their starts, retries of 2.63 to 9.23 minutes. The database server's log holds six statement timeouts at those six end times, each on `frs_near_river_walk`.
- **The pins:** the commits in the README match the tags; each library holds only fresh and crate, at those commits; `ef562092` changes `DESCRIPTION` alone; the merge from main is in. The other pins in `Remotes:` name no second fresh, crate or gq tag.
- **The recompute:** I walked link's call graph from `wsg_recompute_one.R`. It reaches `frs_db_conn()`, `frs_network_features()`, `frs_wsg_drainage()` and `frs_wsg_outlets()`, and every function those reach is the same at both tags. So are `frs_aggregate()`, `frs_point_snap()`, `frs_break_apply()`, `frs_barriers_minimal()` and `frs_candidates_pick()`.
- **RUNBOOK's account:** the two measure columns, the refusals and `near_river_extent`'s default agree with fresh's code; `lnk_persist_write()` names its columns; the persisted `streams_near_river` has no measure column; the first of the two internals is read from link 0.56.0 on, and both by 0.115.0. It leaves out the changes to `frs_break_find()` (0.63.0, 0.65.0) and the blank cluster default (0.66.0), which link's calls do not meet.
- **crate:** nothing under `R/` differs between the tags; one schema added with its registry row, one reworded.
- **wet:** the pinned loader and the newest one both refuse a table whose columns differ, so "whatever the wet version" holds.
- **Private text:** searched the added lines for home paths, host names, network addresses, session links and private repository names; none found.

## Not findings, but due before the merge

- The 14 scratch schemas are still in the database, as the README's past tense already assumes they are not.
