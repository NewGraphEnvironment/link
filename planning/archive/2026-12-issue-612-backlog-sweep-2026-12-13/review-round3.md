# Code-check round 3: backlog sweep build (#612)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14 of 14, table rows and evidence blocks skipped): "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". Standalone rules, Security, Spreadsheets and PDFs: headings from the index, none in full (the diff is Markdown planning text, no code).
- code-check-r.md: headings from the index (136), 0 in full (no R in the diff).
- code-check-shell.md: headings from the index (77), 0 in full (no shell in the diff; `backlog_moves.sh` run read-only, not changed).
- code-check-spatial.md: headings from the index (101), 0 in full (no spatial code).

index, diff and changed files read from file

What was checked against the world (read-only): `backlog_moves.sh list`, `free`, `lanes`, `prwaits` on the branch's file (rows parse; `free` names #601; every CLASH with 40 answered by a `waits on`), and `unplaced` fed the live open-issue list; the misc CSV in all four declaring bundles on `origin/main` (42 rows / 14 groups / 26 `POTENTIAL` 16 `BARRIER` / 31-7-2-1-1 subtypes; 26 rows / 11 groups in the other two; ids start at 3, or 1 in the older copy); `.lnk_dams_usa_sql()` and `cabd_additions.csv` (five dam rows); the four `extends: default` bundles; `default`'s four barrier rules; issue close times and PR closing keywords for #516, #553, #590, #604, #605, #609, tags v0.108.2 and v0.109.0; upstream bcfishpass's two open issues; what changed on `origin/main` since 5532336b in files batch 54 names or that mention the misc file; the bodies of #502, #537 and #608; the umbrella body against batch 54 (Why-here and Touches byte-equal, by script).

## The mechanism

Text drafted against a snapshot, then the world moved and only the lines the diff adds were re-read. The snapshot
is the read at 5532336b and the report the owner read; after it, the owner answered (a), PR 614 and PR 613
merged, and PR 613's build filed two new issues. Each round fixed the sentence it was shown, and the enumeration
bounded its set "by construction" to the lines `git diff origin/main -- planning/backlog.md` adds plus the
umbrella body. The mechanism is not bounded that way: a changed fact falsifies unchanged lines whose truth
depended on it, files on `main` that moved under a drafted list, issue bodies outside the repo, and planning
files outside the regions the accepted tradeoffs cover. That is code-check.md "Written data outlives the fix"
("enumerate every artifact quoting it ... issue bodies in every repo you filed into ... An inventory is only
complete relative to a boundary, so name the boundary") and "The probe is broken before the world is" (a
baseline "is only valid against `git merge-base HEAD origin/main`, re-derived when you use it").

Places it reaches, and whether the enumeration covered them:

