# Code check, round 4 (the closing round): #662's backlog sweep

Reviewed at 0499a440 against origin/main 750690a8. The unit is what round 3's fixes changed, and #664's body.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: "Documentation Staleness" and "One fact derived twice", both in full; no other heading read, by this round's narrower scope.
- `code-check-shell.md`, `code-check-r.md`, `code-check-spatial.md`: none read, by the same scope.
- The index was read in part. The diff file equals `git diff origin/main...HEAD` byte for byte; of it, the last commit was read in full. Of the changed files, batches 64 to 66, the end of the Order table, the Singles and the last phase of `progress.md` were read.

index, diff and changed files read from file

## Clean

No issues found.

## Enumeration

The set has 18 members: round 3's 4 rows marked wrong or not covered (1 to 4), its 5 other entries on text the commit or #664's edit touched (5 to 9), 5 rows for the sentences the commit adds to `planning/backlog.md` and `planning/active/progress.md` that those do not already cover (10 to 14), and 4 for the file against #664 (15 to 18). All 18 hold.

| # | member | source read | verdict |
|---|---|---|---|
| 1 | round 3 row 25: Order row 66's size | the cell now names the research file, `RUNBOOK.md` and `CLAUDE.md`, as batch 66's Touches and Done when do. `RUNBOOK.md` carries only (b) of the four; the batch says so | holds |
| 2 | round 3 row 47: the same words in #664's "Why here" | #664's body today: the same three places, "No code moves" | holds |
| 3 | round 3 row 40: where `CLAUDE.md` states (a) to (d) | the list is gone; the sentence is a rule with an instruction to search | holds |
| 4 | round 3 row 59: `CLAUDE.md:1209` | "rests on" covers it. Counted again from `default`'s presence table with its overlay: 14 groups hold bull trout, grayling, kokanee and rainbow trout, the same 14 | holds |
| 5 | round 3 row 26: "no code moves, so it and batch 65 share one plan" | batch 66's Touches: documents only | holds |
| 6 | round 3 row 41: `research/README.md`'s row, the gate | the row names the subject and none of (a) to (d) | holds |
| 7 | round 3 row 42: batch 66's Done when | widened to "states or rests on it", which now matches the sentence before it | holds |
| 8 | round 3 rows 48 and 49: #664's Touches, gate and Done when | row 17 and row 18 below | holds |
| 9 | round 3 rows 50 to 58: the places the batch covered before | `research/access_columns.md:46`, `:50-52`, `:74-76` and its last section; `RUNBOOK.md:554-555`; `CLAUDE.md:665`, `:974`, `:977`, `:979`. Each still falls under the rule | holds |
| 10 | "In `CLAUDE.md`, every present-tense statement that repeats or rests on (a) to (d)" | a fresh search of the tracked files, outside `planning/` and `data-raw/logs/`, for the settled wording, the fresh issue and tolerance, record thresholds of 5, and the groups holding kokanee: no undated stale statement outside the three files | holds |
| 11 | "Done when: … every one of the three files" | the three are the research file, `RUNBOOK.md` and `CLAUDE.md`, as #664 names them; the fourth path in Touches, `research/README.md`, has its own condition | holds |
| 12 | `progress.md`: "an enumeration of 65 members, two findings, fixed" | `review-round3.md`: 65 members, two findings; both fixes are rows 1 to 4 | holds |
| 13 | `progress.md`: "each fix had kept a hand-written list … found it short" | rounds 2 and 3's findings | holds |
| 14 | `progress.md`: "the rule and no list; the two 'why here' lines are resized. Round 4 checks those changes alone" | rows 1 to 3; this round's scope | holds |
| 15 | file and issue: why here | Order row 66 and #664 | agree |
| 16 | file and issue: Touches | the same four paths in the same order | agree |
| 17 | file and issue: gate | "none; the file says what the code does", "nothing to decide: the file says what the code does" | agree |
| 18 | file and issue: Done when | both: each of the four, in the three files, wherever it is stated or rested on, and the research check reads `OK` (it flags age today) | agree |

## Also checked

- **The facts under (b) to (d).** The fresh issue is closed as not planned; `default`'s `parameters_fresh.csv` holds 2 for grayling and kokanee; the overlay marks kokanee present in 129 groups, CARP not among them.
- **Parser.** `list`, `next`, `lanes` and `free` all exit 0. `list` reads move 50 as open with batches 65 and 66, with no warning; `next` gives #656; `free` gives #656, #657 and #664; `lanes` prints the same four `UNORDERED` clashes (17 with 50 on `CLAUDE.md`; 48, 49 and 50 on `RUNBOOK.md`). The checkout was unchanged after them.
- **Private text.** The commit's added lines and #664's body were searched for home paths, addresses, remote-login commands, account names, credentials, ports, machine names and private repository names: none found.
