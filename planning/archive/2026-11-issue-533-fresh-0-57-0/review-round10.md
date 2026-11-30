# Review round 10: the merge of origin/main (0.96.0) and 533f436d

## Checklist read

- code-check-r.md: read "Two repos pinning the same remote at different tags is an unsolvable install", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree", "A `skip_if_not()` skips only its own `test_that()` block". Not read: the rest (about 150 headings), none naming a tool or shape this diff uses.
- code-check.md: read the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped). Not read: the stand-alone rules, Security, Spreadsheets and PDFs (about 25 headings).
- code-check-shell.md: none read (the diff holds no shell). code-check-spatial.md: none read (no spatial code).

What was checked:

- Each side's change to the four conflicted files against the merge base `67e164ae`: `git diff bcd902c7 HEAD` on DESCRIPTION, NEWS.md, CLAUDE.md and RUNBOOK.md holds only the branch's hunks, and the branch-side NEWS entry differs from `c5a0a306`'s only in its heading. Nothing from main (0.95.2, 0.96.0 NEWS sections; the #532 CLAUDE.md block; Version and Date) was lost or duplicated, and nothing from the branch was lost.
- Main's added lines against the branch's invariants (code-check.md, "A fix lands in one of two callers that share a harness", merge paragraph): main adds no `read_yaml`/`yaml.load_file` in `R/`, and no fresh 0.56.0 floor or API dependence in `R/`; `data-raw/pretest_inputs.csv` carries the branch's two rows with main's file otherwise unchanged.
- Every non-archive `0.96.0` / `0.97.0` reference in the tree: the remaining `0.96.0` ones are main's (`pscis_from` default, RUNBOOK §6/§7/§8d PSCIS lines, NEWS 0.96.0, CITATION.cff, main's CLAUDE.md block); the branch's two (CLAUDE.md heading, RUNBOOK pin sentence) name 0.97.0, which `Bump: minor` on 0.96.0 gives.
- The test comment in 533f436d, on R 4.5.2: `str2lang()` of `"f"(x)` gives a name at the head; `a$"b"`, `a::"b"`, `a:::"b"`, `a@"b"`, `"x" <- 1` and `"x" = 1` keep a character. The corrected comment is right, and the code still collects both names and strings, so the comment's closing claim (a reader-named symbol is already a token hit) holds.

## Findings

- **[severity: fragile]** PR #541 body, the "Also:" line — it says "NEWS (0.96.0)". After the merge the NEWS entry sits under `# link (development version)` and releases as 0.97.0 (`Bump: minor` on main's 0.96.0), so the PR body, which `/gh-pr-merge` reads for its release bookkeeping and which stays as the PR's record, names the version main already released for #532. Edit it to "NEWS (development version, released as 0.97.0)" or drop the version.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/archive/2026-11-issue-533-fresh-0-57-0/review-enumeration.md:17 — the enumeration still says the parser "turns a string into a name after `::`, `$`, `@`, at a call's head and on the left of `<-`", the claim 533f436d corrected in the test comment (only a call's head does). It is this branch's convergence record and the only other copy of the sentence, so the correction reached one of its two copies. Low stakes (the code collects both, and the archive is history), but the file reads as a current statement of the scan's grammar.
  - **Rule:** code-check.md "Written data outlives the fix"

Not a finding (accepted by the brief): the archive README and progress.md name 0.96.0 for this move's landing.

index, diff and changed files read from file
