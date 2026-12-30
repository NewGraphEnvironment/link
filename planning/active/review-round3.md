## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of the 14 H3s under Mechanisms, tables skipped, long lines read to their first 300 to 420 characters; also "Documentation Staleness", "Percent-encode a URL at construction, not at consumption" and "\"Public bucket\" ≠ listable: GetObject vs ListBucket". The file's other H3s not read.
- `code-check-r.md`: "Two repos pinning the same remote at different tags is an unsolvable install", "A `skip_if_not()` skips only its own `test_that()` block". 140 of 142 not read.
- `code-check-shell.md`: "A failed `git fetch` leaves the comparison you make next reading stale refs", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". 77 of 79 not read.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start", "GDAL caches a failed `/vsicurl/` open, so an in-process retry sends no request". 101 of 103 not read.

index, diff and changed files read from file: the index file was empty (0 bytes), so the headings were listed from the five checklist files instead. The saved diff leaves out the two earlier review files and otherwise equals the branch's diff; the changed files were read from the checkout.

## Mechanism and set (what it is, how it was split, its size)

The named mechanism (one fact in several places, a correction reaching some of them) holds for rounds 1 and 2, and is now exhausted: every line of batches 25 and 75 to 77 is in #502 and #722 word for word, the edit script over main's file gives `planning/backlog.md` byte for byte, and the copies in `task_plan.md` and `findings.md` agree with them. What is left is a second shape: a "no" or "none" in the plan's report resting on a check that reads a narrower set. The clash check compares moves with moves, and the report states its result for singles and track items too.

Split by script: added lines of `planning/backlog.md` (from the diff), all of `task_plan.md`, `findings.md` down to the frozen set, `progress.md` without its resume block, the bodies of #722, #723 and #502 whole, and the added last lines of #720, #707, #715, #718, #719 and #717. Lines were joined into paragraphs and cut at sentence ends, colons and semicolons; table rows and list items stand alone. 463 pieces, 361 distinct once exact copies are grouped (backlog 92, plan files 206, issue bodies 165). Numbers below are that numbering. Read on 2026-12-30 against `origin/main` 4ad4bb03, still main's head.

## Claims (table)

