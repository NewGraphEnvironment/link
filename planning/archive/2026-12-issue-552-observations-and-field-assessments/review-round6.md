# Code-check round 6 (#552): terminal check

## Checklist read

- `planning/active/review-round5.md` in full (80-row claim table, six findings); `review-round4.md` by reference to its fixes.
- `git show 03897073 9545ecb8` outside `planning/`, word-diffed, and `git show bf8cd601` (committed after round 5: the rerun proof, `env_stamp.R` / `env_stamp.csv`, one new README sentence).
- `git diff cb619924 HEAD -- R/ inst/ data-raw/*.R data-raw/*.sh DESCRIPTION` (only `R/lnk_presence_measures.R` roxygen).
- Code read: `R/lnk_observation_records.R` (`.lnk_observation_source()` in full), `R/lnk_barrier_rules.R` (lines 60-509), `R/lnk_presence_measures.R` (roxygen, `.lnk_presence_measures_sql()`), `data-raw/crossing_assessments_link_check.R`, `data-raw/logs/field_assessments_557/aggregate.R` (trace query).
- Evidence read: `inst/extdata/configs/{default,bcfishpass}/parameters_barrier_rules.csv`; `data-raw/logs/observations_link_542/{env_stamp.csv, equal_*_rerun.csv (row and FALSE counts only), standin_trace_DUNC.csv, standin_bundle/*}`; `data-raw/logs/field_assessments_557/trace_BULK.csv`, `standin_BULK.csv` (the `1001800041` row); `.Rbuildignore`.
- Prose read: CLAUDE.md "## Status (2026-12-03)" block; NEWS development section; RUNBOOK §7 "Link's own records"; `research/barrier_rules.md` header and lines 44-75; `research/species_presence.md` header and line 125; both proof READMEs in full.
- Checklist: the index; in `code-check.md`, "A guard that fails toward pass" and "Documentation Staleness" in full.

## Table 1: round 5's 80 rows, as the tree now stands

Code evidence: no file under `R/` changed after round 5 but `R/lnk_presence_measures.R`, and only its roxygen (9545ecb8). Evidence CSVs cited by round 5 were not rewritten after it (bf8cd601 added only `*_rerun.*` and `env_stamp.*`). So a row holds unless its sentence changed.

| # | Status now | Note |
|---|---|---|
| 1-2 | holds, unchanged | |
| 3 | holds, unchanged | CLAUDE.md wording from 03897073; `R/lnk_presence_measures.R:223-229,361,369-379` |
| 4 | holds, unchanged | `:225` ST_Z, `:227` s.gradient, `:238-241` `'line:'` |
| 5-21 | holds, unchanged | |
| 22 | holds, sentence changed | now "else the modelled crossing, or the PSCIS crossing the build matched to it ... where there is one"; `R/lnk_barrier_rules.R` join's three branches and `dup` / `two` checks |
| 23-44 | holds, unchanged | |
| 45 | holds, sentence changed | window now 22:19 to 23:20 UTC: `env_stamp.csv` earliest start 22:19:44 (`zz552_default_main` DUNC), latest non-rerun end 23:20:52 (`zz552_default_standin` BULK); fresh 0.57.1 and 375,959 rows now have a producer (`env_stamp.csv` `fresh_version`, `bcfishobs_rows_now`, by `env_stamp.R`). The field README states the count without the obs README's "(read 2026-12-03)"; the count was read after the builds, no build row carries one (noted, not a finding) |
| 46 | holds, unchanged | |
| 47 | holds, sentence changed | `standin_diff.R:3-4` and `standin_bundle/config.yaml:2` now say "never part of the package"; `.Rbuildignore` `^data-raw$` |
| 48-59 | holds, unchanged | |
| 60 | holds, sentence changed | "No modelling run reads the knowledge repository's records": no `LNK_KNOWLEDGE_DIR` or knowledge read in `R/`, `wsg_run_one.R`, `wsg_recompute_one.R`, `study_area_run.sh` |
| 61-73 | holds, unchanged | row 72's sentence is `research/barrier_rules.md:50` |
| 74 | holds, sentence changed | line 59 now "What `default` ran from #535 ...; since #557 that rule is `status_unassessed` where none of our field rows joins the crossing, beside `dam_status` and `field_assessment`": default rules CSV rows 2-4; line 65 now "At #535 no crossing rule file changed" |
| 75 | holds, unchanged | `standin_trace_DUNC.csv` last row |
| 76 | holds, sentence changed | NEWS now "or the PSCIS crossing the build matched to that modelled crossing where there is one (a row that would rule two is refused)": join and `two` check |
| 77-78 | holds, unchanged | |
| 79 | holds, sentence changed | measures description now "one row per record of `observations` (the provincial records, or those and the bundle's own)"; SQL reads `FROM %s o` of the `observations` argument (`R/lnk_presence_measures.R:211-244`) |
| 80 | holds, unchanged | |

