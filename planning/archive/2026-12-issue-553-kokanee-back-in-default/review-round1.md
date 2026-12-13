# Code-check round 1 (#553): `git diff 5532336b...HEAD`

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14), evidence tables skipped; of "Rules that stand alone", "Documentation Staleness" and "Do not edit files a long test run is reading". About 25 other headings not read.
- code-check-r.md, by heading: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "`sort()` and `order()` collate by `LC_COLLATE`…", "`read.delim()` quotes by default…", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "`$` on a list partial-matches…", "bcdata: `filter()` translates the calls inside it…" (spatial file). About 150 others not read.
- code-check-shell.md, by heading: "A failed `cd` lets every later command run in the directory you were already in", "`for x in $(cmd | grep … || true)` hides a failing `cmd`", "A `pgrep -f` waiter…". About 100 others not read.
- code-check-spatial.md, by heading: "bcdata: `filter()` translates the calls inside it, so build strings, value lists and transforms before the query", "sf: `st_join(largest = TRUE)` ignores the join predicate". About 110 others not read.

What was checked against artifacts: every row of `kokanee_calls.csv` re-derived from the rule (126 present, 11 undecided, the two boolean columns agree); the review tracker compared row by row with `5532336b` (exactly 149 rows changed: 138 KO, 11 #590; quoting and every other row unchanged; 248 add, 96 keep, 12 remove, none pending; two KO story bodies changed under the seed, TOBA and UPCE, as the README says); the overlay (262 rows: 249 `t`, 13 empty, 129 `ko`; only the 4 old `ko` rows changed or went, plus KUSR `ch`); the two config.yaml checksums equal the files' sha256; `after/disagreements.csv` (95 flagged, all `keep`; MESI SK is the one kept row not flagged); the md5s of the 516, 542 and 501 measures; ADMS and DRIR as the two sockeye-above-barrier groups; `km.csv`, `same_seg.csv`, `lifts.csv` and `same_seg_lines.txt` against every number in the kokanee_return README, NEWS and CLAUDE.md; `ranges_eleven.csv` against `calls.csv`'s range column. In a detached worktree: every bundle's tokens resolve as stated (five `default`-family bundles at `acc-v10`, bcfishpass unchanged), and test-lnk_config (290), test-lnk_csv_sync (54), test-lnk_pipeline_species (19), test-lnk_vocabulary (136) and test-lnk_log (365) pass with 0 failed, 0 error.

## Findings

- **[severity: security]** data-raw/logs/presence_check_516/stamp.txt:3 and data-raw/logs/presence_check_516/after/stamp.txt:3 — the `config:` line records the presence table and overlay by absolute path, which carries the account's home directory and the worktree's location on the host. The repo is public; the stamps of the earlier runs this README compares against (`presence_check_542/stamp.txt`, `presence_check_501/stamp.txt`) record repo-relative paths. Rewrite both lines to the relative form before the merge.
  - **Rule:** none

- **[severity: security]** CLAUDE.md:28 (the new "Facts not worth re-deriving" bullet on the database container wedging), planning/active/findings.md:46 and :52, planning/active/review-plan.md:10-11, planning/active/progress.md:66, planning/active/task_plan.md:26-27 — these record facts about one machine's setup: its free disk, its database container names and health, their restart policy, and a scratch R library's path. The repo is public and `planning/` is committed and archived, and the owner's global rule keeps host specs and machine state out of the repo (machine-local memory instead). The host label alone, beside a measurement, is the allowed exception; the container state, disk and library path are not measurements of the package. CLAUDE.md already carries older facts of this kind, so this is an addition to an existing pattern, not a new one.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/kokanee_return_516/README.md:52 and CLAUDE.md:29 — "KOTL took 24.6 min on the branch" disagrees with the run it cites: `build.log:14` prints `KOTL done in 24.7 min`, and its timestamps (04:32:23 to 04:57:09) give 24.8 min. Every other number in that README matches `km.csv`, `same_seg.csv`, `lifts.csv` and `same_seg_lines.txt`. Use 24.7 (the logged figure) in both places, or name the source of 24.6.
  - **Rule:** code-check.md "One fact derived twice"

Nothing else found: the decide scripts' refusal guards, the kokanee rule's reproduction checks, the vocabulary rows, the re-pinned tests and the Rd example all hold against the artifacts above.

index, diff and changed files read from file
