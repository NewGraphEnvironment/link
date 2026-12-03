# Code-check round 1b (data-raw, dictionaries, prose) — link#552

## Checklist read

- code-check-python.md: in full.
- code-check.md: every H3 under "## Mechanisms" read in full (prose, table rows skipped): A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Standalone rules and Security sections not read (none matched a shape in this scope beyond the index line).
- code-check-r.md: read by heading from the index; no full sections opened beyond the index lines for `on.exit()` at top level, `sub()` single replacement, `system2()`, `match()`/`%in%`, `information_schema` lookup, Postgres row order, `[[`/`$` partial matching (index sentences sufficed); remaining headings not opened (about 140).
- code-check-shell.md: read by heading from the index (set -e/pipefail, `&` binding, failed `cd`, heredoc); none opened in full; remaining headings not opened (about 110).
- code-check-spatial.md: read by heading from the index (FWA measure overlaps, `upstream_route_measure` gap); none opened in full; remaining headings not opened (about 120).

## Findings

- **[severity: fragile]** NEWS.md:32 — "one naming a key the database lacks, a row on no segment or in another group, and a malformed row are refused before a run opens." Only the malformed-row checks (`.lnk_observations_link()`, reached from the vocabulary through the record-rule spec) run before the run's log row opens. The three database refusals live in `.lnk_observation_source()`, which `lnk_pipeline_prepare()` calls; `lnk_pipeline_run()` opens the log row (`.lnk_log_run_start()`, R/lnk_pipeline_run.R:203) before setup, load and prepare. `data-raw/observations_link_check.R`'s own header says so ("A run makes these in prepare, in every group"), and RUNBOOK §7 words it correctly. The NEWS sentence tells an operator a bad row cannot open a run, when it fails every group in prepare after its log row is open.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/observations_link_542/README.md:13 — "a barrier below them that provincial records had already lifted for the same eight species". The committed `standin_ADMS.csv` evidence rows at GRADIENT-22864 (line 356333292, 1355) are 14 = 7 species (BT, CH, CM, CO, PK, SK, ST) x 2 records, matching the 7 new `barrier_overrides` rows the line above lists. Seven, not eight.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/observations_link_542/README.md:14 — "the segment above GRADIENT-13602 moves CH 0 to 2 and BT, CO and SK 0 to 1 ... RB stays 0". PK is lifted at that barrier too (its `barrier_overrides` row is in the CSV; PK's `access_gradient_max` 0.15 equals CH's) and PK is classified in ADMS under `default` (`equal_default.csv`: `streams_habitat_pk` ADMS 15,780 rows). In `standin_ADMS.csv` PK's habitat row at 119.685 differs between branch and stand-in exactly as BT's, CO's and SK's do, while unlifted RB's does not (only the new 450 m piece appears); habitat rows carry `accessible`, so PK's access moved as well. The list omits PK.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/field_assessments_557/README.md:12 — "its below-next-barrier totals grow ... (BT, CO and RB spawning 5.599 to 6.322 km; ...)". `aggregate_BULK.csv` shows `spawning_belowupstrbarriers_km` moving 5.599 to 6.322 for CM and PK as well (CH and ST stay 1.778). The list reads as complete and is not; the rearing list in the same sentence is complete.
  - **Rule:** none

- **[severity: fragile]** research/barrier_rules.md:71 — "A row moves the marks, codes and totals of its own crossing and nothing else, never access." The committed evidence contradicts it: the BULK stand-in row on modelled crossing 1800041 moved the below-next-barrier totals of a different crossing, PSCIS 57793 (`aggregate_BULK.csv`; field README line 12; CLAUDE.md's own fact "only 57793's below-next-barrier totals moved"). A passable assessment changes the totals of the next barrier downstream, which is the effect the sentence rules out.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** inst/extdata/configs/dictionary_parameters_fresh.csv:3 (and the rendered configs/README.md row) — the branch re-points `access_gradient_max`'s `consumed_by` from `R/lnk_pipeline_prepare.R:522` to `:530`, but line 530 is inside `.lnk_pipeline_prep_locate()`'s SQL (`FROM (`) and names no `access_gradient_max`; the column is read at lines 746 and 876. The old `:522` was already stale on main (main reads it at 738), and the edit shifted the stale number by the lines this branch added rather than re-deriving it, so the dictionary now publishes a second wrong line.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** data-raw/wsg_species_presence_check.R:420 — the run stamp still reads `"bcfishobs.observations rows: %d"`, but `records` now comes from `obs_src` (bcfishobs plus the bundle's counting rows, line 96-101). Once `observations_link.csv` holds a counting row, the stamp labels the union count as the provincial table's row count, so a reader comparing it with the bcfishobs load (as the research file's "bcfishobs 375,962 rows" does) gets a wrong provenance figure.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/field_assessments_557/README.md:5 and NEWS.md:34 — "so only `log_parameters_barrier_rules` and the log row's `config_hash` move" / "only the logged rule set, each crossing's `barrier_rule_id` name and `config_hash` move". `equal.R` excludes every log table (`table_name NOT LIKE 'log%'`), so the proof never compared the log tables; the "only" is unmeasured. Under `bcfishpass`, whose rule file and config did not change, neither `log_parameters_barrier_rules` nor `config_hash` should move at all, so the sentence placed right after "48 of 48 under `bcfishpass`" also over-states what moved there.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/species_presence.md:125 — "Since #542 a reviewed row of `default`'s `overrides/observations_link.csv` records it, counted by the model and the check ..." states in the present tense that a row records the Duncan sighting; the same sentence then says the table ships header-only and the DUNC cell still rests on the copy. No such row exists (the committed CSV is the header alone). Reword as "can record it once ...".
  - **Rule:** none

index, diff and changed files read from file
