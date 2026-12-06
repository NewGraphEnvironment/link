# /code-check branch: the enumeration that ends the loop (#480)

Round 3 named the mechanism: each fix corrected the sentence a reviewer cited and not the other
sentences restating the same fact. The candidate set is every line of the repo's text that names
one of the six facts this branch changed, taken by pattern over NEWS.md, README.md, RUNBOOK.md,
research/*.md, vignettes/*.Rmd, every bundle README and config.yaml, data-raw/habitat_score/README.md,
the two evidence READMEs and the four scripts' headers (CLAUDE.md excluded: its status is written
at the archive). Verdict per hit, at `0bf021de` plus this commit:

| Fact | Pattern | Hits | Verdict |
|---|---|---|---|
| default_tuned's retired values (0.043, 0.078, 0.1349, 0.96, 0.97, 0.011, 0.019, 0.57) | `default_tuned[^.]*(<values>)` | 9 | NEWS 658 and 850: dated release entries (history). habitat_discharge_models.md 21 and 44: inside sections dated 2026-10-02/03. habitat_discharge_models.md 93, habitat_scoring.md 64, habitat_thresholds.md 37 and 130, species_pooling.md 92: past tense with #480 named. All hold. |
| which bundles set `discharge_fill` | `default_tuned only` | 1 | NEWS 807: dated release entry. Holds. |
| default_tuned "calibrated" | `calibrat…default_tuned` | 6 | NEWS 3 (this release, says retired), NEWS 848 and 893 (dated), two Verified lines, habitat_thresholds.md 37 (retired). Hold. |
| the seed's premise and refusals | `cut…acc…(same rows / alone)` | 0 | the five copies (script header, RUNBOOK §8c, NEWS, decisions hint, research) were rewritten in rounds 2 and 3 and read against the script. |
| the retired ladder inputs | `variants_302 / variants_331.csv / variants.csv / wsg_roles_302` | 6 | habitat_score/README 32-33 and habitat_scoring.md 5 name them as git history; habitat_scoring.md 31, 96, 98 and habitat_discharge_scoring.md 92 describe the dated runs under those notes. habitat_scoring.md 5's "still scores … model-only and structure" was wrong: fixed in this commit. |
| the discharge join's plan | `lateral / per row` | 5 | R/lnk_discharge.R only, each describing the code beside it. Hold. |

Nothing left above its source of truth.

## Second pass, after round 4 (at `7d7a4980` plus the fixing commit)

Round 4 showed the first pass too narrow: six facts, no `R/`, `tests/` or `data-raw` scripts, and
patterns that depend on word order. It found three restatements round 3 had reworded wrongly
(habitat_thresholds.md 33, habitat_discharge_models.md 129, habitat_scoring.md 5), cut rather
than reworded a third time, and two lines outside the text scope (R/lnk_discharge.R 267,
tests/testthat/test-lnk_config.R 542), both fixed.

Widened set: every line naming `default_tuned` within 80 characters of `only`, `calibrat`,
`0.1349`, `0.043`, `0.078`, `0.96`, `alone`, `keeps` or `carries`, over `R/`, `tests/`,
`data-raw/*.R`, `data-raw/*.sh` and `inst/extdata/configs/`: 2 hits after the fixes,
tests/testthat/test-lnk_config.R 433 (a test named for what it checks) and default_mad/README.md 23
(the vocabulary sentence); both hold. Round 4's added facts:
- rules fitted on width that run on a MAD floor: habitat_thresholds.md 33 and the default_tuned
  README name both; default_tuned/config.yaml 15-16 names GR only and is left (editing it moves the
  bundle's config_hash; accepted in round 2).
- the MAD maxima: both bundle READMEs give the full list (rounds 1 and 3).
- which cells knowledge fills: the over-claiming parenthesis is cut.
- "tune here": the bcfishpass README and RUNBOOK 2094 rewritten in round 3; no other hit for `tune`
  near `default_tuned`.
- "thresholds alone": RUNBOOK §7 and habitat_discharge_models.md both name default_tuned's dimensions.
- bundle_cfg parity: barriers_seed.R's comment says what bundle_cfg() does not compare.
- which inputs build at HEAD: only data-raw/habitat_score/README.md says, and the research file points to it.
- data-raw/species_pooling_evidence.R 347 labels a dated figure ("0.1349 (default_tuned)"): historical, left.

Round 4's fixes are a cut sentence, a cut parenthesis, a cut clause and two one-line corrections,
so no new claim was written for a further round to check.
