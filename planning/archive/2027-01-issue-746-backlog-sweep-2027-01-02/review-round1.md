# Review round 1: backlog sweep 2027-01-02 (#746)

Read at 32f52f84 (`origin/main` b9bcb58b, nothing newer on it at the read), 2027-01-02, by reading alone. No database query and no model run.

## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of all 14 H3s under "Mechanisms", without the table rows and the evidence blocks, and with long lines cut at 1,200 characters; "Documentation Staleness"; "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it". The other 23 of 39 headings not read past the index
- code-check-shell.md: "`gh` CLI", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`" (for the commands in `progress.md`'s resume block). The other 78 of 81 not read past the index
- code-check-r.md: none of its 145 headings read past the index; the diff holds no R
- code-check-spatial.md: none of its 103 headings read past the index; the diff holds no spatial code

Of the index, every heading line was read from file, and the first sentences from the copy in the project instructions. The prepared diff is byte-identical to the worktree's own `git diff`, which was read. The plan files were read whole, except `backlog_edits.py` (lines 1 to 60 and 108 to 151; the rest is the parked wording); `planning/backlog.md` was read at every added line and around it, not whole.

index, diff and changed files read from file, as far as the paragraph above says

## 1. Sentences added to planning/backlog.md

| # | claim | source | verdict |
|---|---|---|---|
| V1 | 26 open issues at the read, six placed nowhere | the open list on GitHub (29 now, less #747 to #749) | held |
| V2 | link pins fresh v0.68.1; latest release v0.69.0; link 0.130.0 at b9bcb58b | `DESCRIPTION` 33, 45; fresh's releases | held |
| V3 | nothing compares a reduced table with its source | `R/lnk_pipeline_prepare.R` 860, the one call; the tests that name the function | held |
| V4 | the dictionary's text is as #741 quotes it | `dictionary_parameters_fresh.csv` row 10 | held |
| V5 | `RUNBOOK.md` asks for new `cut` tokens when the function changes | `RUNBOOK.md` 1262 to 1273 | held |
| V6 | a parent build reads the minimal network's log rows alone | `R/lnk_gradient_parent.R`, `.lnk_streams_parent_builds()`, `_state()`, `_judge()`, `_apply()` | held |
| V7 | the driver refuses cloud machines on an earlier load | `data-raw/study_area_run.sh` 1393 to 1410 | held |
| V8 | #744 and #743 lacked these before the pass | edit history not read | cannot tell |
| V9 | both bodies now say them | live bodies | held |
| V10 | two faults in fresh, and one on the walk that stalls, all open | fresh#439, #440, #444 | held |
| V11 | two issues in the knowledge repository wait for the new builds | search on two of the phrases: two open issues; bodies not read | held on the count |
| V12 | the three outside waits are still open | crate#66 and fwapg#36 open; move 25's map not checked | held for two, cannot tell for the third |
| V13 | move 17 claimed with its run going; #745 claimed on its own branch | #502's body, #745's claim comment, both branches on origin | held |
| V14 | the research check flags two files | the check run again: the same two, on sections and on age | held |
| V15 | two umbrellas filed, for moves 57 and 58 | #747, #748 | held |
| M1 | row 57: batches 81 and 82, 3 issues, waits on 17 | sections, members | held |
| M2 | row 58: batch 83, 1 issue, waits on 17 | section | held |
| O1 | Order 81: 2 issues, one pin; the dictionary stops being true at it | #744, #741 | held |
| O2 | Order 82: after the pin; one gate serves both | #740; `pretest_inputs.csv` rows for the prepare step and for fresh's function | held |
| O3 | Order 83: the driver and the cloud prep, which the other two leave alone | the three Touches lines | held |
| 81.0 | cuts come back in 19 groups | #744's table, 19 codes counted; fresh's NEWS at v0.69.0 | held |
| 81.1 | move 17's builds are on v0.68.1; its branch takes `main` before its next run that rents machines | that branch's plan, the "Was held, now lifted" paragraph | held |
| 81.2a | three live `cut` tokens, each with a successor on the same spec | `vocabulary.csv`, every row with an empty `retired` | held |
| 81.2b | `grad-parent-2` names `cut-min-2`, so it gets a successor | same | held. The successor's own spec has to name the new cut token, which neither text says; the same spec would be refused loudly |
| 81.2c | `next` in both columns, a minor bump | `CLAUDE.md`, the vocabulary rule | held |
| 81.2d | stored builds stand; a group built again under a parent bundle is refused until both networks carry the new tokens | `.lnk_gradient_parent_judge()`, the `want` list; the export records tokens and does not match them | held |
| 81.2e | `barriers_seed.R` refuses rows from an older build | lines 158 to 168 | held |
| 81.3 | two open faults, about 52 and 33 km | fresh#439 (52.4), fresh#440 (32.7 and 33.4) | held |
| 81.4 | the rebuild is an issue of its own, owed in the 19 groups; the owner's decision of 2027-01-01 | #744's last box; #502, "2027-01-01, later" | held |
| 81.5 | CLRH, FINL, LNTH, NASC, TAHR not built on the fix; later runs load the source data again | #744; `study_area_run.sh` 1393 to 1410 | held |
| 81.6 | two dictionary rows, true up to fresh 0.68.2 | fresh's `R/frs_cluster.R` between the tags; its NEWS for 0.68.3 | held |
| 81.7 | the configs' README is generated from the dictionary | `inst/extdata/configs/README.md`, "From `dictionary_parameters_fresh.csv`" | held |
| 81.8 | eleven rows name lines of `R/frs_habitat.R` that no longer hold what they cite | rows 2 and 6 to 15 resolved at v0.68.1 and v0.69.0 | held as worded, but it leaves out rows whose lines in two other fresh files are stale too: finding 1 |
| 81.9 | closes on #744's boxes but the rebuild, and both of #741's | #744 (six boxes), #741 (two) | held |
| 82.0 | every barrier is in the reduced table, or has a kept one at or below it | #740, first box | held |
| 82.1 | on fresh 0.68.1 the check stops the groups that lost a cut | #740, "Order"; #744, "Order" | held |
| 82.2 | the place in the loop, both tables standing | `R/lnk_pipeline_prepare.R` 800 to 862 | held |
| 82.3 | the rule on one line and between two; fresh wants both answers on one line | #740; fresh's `.frs_barriers_reduce()` at v0.69.0 | held |
| 82.4 | the step's tests run on a stand-in connection that returns no rows | `test-lnk_pipeline_prepare.R` 293 to 325 | held in effect: the connection is a string and the statement helper is replaced, so a query would stop, not return nothing |
| 82.5 | the prepare file and the pin void the gate's record; the release's fill voids it again | `pretest_inputs.csv`; `RUNBOOK.md` 3385 to 3398 | held |
| 82.6 | timed on the largest groups | #740, fourth box | held |
| 82.7 | #740 has five boxes | counted | held |
| 83.0 | send each cloud machine the rows a parent build reads | #743 | held |
| 83.1 | after move 17 and #745; the same driver files | #743, "Order"; #745's plan on its branch | held |
| 83.2 | closed where the copy takes most of the hours it saves | #743, last line of "Proposed" | held |
| 83.3a | one `streams` table of about 9 GB, not two | #743; the size not measured here | held by its text |
| 83.3b | a run on exact lists sends no barrier rows; the recompute settles access | `study_area_run.sh` 53 to 63 | held |
| 83.4a | a cloud machine's prep loads that day's data; the driver refuses otherwise | the prep script's header, step 5; `study_area_run.sh` 1393 to 1410 | held |
| 83.4b | today the check compares machines with each other | `compare_inputs()`, `study_area_run.sh` 1622 to 1663 | held |
| 83.4c | `RUNBOOK.md` §8d says to build such a chain without cloud machines | `RUNBOOK.md` 3585 to 3594 | held |
| 83.5 | a parent bundle takes its minimal network's schema from that bundle | `.lnk_gradient_parent()`; `LNK_SCHEMA` sets the run's own schema alone, `wsg_run_one.R` | held |
| 83.6 | `R/lnk_gradient_parent.R` does not change | #743, fourth box | held |
| 83.7 | the driver and the consolidate script void the record; parent pairs are judged the same way | `PRETEST_LINK_PATHS`; both mapped `unexercised`; `streams_parent_code_why()` | held |
| 83.G | (a) one machine for a day, about 6 dollars at 0.25 an hour; (b) no machine, the proof an issue of its own | #502's comment of 2027-01-01 06:44 UTC; 24 x 0.25 | held |
| 83.D | the closing sentence, under (a), (b) and the early close | #743's six boxes | held |
| S1 | #203: its one live join was mended by PR #742; batch 81 files the next rebuild's issue | that PR's files and #203's last section; batch 81 (4) | held |
| S2 | #745: parked on its branch, its own pull request closes it, move 17's later runs wait for it | the branch (one commit, plan files alone); #502, "Answered by the owner, 2027-01-02" | held |

## 2. Touches lines

Every path not marked "a new" exists, and no path marked "a new" exists yet.

| batch | verdict |
|---|---|
| 81 | Complete by a search for the four tokens and for the pin's version outside `NEWS.md`, the logs and `planning/`. Two further files name a token and need no edit: `data-raw/streams_parent.R` and `tests/testthat/test-streams_parent_build.R` take any numbered successor. `NEWS.md` is on one Touches line in the whole file, so its absence is the file's habit |
| 82 | Complete: the two test files are the only ones that reach the step |
| 83 | One file missing, `research/minimal_network.md`: finding 2. Cannot tell for `R/lnk_artifact.R` (`.lnk_inputs_agree()`, which move 15 also edits), `tests/testthat/test-lnk_artifact.R` and `data-raw/host_inputs.R`: point (4)'s comparison with `log_input` could go there or stay inside the driver |

The lane check prints four clashes among the moves the pass adds (15 and 58, 25 and 57, 25 and 58, 57 and 58) and no `UNKNOWN`. On a copy, `tick` takes both new moves and their batches. `umbrellacheck` prints no difference for either move.

## 3. Live state on GitHub

| issue | against the file |
|---|---|
| #740 | agrees with batch 82, order included |
| #741 | agrees with batch 81 |
| #743 | agrees with batch 83: log rows alone, the driver's exception, the group built new, the order |
| #744 | agrees with batch 81: tokens, the rebuild as an issue of its own, the owner first on the two open faults. It reads as if `grad-parent-2`'s successor kept its spec (81.2b) |
| #745 | agrees with its single |
| #747 | batch 81's and 82's text is the file's, compared by script |
| #748 | batch 83's text is the file's, compared by script |
| #749 | as `findings.md` drafts it; unplaced on purpose |
| #203 | agrees; its body carries the same condition for the next read |

No two of them contradict each other.

## 4. Ticked boxes in task_plan.md

| box | verdict |
|---|---|
| step 0 again, the frozen set | the set is in `findings.md` with 26 numbers; the scratch copy in the git dir was not read |
| step 5, the draft and the coverage check | held: on the numbers tried (the six, #735, #687, #203 and the three filed), the script prints #749 and #746 alone, both expected |
| step 6, the umbrella and research bodies, the scan | the bodies match; the scan's own output is not in the plan files |
| step 7, file them, run the checks | held: #747, #748, #749 filed, the numbers written, `tick` and `lanes` read as said |
| the hand edits to #744 and #743, then the umbrella block | held: each edit `findings.md` lists is in the live body, and both umbrellas were updated after them |
| step 8, on this branch | held: 32f52f84 is on this branch and not on `main` |

The open boxes are rightly open.

## 5. Private text

Kinds searched, over the added lines of the whole diff and the bodies of #740, #741, #743, #744, #747, #748 and #749: home paths, host names, network addresses, credentials and tokens, cloud machine names, and the names of every private repository the account can read. Nothing found but one bare name that may be named in prose.

## Findings

- **[severity: fragile]** planning/backlog.md, batch 81, the #741 paragraph (and #747, generated from it); planning/active/task_plan.md, "What the issues leave out" — The batch sends the next session to read eleven dictionary rows again at the new tag, and thirteen cite lines of fresh that no longer hold what they cite. The eleven are the rows that name `R/frs_habitat.R`. Row 3 (`access_gradient_max`, `R/frs_habitat_classify.R:169`) and row 4 (`spawn_gradient_min`, `R/frs_habitat_classify.R:171` and `R/frs_habitat_predicates.R:87`) land on help-text comments at both v0.68.1 and v0.69.0, and so does row 2's second reference (`R/frs_habitat_classify.R:165`). The code that reads those columns is at `frs_habitat_classify.R` 253 to 261 and `frs_habitat_predicates.R` 250 and 260. The backlog's sentence is true as worded, but its instruction leaves rows 3 and 4 wrong in the dictionary and its generated README. `task_plan.md` says "Eleven rows ... point at lines of fresh's code", which is false. In the same column, rows 16 to 20 and row 2's third reference cite lines 140 to 156 of link's `R/lnk_barrier_overrides.R`, which do not hold those reads either (they are at 166 to 235). Say thirteen and name the three fresh files, or tell the session to resolve every reference in the column.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md, batch 83, the **Touches** line (and #748) — `research/minimal_network.md` is missing. Its line 119 says `default_parent` "runs only on the dispatcher, where `fresh_default` and `streams_parent` live", which is the fact this batch changes. The line lists the two other places that say so (`RUNBOOK.md` and `inst/extdata/configs/default_parent/README.md`), so a session working from it updates two of three and leaves a research file telling the next planner that cloud machines cannot be used. Move 17 edits that file first and may rewrite the line, and move 58 waits on it, so the order is safe; the path is what is missing.
  - **Rule:** code-check.md "Documentation Staleness"