| place | covered by the enumeration | state |
|---|---|---|
| Verified block, Moves rows 17/25/40, Order row 54, batch 25's new sentence, batch 34's sentence, batch 54's prose, Closed rows | yes (added lines) | hold, bar finding 5 |
| batch 51's Order row and prose (`backlog.md:269`, `:1015`) | no (unchanged lines) | finding 1 |
| #502's body (move 17's umbrella), #608's body | no (outside the repo) | finding 2 |
| open issues filed after the go (#615, #616) | no | finding 3 |
| batch 54's Touches line against `main` after PR 614 | no (only "paths exist" was checked) | finding 4 |
| `task_plan.md` decisions bullets (outside "## The report") | no | finding 6 |
| `findings.md` "What the read measured" (outside "Draft edits") | no | finding 7 |
| `progress.md` | no | finding 8 |
| `task_plan.md` "## The report", `findings.md` Draft edits and Lanes, `review-plan.md` | accepted tradeoffs / historical records | not reported |
| umbrella body | yes (synced by script) | carries findings 4 and 5 |

## Findings

- **[severity: bug]** `planning/backlog.md:269` (Order row 51, "so before move 17's provincial runs where it can") and `:1015` (batch 51's prose, "and lands before move 17's provincial runs where it can") — under the owner's answer (a), move 17 waits on move 40, which waits on move 38, so move 38 lands before move 17 necessarily. Batch 25 (`:630`) now says exactly that ("lands before it too: move 40 waits on moves 37 and 38, so the runs wait on them through it"), and the previous pass's provincial-run rationale ("a wait on it would hold the runs on moves 29 and 37 as well") is what was dropped from batch 25 in round 1. Batch 51's "where it can" is the old ordering, left in unchanged lines the enumeration's diff-bounded set could not see; a `/planning-init #608` session reads batch 51, not batch 25. Fix: "lands before move 17's provincial runs, which wait on it through move 40 (#612)".
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: bug]** issue #502's body (move 17's umbrella, public; last paragraph) says "Move 38 (#608, `default`'s range rule) lands before this move where it can, and is not a wait (owner, 2026-12-12)", and lists the move's added waits pass by pass up to move 39 (#606's pass). This pass's decision (a) makes move 17 wait on move 40 and, through it, on moves 37 and 38, so the body now states the opposite of the file. Every earlier pass that added a wait to move 17 appended it to #502's body; `task_plan.md`'s Phase 3 has no step to edit #502 (nor #608's body, whose opening and line 21 carry the same "where it can"). Fix: add a Phase 3 box to append "The 2026-12-13 pass (#612) adds move 40 (#611's misc crossings; owner, #612), and through it moves 37 and 38" and drop "and is not a wait"; and reword #608's "where it can".
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** `planning/backlog.md:126-143` (Verified block) and `task_plan.md` Phase 2 box 1 (`:133-134`, ticked) — two open issues were filed at 2026-12-14T02:38Z, after the go and after the build's re-list, a minute before the write commit (5022d07e, 02:39Z): #615 (`lnk_presence()$is_present()` and upper-case codes) and #616 (KOTL's `default` build five times slower with kokanee), both follow-ups of move 29's build (#553). `gh issue list --state open --json number -q '.[].number' | backlog_moves.sh unplaced planning/backlog.md` prints `#616` and `#615`. The Verified block records the post-go closures (#516 ... #609) but not the post-go openings, nothing in the branch names them as `GO-NEW`, and the enumeration's "each was read against the merged state" missed them. As written, the file this PR merges is "not finished" by its own rule (the paragraph above the Moves table). Fix: name #615 and #616 as `GO-NEW` in the Verified block's provenance clause ("#615 and #616 filed after the build's re-list, left for the next pass"), and in step 8's report and the PR body.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `planning/backlog.md:1054` (batch 54's Touches) and the identical umbrella body — the list has `R/lnk_pipeline_load.R` and `man/lnk_pipeline_load.Rd` but not `tests/testthat/test-lnk_pipeline_load.R`. Since PR 614 (merged after the read at 5532336b), that test's "lnk_pipeline_load writes no crossings table and updates none (#604)" stubs `user_crossings_misc` and pins `written` to exactly `c("crossing_fixes", "pscis_fixes")`; option 1's "its rows staged again where the union can read them", if done in the load (the file the Touches names), breaks that pin. The list was drafted at 5532336b; round 1 and 2 checked that every path exists on `origin/main`, not that the files moved on `main` since the read were re-derived. `git diff 5532336b origin/main -G'crossings_misc' --name-only` lists the test. Fix: add `tests/testthat/test-lnk_pipeline_load.R` to the Touches line in the file and the body (no new lane clash: no open move names it).
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `planning/backlog.md:1072-1073` (batch 54) and the identical umbrella body — "It waits on moves 37 and 38 (the `default` family's `config.yaml` files and `RUNBOOK.md`)". Move 37 shares no `config.yaml` with batch 54 (its Touches: `default_minimal/config.yaml` and a new `default_minimal_wet/config.yaml`, neither in batch 54's list); `lanes` and `findings.md` "Lanes" give its clash as `inst/extdata/vocabulary.csv`, `tests/testthat/test-lnk_vocabulary.R` and `RUNBOOK.md`. The parenthetical was written for "moves 29, 37 and 38"; round 2's fix moved 29 out of the list and kept the reason, so the public body now misstates why move 40 waits on move 37. Fix: "It waits on moves 37 (`vocabulary.csv` and its test, `RUNBOOK.md`) and 38 (the `default` family's `config.yaml` files, `RUNBOOK.md`)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/task_plan.md:24` ("Move 40 waits on moves 29, 37, 38 and 39, the four open moves it clashes with") and `:28` ("No open move fits #611: move 39 is the move it came from, ... and moves 29, 37 and 38 change presence, a bundle and a range rule") — both sit in "## Decided at the gate", outside "## The report" that the accepted tradeoff and the supersede note cover, and both call moves 29 and 39 open. Round 2 named this sentence at `:24` (now `:28`); its fix landed in `backlog.md` and the umbrella body, not here, and the decisions' last bullet (`:39-43`) says both merged. The same section's `:23` bullet ("the one ordering ... was put to the owner and is answered below") is reconciled; these two are not. Fix: "the four moves it clashed with at the read (29 and 39 merged since)" and the same tense change at `:28`.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** `planning/active/findings.md:33-35` ("Move 39 (#609) is parked on its branch (... baseline commit only, no PR), so that sentence reads move 39's planned change") and `:45-46` ("#611 was opened after the park commit and is that issue, so move 39 must not file it again") — the same section's `:47` says move 39 carried `in-flight` at the read, the Verified block says "move 39 in its build at the read, which filed #611", and `task_plan.md`'s last decision says "Move 39 filed #611 itself during its build". So "must not file it again" names as a risk the act that had already happened, and "parked" contradicts `:47`. findings.md's only supersede note sits above "## Draft edits", not this section. Fix: one line under the section heading saying move 39 was in its build at the read and filed #611 itself (as the Verified block now says), or reword the two bullets.
  - **Rule:** none

- **[severity: fragile]** `planning/active/progress.md:3-10` — the only entry is the park session, ending "Next: parked 2026-12-13; paste the block under ### Resume into a fresh session". The build (resume, the merge of `origin/main`, Phases 1 and 2 ticked in `task_plan.md`, rounds 1 and 2, the enumeration; commits 5022d07e, e7827658, ed34474a, f88abd29) has no entry, so the Reboot test's "What have I done?" answers with the park and points the next session at a resume that has already run.
  - **Rule:** none

Checked and holding: the misc CSV counts and the id collision (3 to 5 in the 42-row copy; the 26-row copies also hold id 1, which batch 54 does not claim about them); the eight bundles; the four rule scopes; the closure rows (PR closing keywords, UTC close dates, versions); the two upstream issues; Moves rows parse (7 cells); no cycle among 17, 25, 29, 37, 38, 39, 40; no host, port, private repository or upstream `owner/repo#N` in the added text or the body.
