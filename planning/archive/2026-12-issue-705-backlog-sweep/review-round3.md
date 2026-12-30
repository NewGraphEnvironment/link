## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows and evidence blocks skipped; paragraphs over 600 characters cut there), plus "Documentation Staleness"; the other 24 of 39 not read.
- code-check-r.md: none of 142 read. code-check-shell.md: none of 79 read. code-check-spatial.md: none of 103 read (the diff adds prose and one Python script).
- This round's folder held an empty index, no list of changed files, and only the Python file. The index, `code-check.md` and the list of changed files were read from round 2's folder; that list lacks `review-round2.md`, which was read in the diff.
- index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/backlog.md:1758-1761 (batch 72, the gate's question; the same text in `planning/active/backlog_edits.py`:74-77 and #712) — the first two evidence sentences drop the limit #697 puts on each, one on each side, and the owner decides on this text. For 15 %: #697 says the study's cut "does not test where young bull trout stop, and about 95 % of the juvenile sites in their data are at 12 % or less"; the question is about rearing, and the batch gives only the "under 1 % of the fish records" half. Against it: #697 says the two papers read others' studies of Idaho, that "neither original states that limit", and that the later original plots bull trout in six reaches from about 11 to 16 %. That original is also the source of the batch's "found to about 16 %", so one study stands on both sides unmarked and the two papers read as two measurements. This hits text written in round 1; the 15 % half was named in round 1's fourth finding and did not reach the fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/active/task_plan.md:34 — "No issue records a failure seen again since it was filed" is false. #487, open and in the frozen set, was filed 2026-11-14, and its body records the same stall again on 2026-11-18, 2026-11-24 and 2026-12-07 (three groups in one run). The sentence supports the report's ranked top three, which goes to the owner. #487 needs naming there; its fix waits on a captured plan (the tracks line), which may be why it is not ranked.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:521 (batch 74's `## Order` row, copied as "Why here" in #713; `backlog_edits.py`:40) and the head of #713 (`findings.md`:57) — "every move adds to it" and "each release adds more" are both false. The pull requests of eight ticked moves changed nothing in `CLAUDE.md` (moves 12, 30, 36, 41, 42, 43, 47, 49). Of the 44 steps between the last 45 release tags, 10 left the part above the marker the same size or smaller (0.121.0 to 0.121.1 to 0.122.0 among them). #695 makes neither claim. "Most moves add to it" and "most releases add more" hold.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:343-344 (the `**Verified:**` block) and planning/active/findings.md:19 — "five tests fail" holds only for a copy whose thresholds cell moved and whose checksum in `default`'s `config.yaml` did not. Run again both ways on a copy: checksum left stale, 5 of 54 fail; checksum rewritten, as batch 72's Touches has it, 1 fails (the table of departures). The other four are provenance checks on the stale checksum. As written, a session reads five tests to change where the batch, rightly, names one.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1748-1749 (batch 72, point (1), rewritten in round 2; `backlog_edits.py`:64-65 and #712) — "Whatever is built at the current commit also moves for what changed in link, fresh and the inputs since 0.105.0" states a movement nobody has measured in PARS. Round 2 listed what could move it and said the size was not measured. The instruction that follows (read the gradient's share from two builds at one commit) is right; its reason should read "can also move". This finding hits the round 2 fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1808 (batch 74, point (2); `backlog_edits.py`:124, #713, and task_plan.md:38) — "68 paragraphs open with "Owed"" counts lines that start with it. Eight more owed entries are list items ("- **Owed:** …") in the sections of 2026-10-24 to 2026-10-28, so a session that works from the 68 cuts those sections with their owed steps unplaced, which is what the point exists to stop. Say 68 paragraphs and 8 list items.
  - **Rule:** code-check.md "One fact derived twice"

## The set

Split by script on sentence and clause ends: 109 pieces in planning/backlog.md, 52 in the four umbrella heads (#712 11, #713 11, #502 15, #537 15, their unchanged sentences included), 4 last lines (two in #697, one each in #695 and #689), 71 in task_plan.md's report; and by hand 16 rows and 11 sentences in findings.md's two check sections. **263 in all.** The number in brackets is how many pieces a line holds.

### planning/backlog.md (109)

| # | first words | source reread | verdict |
|---|---|---|---|
| 1-2 (2) | Verified: 23 open issues; no comments on any | frozen set counted; the three issues' comment counts | held |
| 3 (1) | `default`'s row still holds 0.1049; the edit tried on a copy | the row; the fill run twice on a copy and compared; six test files run | qualifier lost on "five tests" (finding 4), the rest held |
| 4 (1) | the vignette's own check fails too | the `tuned-load` chunk's comparison | held |
| 5 (1) | the evidence merged, d32fe530, register 0.15 | that commit; the register on main | held |
| 6-7 (2) | `CLAUDE.md` holds 337,747 bytes; `recompute_cost.md` still says | recounted; the file | held |
| 8 (1) | open work in the knowledge repository | the search, its read of seven sources, its retune batch | held, as a choice of two from 25 hits |
| 9 (1) | the outside waits re-read | crate's and fwapg's issues open; #332, #694, #700 closed | held (the map's own issue not opened) |
| 10 (1) | fresh v0.68.0, link pins v0.62.0 | the release; DESCRIPTION; the open bodies searched for a later pin | held |
| 11-12 (2) | no move claimed, no pull request open; #707 and #711 later | branch list, pull requests' times, the issues' times | held |
| 13-14 (2) | the owner's decision is in batch 25; the research check | #687; the check run again: two files flagged | held |
| 15-16 (2) | rows of moves 17, 25, 53, 54 | #502, #537, #712, #713; file history | held |
| 17-22 (6) | the tracks line | PRs #693, #698, #699, #701 and their issues; the rest unchanged | held |
| 23-28 (6) | what knowledge waits on | #697; the retune batch; the rest unchanged | held |
| 29-30 (2) | `## Order` rows 72 to 74 | the batches; `CLAUDE.md` at 45 tags; the ticked moves' pull requests | 72 and 73 held ("owed again" given a yes); 74 false (finding 3) |
| 31 (1) | builds of December 2026 in five schemas | each schema's `log`, wet builds of 2026-12-05 to 2026-12-29; the flow table's comment | held on the database read |
| 32-34 (3) | on the host that holds that load whole; #687's count; another host | #687 | held |
| 35-36 (2) | rename or drop by hand; after the reload | #687 | held |
| 37-41 (5) | batch 34's gate and wait | #678; #537's earlier text; the four closed issues | held |
| 42-44 (3) | batch 72's head, Touches, the change | #697; every use of the old value searched for | held |
| 45-48 (4) | which bundles; `config_hash` for nine; no token | the `extends:` lines; `.lnk_config_files()`; the vocabulary test on the copy | held |
| 49 (1) | the test's table gains one; a check of its own | the two tests; the register's three rows | held |
| 50-51 (2) | the vignette stops; what changes with it | the chunk; the sentence; `data-raw/readme_figure.R` | held |
| 52-55 (4) | (1) reads wet; the cache's build; settle first | the bundle's config; #687; `builds` in `pars_tuned.rds` | held |
| 56 (1) | whatever is built also moves | no measurement found | cause not measured (finding 5) |
| 57-60 (4) | (2) `tuned_schemas`; (3) the other four files | the script's writes; the directory | held |
| 61 (1) | README.md and RUNBOOK.md at the old value | README.md:40, 54-59; RUNBOOK.md:2605 | held |
| 62 (1) | the question | #697 | held |
| 63-64 (2) | one study cut its streams; two papers | #697; the register's note | qualifier lost in both (finding 1); the clause on the fitted model held |
| 65-66 (2) | link's own check; bull trout alone | `research/habitat_scoring.md`, step 5; #697 | held |
| 67-72 (6) | yes, no, wait; what each does; another value | the file's own rules on waits and ticks; #697 | held (move 17 stays on the operator's word) |
| 73-74 (2) | cited at the merge commit; 13 words under | the commit; the research check: 2,987 | held |
| 75-80 (6) | before-and-after build; move 17 waits; published maps; closes when | batch 43; the row; the export's rules | held |
| 81-82 (2) | batch 73's head; the file's date, three statements | the file; #689 | held (two of the three sit in sections dated 2026-10-29) |
| 83-85 (3) | the provincial share; the observation walk; row counts | `research/study_area_run.md`; `R/lnk_pipeline_access.R`:335; #689 | held |
| 86-90 (5) | two later builds; `provenance/`; closes when | #689; `R/lnk_scenario_export.R`; `data-raw/habitat_publish.R` | held in the code; no published file opened |
| 91-96 (6) | batch 74's head; (1) most of the text | #695; recounted | held |
| 97 (1) | (2) 68 paragraphs open with "Owed" | recounted: 68 lines, and 8 list items | qualifier lost (finding 6) |
| 98-99 (2) | an owed step still open; one machine's scratch | the plan's own instruction | held |
| 100-101 (2) | (3) what points into `CLAUDE.md`; a heading that is gone | `git grep`: RUNBOOK.md, two scripts, four research files | held |
| 102 (1) | (4) three files within 50 words | the research check: 2,987, 2,991, 2,955 | held |
| 103-108 (6) | (5), (6), a new file's row, closes when | #695, its four items | held ((6) is the pass's own addition) |
| 109 (1) | members; the four closed lines | the four pull requests; NEWS.md | held |

