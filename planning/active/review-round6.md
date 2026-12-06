# Code-check round 6: #583, the five round-5 fixes (HEAD 32d0967e)

## Checklist read

- `code-check.md`: the prose of every H3 under `## Mechanisms` read, with "A guard's scope, escape hatches, and remedies" in full. Rules that stand alone, Security, and Spreadsheets and PDFs: index headings only.
- Other checklist files: headings from the index only. The diff is prose, with no code.
- Round 5's findings (`planning/active/review-round5.md`) read in full.

index, diff and changed files read from file

## Method

Each rewritten sentence was checked against its artifacts:

1. **Base minutes.** `build_583.log` puts the base at 10:50:35, its first line, through its last recompute at 11:41:17, which is 50.7 min. The three variant passes in that log are `default`, `default_before` and `default_mad`, and the log ends `build all done in 61.4 min`. In `variant_timing.csv`, base_model plus base_recompute sums to 50.5 min, which agrees. **Holds.**
2. **Focal groups.** `planning/active/findings.md:101-106` prices SWIR's closure at 2 groups and 2.8 min, CAMB's at 1 group and 3.0 min, and TESR's at 6 groups and 11.5 min, all from the 0.78.2 provincial run. It says the Yukon records are thin and lists them as GR+CH: TESR 20+15, GLAR 42+10, SWIR 16+3, JENR 6+3, UJER 3+2. `task_plan.md:89` says PARS is "the vignette's and README's group". In the default presence copy, CAMB and SWIR both hold GR and CH. **Partly holds; see the finding.**
3. **BLOCKED lines.** `build_583.log` has 12 `BLOCKED` lines: 8 on groups in `closure.txt` (LPCE, TESR, GLAR, JENR, UPCE, PCEA, PARA, PARS) and 4 on groups in `line_added.txt` (ATLL, FINA, LBTN, NAHR). None is on any other group. **Holds.**
4. **Register.** At `cd0208c4`, `inst/method/baselines.csv` has 12 rows, 6 for GR and 6 for CH, read with `gh api`. Against `origin/main`'s `default` thresholds, exactly three differ: GR `rear_gradient_max` 0.0349 against 0.0549, GR `spawn_channel_width_min` 4 against 3, and CH `rear_mad_min` 0.28 against 0.5. HEAD equals the register in all 12. **Holds.**
5. **NEWS figures.** `model_verdict.csv`, `default_before`, GR, stage `any`, removed:
   - rearing: band 940.0 km, n_band 3, expected 21.85;
   - spawning: band 276.3 km, n_band 1, expected 22.64.

   For the comparison with #480, `research/habitat_thresholds.md:72` gives GR rearing in PARS as 367 km added with 0 locations where 48 were expected. The parenthetical sits on the rearing clause, so it is scoped right. **Holds.**

The rewritten sentences still read correctly in their paragraphs. The NEWS clause "and the spawning 1 where 22.6" is elliptical but leaves its meaning clear.

## Findings

- **[severity: fragile]** data-raw/logs/grayling_default_580/README.md:30-32. The sentence "the cheapest groups holding GR and CH outside the Peace (SWIR's closure 2.8 min, CAMB 3.0, …) hold few records" claims CAMB holds few records. The cited `findings.md` gives no record count for CAMB: its "Yukon records are thin" list covers only TESR, GLAR, SWIR, JENR and UJER. CAMB is not in TESR's closure, and nothing in `findings.md` or the evidence directory shows its grayling or chinook locations. For SWIR the record supports "few" only for SWIR's own counts (16 GR and 3 CH); the other group in SWIR's 2-group closure is not counted. Fix either way: count CAMB's records and record the count in findings.md, or narrow the sentence to what the record shows. For example: "the Yukon groups' records are thin (SWIR's closure, 2.8 min, holds 16 GR and 3 CH locations; CAMB, 3.0 min, was not counted), so TESR's closure (11.5 min) was taken to pool them".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a rewritten sentence gained a claim about a member its source does not cover)
