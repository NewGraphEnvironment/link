# Review round 11: the merge of origin/main (0.96.0), 533f436d and 1a7e52b9

## Checklist read

- code-check.md: read the prose of all 14 H3s under `## Mechanisms` (table rows skipped), closest reads on "One fact derived twice", "Written data outlives the fix", "A guard's scope, escape hatches, and remedies" and "A fix lands in one of two callers that share a harness". Not read: the other 24 headings (stand-alone rules, Security, Spreadsheets and PDFs), none naming a shape this diff uses.
- code-check-r.md: read "Two repos pinning the same remote at different tags is an unsolvable install" (the diff moves `Remotes:`; wet@v0.4.7, crate and gq pin no fresh, so no transitive conflict). Not read: the other 133 headings; the diff's only R change is a test comment, checked by running the parser on R 4.5.2.
- code-check-shell.md: none read (75 not read; no shell in the diff). code-check-spatial.md: none read (99 not read; no spatial code).

## The mechanism

Round 10's two findings are one shape: a fact written in several copies (code-check.md, "Written data outlives the fix": "When a derived value changes, enumerate every artifact quoting it — repo prose, release notes, PR descriptions, issue bodies"). The merge changed two facts, and each copy has to be found and re-derived, because nothing ties the copies together.

### Fact 1: the release this PR cuts

Every copy found, and its check:

| Copy | Says | Verdict |
|---|---|---|
| CLAUDE.md:20, status heading | `(#533, 0.97.0)` | holds only if #541 merges before #544 (finding 1) |
| RUNBOOK.md:2497 | "since link 0.97.0 (#511)" | same |
| PR #541 body, "Also:" line | "to release as 0.97.0 after main's 0.96.0" | same |
| NEWS.md:1 | `# link (development version)` | version-free; correct |
| DESCRIPTION | 0.96.0, pin `>= 0.57.0`, `fresh@v0.57.0` | the intended shape |
| PR #541 body, `Bump: minor` | minor | consistent with 0.96.0 -> 0.97.0 |
| #533 and #511 bodies, planning/backlog.md (rows 21/29) | no version | nothing to change |
| data-raw/logs/fresh_pin_511/README.md:47 | "link 0.95.1 (`67e164ae`) before" | the measured base, history; correct |
| archive README.md:3, progress.md:60, task_plan.md:45 | 0.96.0 as the landing | history; README and progress accepted by the brief, task_plan.md:45 ("Landed as `# link 0.96.0` ...") is the same class |
| main's 0.96.0 copies (verify `pscis_from`, RUNBOOK PSCIS lines, NEWS 0.96.0, CITATION.cff, the #532 block) | 0.96.0 | main's release; correct |

### Fact 2: which strings the parser turns into names

Checked on R 4.5.2 with `str2lang()`: only `"f"(x)` gives a name at the head; `a$"b"`, `a::"b"`, `a:::"b"`, `a@"b"`, `"x" <- 1`, `"x" = 1`, `1 -> "x"` and `"x" <<- 1` keep a character; `c("a" = 1)` keeps "a" as a tag.

| Copy | Verdict |
|---|---|
| tests/testthat/test-yaml_locale.R:95-99 (`tree_strings()` comment) | correct |
| tests/testthat/test-yaml_locale.R:73-79 (header: `yaml::"read_yaml"` counted as a string literal) and the fixture's expected `"read_yaml"` token for line 5 | consistent: after `::` the string stays STR_CONST |
| review-enumeration.md:17 (STR_CONST row, corrected by 1a7e52b9) | correct |
| review-enumeration.md:38, :40 ("as a character constant, a call's tag or a symbol") | consistent with the correction |
| PR #541 body, Notes | correct: it says the old comment named `::`, `$`, `@` (it also named `<-` and a call's head), that only a call's head does, and that it was corrected (533f436d) |
| review-round8.md:21 ("string on the left of `<-`" among forms reported as placeholders) | a placement probe, not the name claim; holds |
| review-round10.md:21 (quotes the old claim as its finding) | history, accepted |
| CLAUDE.md, NEWS.md, RUNBOOK.md, findings.md, review-verdict.md, review-round9.md | carry no copy |

## Findings

- **[severity: fragile]** CLAUDE.md:20, RUNBOOK.md:2497 and the PR #541 body's "Also:" line — all three name 0.97.0 as this PR's release, which is true only if #541 merges before PR #544. #544 (backlog move 22) is open, `MERGEABLE`, carries `Bump: minor` and keeps its NEWS under `# link (development version)`; it names no version anywhere (its subject is vocabulary rows naming their release `next` for exactly this reason). If #544 merges first it releases 0.97.0 and #541 releases 0.98.0. NEWS would then conflict and force a re-merge, but the CLAUDE.md heading and the RUNBOOK sentence sit on lines main does not touch, so they would merge clean and stay wrong, and `/gh-pr-merge` step 7 greps for the previous version (0.96.0), not the next, so it would not catch them. Either state in the PR body that #541 merges before #544 and hold to it, or write the three copies without the number (the heading and RUNBOOK sentence filled at the release, as #544 does for its rows).
  - **Rule:** code-check.md "Written data outlives the fix"

## Not findings

- PR #541's head on GitHub is still `c5a0a306` (the merge and both later commits are local only), so GitHub reports it `CONFLICTING` / `DIRTY` while the body already describes the merged tree (development heading, 0.97.0, the comment "corrected ... (533f436d)"). GitHub refuses the merge until the push, so nothing can land in this state; the push is what makes the body true.
- The PR body's ticked test-plan line ("1,613 and 1,608 blocks", branch against `origin/main` on fresh 0.56.0) measured the pre-merge tree; the merged tree adds #532's code and tests. A suite run on the merged head is in flight; the line should name that run's head and counts once it finishes.

index, diff and changed files read from file