### Umbrella heads and last lines (56)

| what | source reread | verdict |
|---|---|---|
| #712's head (11) | #697; the row | held; its batch text carries findings 1 and 5 |
| #713's head (11) | #695; `CLAUDE.md` at 45 tags | "each release adds more" false (finding 3), the other 10 held |
| #502's head (15) | the row; #687; the merges named | held |
| #537's head (15) | the row; #678; the four closed issues | held |
| last lines of #697 (2), #695 (1), #689 (1) | the rows and batches | held |

### findings.md's two check sections (27)

| what | source reread | verdict |
|---|---|---|
| "The checks", row 3 (1) | the tests run both ways | qualifier lost (finding 4) |
| its other rows (15) | as in the first table, and `CLAUDE.md` recounted at 53a97613 (335,165, 2,234, 117, 289,585, 68) | held; the "68" row carries finding 6 |
| "The go's re-read" (11) | NEWS.md 0.123.0 to 0.126.0; #711; RUNBOOK.md's changed lines between the two commits; the live bodies | held |

### task_plan.md's report (71)

| what | source reread | verdict |
|---|---|---|
| read, closures, the moves table (13) | the frozen set; the rows; #697, #689, #695 | held |
| ranked top three (5) | #697, #418, #487 | the last sentence false (finding 2), the other four held |
| what #697 does (8) | the copy; the commit; `research/habitat_scoring.md` | held |
| what #695 needs (2) | recounted | qualifier lost (finding 6) |
| the waits (8) | the three outside issues; file history for the three dates | held |
| the rest: existing text, members, lanes, documents, pull requests, research check, umbrellas, count, scan (35) | the diff, the Touches lines, the research check, the live issues | held (the clashes were not recomputed) |

`planning/backlog.md` is still the edit script's output with #712 and #713 put in, compared byte for byte.

## Does the mechanism reach a place the set leaves out?

Yes, four, all about this same work:

- **`planning/active/backlog_edits.py`** holds a copy of every new sentence; a fix has to land there, in planning/backlog.md, and in #712 or #713 where it is batch text.
- **task_plan.md's "Decided at the gate"** (above the report): reread, held. Its "owed again" depends on a yes, as in `## Order` row 72.
- **progress.md's build lines:** reread. "Four plan files had moved" held.
- **The pull request's body and the archive's README,** not written yet. Both will compress these same sources, so findings 1, 3, 4 and 6 are the sentences not to carry over.

Round 1's and round 2's tables are records; round 1's row on five failing tests has the limit in finding 4.

Private text: the added lines were searched for home-directory paths, addresses, machine names, connection details and credentials. None found.
