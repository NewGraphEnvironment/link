# Code-check round 4 of #730 (closing the enumeration)

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (evidence blocks and table rows skipped, long lines cut at 420 characters). The other 25 of its 39 H3s not read.
- `code-check-shell.md`: 8 of 79 headings, each to about its first 30 lines: "Two bash 3.2 traps", "`a && b || c`", "A `pgrep -f` waiter", "A second `trap … EXIT`", "An apostrophe in a comment", "`grep -c`", "An Actions `run:` step", "`pipefail` fails". 71 not read.
- `code-check-r.md`: 7 of 142 headings, cut the same way: "An `information_schema` lookup", "A database driver's value", "A value compared as `::text`", "Postgres row order", "`on.exit()` at a script's top level", "`load_all()` refuses", "Rscript reads a script as it runs". 135 not read.
- `code-check-python.md` (11) and `code-check-spatial.md` (103): not read; the commit holds no Python and no spatial operation.

commit and files read from the repo

## Findings

None of these touches the result: every pair is still identical.

- **[severity: fragile]** data-raw/logs/fresh_pin_730/run.sh:90 (header, line 19) — after any failed build the script runs `DROP SCHEMA IF EXISTS working_<wsg> CASCADE`, on the ground that "this run made it". It does not check that. The new question is asked before the build only, so a schema another session makes while the build runs (up to a quarter of an hour or more here), or between the question and the build's own setup, is dropped. Reproduced on a copy with stub commands: the build fails after another session has replaced the schema, the script drops the other session's schema, builds again and ends with `RUN730_DONE`, exit 0. The owner can be read: `lnk_pipeline_run()` writes the run id into the schema's comment, and this script gives every build its own id. Round 3's finding 7 named this same drop; its fix closed the wait before the builds and left this. It needs two sessions on one group and did not happen in the recorded run.
  - **Rule:** code-check.md "A guard that fails toward pass"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:23 — "`exercised.csv` counts segments of the after builds". For lake rearing, wetland rearing and known habitat, 17 of the 36 rows, `compare.R` (lines 145 to 152 and 187) adds up each species' count, so a segment is counted once per species, and the column calls it "segments, any species". In BABL the file says 18,520 for wetland rearing and 11,304 for lake rearing; the segments are 5,469 and 2,895. A reader who takes the number as a count of segments is wrong by three to four times. The check itself needs only a number above 0, so it is unaffected. The phrase was in the sentence before; the round 3 fix rewrote the sentence and kept it.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:13 with :19 — the column "what it holds of what changed" still lists "filled discharge" for BULK. Fresh changed nothing there: the fill is link's own step, and `frs_col_join()`, which carries it to the segments, is the same at both tags. Round 3 named this under finding 1 (its item 12). The fix took "each path the new fresh changed" out of the paragraph below and left the heading.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Enumeration

### A. The 17 members round 3 judged false, overstated or incomplete

Round 3 gives the number and not a list. These are the sentences whose verdict there is one of those words, or points at one of findings 1 to 8 or item 69.

1. Item 7, README:11, "columns' names, full types and order included": **true**. `format_type()` gives length and geometry subtype; a changed length and a point against a line both change the digest (section C).
2. Item 9, README:11, "The log's other 14 columns name the run, the moment, the host and the code, and are not compared": **true**. The 14 of `log_stamps`; 45 columns less 31 compared.
3. Item 12, README:13, "what it holds of what changed": **still false for filled discharge** (finding 3). True for the other rules named.
4. Item 21, README:23, "counts segments of the after builds under the rules these groups were chosen for (for filled discharge, it reads the log's flag)": the claim about every changed path is gone, **true** on that; **"segments" overstated** (finding 2).
5. Item 25, README:25, "What the builds do not run:" with `lnk_aggregate()` added: **true**. No longer says it is the whole list. What else calls fresh outside a build (`frs_wsg_outlets()`, `frs_wsg_drainage()`) persists no habitat and is the same at both tags.
6. Item 27, README:27, "each species with both a habitat threshold row and a `parameters_fresh.csv` row": **true**. 11 species in `default`, 9 in `bcfishpass`; (12 × 11 + 9) × 4 = 564.
7. Item 48, README:44, "It waited once, for five checks a minute apart that found no other client running a statement": **true** (`run.out`: 15:55:54 to 15:59:54).
8. Item 50, README:44, "`compare.R` stops on anything outside the answer above; `digest.R` holds its digest" (text unchanged): **true** now that the answer claims no more than is checked.
9. Item 69, RUNBOOK:3235-3236, "The changes on the modelling path that bear on link's calls:": **true**. What is left out (the `frs_break_find()` refusal and `exits`, the blank direction default, the write refusal) meets none of link's calls.
10. Item 81, run.sh:9-12, the refusal asked again before each build: **true** (section C). The drop after a failure is a separate line (finding 1).
11. Item 87, run.sh:61, "no five quiet checks in a row in N min": **true**.
12. Item 93, digest.R:5, "one row per base table but log and log_input": **true** of every table here (25 or 22 a schema).
13. Item 97, digest.R:11-12, "order, names, full types (length and geometry subtype) and NOT NULL": **true** (section C).
14. Item 101, compare.R:2-3, "moves no persisted output. Stops on anything outside that" (unchanged): **true** with the list under it.
15. Item 105, compare.R:9-11, "one of the rules counted in exercised.csv, those the groups were chosen for, with nothing to work on in the after builds": **true**.
16. Item 110, compare.R:116 and :218, "The ground the after builds held …" and "nothing to work on for": **true**.
17. Item 113, predicates.R:2-5: **true**, as 6.