## Table 2: sentences changed by 03897073 and 9545ecb8 (outside planning/), and bf8cd601's one new sentence

| # | Where | Claim | Verdict | Evidence |
|---|---|---|---|---|
| A1 | CLAUDE.md status | presence measures read a link row; its 50k-code, zone and lake measures NULL (waterbody columns not filled) | holds | `R/lnk_presence_measures.R:223-224,229,361,369-371,377-379`; `R/lnk_observation_records.R` `expr` list stages no `new_watershed_code`, `waterbody_type`, `waterbody_identifier` |
| A2 | measures `@param observations` | no 50k code / waterbody columns, so own-50k-code test, zone, lake measures NULL; waterbody its blue line; elevation, barrier below, gradient as a provincial record's | holds | as A1; `:238-241` (`'line:'`), `:225` (`ST_Z` of the staged `ST_Force3DZ` point), `:227` (`s.gradient` on the staged `linear_feature_id`) |
| A3 | field README | scratch bundle "never part of the package; its files in `../observations_link_542/standin_bundle/`" | holds | `.Rbuildignore` `^data-raw$`; `standin_bundle/` holds config.yaml and both CSVs |
| A4 | field README | 55 segments above sit above PSCIS 57793 on the same line; line and measure in `standin_BULK.csv` | holds | `trace_BULK.csv` rows 2-3 (55; 57793, `blue_line_key` 360887375, 1,947); `standin_BULK.csv` row 2 (`1001800041`, 360887375, 7519.22) |
| A5 | obs README | stand-in rows "not records and never part of the package; its three files are in `standin_bundle/`" | holds | `standin_bundle/observations_link.csv` `source_ref` "link#552 proof (not a record)"; `.Rbuildignore` |
| A6 | research/barrier_rules.md header | field-assessment paragraph verified 2026-12-03 against the #552 proof builds | holds | `data-raw/logs/field_assessments_557/` |
| A7 | research/species_presence.md header | Duncan cutthroat record read 2026-12-03 in `standin_trace_DUNC.csv` | holds | that file's last row |
| B1 | CLAUDE.md status | one field row rules a `stream_crossing_id` alone, else the modelled crossing, or the matched PSCIS crossing where there is one | holds | `.lnk_crossing_assessments_link_join()` three UNION branches; `dup` and `two` refusals |
| B2 | NEWS | same, "(a row that would rule two is refused)" | holds | `two` check |
| B3 | measures roxygen title | one row per record of `observations` | holds | `.lnk_presence_measures_sql(observations =)` |
| B4 | RUNBOOK §7 | no modelling run reads the knowledge repository's records | holds | as row 60 |
| B5 | both READMEs | builds 2026-12-02 22:19 to 23:20 UTC, each build's own log row in `env_stamp.csv` | holds | `env_stamp.csv` `start_utc` / `end_utc` (non-rerun rows) |
| B6 | obs README | 375,959 rows (read 2026-12-03); fresh 0.57.1 | holds | `env_stamp.csv` `bcfishobs_rows_now`, `fresh_version` |
| B7 | `standin_diff.R` header | scratch bundle never part of the package, files in `standin_bundle/` | holds | as A3 |
| B8 | `standin_bundle/config.yaml` description | never part of the package; stand-in rows, not records | holds | as A3, A5 |
| B9 | research/barrier_rules.md:59 | default ran the province's result from #535; since #557 `status_unassessed` where no field row joins, beside `dam_status` and `field_assessment` | holds | default `parameters_barrier_rules.csv` rows 2-4 (`barrier_status IN` AND `fa.barrier_result_code IS NULL`, scope PSCIS;MODELLED_CROSSINGS) |
| B10 | research/barrier_rules.md:65 | at #535 no crossing rule file changed, no output moved | holds (history) | `data-raw/logs/barrier_rules_535/` (pre-existing record) |
| C1 | obs README (bf8cd601) | branch rebuilt at `cb619924`, code differs from head only in roxygen; again equal to main, 57 of 57 and 48 of 48; 01:56 to 02:23 UTC | holds | `git diff cb619924 HEAD -- R/ inst/ ...` touches only roxygen lines; `equal_*_rerun.csv` 57 and 48 rows, 0 FALSE; `env_stamp.csv` rerun rows 01:56:25 to 02:23:02 |

