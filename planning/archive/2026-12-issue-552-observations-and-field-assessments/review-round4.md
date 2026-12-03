# Code-check round 4 — #552 (whole branch): the claim enumeration

## Checklist read

- `code-check-python.md`: in full (no Python in the diff; nothing applies).
- `code-check.md`: the prose of all 14 H3s under "## Mechanisms" (table rows skipped). Of the stand-alone rules, read: "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". Not read: the remaining stand-alone, Security, and Spreadsheets/PDF headings (about 20), which name no tool or shape this diff uses.
- `code-check-r.md`, by heading: "A `data-raw/` script must load the source tree, not the installed package", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "Postgres row order is never fixed unless the query fixes it…", "`nzchar(NA)` is TRUE…", "`paste()` with a zero-length argument returns length ONE…", "`ifelse()` with an all-NA test returns a logical vector…", "`as.integer("NaN")` is `0`…", "`match()` treats NA as a matchable VALUE…", "`data.frame()` recycles a scalar against a zero-length column", "Rscript reads a script as it runs…", "`sub()` takes one replacement, not one per element", "`expect_message(expr, regexp)` checks only the FIRST condition…", "A `skip_if_not()` skips only its own `test_that()` block". About 160 headings not read (no matching tool or shape).
- `code-check-shell.md`, by heading: "A failed `cd` lets every later command run in the directory you were already in", "psql does not interpolate `:'var'`…", "`a && b || c` runs `c`…", "Paths". About 110 not read.
- `code-check-spatial.md`, by heading: "FWA `upstream_route_measure` misses the next segment's start", "A relation between FWA watershed codes is not a place", "A Freshwater Atlas main stem's downstream end lies on the receiving river's centreline…". About 115 not read.

## Claim table

Candidate set: every fact-stating sentence the branch wrote or changed in the in-scope prose (and in the roxygen and dictionaries it changed), plus copies of each changed fact. "Holds" means a committed file or the code produces or holds it.

### CLAUDE.md, Status (2026-12-03)

| # | claim (line) | verdict | evidence |
|---|---|---|---|
| 1 | L22 observations_link read beside bcfishobs as one relation by the observation tables | holds | `R/lnk_pipeline_prepare.R:355-359` (`src` into both tables); `R/lnk_observation_records.R` `.lnk_observation_source()` final `sprintf` |
| 2 | L22 a row feeds the breaks, code 2, the lifts and their evidence | holds | breaks read `<schema>.observations` (`R/lnk_pipeline_break.R:164-185`); lifts read `observations_province` (`R/lnk_pipeline_prepare.R:699`); DB test in `test-lnk_observation_records.R` (break, access, override, evidence) |
| 3 | L22 "…and the presence check and measures, as a provincial record does" | **does not hold** for the measures | see Finding 1 |
| 4 | L22 a held provincial key counts nowhere, an unknown one is refused | holds | `.lnk_observation_source()`: `gone` stop, then `rows[is.na(observation_key_province), ]` |
| 5 | L22 crossing_assessments_link is source `field_assessment`, staged by `lnk_pipeline_load()` | holds | `R/lnk_pipeline_load.R:95-96`; `.lnk_barrier_rule_sources$field_assessment` |
| 6 | L22 default and its family rule by the three ids; bcfishpass keeps status | holds | `parameters_barrier_rules.csv`; test "default ships the three…; its family inherits them"; test "bcfishpass ships the one reproducing row" |
| 7 | L22 with empty tables DUNC, ADMS, BULK equal 0.102.0 under both configs in every persisted table but the logs | holds | `equal_default.csv` 57/57 TRUE, `equal_bcfp.csv` 48/48 TRUE; the 19 and 16 tables are every model table `lnk_persist_init()` creates (`R/lnk_persist_init.R:559-702`) |
| 8 | L22 RUNBOOK section references (§7 two subsections, §2a, §5, §6b) | holds | RUNBOOK.md:143 (in §2a), :826 (§5), :1161 (§6b), :1889 and :2018 (§7) |
| 9 | L24 owed: config_hash moves for the default family | holds | declared files and `parameters_barrier_rules.csv` checksum changed in `config.yaml` |
| 10 | L27 placed by line and measure; half-open; lower segment in overlap; top carried across the gap | holds | `.lnk_observation_source()` `placed` LATERAL (`GREATEST(upstream, lead(downstream))`, `ORDER BY … LIMIT 1`) |
| 11 | L27 `ST_Force3DZ` of `ST_LocateAlong()`, clamped in the gap; not `FWA_LocateAlong()` | holds | same SQL (`LEAST(measure, upstream_route_measure)`) |
| 12 | L27 the presence measures read its Z as elevation | holds | `R/lnk_presence_measures.R:220` |
| 13 | L28 GRADIENT-22864 gained 14 evidence rows and no lift | holds | `standin_ADMS.csv` evidence rows at (356333292, 1355): 7 species × 2 keys; `barrier_overrides` diff has no row at 1355; id from `standin_trace_ADMS.csv` row 3 |
| 14 | L29 one field row rules one crossing; two rows on one, one row on two refused | holds | `.lnk_crossing_assessments_link_join()` `dup` and `two` stops; DB tests |
| 15 | L29 2 such ids in BULK, each an xref beside a snap | holds | `shared_modelled_ids.csv` (1801466, 1804117) |
| 16 | L29 a field rule scoped to CABD or `*` is refused | holds | `R/lnk_barrier_rules.R` `fa_scope`; test "a field_assessment row is scoped…" |
| 17 | L30 BULK 1800041 sits above PSCIS 57793; no segment's mark moved | holds | `trace_BULK.csv`; `standin_BULK.csv` (only `barriers` differs) |
| 18 | L30 of the two crossings aggregate.R measured, only 57793's below-next-barrier totals moved | holds | `aggregate_BULK.csv` (upstream totals equal, `*_belowupstrbarriers_*` moved); 1001800041 absent on the stand-in side as README says |

