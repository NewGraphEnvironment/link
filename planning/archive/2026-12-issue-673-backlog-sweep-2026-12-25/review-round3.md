## Checklist read

- `code-check-python.md`: in full.
- `code-check-shell.md`: "`gh` CLI", "A list read page by page repeats an item when the list grows between pages"; the other headings not read, the diff holding no shell of its own beyond the pasted resume block.
- `code-check-r.md`: none; the diff holds no R.
- `code-check-spatial.md`: none; the diff holds no spatial code.
- `code-check.md`: the prose of all 14 headings under Mechanisms, "A preview flag is only safe if it previews", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it"; the rest not read.

index, diff and changed files read from file

## Clean

No issues found.

## The mechanism, and every place it reaches

Round 1's defect was a sentence resting on something it did not say: a default, a state at a moment, or a second copy. Each such place in what the diff writes, checked now at df645ffb.

**A default not stated**

- The presence-check run: the script takes six arguments. `--out` and `--evidence` are given. `--config`, `--n-min` and `--year-min` are left at `default`, 1 and 1950, the rule in force, and the database is the local one, named in the batch's needs. Its only write outside `--out` is the tracker, which `--seed-tracker` asks for.
- The hand run of the sync: a manual trigger with no inputs, one job, and "from the default branch" is said.

**True when drafted, may not be now**

- #672 merged and #671 closed on 2026-12-25, tag v0.115.3: the new clause, the new line under `## Closed and transferred` and the new progress entries all hold. No live line still calls PR #672 open; the drafted report and append do, and `progress.md` says so.
- The #671 line against `verify_extra.sql` at HEAD: one identity (version id, else md5) per table outside the Freshwater Atlas, the estimate asserted only where some row has neither, and the failing table named with its values per host. It agrees with the release note.
- `origin/main` since the park changed five files, none of them named by batch 67 or 68, so both batches' premises stand: no timeout on the sync, coho unmarked for NAZR in the copy, the overlay and the tracker, `acc-v10` live, 2,840 and 2,997 words by the research check, one file flagged.
- Outside waits: crate#66, fwapg#36, knowledge#301, #506, #520 and the open pull request with the coho rule (#523) are open; knowledge#220 closed on 2026-11-29; fresh's latest is v0.64.1 and link pins v0.62.0. Batch 67 covers both states of that pull request.
- Open issues now: the 25 of the frozen set less #671, plus #674. No other pull request is open in link.
- The sync's last ten runs: 2.4 to 4.8 minutes.

**One fact in two places**

- #674's body equals the plan's text word for word. Its flags, bundles and done-when agree with batches 67 and 68.
- Every block of the append is in `planning/backlog.md` as drafted except the two the merge of PR #672 changed: the clause in the `**Verified:**` paragraph, and the `## Singles` line, now under closed.
- Move 51 before move 17: the Moves row, the `waits on` cell, both `## Order` rows, batch 25, #502 and #540 agree. #510's pin matches `DESCRIPTION`. The tracks line on #540 matches its body.
- Seven bundles in the `default` family, from each `extends:`.

**The parser, on the merged file:** `next` and `free` give #674, `lanes` gives only the ordered 17 and 51 clash, `members` reads batches 23, 25, 34, 67 and 68, and a tick on a copy closes the row and both sections.

**Private text:** searched the added lines for home paths, network addresses, ports, host names and credentials; nothing found.

Not run, as instructed: the test suite, any R script of the repo, anything that reads a database.
