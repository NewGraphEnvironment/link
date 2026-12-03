# Code-check round 3, #552 (whole branch)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under "## Mechanisms" (table rows skipped). Under "Rules that stand alone": none read in full (the index lines checked; none names a shape this diff uses beyond the mechanisms).
- code-check-r.md, read by heading: "Postgres row order is never fixed unless the query fixes it, …", "`match()` treats NA as a matchable VALUE, …", "A database driver's value is not a base R type — and it fails twice", "Tests that silently do not run", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". About 165 headings not read.
- code-check-spatial.md, read by heading: "FWA `upstream_route_measure` misses the next segment's start", "A relation between FWA watershed codes is not a place". About 138 headings not read.
- code-check-shell.md: no heading read in full (build.sh is one `set -euo pipefail` loop with a subshell `cd … &&`; index lines checked). About 95 headings not read.

## Mechanism

One assumption produced every round's findings: **a sentence is written from what the author saw or meant, at a wider scope than the artifact that records it.** Two lists are kept by hand and agree only where someone re-derived them: the claims in the prose, and what the committed CSVs, scripts and code actually hold. The three shapes it takes:

1. **The sample stated as the population.** A property measured on the cases at hand (two crossings, the gap seen in one fixture, three groups) is written as "only", "every" or "exactly" over all of them. Rounds 1 and 2 found it as "nothing else", the empty-table "every persisted table", "feeds everything". It reaches here: the per-crossing "only" (finding 2).
2. **The console reading recorded as evidence.** A number or value looked at live (an access value, a segment's upper end, a barrier id, a record's year) goes into a README whose committed CSV holds only the row's line, start and count. Round 2 found three. It reaches four more places (finding 1).
3. **The code's common case written as its rule.** Round 2's placement bug was this in code: segments were taken to tile the line, `[downstream, upstream)`. The fix carries each top to the next segment's start, and the prose names that "FWA's millimetre gap". The code bounds nothing, so the prose describes the case seen on a full FWA load (gaps up to 9.3 mm per the spatial checklist), not the rule. On a full load the two agree, so no finding (see Edge cases).

Where it reaches: every proof README sentence that states a value, every "only"/"exactly" in NEWS, CLAUDE.md, RUNBOOK §2a, research/barrier_rules.md, and every hand-kept `file:line` in a dictionary row the branch edited (finding 3).

## Claim table

Candidate set: each fact-stating sentence the branch wrote or changed in the in-scope prose, plus its copies.

