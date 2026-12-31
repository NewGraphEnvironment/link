# Code-check round 5 of #730 (closing the enumeration)

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped, long lines cut at 420 to 600 characters). The other 25 of its 39 H3s not read.
- `code-check-shell.md`: 14 of 79 headings, each to about its first 28 lines: "Two bash 3.2 traps", "`wait` with no argument", "A second `trap … EXIT`", "A failed `cd`", "`a && b || c`", "Parallel writers", "A verification command can be shadowed", "A `local` statement", "`exit` inside a loop condition", "An apostrophe in a comment", "A destructive setup and its undo", "Reading a file line-by-line", "On this Mac `stat` and `date` are GNU", "`if ! cmd; then rc=$?`". 65 not read.
- `code-check-r.md` (142), `code-check-python.md` (11), `code-check-spatial.md` (103): not read; the commit holds no R, Python or spatial code.

commit and files read from the repo

## Clean

No issues found.

Two double faults, neither made by this commit, are named under A as limits (A24 and A25). Neither can put a wrong number in the evidence.

## Enumeration

### A. run.sh, from the first question about a working schema to the exit

Run on a copy with stub `psql`, `Rscript` and `sleep`, Homebrew bash 5, one lane unless said. The fault is planted on KOTL `default` (its before build, then its after build), the last lane. "Mine" is a schema whose comment ends in that build's run uid; "other" names another run; "no comment" has none. A refused build is asked again after the lanes end.

Before a build:

1. Schema absent, first pass: built.
2. Schema absent, retry: built.
3. Other's, there at the start: exit 2, nothing built, schema left.
4. There at the start with this build's own uid (left by an earlier run): exit 2, nothing built, schema left.
5. The question fails at the start: exit 2, nothing built.
6. Other's, appears in the wait: both KOTL builds refused, twice; schema left; `RUN730_FAILED`, exit 1.
7. No comment, appears in the wait: as 6.
8. The question fails on the first pass only: refused, then built on the retry; exit 0 with all 14 built.
9. The question fails on the retry: refused, exit 1.

After a build that failed, first pass:

10. No schema left: no drop; retried; exit 0 when the retry succeeds.
11. Mine: dropped; the next build of the group runs; retried; exit 0 when the retry succeeds.
12. Other's: left; the next build refused; both refused again at the end; exit 1. This is round 4's case, which dropped the schema and exited 0.
13. Other's, whose run id only ends in this uid (`run x730_…`): left, as 12.
14. No comment: left, as 12.
15. The comment query fails: left, the next build refused, exit 1.
16. The drop fails: left, the next build refused, exit 1.

After a build that failed, retry:

17. No schema, or mine (dropped): exit 1.
18. Other's or no comment: left, exit 1; a later retry of the same group is refused.
19. The comment query or the drop fails: left, exit 1.

After a build that succeeded, first pass or retry:

20. No schema left: next build runs; exit 0.
21. Mine, other's or no comment, with a build of the group still to come: left, that build refused, exit 1.
22. The same after the group's last build: left; exit 0, rightly, since all 14 builds ended with exit 0.
23. Three lanes at once, a failure in four groups, each leaving its own schema: four drops, each of its own schema, four retries, exit 0.

Limits, neither one a finding:

24. The run uid names step, config and group, not the launch. Two launches of `run.sh` that overlap give one build the same uid, so a failed build of one could drop the other's schema. Read from the code, not staged. The two would already be writing the same scratch schemas, so the pair is spoiled before the drop.
25. `RUN730_DONE` rests on `failed.txt`. Where that file cannot be written, a failed build is not recorded: reproduced with a directory in its place, the last build failed and the script ended `RUN730_DONE`, exit 0. `status.tsv` still held exit 1, and `compare.R:42-45` stops on a pair whose last row is not 0 or is missing. Older than this commit.

Between the comment query and the drop there is one round trip to the database, in which another session could replace the schema; not staged.

The uid match, against the code that writes it:

26. `.lnk_working_stamp()` ends the comment `; run <uid>`, and `run.sh` passes `LNK_RUN_UID` as the same string it asks for. The function and the `COMMENT ON SCHEMA` call are the same at both arms' commits.
27. The query on the live database (17.5, read-only): `yes` for a schema whose comment ends in the id asked for; nothing for that id short of its first character, for a schema with no comment, and for no such schema. On literal comments: the before uid does not match the after build's comment.
28. A failure between the schema's creation and its comment leaves this build's schema with no comment: it is left and the next build refused, as 14. The wording "where its comment names that build" covers it.

### B. Sentences the commit wrote or changed

README.md

1. Line 13, heading "what it was chosen for": true. The source is the group table in `planning/active/task_plan.md`, Phase 2.
2. ADMS `default`: true (connected spawning 869, known habitat 647, pair `channel_width:15:1000` walked).
3. ADMS `default_minimal`: true, same rules, minimal segments.
4. BABL `default`: true (sockeye 1,340, kokanee 199, known habitat 461).
5. KOTL `default`: true (kokanee spawning 397, westslope cutthroat rearing 5,758, bull trout lake rearing 693 segments in the after build).
6. BULK `default_mad`: true (`discharge_fill` TRUE from wet, known habitat 1,130, `discharge:3:1000`). "Filled discharge" is no longer said to have changed.
7. MORR `default_tuned`: true, four pairs, each with rows.
8. MORR `bcfishpass`: true (order-1 exception 8, trigger 13, 127 and 68).
9. Line 23, "counts segments … once for each species where it says 'any species'": true. 17 of the 36 rows say it: lake rearing 7, wetland rearing 7, known habitat 3, each a sum over species in `compare.R:145-152` and `:187-191`. Counted again in the after builds, all 14 lake and wetland rows equal the per-species sum (BABL wetland 18,520 against 5,469 distinct segments).
10. Line 23, the rows without the phrase: true. Each counts one species or one pair; in `streams_near_river` no segment repeats within a pair, in any of the five builds that walk one.
11. Line 23, "for filled discharge, it reads the log's flag": unchanged, true.

run.sh

12. Lines 19 to 20, "dropped where its comment names that build, and the build runs once more, alone, after the lanes end": true. Where the schema is left, header item 1 says the build is then not run.
13. Line 48, "yes only when that schema's comment ends …": true (A27).
14. Lines 92 to 94, "only where the comment ends in this build's run uid, as `lnk_pipeline_run()` writes it": true (A26).
15. Lines 93 to 94, "Any other is left, and the next build of the group is then not run": true (A12 to A16).

Outside `planning/`, no other copy of the old heading or the old `exercised.csv` sentence is left.

### Sizes

A: 28 (23 paths, 2 limits, 3 on the match). B: 15, all true. Findings: 0.
