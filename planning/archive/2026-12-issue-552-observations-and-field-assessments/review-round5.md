# Code-check round 5 (#552): terminal claim enumeration

## Checklist read

- `code-check-python.md`: in full (no Python in this diff; nothing applies).
- `code-check-r.md`, by heading, read: "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "Postgres row order is never fixed unless the query fixes it, ..."; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "A database driver's value is not a base R type — and it fails twice"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other". About 150 other headings not read (no tool or shape of theirs in this diff, per the index).
- `code-check-shell.md`, by heading: index lines checked against `build.sh` (subshell `cd … &&`, `set -euo pipefail`, psql `-v ON_ERROR_STOP=1`); no section matched a shape that differs from the index line, so none read in full; about 120 not read.
- `code-check-spatial.md`, by heading: index lines for FWA placement read ("FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place"); the first is the gap the branch now handles. About 110 not read.
- `code-check.md`: the prose of all 14 H3s under "## Mechanisms" (table rows skipped); of the stand-alone rules, "Documentation Staleness". Security and Spreadsheets/PDF not read (no shape of theirs here).

## Claim table

Candidate set: every fact-stating sentence the branch wrote or changed in the in-scope prose and roxygen, plus copies elsewhere in those files of a fact it changed. Evidence is a committed file and row or a code line; "unsupported" means no committed file produces the value.

