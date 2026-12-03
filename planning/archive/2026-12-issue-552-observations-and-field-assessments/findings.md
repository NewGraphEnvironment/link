# Findings — Backlog move 28: A link-owned table of fish observations, and a barrier rule that reads our own field assessments (#552)

## Issue context

**If we do it:** fish records the provincial database does not hold (our surveys, colleagues' data, the literature) count in link the way bcfishobs records do, each with its source. A bundle's barrier rules can also read what our own crews measured at a crossing, beside the province's PSCIS assessment. **If we never do:** such a record can only be written into a presence tracker's story, where nothing reads it. A crossing we have assessed and the province has not yet published is ruled on its modelled type.

Backlog move 28 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 28.

## Batch 37: A link-owned table of fish observations

**Why here:** one new bundle file and its reader, before any row is added; the owner asked for it at move 22's gate.
**Touches:** a new `inst/extdata/configs/default/overrides/observations_link.csv`, `inst/extdata/configs/default/overrides/README.md`, `inst/extdata/configs/default/config.yaml`, `R/lnk_observation_records.R`, `R/lnk_presence_check.R`, `R/lnk_pipeline_prepare.R`, `R/lnk_pipeline_break.R`, `R/lnk_pipeline_access.R`, `R/lnk_vocabulary.R`, `data-raw/snapshot_bcfp.sh`, `tests/testthat/test-lnk_observation_records.R`, `tests/testthat/test-lnk_vocabulary.R`, `RUNBOOK.md`, `research/species_presence.md`, `inst/extdata/vocabulary.csv`
**Decided at the gate:** its shape (a bundle file beside the exclusions, or a dataset loaded beside bcfishobs) and columns; what it feeds (the presence check only, or also the breaks, code 2 and the lifts, which moves the `cut` and `acc` specs with every row); how a source is cited; the first row, the Duncan cutthroat sighting, whose date and place come from the owner. The knowledge repository is building per-stream record sets from the literature and from our own eDNA beside the Province's observations (an open-issue search there for "observations"): the plan decides whether this table reads them or they read it. Waits on move 23, which writes `inst/extdata/vocabulary.csv`, move 26, which edits the token pins' test, and move 27 (`RUNBOOK.md`); moves 12, 15 (`data-raw/snapshot_bcfp.sh`) and 29 wait on this move.

| issue | title |
|---|---|
| #542 | A link-owned table of fish observations: our surveys, colleagues' data and the literature |

## Batch 40: A barrier rule reads our own field assessments

**Why here:** batch 37 decides the shape of a link-owned record table, which is #557's first question, and both edit the bundle's override files; one gate settles both tables. Split from move 23, so it joins a move other than that one.
**Touches:** `R/lnk_barrier_rules.R`, `R/lnk_pipeline_crossings.R`, `R/lnk_pipeline_load.R`, `tests/testthat/test-lnk_barrier_rules.R`, `tests/testthat/test-lnk_pipeline_load.R`, `inst/extdata/configs/dictionary_parameters_barrier_rules.csv`, `inst/extdata/configs/default/parameters_barrier_rules.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default/overrides/README.md`, a new `inst/extdata/configs/default/overrides/crossing_assessments_link.csv`, `data-raw/pretest_inputs.csv`, `data-raw/regen_provenance.R`, `RUNBOOK.md`, `research/barrier_rules.md` (for a bundle-file answer; another answer re-runs `lanes` at the plan)
**Decided at the gate:** the table (its own bundle file, or batch 37's table widened) and its key to a crossing (`stream_crossing_id` where one exists, else a modelled crossing id or a position); how a row is told from the province's once it is published; where both have assessed a crossing, which the rules read. A `barrier` rule moves barrier-below marks, mapping codes and per-crossing totals, never access, so it moves no `acc` spec.

| issue | title |
|---|---|
| #557 | A barrier rule can read our own field assessments of a crossing |

### #542: A link-owned table of fish observations: our surveys, colleagues' data and the literature

**If we do it:** fish records the provincial database does not hold (our own surveys submitted but not yet loaded, colleagues' data, records found in the literature) count in link the way bcfishobs records do, each with its source. **If we never do:** such a record can only be written into a presence tracker's story, where nothing reads it, and a cell resting on it cannot be told apart from one resting on nothing.

Split out of backlog move 22 (#534), from #515's last cell: the owner saw a cutthroat in the Duncan on a snorkel survey, and asked at the plan gate (2026-11-29) for it to be recorded as a dated observation. link has no table of its own observations that a run reads. The owner's note: we hold a fair amount of fish data that does not appear in the provincial system even though it was submitted, and the same file could take other datasets, from colleagues and from literature searches.

## Today

- Every record a run counts is bcfishobs's (`<schema>.observations`, `observations_province`), filtered by `.lnk_observation_exclusion_keys()`: the bcfishpass copy `observation_exclusions.csv` plus link's own `observation_exclusions_link.csv` (#472). link can take records out, never add one.
- The record rule (`species_pooling.csv`, RUNBOOK §7) decides which codes count as which species; the presence check (`.lnk_presence_check()`) reads the same records.

## To decide

- Its shape: a bundle file (`overrides/observations_link.csv`, as the exclusions are), or a dataset loaded into the database beside bcfishobs; which columns (species, date, position on the network or a point, source and citation, who recorded it, life stage).
- What it feeds: the presence check only, or also the observation breaks, code 2 and the barrier lifts. Feeding the model moves the cut and acc specs whenever a row is added.
- How a source is cited, and whether a record from a report waits for its Zotero entry.

## First row

The Duncan cutthroat sighting: date and place to come from the owner.

Relates to #515, #534, #472, #402.

### #557: A barrier rule can read our own field assessments of a crossing

**If we do it:** a bundle's `parameters_barrier_rules.csv` can count a crossing as a human-made barrier, or not, on what our own crews measured there, beside the province's assessment. **If we never do:** a rule reads only the crossing row and the province's PSCIS assessment, so a crossing we have assessed and the province has not yet published is ruled on its modelled type.

Split from move 23 (#535), which settled what `default` runs on the sources that exist (#341). Placed in move 28 (#552), batch 40, by the 2026-12-02 backlog pass (#561).

- **A table to read.** link holds no field-assessment table. Decide what it is (a link-owned table loaded from our submissions, or the observations table #542 asks for, widened), its key to a crossing (`stream_crossing_id` where one exists, else a modelled crossing id or a position), and how a row is told from the province's once it is published.
- **A source in the registry.** `.lnk_barrier_rule_sources` (`R/lnk_barrier_rules.R`) takes one more entry: table, alias, join, derived columns. A row reading it must be scoped so a crossing with no field assessment reads NULL and matches only `is_null`, as the PSCIS source is.
- **Which wins.** Where both the province and we have assessed a crossing, say in the rules, not in code, which is read.
- **Proof.** A fixture crossing ruled differently by a field row, in the four barrier sets; a bundle declaring no such rule reproduces today.

## What the code holds today (read 2026-12-02 at `db120891`, link 0.102.0)

### The fish records

- **One build point.** `.lnk_observation_table_build()` (`R/lnk_observation_records.R`) writes `<schema>.observations` (the group's own records) and `<schema>.observations_province` (every group's) by `SELECT o.* FROM <observations> o JOIN (VALUES <the record rule>)`, called twice from `.lnk_pipeline_prep_observations()` (`R/lnk_pipeline_prepare.R`). The source is interpolated as `FROM %s o`, so a parenthesised subquery works where a table name does.
- **Every model reader reads those two tables.** The breaks (`.lnk_pipeline_break_obs()`, `<schema>.observations`), code 2 (`lnk_pipeline_run()` passes `<schema>.observations_province`, and `<schema>.observations` as the gate under `group_gated`), the lifts and their evidence (`lnk_barrier_overrides()` on `<schema>.observations_province`).
- **The readers outside the model read the provincial table directly:** `data-raw/wsg_species_presence_check.R` (three queries), `.lnk_presence_measures()` (its statement names `bcfishobs.observations`), `lnk_habitat_validate()` (an `observations` argument, the provincial table by default), and one-off producers under `data-raw/`.
- **The provincial table's layout** (local fwapg): 34 columns, `observation_key` text, 10 hex characters on all 375,959 rows, all distinct. The model's readers use `observation_key`, `species_code`, `watershed_group_code`, `observation_date`, `blue_line_key`, `downstream_route_measure`, `wscode`, `localcode`; the presence measures also read `geom` (Z), `linear_feature_id`, `waterbody_type`, `waterbody_identifier`, `source`, `source_ref`.
- **The Duncan holds one cutthroat record today,** a 1913 release (`dab923d8c4`), so the cell kept present at move 22 rests on the owner's sighting alone.
- **The record rule reads presence columns, so a cutthroat record cuts streams in a group that marks CT present** even though `default` models no CT access column: the first row can move one break in DUNC and no access value.
- **Records are data in the vocabulary.** `.lnk_vocabulary_spec_cut()` and `.lnk_vocabulary_spec_acc()` digest the record rule, the presence table and the lift rules; no record, and neither exclusion file, is in a spec. `.lnk_vocabulary_barrier_inputs` holds the three files whose presence is method.
- **A link-owned bundle file is registered in five places** (`observation_exclusions_link.csv` is the pattern): the bundle's `files:` entry with `read_as: text`, its provenance entry (`source: link (hand-authored; ...)`), `data-raw/regen_provenance.R`, `data-raw/pretest_inputs.csv`, and `overrides/README.md`. `default_tuned`, `default_parent` and `default_minimal` extend `default` and inherit it; `bcfishpass` does not.
- **Dictionaries are discovered by name:** every `inst/extdata/configs/dictionary_*.csv` renders into `configs/README.md`, and `test-dictionaries.R` fails a stale render.

### The crossings

- **`<schema>.crossings` is keyed by `aggregated_crossings_id` and `crossing_source`** (`R/lnk_crossings_union.R`): a PSCIS crossing's id is its `stream_crossing_id`, a modelled crossing's is `modelled_crossing_id + 1000000000`, a dam's its `dam_id`. A modelled crossing a PSCIS crossing is matched to is left out of the union (`<schema>.pscis.modelled_crossing_id`), so a crossing changes source when the province publishes it.
- **`.lnk_barrier_rule_sources` holds two sources,** the crossing row and `pscis_assessment` (a `LEFT JOIN` on PSCIS crossings; derived `slope_length`). `.lnk_barrier_rules()` refuses a `pscis_assessment` row scoped beyond PSCIS, and `.lnk_barrier_rules_apply()` refuses two assessments for one crossing and passes the province's table as an argument.
- **Rules already express precedence:** rows sharing a `rule_id` are ANDed, rule ids are ORed, each condition is `COALESCE(..., false)`, so NULL matches only `is_null`.
- **`lnk_pipeline_load()` stages bundle tables into the working schema** (`crossing_fixes`, `pscis_fixes`) before `lnk_pipeline_crossings()` runs.
- **`user_crossings_misc` reaches no output,** so a crossing in neither PSCIS nor the modelled crossings cannot be ruled today.
- **The province's view** (`whse_fish.pscis_assessment_svw`) names the measurements a rule reads: `assessment_date`, `crossing_type_code`, `crossing_subtype_code`, `diameter_or_span`, `length_or_width`, `outlet_drop`, `culvert_slope`, `stream_width_ratio`, `final_score`, `barrier_result_code`.

### Around the work

- **The knowledge repository's open work on records** is two per-stream compilations: salmon records per stream beside DFO's escapement table, and upper Fraser coho records with our own eDNA results, which include non-detections and a verdict per record. Neither is a table a model run reads.
- **This machine's installed link is 0.78.1** (a local install); the work runs by `load_all()`. lintr resolves names against the installed package, so a lint on a name this branch adds is checked with `exists(name, asNamespace("link"))` first. fresh is 0.57.1 and crate 0.23.0, both at or above the floors.
- **`NEWS.md` opens at `# link 0.102.0`,** with no development heading: the build adds one.

## Errors Encountered

| Error | Resolution |
|-------|------------|
