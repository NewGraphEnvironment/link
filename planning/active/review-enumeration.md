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