| # | Where | Claim | Verdict | Evidence |
|---|---|---|---|---|
| 1 | CLAUDE.md status | `observations_link.csv` read beside `bcfishobs.observations` as one relation by the observation tables | holds | `R/lnk_pipeline_prepare.R` (src from `.lnk_observation_source()` into obs_province and observations); `R/lnk_observation_records.R` last line (UNION ALL) |
| 2 | CLAUDE.md, NEWS, prepare roxygen | a row feeds breaks, code 2, lifts and evidence, presence check | holds | break reads `<schema>.observations` (`R/lnk_pipeline_break.R:176,185`); access and lifts read `observations_province` (`R/lnk_pipeline_run.R:385`, prepare 691); presence driver `data-raw/wsg_species_presence_check.R:96-104` |
| 3 | CLAUDE.md, NEWS, measures roxygen | presence measures read it; 50k-code, zone and lake(-record) measures NULL | holds | `R/lnk_presence_measures.R:222-228,353-379`: `code_other_group`, `in_hist_zone`, `lake_record`/`lake_ha`/`known_sockeye_lake` NULL when `new_watershed_code`/`waterbody_type` are NULL; staged columns `R/lnk_observation_records.R` expr list (none of the three) |
| 4 | measures roxygen | waterbody is its blue line; elevation, barrier below, gradient measured as a provincial record's | holds | CASE ELSE `'line:'`; `ST_Z(o.geom)` of a Z point (`ST_Force3DZ`); `s.gradient` joined on `linear_feature_id`, set from the segment |
| 5 | CLAUDE.md, NEWS, RUNBOOK | a row naming a held provincial key counts nowhere; unknown key refused | holds | `.lnk_observation_source`: `gone` refusal, `rows[is.na(observation_key_province)]` |
| 6 | NEWS, RUNBOOK | malformed row refused before a run opens (stops the vocabulary) | holds | `.lnk_observations_link()` called from `.lnk_observation_species_map()`, which `.lnk_record_rule_digest()` and the acc spec read; test-lnk_observation_records.R:515 |
| 7 | NEWS, RUNBOOK, roxygen | key the DB lacks, row on no segment, row in another group refused in each group's prepare | holds | `.lnk_observation_source` `off`, `wrong`, `gone`, `clash`; called per group in prepare |
| 8 | CLAUDE.md, RUNBOOK, dictionary, roxygen | placed by line and measure: half-open, lower segment in an overlap, top carried across the mm gap, point clamped, ST_LocateAlong not FWA_LocateAlong | holds | `R/lnk_observation_records.R` `placed` SQL: `seg_top = GREATEST(upstream, lead(downstream))`, `>= d AND < seg_top`, `ORDER BY drm, lfid LIMIT 1`, `LEAST(measure, upstream)`, `ST_Force3DZ(ST_GeometryN(ST_LocateAlong(...)))` |
| 9 | roxygen | `lnk_` + six digits cannot equal a 10-char hex key | holds | `l`, `n`, `k`, `_` are not hex |
| 10 | roxygen `.lnk_observations_link` | each listed check | holds | regexes and `bad()` calls in the function |
| 11 | dictionary observations_link | 18 columns, each description | holds | `.lnk_observations_link_cols` (18); `inst/extdata/configs/README.md:78` |
| 12 | dictionary | undated record never counts toward a lift; under lift_floor only for a species with no floor | holds | `.lnk_observation_table_build` `m.date_min IS NULL OR date >= floor`; lift floor 1900-01-01 rule (pre-existing) |
| 13 | dictionary | exclusion files and lift evidence name a record by its key | holds | `.lnk_observation_exclusion_rows` text keys; standin_ADMS.csv evidence rows name `lnk_900002/3` |
| 14 | CLAUDE.md, NEWS, RUNBOOK | crossing table is barrier-rule source `field_assessment`, staged by `lnk_pipeline_load()` whenever declared, rows or none | holds | `R/lnk_pipeline_load.R` call; `.lnk_crossing_assessments_link_stage` returns early only on NULL |
| 15 | CLAUDE.md, NEWS, RUNBOOK | `default` (and family) rules by `dam_status`, `status_unassessed`, `field_assessment`; `bcfishpass` keeps `status` | holds | `configs/default/parameters_barrier_rules.csv`; `configs/bcfishpass/parameters_barrier_rules.csv`; children declare no own file; test "its family inherits them" |
| 16 | CLAUDE.md, NEWS | no output token moves | holds | `R/lnk_vocabulary.R:305-307` keeps only non-`barrier` rules (none); species map adds no link rows; vocabulary.csv unchanged |
| 17 | CLAUDE.md, NEWS, READMEs, research | with empty tables DUNC, ADMS, BULK digest equal to 0.102.0 under both configs in every persisted table but logs | holds | equal_default.csv 57/57 TRUE, equal_bcfp.csv 48/48 TRUE; `db120891:DESCRIPTION` 0.102.0; logs excluded in equal.R |
| 18 | CLAUDE.md, NEWS, field README | default's logged rule set and config_hash change | holds | `R/lnk_log.R:1064-1067` snapshots `.lnk_barrier_rules()`; config.yaml checksums moved |
| 19 | READMEs, NEWS | three rules mark exactly the crossings status selected, 0 disagreeing; counts DUNC 1,606/1,740, ADMS 3,541/3,615, BULK 4,907/5,578; names dam_status, status_unassessed | holds | equal_default_marks.csv rows 2-4 |
| 20 | field README | ADMS holds dams | holds | equal_default_marks.csv: ADMS names include `dam_status` |
| 21 | CLAUDE.md | ADMS GRADIENT-22864 gained 14 evidence rows and no lift | holds | standin_ADMS.csv evidence rows at (356333292, 1355): 14; no barrier_overrides row there; standin_trace_ADMS.csv row 3 |
| 22 | CLAUDE.md, RUNBOOK | one field row rules one crossing; two rows to one crossing refused; one row to two refused | holds | `.lnk_crossing_assessments_link_join` `dup` and `two` checks |
| 23 | CLAUDE.md, RUNBOOK, field README | 2 such modelled ids in BULK, each an xref beside a snap | holds | shared_modelled_ids.csv (1801466: 58122 xref, 58123 snap; 1804117: 123507 snap, 123508 xref) |
| 24 | CLAUDE.md, RUNBOOK, dictionary | `field_assessment` scoped to CABD or `*` refused | holds | `R/lnk_barrier_rules.R` `fa_scope`; test-lnk_barrier_rules.R "scoped to PSCIS and modelled crossings" |
| 25 | CLAUDE.md, research | passable assessment moves marks and per-crossing totals only where its crossing was the next human-made barrier | holds | logic of the join (one crossing changes) and `lnk_aggregate` below-next-barrier totals |
| 26 | CLAUDE.md, field README | BULK 1800041 sits above PSCIS 57793; no segment's mark moved | holds | trace_BULK.csv (55 segments above; one barrier below, 57793 at 1,947); standin_BULK.csv (only `barriers` differs) |
| 27 | CLAUDE.md, NEWS | of the two crossings aggregate.R measured, only 57793's below-next-barrier totals moved | holds | aggregate_BULK.csv; 1800041 absent from the stand-in by `merge()` (aggregate.R), as the field README says |
| 28 | field README | 57793 upstream totals unchanged (BT rearing 14.611) | holds | aggregate_BULK.csv BT row cols 5 and 17 |
| 29 | field README | BT, CM, CO, PK, RB spawning below 5.599 to 6.322; rearing 5.812 to 8.257 for BT, CH, RB, ST; CO 6.205 to 9.208 | holds | aggregate_BULK.csv columns spawning/rearing_belowupstrbarriers |
| 30 | field README | barriers loses 1001800041, MODELLED_CROSSINGS, POTENTIAL, line 360887375 at 7,519 m | holds | standin_BULK.csv |
| 31 | field README | stand-in row calls 1800041 PASSABLE, an open-bottom structure | holds | standin_bundle/crossing_assessments_link.csv (OBS, BRIDGE, PASSABLE) |
| 32 | field README | aggregate_BULK.csv the same both runs | holds | one committed version (git log: d53e2604 only) |
| 33 | field README | `.lnk_barrier_rules_apply()` refuses a field row naming only such a modelled crossing | holds | `two` check joins `crossings`, which holds both PSCIS crossings (accepted pre-existing union behaviour) |
| 34 | obs README | DUNC CT stand-in at 3,400 m on 356554215, no provincial record on that line | holds | standin_bundle/observations_link.csv row 1; standin_trace_DUNC.csv row 1 (0) |
| 35 | obs README | only difference the segment [3,276, 3,515) cut at 3,400 and the new piece's rows | holds | standin_DUNC.csv; standin_trace_DUNC.csv segment rows |
| 36 | obs README | ADMS CH stand-ins at 300 and 450 on 356246598 above GRADIENT-13602 (119.7 m) | holds | standin_bundle/observations_link.csv rows 2-3; standin_trace_ADMS.csv row 1 |
| 37 | obs README | segment above the barrier cut at 450 (CH top) | holds | standin_ADMS.csv streams rows |
| 38 | obs README | barrier_overrides +7 at GRADIENT-13602: CH, CM, CO, PK, SK, ST own rule, BT salmon | holds | standin_ADMS.csv barrier_overrides and evidence `lift_rule` |
| 39 | obs README | RB not lifted (no RB rule counts salmon) | holds | `parameters_fresh.csv` RB `observation_species = RB`; `parameters_barrier_lifts.csv` BT only |
| 40 | obs README | evidence +28 naming lnk_900002/3: 14 at 120, 14 at GRADIENT-22864 (356333292, 1,355) already lifted for the same seven species | holds | standin_ADMS.csv evidence rows; no overrides diff at 1355 |
| 41 | obs README | 182 segments on 8 lines CH 1 to 2 and nothing else; 143 on 356333292 | holds | standin_trace_ADMS.csv `access_ch 1 -> 2`; standin_ADMS.csv streams_access rows |
| 42 | obs README | segment above moves CH 0 to 2, BT, CO, PK, SK 0 to 1, has_barriers cleared for five; RB stays 0 | holds | standin_trace_ADMS.csv rows 3-13 (no access_rb row) |
| 43 | obs README | streams, habitat, mapping code differ only on 356246598 above the barrier | holds | standin_ADMS.csv |
| 44 | obs README | builds into zz552_<config>_<side> by wsg_run_one.R with LNK_GUARD_DOWNSTREAM=warn | holds | build.sh |
| 45 | both READMEs | environment: builds 2026-12-02 22:19 UTC to 2026-12-03 00:20 UTC; bcfishobs 375,959 rows; fresh 0.57.1 | **does not hold** (end) / unsupported (rest) | see finding 4 |
| 46 | obs README | standin_bundle holds the three input files; "never part of the package" | holds | standin_bundle/ (3 files) |
| 47 | standin_diff.R header, standin_bundle/config.yaml | scratch bundle "never committed" | **does not hold** | see finding 5 |
| 48 | RUNBOOK §2a | PSCIS assessment `applies_to` PSCIS only | holds | `pa_scope` check |
| 49 | RUNBOOK §2a | each source's table a function of schema and args, no site special-cases one source (table resolution) | holds | `.lnk_barrier_rule_sources` and its two call sites in `.lnk_barrier_rules_apply` |
| 50 | RUNBOOK §2a | crossing checks run from `.lnk_barrier_rules()`, stop before a run opens | holds | unconditional call; `R/lnk_vocabulary.R:305`; test through `lnk_vocabulary_resolve` |
| 51 | RUNBOOK, research, dictionary | unmatched: both crossings exist, row rules only the modelled one | holds | join's third branch needs `pscis.modelled_crossing_id` |
| 52 | RUNBOOK | crossing with no row reads NULL | holds | LEFT JOIN in `.lnk_barrier_rule_sources$field_assessment$join` |
| 53 | RUNBOOK | `status` is what `bcfishpass` ships as its one row | holds | bcfishpass rules CSV |
| 54 | RUNBOOK §2a | with the table empty no barrier moved and no persisted table outside the logs changed; `barrier_rule_id` names changed | holds | equal_*.csv; `barrier_rule_id` is not persisted (only in working `crossings`) |
| 55 | RUNBOOK | check script lists rows the province has since assessed, and rows on unmatched modelled crossings | holds | `data-raw/crossing_assessments_link_check.R` `later`, `unmatched` |
| 56 | RUNBOOK §5 | presence check on both sources; measures take the relation as `observations`; a link record named among its sources | holds | driver lines 96-104, 138; `R/lnk_presence_check.R:146-147` source names |
| 57 | RUNBOOK §6b | own records and field assessments get no token; config_hash carries them | holds | declared files enter config_hash; not in any token spec |
| 58 | RUNBOOK §7 | default declares observations_link header only; source prefixes; stages LIKE; relation text; plain name with no counting row | holds | config.yaml files entry; overrides CSV header only; function body |
| 59 | RUNBOOK §7 | `lnk_habitat_validate()` and one-off producers still read the provincial table | holds | `R/lnk_habitat_validate.R:281` default `bcfishobs.observations` |
| 60 | RUNBOOK §7 | "Neither the knowledge repository nor link reads the other at run time" | **does not hold** as worded | see finding 3 |
| 61 | RUNBOOK §7 Copies | three link-own files, each provenanced `source: link (hand-authored; ...)`, which the sync never selects | holds | config.yaml provenance entries |
| 62 | default README, overrides README | four files there are link's own | holds | `overrides/` listing against provenance sources |
| 63 | dictionary barrier rules | field_assessment joins and scope; refused with no file; both assessments derive slope_length | holds | `R/lnk_barrier_rules.R` sources list and the no-file stop |
| 64 | dictionary crossing assessments | 18 columns; key rules; required columns | holds | `.lnk_crossing_assessments_link_cols`, `.lnk_crossing_assessments_link()` |
| 65 | dictionary parameters_fresh | access_gradient_max read at `R/lnk_barriers_unify.R:140`, `R/lnk_pipeline_prepare.R:746` | holds | those lines |
| 66 | dictionary presence review | consumed at `R/lnk_presence_check.R:450-458` | holds | those lines |
| 67 | barrier rules roxygen | an `is_null` row on ours ANDed with the province's says "theirs where we have none" | holds | rules semantics; default's `status_unassessed` |
| 68 | `_join` roxygen | PSCIS crossing stands in the modelled one's place in `crossings` | holds | MODELLED key `id + 1e9` vs `aggregated_crossings_id` (BULK 1001800041) |
| 69 | `_stage` roxygen | nothing between load and the rules drops it | holds | the BULK stand-in reached the rules (standin_BULK.csv) |
| 70 | load, access, break roxygen | the new source descriptions | holds | as rows 1-2 |
| 71 | presence_check roxygen | link record supports a cell and is named among its sources | holds | `R/lnk_presence_check.R:146` |
| 72 | research barrier_rules header and §"Which crossings" line 50 | default shipped status until #557; one row reproduces the set | holds | rules CSVs; barrier_copies_386 (pre-existing) |
| 73 | research barrier_rules line 71 | field-assessment paragraph | holds | rows 14-27 |
| 74 | research barrier_rules line 59 (copy of a changed fact) | "What `default` runs …: the province's result, as its one rule" | **does not hold** | see finding 1 |
| 75 | research species_presence line 125 | DUNC rests on the copy and one CT-coded bcfishobs record, a 1913 release that does not count | holds | standin_trace_DUNC.csv last row (only CT/CCT/ACT/CT/RB record; `Releases Database:`) |
| 76 | NEWS | "A row rules one crossing: …, or, with no PSCIS id, the modelled crossing it names **and** the PSCIS crossing the build matched to it" | **does not hold** as worded | see finding 2 |
| 77 | NEWS | `observations_link_check.R` runs the DB refusals and lists candidates | holds | script steps 2 and 3 |
| 78 | NEWS | stand-ins traced each difference: two CH records lift a gradient barrier in ADMS and give code 2 below it | holds | rows 38-42 |
| 79 | measures roxygen title (copy of a changed fact) | "returns one row per record of `bcfishobs.observations`" | **does not hold** | see finding 6 |
| 80 | pretest_inputs.csv | new map rows for the two files | holds | rows added; `crossings`, `observations`, `obs_upstream`, `gradient`, `segments` are existing inputs |

