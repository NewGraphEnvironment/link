# Code-check round 7: #583, round 6's one-sentence fix (HEAD 57a9ca16)

## Checklist read

- `code-check.md`: "A guard's scope, escape hatches, and remedies" read in full. Other sections and checklist files: headings from the index only. The diff is prose, with no code.
- Round 6's findings (`planning/active/review-round6.md`) read in full.

index, diff and changed files read from file

## Method

The new sentence is "PARS is the vignette's and README's group; TESR's closure (11.5 min of the 0.78.2 provincial run) was taken for its grayling and chinook records (the move's archived `findings.md`)." Each part was checked against its source:

- **"PARS is the vignette's and README's group".** `task_plan.md:89` says this. **Holds.**
- **"taken for its grayling and chinook records".** `findings.md:104-106` says Yukon records are thin and lists TESR 20+15 (the most chinook of the five), then gives "focal = PARS plus TESR's closure". **Holds.**
- **"0.78.2 provincial run".** `findings.md:101-102` cites run `20261103_163715-269b585a`, which is 0.78.2. **Holds.**
- **Round 6's finding.** The CAMB and SWIR claim is gone, so nothing that `findings.md` does not cover is asserted any longer. **Resolved.**
- **The paragraph.** The sentence reads correctly between the bundle list and the `BLOCKED` sentence.
- **"11.5 min" against the set it is attached to.** See the finding.

## Findings

- **[severity: fragile]** data-raw/logs/grayling_default_580/README.md:30-31. The sentence attributes "11.5 min" to "TESR's closure", but the 11.5 min covers 6 groups: TESR's closure plus one level of the line rule. The heading of `findings.md:101-103` says every figure in that line is priced "closure plus one level of the line rule" ("TESR 6 / 11.5"). Line 105 then names the six: "TESR's closure (TESR, GLAR, JENR, SWIR, UJER; NAHR added by the line rule)". The README draws the same line itself. At lines 22-23, TESR's Yukon groups are the five, "plus one level of the line rule". `line_added.txt` lists NAHR as a line-rule group, not a closure group, and the next sentence separates "closure and line-rule groups". So the README's own definition of "TESR's closure" excludes NAHR, while the 11.5 min includes NAHR's minutes. This wording carried over from the replaced sentence, so it is not new to this commit, but the rewrite kept it. Fix: write "TESR's closure with its line-rule group NAHR (6 groups, 11.5 min of the 0.78.2 provincial run)", or drop the minutes.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (pin a stated quantity's scope against its source of truth: the figure is priced over a larger set than the label it carries)