| # | file:line (approx.) | claim | verdict | evidence |
|---|---|---|---|---|
| 1 | NEWS #552 b1 | observations_link.csv ships header only | holds | `overrides/observations_link.csv` (1 line) |
| 2 | NEWS b1 | a counting row placed from line and measure, read beside bcfishobs as one relation | holds | R/lnk_observation_records.R `.lnk_observation_source()`, `UNION ALL` return |
| 3 | NEWS b1 | feeds the observation tables, top-per-species breaks, code 2, lifts and evidence | holds | R/lnk_pipeline_prepare.R:355-363 (src into obs_province and observations) |
| 4 | NEWS b1 | presence check and measures read it; `lnk_habitat_validate()` reads the provincial table alone | holds | data-raw/wsg_species_presence_check.R:96,138; R/lnk_habitat_validate.R:281 default |
| 5 | NEWS b1 | a row naming a held provincial key counts nowhere | holds | `.lnk_observation_source()`: `rows[is.na(observation_key_province), ]` |
| 6 | NEWS b1 | a malformed row is refused before a run opens | holds | `.lnk_observations_link()` from `.lnk_observation_species_map()` (:82), reached by `lnk_vocabulary_resolve` (R/lnk_vocabulary.R:293) |
| 7 | NEWS b1 | a key the database lacks, on no segment, or in another group fails each group's prepare | holds | `gone`, `off`, `wrong` refusals in `.lnk_observation_source()`, called from prepare |
| 8 | NEWS b1 | observations_link_check.R runs those refusals and lists candidates | holds | data-raw/observations_link_check.R:44, `near` query |
| 9 | NEWS b2 | a row rules the PSCIS crossing it names, or the modelled one and the PSCIS matched to it | holds | `.lnk_crossing_assessments_link_join()` three branches; R/lnk_crossings_union.R:78-81 drops matched modelled |
| 10 | NEWS b2 / CLAUDE.md | default replaces `status` with `dam_status`, `status_unassessed`, `field_assessment`; bcfishpass keeps `status` | holds | default/parameters_barrier_rules.csv |
| 11 | NEWS b3, CLAUDE.md, RUNBOOK §2a, research/barrier_rules.md, field README | DUNC, ADMS, BULK digest equal to 0.102.0 under both configs in every persisted table but the logs | holds | equal_default.csv 57/57 TRUE (19 tables x 3), equal_bcfp.csv 48/48; `git show db120891:DESCRIPTION` 0.102.0 |
| 12 | NEWS b3, field README, obs README | three rules mark exactly the crossings `status` did (DUNC 1,606/1,740, ADMS 3,541/3,615, BULK 4,907/5,578, 0 disagreeing) | holds | equal_default_marks.csv |
| 13 | NEWS b3 | no token moves | holds | R/lnk_vocabulary.R:305-307 drops `barrier` rules from the acc spec; records are vintage |
| 14 | NEWS b3 | two chinook records lift a gradient barrier in ADMS and give code 2 below it | holds | standin_ADMS.csv barrier_overrides 7 rows at 356246598/120; streams_access rows on 8 lines |
| 15 | NEWS b3 | a passable assessment … moves only the below-barrier totals of the barrier beneath it | does not hold as stated | aggregate.R:22-34 computes totals for two crossings only (finding 2) |
| 16 | CLAUDE.md fact 1 | placed by line and measure; half-open; lower segment in an overlap; top carried across the mm gap; ST_LocateAlong clamped; never FWA_LocateAlong | holds on a full FWA load | placement SQL; the carry is unbounded (Edge cases) |
| 17 | CLAUDE.md fact 2 | ADMS GRADIENT-22864 gained 14 evidence rows and no lift | holds in substance; barrier id unrecorded | standin_ADMS.csv: 14 rows at 356333292/1355, no override row there; the id appears in no committed file (finding 1) |
| 18 | CLAUDE.md fact 3 | `.lnk_barrier_rules_apply()` refuses two rows on one crossing and one row on two; 2 such ids in BULK, each xref beside snap | holds | `dup`/`two` queries reached through `spec$prepare`; shared_modelled_ids.csv (1801466, 1804117) |
| 19 | CLAUDE.md fact 3 | a field_assessment rule scoped to CABD or `*` is refused | holds | R/lnk_barrier_rules.R `fa_scope` |
| 20 | CLAUDE.md fact 4 | a passable assessment moves a barrier-below mark only where its crossing was the lowest; so only 57793's below-next-barrier totals moved | first half holds (mechanism); "only 57793's" does not hold as measured | trace_BULK.csv; aggregate.R scope (finding 2) |
| 21 | CLAUDE.md | Mechanics RUNBOOK §7 (record rule, copies and overlays), §2a, §5, §6b | holds | RUNBOOK hunks at 136, 172, 825, 1161, 1889, 2016 |
| 22 | RUNBOOK §2a | pscis_assessment applies_to PSCIS only | holds | R/lnk_barrier_rules.R `pa_scope` |
| 23 | RUNBOOK §2a | crossing table checked from `.lnk_barrier_rules()`, so a bad row stops before a run opens | holds | `.lnk_crossing_assessments_link(loaded)` in `.lnk_barrier_rules()`; vocabulary:305 |
| 24 | RUNBOOK §2a | staged whenever the file is declared, rows or none | holds | `.lnk_crossing_assessments_link_stage()` returns only on NULL |
| 25 | RUNBOOK §2a | unmatched: both crossings exist, our row rules only the modelled one | holds | join branch 3 needs a `<schema>.pscis` row |
| 26 | RUNBOOK §2a | a crossing with no row reads NULL | holds | LEFT JOIN in rules |
| 27 | RUNBOOK §2a | empty table: no barrier moved; `barrier_rule_id` names, logged rule set, `config_hash` changed | holds | equal_*.csv; marks.csv names |
| 28 | RUNBOOK §2a | crossing_assessments_link_check.R lists rows assessed since and rows on unmatched modelled crossings | holds | the script's `later` and `unmatched` queries |
| 29 | RUNBOOK §5 | presence check on bcfishobs and bundle rows; measures take the relation | holds | wsg_species_presence_check.R:96,138 |
| 30 | RUNBOOK §6b | observations_link and crossing_assessments_link get no token | holds | as 13 |
| 31 | RUNBOOK §7 | records counted under the same rule, cell and exclusions; staged LIKE in `<schema>.observations_link`; relation text | holds | code |
| 32 | RUNBOOK §7 | lower one in a millimetre overlap; top carried across FWA's millimetre gap | holds on a full load | as 16 |
| 33 | RUNBOOK §7 | no counting row: plain table name, same SQL | holds | early returns |
| 34 | RUNBOOK §7 | the checks stop the vocabulary before a run opens | holds | as 6 |
| 35 | RUNBOOK §7 | `lnk_habitat_validate()` and one-off producers still read the provincial table | holds | R/lnk_habitat_validate.R:281 |
| 36 | RUNBOOK §7 copies | the two new files are provenanced `source: link (hand-authored; ...)`, never sync-selected | holds | default/config.yaml:294,299 |
| 37 | research/barrier_rules.md | `bcfishpass` one row; default's three select the same set while empty | holds | as 11, 12 |
| 38 | research/barrier_rules.md | keyed by stream_crossing_id alone, else modelled; matched → PSCIS; unmatched → modelled only | holds | as 9, 25 |
| 39 | research/barrier_rules.md | a row changes the barrier set by its own crossing alone; marks, codes and per-crossing totals move only where that crossing was the next human-made barrier; never access | holds | one row per crossing (refusals); access past natural barriers only |
| 40 | research/species_presence.md:125 | the Duncan cutthroat can be a reviewed row, counted by the model and the check | holds | as 3, 29 |
| 41 | research/species_presence.md:125 | the one bcfishobs cutthroat record in DUNC is a release that does not count | holds | presence_check_402/disagreements.csv DUNC CT: 1 record, 1 release |
| 42 | research/species_presence.md:125 | … a 1913 release | year unrecorded | only planning/active/findings.md:71 (finding 1) |
| 43 | default/README.md, overrides/README.md | four files in overrides are link's own | holds | config.yaml provenance: overlay, exclusions_link, observations_link, crossing_assessments_link |
| 44 | dictionary_observations_link.csv | each column's required/empty rule and consumer | holds | `.lnk_observations_link()` checks per column |
| 45 | dictionary_observations_link.csv downstream_route_measure | a measure on no segment is refused; a millimetre overlap takes the lower | holds on a full load | as 16 |
| 46 | dictionary_crossing_assessments_link.csv | ids, required fields, codes, one row per crossing | holds | `.lnk_crossing_assessments_link()`; join refusals |
| 47 | dictionary_parameters_barrier_rules.csv source_table | three sources, scopes, refusal with no file, NULL matches only is_null | holds | R/lnk_barrier_rules.R |
| 48 | dictionary_wsg_species_presence_review.csv | refs R/lnk_presence_check.R:450-458 | holds | lines 450-458 name each column in order |
| 49 | dictionary_parameters_fresh.csv access_gradient_max | refs R/lnk_pipeline_prepare.R:746 and R/lnk_barriers_unify.R:139 | :746 holds; :139 does not | unify:139 is `for (sp in species) {`; the read is :140 (finding 3) |
| 50 | obs README env | 22:19 to 00:20 UTC; main db120891 0.102.0; branch 8c51bddd | holds | log mtimes 15:19-16:20 at UTC-7 (`date +%z`); both commits ancestors |
| 51 | obs README | DUNC stand-in at 3,400 m: only difference the segment from 3,276 cut at 3,400 | holds | standin_DUNC.csv |
| 52 | obs README | … the segment [3,276, 3,515) | upper end unrecorded | standin_DUNC.csv holds starts only (finding 1) |
| 53 | obs README | no record on that line; an earlier placement at 8,100 m on line 356569776 cut nothing | unrecorded | no committed file (finding 1) |
| 54 | obs README | GRADIENT-13602 (119.7 m) | measure holds, id unrecorded | standin_ADMS.csv streams 119.685; overrides at 120 |
| 55 | obs README | barrier_overrides +7 at 120 m: CH CM CO PK SK ST and BT by `salmon`; RB not lifted | holds | standin_ADMS.csv overrides and evidence rows (`salmon` rule on BT) |
| 56 | obs README | evidence +28: 14 at 120 m, 14 at line 356333292, 1,355 m | holds | standin_ADMS.csv evidence cell tallied |
| 57 | obs README | 182 segments on 8 lines below move | count holds | branch side: 183 rows on 8 lines, less the segment at 119.685 |
| 58 | obs README | … move CH 1 to 2 and nothing else; above: CH 0→2, BT CO PK SK 0→1, has_barriers_ch_dnstr cleared, RB 0 | values unrecorded | standin_ADMS.csv `rows` is NA for streams_access (finding 1) |
| 59 | obs README | streams, habitat, mapping code differ only on line 356246598 above the barrier | holds | standin_ADMS.csv |
| 60 | field README | branch and stand-in identical but `barriers`, which loses 1001800041 (POTENTIAL, line 360887375, 7,519 m) | holds | standin_BULK.csv |
| 61 | field README | 55 segments above sit above PSCIS 57793 (BARRIER, the same line, 1,947 m) | holds (line not recorded, implied by `fwa_downstream`) | trace_BULK.csv |
| 62 | field README | per-crossing values for 57793 (14.611; 5.599→6.322; 5.812→8.257; 6.205→9.208) and species lists | holds | aggregate_BULK.csv |
| 63 | field README | the crossing itself has no row in the stand-in build | holds for aggregate.R's input only | agg_x drawn from `barriers` (finding 2) |
| 64 | field README | 2 modelled crossings with two PSCIS each (snap + xref) | holds | shared_modelled_ids.csv |