## Findings

- **[severity: fragile]** `research/barrier_rules.md:59` — the section on which crossings are barriers still says, in present tense, "**What `default` runs (owner's decision, 2026-12-01, #341, #535): the province's result, as its one rule.**" Since this branch `default` runs three rules, and where one of our rows joins a crossing our result decides in place of the province's (`configs/default/parameters_barrier_rules.csv`). Lines 50 and 71 of the same file were revised; this copy of the fact was not. Line 65's "No crossing rule file changed" belongs to #535 and now reads as current too.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** `NEWS.md` (#552 bullet, "Our own field assessments") — "A row rules one crossing: the PSCIS crossing it names, or, with no PSCIS id, the modelled crossing it names and the PSCIS crossing the build matched to it." The "and" names two crossings inside a sentence that says one. The code joins whichever of the two is in `crossings`, and refuses a row that would join both (`.lnk_crossing_assessments_link_join`, the `two` check). RUNBOOK, the research file and the dictionary say "or". The CLAUDE.md fact "a `stream_crossing_id` alone, else the modelled crossing and the PSCIS crossing the build matched to it" has the same "and".
  - **Rule:** none
- **[severity: fragile]** `RUNBOOK.md` §7 "Link's own records" bullet — "Neither the knowledge repository nor link reads the other at run time" is wider than what is true. `data-raw/habitat_validate_inputs.R:17` reads the knowledge repository's FISS snapshots (`LNK_KNOWLEDGE_DIR`) in a link validation run. And other parts of this RUNBOOK and CLAUDE.md describe knowledge reading link's persisted tables. What holds is narrower: no modelling run reads knowledge's records, and a record judged there enters link only as a reviewed row.
  - **Rule:** none