### NEWS.md (development bullet for #552)

| # | claim (line) | verdict | evidence |
|---|---|---|---|
| 19 | L4 ships header only | holds | the CSV is one line |
| 20 | L4 feeds observation tables, top-per-species breaks, code 2, lifts and evidence | holds | as #2 |
| 21 | L4 presence check and its measures read it; `lnk_habitat_validate()` reads the provincial table alone | holds | `wsg_species_presence_check.R:96-104,148`; `R/lnk_habitat_validate.R:281` |
| 22 | L4 malformed row refused before a run; unknown key / no segment / other group fails each prepare | holds | record-rule call `R/lnk_observation_records.R:80-82`; vocabulary test; `.lnk_observation_source()` stops |
| 23 | L4 `observations_link_check.R` runs the DB refusals and lists candidate rows | holds | script steps 2 and 3 |
| 24 | L5 a row rules one crossing (PSCIS named, or modelled and its matched PSCIS) | holds | as #14 |
| 25 | L5 `crossing_assessments_link_check.R` lists rows the province has since assessed | holds | script `later` query |
| 26 | L6 equal to 0.102.0 in every persisted table but logs; three rules mark exactly the status crossings | holds | as #7; `equal_default_marks.csv` disagree 0 |
| 27 | L6 two chinook records lift a gradient barrier in ADMS and give code 2 below it | holds | `standin_ADMS.csv` overrides at 120 m; `standin_trace_ADMS.csv` `access_ch 1 -> 2` |
| 28 | L6 "a passable assessment in BULK takes one crossing out…" | holds for the removal; "passable" has no committed producer | `standin_BULK.csv`; see Finding 2 |
| 29 | L6 of the two crossings measured, moves only the below-barrier totals of the barrier beneath | holds | as #18 |

### RUNBOOK.md

