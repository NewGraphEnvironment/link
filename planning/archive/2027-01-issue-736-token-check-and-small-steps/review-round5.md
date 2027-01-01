## Checklist read

- `code-check-shell.md`: 11 of 81 headings read, 70 not (by heading alone). Read: Two bash 3.2 traps under `set -u`; BSD vs GNU sed/grep portability; A `pgrep -f` waiter; `timeout` is GNU coreutils; macOS `/usr/bin/awk` aborts when a regex meets a byte slice; macOS `sed` dies on an invalid byte; An apostrophe in a comment inside a single-quoted program; awk `==` compares version strings as numbers; awk reads escapes in a `-v` value; A sed/awk range can run to EOF; `a && b || c`. The `pgrep` one was cut at 500 characters a line.
- `code-check.md`: the prose of all 14 H3 under Mechanisms, table rows skipped, lines cut at 700 to 900 characters. Of the others, 4 read: Do not edit files a long test run is reading; Documentation Staleness; An ordered dispatch; An assertion that matches an interpolated value.
- `code-check-python.md`, `code-check-r.md`, `code-check-spatial.md`: no section opened. The `index` file was read in part (its first 2 KB here; the same index lines are in the project's `CLAUDE.md`), and of `diff` only this round's part, taken from git.

index, diff and changed files read from file

## Enumeration

Population: `git diff a0fc3b78..HEAD`, without `review-round4.md`, at `f443a9fa`. "Run" means run here, with OpenTofu 1.11.7 offline and made-up values.

| # | where | added or changed | verdict | evidence |
|---|---|---|---|---|
| 1 | NEWS:6 | the check stops where the last file that may set the token does so in a form it cannot read | HOLDS | `hosts_tofu_token()`: `val` is empty only where the last file not `NONE` is a doubt, and that returns 1. Run: an unreadable form in the earlier file passes, in the later one it is refused |
| 2 | hosts.sh, comment | "assignments read before any doubt; a later one may be in a comment or a heredoc" | HOLDS | `why` is never cleared, so `sure` stays at its value from the line before the first doubt |
| 3 | hosts.sh, condition | `if (why == "") sure = n`, after the line's own tests and its brackets | HOLDS | a doubt on the same line as an assignment leaves that line out of `sure`: run with a block comment and with a template on the line |
| 4 | hosts.sh, condition | `sure > 1` gives DUP, before the doubt | HOLDS | 192 of 192 in the author's pairs and 810 of 810 in mine: OpenTofu stops on each |
| 5 | hosts.sh, condition | the doubt is judged next, then `bad`, `OK`, `NONE` | HOLDS | no token other than OpenTofu's in either set, below. Same output from macOS awk and Homebrew's awk on all 11,090 files |
| 6 | hosts.sh, message | "the last file that may set it" | HOLDS | `last` is the last file whose scan is not `NONE`; true as well where the token is only in a comment |
| 7 | findings, round 4 | 58 things, 54 hold, five findings | HOLDS | `review-round4.md`: 58 rows, 54 and 4, five findings |
| 8 | findings, round 4 | "three of them about round 3's own fixes" | **WRONG** | finding 2: four |
| 9 | findings, round 4 | judging the doubt first let two live assignments in an earlier file pass where OpenTofu stops | HOLDS | run: `a0fc3b78`'s file fails the new test, with the later file's token given |
| 10 | findings, round 4 | the count is now of the lines read before any doubt | HOLDS | rows 2 to 4 |
| 11 | findings, round 4 | every ordered choice of one to three of 13 kinds, in the earlier and the later file, 3,770 pairs | HOLDS | 13 + 156 + 1,716 = 1,885, twice; `gen.py` has 13 kinds and writes 3,770 |
| 12 | findings, round 4 | each read by the check and by OpenTofu 1.11.7 offline, made-up values | HOLDS | `tofu version`; all 3,770 run again on the shipped file: the same 3,770 lines |
| 13 | findings, round 4 | a token given: the same one (1,040) or the files refused (873) | HOLDS | `judge.py` on `out.txt` |
| 14 | findings, round 4 | "more than once" 192 times, OpenTofu stops on each | HOLDS | the same |
| 15 | findings, round 4 | 737 refused that OpenTofu reads, all for a comment, a heredoc or a template | HOLDS | 373 + 126 + 238. The 187 where OpenTofu has an empty token are apart from these, and the text does not name them |
| 16 | findings, round 4 | no pair gives a token other than OpenTofu's | HOLDS | the same; below, whether the comparison could hide one |
| 17 | findings, round 4 | the cut-off test passed whoever ended the job; it now also asks that the job did not end by itself | HOLDS | as a statement of what was added; how far it reaches is row 20 |
| 18 | findings, round 4 | three sentences were narrowed | HOLDS | NEWS, the message, the table row (this one corrected rather than narrowed) |
| 19 | km:31 | `7ddccb74`, scored at `3eda2d94`, both 0.105.0, 2026-12-04 | HOLDS | `variant_timing.csv`: base model and recompute of BULK and PARS at `7ddccb74`, and only classifying at `3eda2d94`; `stamp_score.txt`; both `DESCRIPTION` files |
| 20 | parity test | `expect_false("job end" %in% r$calls)` | HOLDS for the shipped script; **WRONG** for one kind of changed script | finding 1 |
| 21 | parity test, comment | "left alone, the job ends by itself after the cut-off, and the call waits for it" | HOLDS for the shipped script | run: with a cut-off that ends the script alone the call takes 16 s and the line is there. The wait is for the job's parent shell, not the job: finding 1 |
| 22 | hosts test, comment | two in an earlier file stop tofu whatever a later one says, or a comment after them | HOLDS | run on OpenTofu (`live+liveb+note first`) |
| 23 | hosts test | the new case: two assignments, then a comment, in the earlier file | HOLDS | passes; fails on `a0fc3b78`'s file |

Total: 23 rows. 21 HOLDS, 2 WRONG (rows 8 and 20, the second for one kind of script).

### The comparison itself

- **Can it read a wrong answer as a right one?** Only through "OpenTofu stops": any non-zero exit counts as a stop, so a run that failed for its own reasons would pass as one. Checked against a model of the 13 kinds written apart from both (a stray or an open bracket, or two assignments, stops; else the last live value): it agrees with OpenTofu's column on all 3,770, so none of the 1,806 stops is an accident. A warning printed before the value would be counted as a wrong token, not as a right one. There is none, since each folder declares the other names.
- **The counts** in `findings.md` are those of `judge.py` on `out.txt`.
- **The kinds it left out:** 2,130 more folders from 60 kinds, alone or beside another live line (plain, CRLF or tabs), in the earlier, the later or the only file, each with and without a final newline. Among them: comments on the assignment's line, CRLF, tabs, a lone carriage return, form feed, NUL and bytes that are not UTF-8, comment marks inside strings and strings inside comments, two assignments on one line, a doubt on an assignment's line. Result: 605 the same token, 195 a token where OpenTofu stops, 810 "more than once" and OpenTofu stops on each, 520 refused. No other token, and no false "more than once".
- Of those 195, 16 have the token in the last or only file: a byte order mark after the first line, or a last line that ends in a carriage return with no newline. OpenTofu stops on both with "Invalid character" and uses no token, which is the accepted case.

### The cut-off test on a slow machine

The job writes `job end` at least 14 s after it starts, and the cut-off comes at 8 s from the script's start. A correct script fails the new line only if the loop that polls every 0.1 s stands still for about 6 s while the job runs. Not seen in the 7 runs of the shipped cut-off here (7 to 8 s each).

## Findings

- **[severity: fragile]** `tests/testthat/test-recompute_parity.R:288` — the new line can still pass when the cut-off ends no job. `r$calls` is read when the call returns. The job writes to its own log, so what the call waits for is the shell above the job, not the job. Where the cut-off ends that shell and misses the job, the call returns at 8 s, `job end` is not there yet, and the loop at the end of the test then waits up to 10 s, in which the job ends by itself. Run in a scratch copy with the kill by id taken out and the jobs started through `timeout`, which takes a process group of its own: green with 5 expectations in 16 s. This is the case the kill by id is there for ("a changed script may give them a group of their own"). The new line does catch the two forms round 4 ran: a cut-off that ends the script alone, and jobs in groups made by `set -m`. Reading `calls` again after the last check, `expect_false("job end" %in% readLines(file.path(d, "calls")))`, catches this one too: with it the same broken copy fails, and the shipped cut-off passes with plain jobs (three runs) and with `timeout` jobs.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** `planning/active/findings.md:214` — "five findings, three of them about round 3's own fixes" should be four. `review-round4.md` says "Findings 1, 2, 3 and 5 are in text or code round 3 wrote or moved; finding 4 is in a sentence round 2 wrote", and git agrees for the fifth: the table row with the wrong commit came in with `32d61b51`, round 3's fixes.
  - **Rule:** code-check.md "One fact derived twice"

Tests run here with every Postgres connection refused: the six token tests (168 expectations) and the cut-off test (5). No failure, no skip. Nothing in the repository was changed but this file.