- **[severity: fragile]** `data-raw/logs/observations_link_542/README.md:3` and `data-raw/logs/field_assessments_557/README.md:3` — the build window "2026-12-02 22:19 UTC to 2026-12-03 00:20 UTC" is an hour long at the end. The last committed build log, `build_BULK_default_standin.log`, was written at 16:20 -0700 (this host's offset, `TZ=America/Vancouver date +%z` is `-0700`), which is 23:20 UTC on 2026-12-02. The start, 15:19 -0700, was converted correctly. Round 3's row 50 read the same mtimes and passed the value. The other values on the line, `bcfishobs.observations` 375,959 rows and fresh 0.57.1, have no committed producer: no log, CSV or script output holds them.
  - **Rule:** none
- **[severity: fragile]** `data-raw/logs/observations_link_542/standin_diff.R:3-4` ("the scratch bundle holding stand-in rows (never committed; link-552-scratch/standin)") and `standin_bundle/config.yaml:2` ("Never committed.") — since round 4 the bundle's three files are committed in `standin_bundle/`, and the README cites them there. Both sentences are now false. The README's "never part of the package" is the accurate form.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** `R/lnk_presence_measures.R:3-4` — the description still says the function "returns one row per record of `bcfishobs.observations`". The branch added `observations =`, so it measures the relation passed, the bundle's own records included, as the new `@param` says. The driver checks the result against that relation's keys (`data-raw/wsg_species_presence_check.R`, the `setequal()` after the measures). This is a copy of a fact the branch changed.
  - **Rule:** code-check.md "Documentation Staleness"

No code defect found. The code paths behind every claim the table marks "holds" were read: placement, refusals, the join and its two refusals, staging, the rule sources, the vocabulary and the presence readers.

index, diff and changed files read from file