| # | claim (line) | verdict | evidence |
|---|---|---|---|
| 30 | L136-141 three sources; pscis_assessment PSCIS only; each with derived slope_length | holds | `.lnk_barrier_rule_sources`; `pa_scope` check |
| 31 | L140-141 each source's table is a function of schema and args; no site special-cases one | holds | `.lnk_barrier_rules_apply()` loops `spec$table(schema, args)` |
| 32 | L144-148 one row per crossing; result required in the province's codes; checked from `.lnk_barrier_rules()` before a run | holds | `.lnk_crossing_assessments_link()`; vocabulary test |
| 33 | L149 staged typed whenever declared, rows or none | holds | `.lnk_crossing_assessments_link_stage()`; test-lnk_pipeline_load.R |
| 34 | L150-154 resolution to one crossing; matched PSCIS stands in; unmatched → modelled only | holds | join SQL; DB test (99 / modelled 7; 1000000001) |
| 35 | L154-157 two-on-one and one-on-two refused | holds | as #14 |
| 36 | L157-159 scope PSCIS/modelled; a dam never joins | holds | join SQL emits only PSCIS and MODELLED_CROSSINGS |
| 37 | L159-162 NULL for no row; three rule ids and what each reads | holds | CSV rows; DB test "a crossing with no row of ours reads NULL" |
| 38 | L163-165 empty table selects exactly status; no persisted table outside logs changed | holds | as #7, #26 |
| 39 | L165-167 check script lists later-assessed rows and unmatched modelled rows | holds | script steps 2, 3 |
| 40 | L172 built-in `status`, which bcfishpass ships as its one row | holds | bcfishpass test |
| 41 | L825-828 presence check judges on both, through one relation the measures take | holds | `wsg_species_presence_check.R:96,148` |
| 42 | L1161-1162 own records and field assessments get no token | holds | test "a link record moves no output token" |
| 43 | L1889-1908 placement, staging `LIKE`, one relation, lnk_ keys, plain table with no row | holds | as #1, #10; test "no file, or a header only…" |
| 44 | L1898-1902 held key stops counting; unknown key, no segment, other group refused; no-DB checks stop the vocabulary | holds | as #4, #22 |
| 45 | L1903-1905 check and measures read the relation; habitat_validate and one-off producers read the provincial table | holds | as #21 |
| 46 | L2017-2019 the two new files are provenanced `source: link (hand-authored; ...)`, never sync-selected | holds | `config.yaml` provenance entries |

### research/barrier_rules.md