## Findings

- **[severity: fragile]** CLAUDE.md "## Status (2026-12-03)", **Owed** — "drop the `zz552_*` schemas and the `link-552-main`, `link-552-proof`, `link-552-scratch` worktrees". bf8cd601 added a fourth worktree, `link-552-rerun` (named in `data-raw/logs/observations_link_542/README.md`'s rerun sentence), which the owed list leaves out. The `zz552_*` glob does cover the new `zz552_<config>_rerun` schemas.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** `R/lnk_barrier_rules.R`, `.lnk_crossing_assessments_link()` (the cast after the `whole()` check) — `whole()` accepts any run of digits, then `as.integer()` turns a value over 2,147,483,647 into NA with only a warning. A row carrying both ids whose `stream_crossing_id` overflows then reads as having no PSCIS id, and `.lnk_crossing_assessments_link_join()` sends it down the `stream_crossing_id IS NULL` branches, so it rules its modelled crossing (and that crossing's matched PSCIS crossing) instead of the one it names. A row with only an overflowing id joins nothing. The duplicate check runs on the text before the cast, so it does not catch this. The fix is to refuse an id that does not fit in an integer where the text is checked, or to cast to a wider type.
  - **Rule:** code-check.md "A guard that fails toward pass"
- **[severity: fragile]** `R/lnk_barrier_rules.R` / `data-raw/crossing_assessments_link_check.R` — nothing refuses or lists a field row whose id names no crossing that exists: a `stream_crossing_id` not in PSCIS, or a `modelled_crossing_id` that is not a modelled crossing. A plausible slip is copying link's own id form (`1001800041`, which both proof READMEs print), which becomes `2001800041` in the join. Such a row joins nothing and changes nothing, silently. The check script's step 3 reports a typo'd modelled id as "our row rules the modelled crossing", which is false. The own-records table, by contrast, refuses an unknown provincial key. A per-group refusal cannot work, since the table is province-wide, but the check script can list rows matching neither `whse_fish.pscis_assessment_svw` nor the modelled crossings table.
  - **Rule:** code-check.md "A guard that fails toward pass"

All 80 of round 5's rows hold in the tree as it stands, and so do all 17 changed sentences in Table 2 (A1-A7, B1-B10) and bf8cd601's new one (C1). Apart from the two findings in `R/lnk_barrier_rules.R`, I saw no defect in `R/lnk_observation_records.R` or `R/lnk_presence_measures.R`.