## Findings

- **[severity: fragile]** data-raw/logs/observations_link_542/README.md:9, :11, :14-15; CLAUDE.md (2026-12-03 block, second fact: the barrier id); research/species_presence.md:125 — values recorded from a live reading, with no committed producer. `standin_diff.R` writes, per table, only a row's line, its smallest and largest start and a count (`rows` NA for any table keyed by segment), so `standin_ADMS.csv` and `standin_DUNC.csv` cannot show: the segment's upper end "3,515"; "no record on that line" and the earlier 8,100 m run on line 356569776; the barrier ids "GRADIENT-13602" and "GRADIENT-22864"; and every access value ("CH 1 to 2 and nothing else", "CH 0 to 2 and BT, CO, PK and SK 0 to 1", "`has_barriers_ch_dnstr` cleared", "RB stays 0"). The year of the Duncan release ("a 1913 release") is only in planning/active/findings.md:71. Round 2 found three numbers of this kind; these are the rest. Commit the values (have `standin_diff.R` keep the differing rows, or a small query of the access columns on those lines, and the barrier id beside each measure), or drop them from the prose.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** CLAUDE.md (2026-12-03 block, last fact): "so only 57793's below-next-barrier totals moved"; NEWS.md #552 third bullet: "moves only the below-barrier totals of the barrier beneath it"; data-raw/logs/field_assessments_557/README.md ("The crossing itself has no row in the stand-in build"). `aggregate.R:22-34` builds its crossing set from `barriers` and limits it to the two ids `1001800041` and `57793`. So the proof measured two crossings, and the sentences state a result over all of them. `lnk_aggregate()` in use takes every crossing (CLAUDE.md's own example passes `working_<wsg>.crossings` with `barriers_anthropogenic`). There, any crossing that is not a barrier, on line 360887375 between 1,947 m and 7,519 m, had 1800041 as its next barrier upstream, so its below-next-barrier totals move too, unmeasured. 1800041 itself keeps a row, as a crossing that is not a barrier. research/barrier_rules.md's wording ("only where that crossing was the next human-made barrier") is the mechanism and holds. Narrow the copies to it ("the crossings whose next barrier up it was: of the two measured, 57793"), or run `aggregate.R` over the group's crossings.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** inst/extdata/configs/dictionary_parameters_fresh.csv, row `access_gradient_max` (rendered into inst/extdata/configs/README.md): of its two refs, the branch re-pointed `R/lnk_pipeline_prepare.R:522` to `:746` (round 1b, "points at the line that reads it"). It left `R/lnk_barriers_unify.R:139` in the same cell, which reads `for (sp in species) {`; the column is read at :140. This half of the cell was already stale on main, but it sits in the cell the branch re-checked.
  - **Rule:** code-check.md "One fact derived twice"