| # | claim (line) | verdict | evidence |
|---|---|---|---|
| 47 | L3 header: "Which crossings…" verified 2026-12-01 against link 0.99.0 | **does not hold** for the #557 paragraph added to that section | see Finding 3 |
| 48 | L50 bcfishpass ships one row; default shipped the same until #557 | holds | CSV diff |
| 49 | L71 key, resolution, three ids | holds | as #34, #37 |
| 50 | L71 empty table equal on DUNC, ADMS, BULK | holds | as #7 |
| 51 | L71 a row changes the set by its own crossing alone; marks and totals move only where it was the next barrier; never access | holds | one-crossing refusal (#14); access reads natural barriers only (RUNBOOK §2a); BULK evidence as #17, #18 |

### research/species_presence.md

| # | claim (line) | verdict | evidence |
|---|---|---|---|
| 52 | L3 header "every record count describes bcfishobs at 2026-10-31 and 2026-11-23" | **does not hold** for L125's new count | see Finding 3 |
| 53 | L125 a reviewed row is counted by the model and the check as a provincial record is | holds | as #2, #21 |
| 54 | L125 the one bcfishobs cutthroat record in DUNC, a 1913 release that does not count | holds (CT-counting codes: CT, CCT, ACT, CT/RB, as `species_pooling.csv` folds them; WCT does not count as CT) | `standin_trace_DUNC.csv` last row; release excluded by source prefix and pre-1950 |

### data-raw/logs/observations_link_542/README.md

| # | claim (line) | verdict | evidence |
|---|---|---|---|
| 55 | L3 env stamp (shas, fresh 0.57.1, 375,959 rows, times) | stamp, the record itself | `8c51bddd`, `db120891` resolve; no producer for the row count (an environment stamp, not a result) |
| 56 | L5 57 of 57, 48 of 48; marks DUNC 1,606/1,740, ADMS 3,541/3,615, BULK 4,907/5,578, 0 disagreeing; names | holds | `equal_*.csv`, `equal_default_marks.csv` |
| 57 | L9 DUNC "one CT stand-in" | **species has no committed producer** | Finding 2 |
| 58 | L9 at 3,400 m on line 356554215; no provincial record there; only difference the segment [3,276, 3,515) cut and the new piece's rows | holds | `standin_DUNC.csv`; `standin_trace_DUNC.csv` rows 2-9 |
| 59 | L10 ADMS "two CH stand-ins at 300 and 450 m" | **300 m has no committed producer** (450 holds: `standin_ADMS.csv` cut; CH and the keys hold: evidence rows) | Finding 2 |
| 60 | L10 above GRADIENT-13602 (119.7 m); cut at 450; habitat and mapping code move on that line; access moves below, 143 on 356333292 | holds | `standin_trace_ADMS.csv` row 2; `standin_ADMS.csv` |
| 61 | L11 overrides gain 7 at 13602 (6 own, BT salmon); RB not lifted | holds | `standin_ADMS.csv` `barrier_overrides`, evidence `lift_rule` column |
| 62 | L12 28 evidence rows: 14 at 120 m, 14 at 22864, already lifted for the same seven, no lift | holds (by inference: evidence implies an override, and the override diff holds none at 1355) | `standin_ADMS.csv` |
| 63 | L13 182 segments on 8 lines CH 1→2 and nothing else; the segment above moves CH 0→2, BT/CO/PK/SK 0→1, has_barriers cleared for those five; RB stays 0 | holds | `standin_trace_ADMS.csv`; 181 + 2 branch rows in `standin_ADMS.csv` = 182 + 1 |
| 64 | L14 streams, habitat and mapping code differ only on 356246598 above the barrier | holds | `standin_ADMS.csv` |

### data-raw/logs/field_assessments_557/README.md

| # | claim (line) | verdict | evidence |
|---|---|---|---|
| 65 | L5 empty tables change nothing; counts and marks | holds | as #56 |
| 66 | L7 one stand-in row calling 1800041 PASSABLE "(an open-bottom structure; …)"; "no observation stand-in in BULK" | **PASSABLE, the structure type and the absence of an observation stand-in have no committed producer** ("the source calls it POTENTIAL" holds: `standin_BULK.csv`) | Finding 2 |
| 67 | L9 only `barriers` differs, losing 1001800041 (MODELLED_CROSSINGS, POTENTIAL, line 360887375 at 7,519 m); stream still cut | holds | `standin_BULK.csv` |
| 68 | L10 no access moved | holds | `standin_BULK.csv` (streams_access identical) |
| 69 | L11 55 segments above, all above PSCIS 57793 (BARRIER, "the same line" at 1,947 m) | holds except "the same line": `trace_BULK.csv` holds no line for 57793 | Finding 2 |
| 70 | L12 upstream totals unchanged (BT rearing 14.611); below totals as listed | holds | `aggregate_BULK.csv` (each listed species and value checked) |
| 71 | L14 two modelled crossings with a snap and an xref each; refused | holds | `shared_modelled_ids.csv`; join `two` stop |

### Roxygen and dictionaries changed

| # | claim | verdict | evidence |
|---|---|---|---|
| 72 | `R/lnk_presence_measures.R:65-67` "so a link record is measured as a provincial one" | **does not hold** | Finding 1 |
| 73 | `R/lnk_presence_check.R` roxygen: supports a cell, named among its sources | holds | test "a link record supports its cell…" |
| 74 | `R/lnk_barrier_rules.R`, `R/lnk_observation_records.R` roxygen of the new helpers | holds | code beside each |
| 75 | dictionary file:line refs (`lnk_barriers_unify.R:140`, `lnk_pipeline_prepare.R:746`, `lnk_presence_check.R:450-458`) | holds | each line read |
| 76 | `dictionary_observations_link.csv` / `dictionary_crossing_assessments_link.csv` rows (required/empty, refusals, consumed_by) | holds | the two checkers; `observer`, `assessor`, `source` (crossing) have no reader, as their empty `consumed_by` says |
| 77 | `dictionary_parameters_barrier_rules.csv` source_table text | holds | as #30, #36, #37 |
| 78 | `inst/extdata/configs/default/README.md` and `overrides/README.md`: four link-owned files | holds | `config.yaml` provenance (four `source: link …` entries under `overrides/`) |

### Round-3 fixes

- `standin_trace.R`'s queries produce what the README cites: the DUNC count on line 356554215 (0), the segments 3,276.0 to 3,515.0 and the split at 3,400, the 1913 CT release; the ADMS barrier ids at both lift positions and every moved `streams_access` column with segment and line counts. Holds.
- The narrowed BULK wording (CLAUDE.md L30, NEWS L6, field README L12) now says "of the two crossings measured" and names the unmeasured remainder. Holds against `aggregate_BULK.csv`.

### Code, one more pass

No defect found. Checked: the gap placement (`GREATEST` ignores the last segment's NULL `lead`); the join's two refusals and the existence check; `.lnk_observation_table_build()` taking a parenthesised relation; `sub("__OBS_SRC__", …)` with one placeholder per query (`wsg_species_presence_check.R:185, 236`); `pg_temp` staging in the two check scripts; `equal.R`'s `side` argument; `standin_trace.R`'s `(blk, drm)` join.

## Findings

- **[severity: fragile]** `R/lnk_presence_measures.R:65-67` and `CLAUDE.md:22`: the roxygen says a link record "is measured as a provincial one", and CLAUDE.md says a row feeds "the presence check and measures, as a provincial record does". The code does not support this for the measures.
  - `.lnk_observation_source()` stages the link rows `LIKE` bcfishobs but fills only the columns in its `expr` list. `new_watershed_code`, `waterbody_type` and `waterbody_identifier` stay NULL.
  - `.lnk_presence_measures_sql()` reads exactly those (`R/lnk_presence_measures.R:218-219, 224, 233-237`). So for a link record, `code50`, the own-50k-code-in-group test (`:351-355`), `in_hist_zone` (`:371-374`), `lake_record`, `lake_ha` and `known_sockeye_lake` (`:364-366`) are NULL, and its waterbody falls back to its blue line.
  - A lake sighting entered as a link row is therefore not counted among a cell's lake records, and never reads in or out of a historical zone.
  - Elevation, the barrier below, gradient and main stem do read alike. NEWS L4 and RUNBOOK L826 and L1903 say only that the measures *read* the relation, which holds.
  - Narrow both sentences to what the measures compute for a link record (or name the three NULL measures). Filling these columns needs the 50k code and waterbody, which the placement could take from the segment.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restatement whose population is wider than what the code covers).

- **[severity: fragile]** `data-raw/logs/observations_link_542/README.md:9-10` and `data-raw/logs/field_assessments_557/README.md:7, 11`: some of the stand-in inputs the READMEs state are held by no committed file, because the scratch bundle is never committed.
  - DUNC's stand-in species ("one CT stand-in"): `standin_DUNC.csv` shows only the cut and the new piece's rows, and `standin_trace_DUNC.csv` no species.
  - ADMS's "300 m": only 450 shows as a cut, and with `top_per_species` a 300 m record cuts nothing.
  - BULK's row "calling modelled crossing 1800041 PASSABLE (an open-bottom structure…)": UNKNOWN would remove the crossing from the barriers the same way, since `field_assessment` matches only BARRIER and POTENTIAL and `status_unassessed` needs no row. NEWS L6 ("a passable assessment") rests on the same row.
  - BULK "no observation stand-in": inferred from equal tables, not recorded.
  - "57793 … the same line at 1,947 m": `trace_BULK.csv` records 57793's measure but not its line.
  - This is the same mechanism round 3 named (a sentence written from what the author saw, wider than the artifact recording it), on the experiment's inputs rather than its outputs.
  - Commit the stand-in bundle's two CSVs (synthetic rows) beside the proof, and add `blue_line_key` to the "human-made barrier below" row of `aggregate.R`'s trace; or cut the unrecorded values from the prose.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (ask of each statement whether it was ever measured, and where that is recorded).

- **[severity: fragile]** `research/barrier_rules.md:3` and `research/species_presence.md:3`: the provenance headers were extended (issues, producers) but their verification statements were not, and they now misdate the changed sections.
  - barrier_rules.md says "Which crossings are human-made barriers" was verified 2026-12-01 against link 0.99.0 on m4. That section's new #557 paragraph (L71) rests on the 2026-12-02/03 builds at 0.102.0 and the branch (`field_assessments_557/README.md:3`).
  - species_presence.md says "the check was not re-run, so every record count describes bcfishobs at 2026-10-31 and 2026-11-23". L125's new count ("the one bcfishobs cutthroat record there") comes from the 2026-12-03 query in `standin_trace_DUNC.csv`, against a 375,959-row load. The header also dates its reading of `R/lnk_observation_records.R` to 2026-11-29, before #542 changed it.
  - Add a section-level date for each (the research convention's section date), or qualify the quantifier.
  - **Rule:** none.

index, diff and changed files read from file
