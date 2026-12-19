## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), with closest attention to "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness" and "Restore the bug and prove the guard fires". No heading under `## Rules that stand alone` or `## Security` names a shape this diff uses (it is Markdown only); not read.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (no R, shell, SQL or spatial code is added); 0 headings read, all not read.

## Clean

No issues found.

What was checked this round, beyond round 1:

- **Umbrella bodies on GitHub against the file.** #644's and #645's `**Why here:**` paragraphs are word for word batch 60's and 61's paragraphs (whitespace-normalised compare), and their `**Touches:**` lines are identical. Each body equals the draft in `task_plan.md` but for a trailing newline. The member tables' titles match #636, #616 and #635 on GitHub. Both umbrellas are open; no private reference in either.
- **#502's edited body** names the 2026-12-18 pass (#640), move 45 (#644) and why the `default` runs wait on it, consistent with the Moves row (`waits on` ends `40, 45`) and batch 25's added sentence.
- **Closed and transferred.** #626, #637 and PR #642 all closed 2026-12-18T18:38Z; the merge commit is in tag v0.112.3; the park commit (`192d87d2`, 09:44 -07:00) precedes it, so "after this pass's report and before its go" holds. Batch 57's checkbox and move 43's row are already ticked to PR #642.
- **Numbers across the file.** BABL under `default` 5.7 to 5.9 min at fresh v0.60.1 (`run_serial.log`: 5.8, 5.9, 5.8, 5.7) and 6.9 for `default_before` (`stream_babl.log`), so the `**Verified:**` block's "5.7 to 5.9 on v0.60.1" and batch 60's "5.7 to 6.9 before kokanee returned" are both true and do not contradict. BABL under `bcfishpass` 73.2, 71.1, 70.2. KOTL 24.7 against 4.8 (`kokanee_return_516/README.md`), so "about five times" and the Done-when's KOTL 4.8 hold. 13 groups lost on 2026-12-16 with KOTL and BABL among them, so "the other 11" is right. The 618-skip tally sums. `default`'s KO `spawn_connected_lake_adjacent` blank and SK `no`; `bcfishpass`'s SK `yes`.
- **"no test reads them"**: no test reads `dictionary_parameters_fresh.csv`'s `R/frs_habitat.R` line references (the line-reference test covers five other dictionaries, `presence_groups` among them, which batch 61's Done-when uses).
- **Internal consistency.** The speed track line now marks #616 "(placed in batch 60, move 45)" and keeps "next #418"; the older `**Verified:**` blocks that mention #616 are dated history. Move 17's waits appear in the row, batch 25 and #502 alike.
- **Parser.** `list`, `next`, `free` read moves 45 and 46 as open, lanes Q and R, models opus and sonnet; `lanes` on the file prints only `CLASH 17 45` (ordered) and `CLASH 44 45` (UNORDERED), as `progress.md` records; `tick` of #644 and #645 on a scratch copy ticks each row and its batch line cleanly. Order and Moves rows have the table's column count.
- **Public scan.** The only home-relative path added is the resume block in `progress.md`, whose form 69 archived plans on `main` already carry.

Noted, not a finding: `origin/main` moved after the go (PR #643, move 42, closed #627 and #623); `planning/backlog.md` is unchanged on `main` by it, so the branch takes it with a clean merge, and the move-42 tick lands as its own commit.

index, diff and changed files read from file