Other copies of these facts in the branch's diff outside `planning/`:

- `NEWS.md:3`, "No output … moves … identical in every persisted table": true; the per-crossing totals rest on unchanged code (`frs_aggregate()` and the three functions under it, parsed at both tags, none differs).
- `RUNBOOK.md:3234`, "No persisted output moves": true.
- `exercised.csv`, "filled discharge, on" and "segments, any species": the first true and names no version; the second is finding 2.
- `run.out`: holds none of the reworded messages.

### B. Sentences the commit newly wrote

README.md (7)

1. Line 11, "columns' names, full types and order included": true.
2. Line 11, the other 14 log columns: true.
3. Line 23, "counts segments …": "segments" overstated (finding 2).
4. Line 23, "A count shows that a rule had ground to work on, not what it changed there": true. "both have ground in other builds": true (near-river pairs in ADMS, BABL, BULK and MORR; wetland rearing in six builds).
5. Line 27, the species of the 564 cases: true.
6. Line 29, `lnk_aggregate()`: true.
7. Line 44, five checks a minute apart: true.

RUNBOOK.md (1)

8. "The changes on the modelling path that bear on link's calls": true.

compare.R (3)

9. Header item 4: true.
10. Line 116's comment: true.
11. Line 218's message: true. Lake and wetland rearing stop only when no build has any, as line 212 says.

digest.R (2)

12. Line 5: true.
13. Lines 11 to 12: true.

predicates.R (1)

14. Header: true.

run.sh (5)

15. Header item 1, "asked again before each build, which is then not run and the schema left alone": true on stubs. A build refused in a lane is asked once more after the lanes end, and refused again if the schema is still there.
16. Line 46, "a failed query is not a yes": true.
17. Line 49's message: true.
18. Line 61's message: true.
19. Line 70's message: true.

planning/active/progress.md (1 line)

20. "119 sentences, 38 checks and 26 other statements … Eight findings … none on the result": true. "tried on stubs" cannot be read from the repo; the stub runs below pass. The text of `review-round3.md` is that round's record and is not enumerated.

`compare.csv` was regenerated: 172 rows, every column but the two `shape` ones as before, `same` TRUE throughout. The shapes and column counts of all 344 tables in the 14 schemas computed again equal the file, and KOTL's 25 rows were digested again whole and match.

### C. The two rebuilt guards

**digest.R**, run against a throwaway database server of my own, one table set a side:

1. Same tables as the old query: yes in all 14 schemas, with the same columns and positions, one row a column, none twice.
2. Would stop: a changed `varchar` length, a point column against a line column in an empty table, column order, NOT NULL dropped, a changed type, an added column in an empty table, a changed row, an added row, an added group, an added empty table, a missing table, a partitioned table in one arm.
3. Would stop: a table with no `watershed_group_code`, `log_dimensions` with no `config_hash`, a row in `log_recompute`, a schema that does not exist.
4. Passes, rightly: two identical sets, two geometry columns of one type, a column added and dropped again.
5. Passes: a table with no columns at all in one arm. The old query passed it too, and no link table is one.

**run.sh**, bash 5.3, stub `psql`, `Rscript` and `sleep`:

6. No trouble: 14 builds, `RUN730_DONE`, exit 0.
7. A working schema there at the start: nothing built, exit 2, left alone.
8. The question fails: nothing built, exit 2.
9. A schema that appears during the wait: its two builds not run, asked again at the end, left alone, `RUN730_FAILED`, exit 1.
10. One build fails: its own schema dropped, built again, exit 0.
11. One build fails and the drop fails too: later builds of the group refused, exit 1.
12. Another session's schema after a build that ended well: the next build refused, left alone, exit 1.
13. Another session's schema during a build that then fails: **dropped**, exit 0 (finding 1).

A build that is refused adds no row to `status.tsv`, and `compare.R` stops where a build has no successful row.

### Sizes

A: 17 (15 true, 1 still false, 1 overstated in one word) and 4 other copies. B: 20 (19 true, 1 overstated). C: 13 cases, 1 acting on what it should not. Findings: 3.