## Edge cases of the round-2 placement fix (checked, nothing reported)

- **Last segment on a line:** `lead()` is NULL, and `GREATEST` ignores NULL, so `seg_top` is the segment's own upstream measure. A measure at or above it is refused as on no segment: loud, correct.
- **Ties in `downstream_route_measure`:** both the window and the outer pick order by `downstream_route_measure, linear_feature_id`. The first tie's `lead` equals its own start, `GREATEST` keeps its upstream, and `LIMIT 1` takes the lower id: deterministic.
- **Overlapping segments:** the next start falls below the current upstream, so `GREATEST` keeps the upstream. A point in the overlap takes the lower start, as documented.
- **A line in two groups:** the window spans every loaded segment of the line, whatever its group. The group check then compares the chosen segment's group with the row's: correct.
- **Clamp and the NULL point:** `LEAST(measure, upstream_route_measure)` moves only a gap measure onto the segment's end. Where the geometry's M range does not reach a measure, `ST_LocateAlong` is empty and the row is refused (`no_point`): loud.
- **Unbounded carry:** nothing limits `seg_top` to a millimetre gap. On a full FWA load the gaps run 1 mm to 1 cm (by up to 9.3 mm, per the spatial checklist), so the prose describes what runs. On a database holding only some groups' FWA (RUNBOOK:1658 names one as a follow-up), a measure in an unloaded stretch between loaded segments is carried onto the segment below. Such a row is refused as "not its segment's group" (a misleading message, but loud), unless its own group is the lower segment's. The same partial load refuses, in every group on that host, any link row whose line it lacks, which provincial records never needed. Whether any run host holds partial FWA is not settled here; noted, not reported.
- **Stage table shape:** `bcfishobs.observations` is created with only `observation_key` NOT NULL (data-raw/snapshot_bcfp.sh:278-312), so `CREATE TABLE … (LIKE …)` and the partial-column INSERT cannot meet a NOT NULL column. Varchar widths (`species_code` 6, `source` 1000, `source_ref` 4000) refuse an over-long value loudly.

index, diff and changed files read from file
