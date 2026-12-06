# Code-check round 8: #583, round 7's one-line deletion (HEAD ea00cc7e)

## Checklist read

- `code-check.md`: "A guard's scope, escape hatches, and remedies" read in full. Other sections and checklist files: headings from the index only. The diff is prose, with no code.
- Round 7's findings (`planning/active/review-round7.md`) read in full.

index, diff and changed files read from file

## Method

After the commit, the sentence reads: "PARS is the vignette's and README's group; TESR's closure was taken for its grayling and chinook records (the move's archived `findings.md`)."

- **Round 7's finding.** The commit removes the "11.5 min" figure. That figure was priced over closure plus line rule (6 groups, NAHR included) but was attached to "TESR's closure". With the figure gone, nothing in the sentence claims more than its label covers. **Resolved.**
- **"TESR's closure ... taken for its grayling and chinook records".** `findings.md:104-106` says Yukon records are thin (GR+CH locations: TESR 20+15, GLAR 42+10, SWIR 16+3, JENR 6+3, UJER 3+2) and concludes "so focal = PARS plus TESR's closure (TESR, GLAR, JENR, SWIR, UJER; NAHR added by the line rule)". The README's own definition at lines 22-23 also counts the five groups as the closure, with the line rule kept separate. **Holds.**
- **"PARS is the vignette's and README's group".** Unchanged by this commit, and verified in round 7 (`task_plan.md:89`). **Holds.**
- **The paragraph (README lines 20-35).** The deletion leaves the sentence well formed. It follows the bundle list's closing parenthesis and comes before the `BLOCKED` sentence, which keeps its separate mention of "closure and line-rule groups". No dangling reference, punctuation or grammar remains from the removed parenthetical.

## Clean

No issues found.
