# Code check round 1b (prose and config half), link#480

## Checklist read

- code-check-python.md: in full (no rule applies; the diff's prose half has no Python).
- code-check-r.md: headings read: "A `data-raw/` script must load the source tree, not the installed package", "Read-back shape must match write-back shape", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`identical()` on two reader results tests the reader, not the file", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it" (6); the remaining headings not read (they name tools this half does not use).
- code-check-shell.md: headings read: "A value validated with one numeric grammar and consumed with another" (1); the rest not read (no shell in this half).
- code-check-spatial.md: headings read: "`sf::st_read()` promotes a mixed POLYGON/MULTIPOLYGON layer to all-MULTIPOLYGON", "`terra::plot()` and `plotRGB()` draw at most 500,000 cells, so a large raster's thin features break up" (2); the rest not read.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), and "Documentation Staleness" under the rules that stand alone.

index, diff and changed files read from file.

## Findings

- **[severity: fragile]** data-raw/habitat_score/README.md:24-26 ("What they still build and score: ... Model-only variants (#300): ... `variants_300.csv`, `variants_305.csv` ... and `variants_331_model.csv`") — those three files take `default_tuned` as their `cw` base (`default_tuned,...,default_tuned,cw`). Since this branch `default_tuned`'s own `parameters_habitat_method.csv` puts all 246 groups on `mad`. `habitat_variants_score.R:349-355` checks every variant, the base included, against the model its bundle's method table assigns. It stops with "default_tuned is a cw variant but its method table puts ... on another model". In the build, each `*_mad` variant's method table also equals the base's. So the inputs this README lists as still buildable can only be built from a commit before #480, as the README already says for the ladders and for #364. Line 104 ("#302's roles plus KO") also points at `wsg_roles_302.csv`, which this branch removed.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** research/habitat_discharge_models.md:3 (the Status field, edited in this diff), :93 and :106; research/habitat_discharge.md:23. These lines still describe 0.043 / 0.043 as `default_tuned`'s current BT values: "at the shipped BT values on wet's discharge `mad` is the closer model for BT", "`default_tuned` as it now ships (BT 0.043 / 0.043, fill on)", "At the shipped values `mad` is the closer model", and "at the shipped BT values ... a `mad` group keeps 19.8 % less stream rearing than `cw`". `default_tuned` now ships BT `rear_mad_min` 0.35 and `spawn_mad_min` 0.041. The new tables in this same branch show the opposite size of effect at those values: held out, rearing drops from 13,044 km to 6,315 km, about −52 % (`data-raw/logs/default_tuned_480/totals.csv`), not −19.8 %. A reader taking "shipped" at face value gets the retired calibration's cost and verdict. Say "at link's retired 0.043".
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** RUNBOOK.md:2248-2259, 2280-2281 and 2294 (the section this diff extends at 2316). These lines still give the pre-#480 mechanics:
  - "`default_tuned`'s are calibrated on fish observations (#302)"
  - "All are inert until a group is moved to `mad`. At `default_tuned`'s values a `mad` group keeps less stream rearing than `cw` (held-out ... −32 % BT, −76 % GR, −2.8 % RB)"
  - "`discharge_fill` (#305; `default_tuned` only, absent means off)"
  - "An all-`cw` `default_tuned` run fills nothing"

  After this branch, `default_tuned` reads knowledge's table and is on `mad` in every group, and `default_mad` also sets `discharge_fill: true`. The repo's CLAUDE.md makes RUNBOOK the durable record of the mechanics, to be updated in the same commit when they change.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** Several numbers are cited to evidence that the committed files do not hold:
  - RUNBOOK.md:2541 (and `data-raw/barriers_seed.R`'s header) gives "a closure of 19, 80 group-minutes, beside 50 added groups at 174".
  - RUNBOOK.md:2561-2563 says "each seed took 4 to 7 minutes (the first includes the export)" and cites `data-raw/logs/default_mad_389/`. Of these figures, that directory holds only the 2,079,471 row count; its README says the run logs "are not committed".
  - research/habitat_discharge_models.md, last bullet: "19 (LARL) to 1,572 (LSKE) lines per group carry no flow after the fill". `control_coverage.csv` holds only BULK and PARS, and `km.csv` holds no coverage columns.
  - NEWS.md:9 and default_mad_389/README.md: "passed the 30 min statement bound in 9 of 19 groups". `discharge_join.csv` lists three groups.

  Either commit the counts (a small CSV per claim) or point at where they can be re-derived.
  - **Rule:** none

- **[severity: fragile]** inst/extdata/configs/default_mad/README.md:15-18. Two enumerations are incomplete, against `default/parameters_habitat_thresholds.csv`:
  - "CH, CO, PK, SK, ST and WCT carry their own" MAD minima leaves out CM, whose `spawn_mad_min` is 0.02312, not a width conversion. CM is the species NEWS and the research file single out as gaining 8 % under `mad`.
  - The list of maxima that read only under `mad` ("CH rearing at 100, CO at 40, ST at 60, and WCT spawning at 59.15") leaves out WCT rearing, `rear_mad_max` 40. `research/habitat_discharge.md` lists it.
  - **Rule:** none

- **[severity: fragile]** data-raw/habitat_score/README.md:93-95 ("PARS for GR and BULK and MORR for CH, CO and ST") and research/habitat_thresholds.md:59 ("CH, CO, GR and ST are read on BULK, MORR and PARS"). `wsg_roles_480.csv` has no `BULK,CO` row, although CO is modelled in BULK (`km_pars_bulk.csv`: 1,816 km spawning). CO is scored on MORR alone, so the CO row of the use-rate table rests on one group. Either add the role or correct the sentence.
  - **Rule:** none

- **[severity: fragile]** inst/extdata/configs/default_tuned/README.md:34 ("Change `TABLE_TAG` and `TABLE_MD5` in `data-raw/thresholds_knowledge_fill.R`"). The script's variables are `table_tag` and `table_md5` (lines 35 and 39). A case-sensitive search for the documented names finds nothing.
  - **Rule:** none

- **[severity: fragile]** research/habitat_thresholds.md:128 ("BT and DV records are pooled (Method, Change 3)"). This diff folded the numbered "Change 1" to "Change 4" bullets into one "Four changes after the rule first ran" line, so the reference now points at nothing.
  - **Rule:** code-check.md "Documentation Staleness"

Checked and found to hold:
- The `default_tuned` thresholds against `default`: exactly the cells NEWS, both READMEs, `config.yaml` and the research table name. These are BT `rear_mad_min` 0.35 plus the spawning pair 1 / 500; CH 0.09 / 0.75 with the pair on discharge and the width cleared; CO and ST floors and pairs; GR gradient 0.0549.
- Every provenance checksum.
- 246 groups on `mad` in both method tables, equal to the presence table.
- Every km and use-rate figure in research/habitat_thresholds.md, NEWS and the vignette, against `km_pars_bulk.csv`, `model_verdict.csv`, `totals.csv`, `trace_pars.csv`, `km_totals.csv` and `pars_tuned.rds`.
- The BULK 440 / 26,099 coverage, LNIC 6.4 s, the 395.9 min build and 2,079,471 rows.
- `barriers_seed.R`'s flags and refusals as RUNBOOK §8c describes them.
- The bundle-variant checks as the harness README describes them.