| pieces | where | claim | source | verdict |
|---|---|---|---|---|
| 1, 115, 164 to 166 | backlog, task_plan | 31 open, six unplaced, 24 placed, #721 its own | open list now is those 31 plus #722, #723; 4 singles, 7 track items, 13 in moves 15, 17, 25, 53, 54; the one open issue a ticked batch names, #270 in batch 9, is carried under Singles | held |
| 1, 118 | backlog, task_plan | #717's claim is the only comment on the six; #721 has its own | comment counts: 1, 1, and 0 on the other five | held |
| 1, 30, 132, 133, 207 to 209, 361 | backlog, #722, task_plan, findings, #720 | five places plus two generated help pages | search of the tree outside `planning/` and the logs: 5 and 2, no other | held |
| 1, 33, 210 | backlog, #722, findings | same ETag, version and bytes at both addresses | headers and SHA-256 of all three files at both, read again: equal | held |
| 34 to 37, 211 to 213 | backlog, #722, findings | reads missed the cache; `log.json` and the CSV carry no `Cache-Control` | the same reads: a miss on each, the header on the manifest alone | held |
| 2, 79, 229 | backlog, #722, findings | `RUNBOOK.md`'s two adjacent paragraphs on `habitat/` | lines 2152 to 2161 | held |
| 2, 83, 138, 139, 232 | backlog, #722, task_plan, findings | `CLAUDE.md` has `Remotes:` only in dated sections and generated text | 8 matches: 7 in Status sections, 1 generated | held |
| 2, 68, 223 | backlog, #722, findings | the gap still returns no point on this pass's database | read-only session: 0 rows at 1153.64 | held |
| 71, 226, 227 | backlog, #722, findings | nearest end; 168 m at measure 1500 | `.lnk_sql_locate()`; its fallback alone gave 168.56 m | held |
| 69, 137, 224, 225 | backlog, #722, task_plan, findings | the stand-in is the function called, and gives the same point | the call is unqualified and the signature fits | held by reading; not run, it writes |
| 3, 233 | backlog, findings | the address change is open in wet and knowledge; fresh's half of #719 is open | organization search | held |
| 3, 140 to 145 | backlog, task_plan | the waits: moves 15 and 25, #366, #203, #270 | crate#66 and fwapg#36 open; Singles; dates from the file's history | held; the review map's own state not checked |
| 3, 144 | backlog, task_plan | fresh's release v0.68.0, link's pin v0.62.0 | the release; `DESCRIPTION` | held |
| 3, 103, 150 | backlog, task_plan | moves 53, 54 and #717 claimed, plan files only | the three branches against main | held |
| 3, 159 to 162, 250, 251 | backlog, task_plan, findings, #723 | three research files flagged; 2,080 words | the research check: the same three, 2,080 | held |
| 4, 5, 109 to 111, 234, 308, 352 to 354 | backlog, task_plan, findings, #502 | move 17 open, the word given, waits on 53 alone | #502's Decisions; every other move in the cell is ticked | held |
| 6, 93, 95, 99, 100, 125 | backlog, task_plan | 1 move, 3 batches, 5 issues, 0 closures | the rows: 1, 2 and 2 members | held |
| 7 to 10, 86, 147 | backlog, task_plan | the tracks line and #711's closed line | #711 and PR #716, 2026-12-30 | held for the added text; the rest of the line is main's |
| 11 to 16, 293, 298, 302 | backlog, #722 | the three Order rows and their "why here" | each batch's section | held |
| 17 to 19 | backlog | batch 25's reworded gate | #502 | held |
| 20 to 22, 112, 113, 157 (first half), 235, 273, 274, 360 | backlog, #502, task_plan, findings, #717 | #717's answer (c) moves `default`'s hash and what `default_mad` draws; merge it before the gate | #717; `default_mad` extends `default` and has no thresholds of its own; WCT's 40 | held, and the copies agree |
| 23, 49, 50, 106 to 108, 218, 219, 265, 356 | backlog, #502, #722, task_plan, findings, #720 | the `R/lnk_log.R` line merges before the gate or after the runs; bucket files `none`; sync scripts not watched | `data-raw/pretest_inputs.csv` lines 11, 74, 75; the watched paths | held, and the copies agree |
| 25 to 32 | backlog, #722 | batch 75's heading, Touches, item (1) | the files; the workflow's second job runs the verify script | held |
| 38 | backlog, #722 | `snapshot_bcfp.sh` reads `log.json` through the default, to skip and to stamp | lines 218 and 442 | held |
| 39 to 43, 134, 214 to 217 (changed in round 1 or 2) | backlog, #722, task_plan, findings | exactly two proof scripts compare the logged address | every reader of the `log_input` table listed by table, not by column: no third compares it, and none compares whole rows of two builds | held |
| 40 | backlog, #722 | `RUNBOOK.md` §6b names the first script | lines 1365, 1366 | held |
| 44, 45 (changed in round 1) | backlog, #722 | the package compares it nowhere; four tables read | `R/`: the ledger join has no row for the flow table; `.lnk_export_input_tables()` | held |
| 46, 51, 220 | backlog, #722, findings | the preflight test matches the path; every bucket test call passes its own prefix | line 95; all 7 calls | held |
| 47, 48 | backlog, #722 | the flow table's comment is compared | `.lnk_discharge_wet_load_id()` and its callers | held |
| 50, 54 (changed in round 1) | backlog, #722 | what is held back becomes its own issue, and the batch closes without it | #720's three boxes; each other | held, no contradiction |
| 60 to 66, 221, 222 | backlog, #722, findings | #707: four lines, three tests, the signals, 60 s, two of seven runs | lines 146, 147, 242, 291; the stubs; `hosts_kept_report()`; `CLAUDE.md` line 995 | held |
| 67, 70, 72 to 74, 135, 136, 228 | backlog, #722, task_plan, findings | #715's two ways, the schema helper, the closing condition | #715, the helper, fwapg PR #72 merged 2026-12-30 | held |
| 78, 80 to 82, 84, 230, 231 | backlog, #722, findings | batch 77; both tuned configs in the prefix | #718, #719; a listing: `default` and the two | held |
| 101, 104, 105, 126 to 130 | task_plan | why one move; ranking; #707 and #487 came back | the five issues; #487's table of dates; the free moves are 53, 54, 55 | held |
| 146, 148, 149, 151, 153, 156 | task_plan | corrections; members match umbrellas; the five issues named in neither plan; no open pull request | six umbrella tables; both branches searched; none open | held |
| 152, 192, 286 | task_plan, progress | three new clashes: 25, 53, 54 | the clash check, run on the file | held |
| 154, 155 | task_plan | no document several moves add to; `RUNBOOK.md` in 25, 53, 54, 55 | the Touches lines. `CLAUDE.md` is shared too, and the check passes over it as an index file | held |
| **158** | task_plan | **no single or track item edits a file of move 55** | #418's body; the plan on #717's branch | **false** (finding 1) |
| 240 to 249, 291, 296, 299, 300, 303, 304 | findings, #722, #723 | the umbrella's head, members' titles, the research issue's opening | the issues | held |
| 252 to 259 | findings, #723 | three stale statements | the file's "Owed"; #398, #400, #402, #403 closed; the 2026-11-03 build; 0.84.0's rule is later than the file | held |
| 260 to 272, 355, 357 to 359 | findings, #720, #707, #715, #718, #719 | the hand edits and the lines they left | the six bodies and #502's title | held, all present |
| 275, 276, 288, 289 | findings, progress | what #502 lost is still said there | #502's head and Decisions | held |
| 305 to 326 | #502 | head, waits, the older half of batch 25 | the moves' ticks; #631, #654, #661, PRs #586, #663, #679, #685 merged as stated | held; 306 describes the schemas at filing |
| 327 to 347 | #502 | the flow reload steps, unchanged by this pass | #687, `data-raw/discharge_wet_load.R`, `data-raw/worker_prep.sh`; equal to main's text | held where those say it; the state of each host's table not checkable here |
| 24, 26, 52, 53, 55 to 59, 75 to 77, 85, 87 to 92, 94, 96 to 98, 102, 114, 116, 117, 119 to 124, 131, 163, 167 to 191, 193 to 206, 236 to 239, 277 to 285, 287, 290, 292, 294, 295, 297, 301, 348 to 351 | all | headings, table frames, member lists, steps, process notes | the files and issues | held; what a past run printed (193, 285, 287) is not checkable |

Private text: network addresses, home paths, credential words, machine names and private repository names were searched in the added lines, and the first two in the nine issue bodies; nothing found that the rules do not allow.

## Findings

- **[severity: fragile]** planning/active/task_plan.md:55 — "No single or track item edits a file of move 55" is false. `RUNBOOK.md` is on the Touches lines of batches 75 and 77, and two track items name it: #418 has the box "RUNBOOK §8d section; a line on #377" in its acceptance list, and the plan parked on #717's branch before this pass's read lists `RUNBOOK.md` among its files and edits its §7 if decision 1 is answered (b) or (c). The clash check cannot show either, because it compares moves only. This line of the report is where such an order is stated, with which goes first, so a coordinator reading it would start move 55 beside #717 as sharing nothing. The sections differ (§6b and §6d against §7 and §8d), so no wait is needed: say that #418 and #717 also edit `RUNBOOK.md`, in other sections, and that either order works. No copy of the sentence is in `planning/backlog.md`, the edit script or an issue. It is not one of the sentences changed since round 1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
