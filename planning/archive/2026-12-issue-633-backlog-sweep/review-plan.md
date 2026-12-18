# Plan review: Backlog sweep 2026-12-17 (#633)

Blockers raised: 1
Owner forks: 0

Run 2026-12-17 against the plan as first drafted, before the baseline commit; one Plan reviewer, brief from
`/backlog-sweep` step 7 (each batch's Touches against the files its members need, each claim against the code,
the grouping, the placed count, the umbrella bodies, public-repo text, models). Each finding was probed against
the files before it was folded.

1. **Blocker, folded.** Batch 57's Touches lacked `inst/extdata/configs/dictionary_presence_groups.csv` and
   `inst/extdata/configs/README.md`: the dictionary cites `R/lnk_presence.R:161` and `:162` (confirmed), which an
   edit above them moves, and `test-dictionaries.R` checks those references. Added to the Touches line, the Order
   row, the batch prose and the umbrella. #635 (filed 16:22 UTC, after the freeze) describes that test running
   only from a source checkout; it is left for the next pass.
2. **Gap, folded.** Batch 59's Touches lacked the manifest's writer and reader: `R/lnk_scenario_export.R`,
   `R/lnk_catalog.R`, `man/lnk_catalog.Rd`, `tests/testthat/test-lnk_publish.R`, and a log directory, as #593's
   change tiles needed. Added (log path a placeholder).
3. **Gap, folded.** Batch 58's Touches lacked `tests/testthat/test-lnk_vocabulary.R` (where a new bundle's tokens
   are pinned) and `tests/testthat/test-lnk_barrier_rules.R` (the bundle's rule rows). Added.
4. **Assumption, folded.** `inst/extdata/tiles_habitat_v1.yaml` says a column change "is a new contract version
   and a new key (tiles/v2/), never a change to v1's file" (confirmed, line 14). The gate now reads: tiles
   contract v2 unless the owner reverses that rule; Touches names a new `inst/extdata/tiles_habitat_v2.yaml`.
5. **Assumption, folded.** `default`'s barrier rules have no row for modelled crossings alone: `status_unassessed`
   and `field_assessment` are scoped to PSCIS and modelled crossings together (confirmed), so the new bundle
   splits them. Reworded. Added to batch 58's gate: whether our own field assessments still decide over the
   outlet-drop rule.
6. **Assumption, folded.** `R/lnk_barrier_rules.R:336` and `:342` list link's own field-assessment columns, not
   `pscis_assessment`'s, which are read live from the province's view (confirmed). The claim stands; the
   citation now names `data-raw/logs/barrier_rules_341/rules_in_place.csv`.
7. **Acceptance, folded.** The 779 of 1,564 figure was measured under `bcfishpass` with the province's result kept
   where both measurements are null (`research/barrier_rules.md` lines 52 and 55, confirmed). Both conditions added.
8. **Gap, folded.** The `**Verified:**` block now ends "#635, filed after the report, is left for the next pass".
9. **Scope, folded.** One move for #630 and #631 and the order 58 then 59 confirmed; "both edit the publish
   driver" was weak for batch 58, so the reason now reads "both are proved by one trial-prefix publish and
   read-back, both reach the manifest".

Confirmed with no change: #626's premise (lines 115, 130, 162); `default_tuned` has no barrier-rule file; the
export and tiles carry no mapping code; barrier-outcome rows reach no token (`R/lnk_vocabulary.R`); #626 as its
own move; the placed count 28 = 4 + 9 + 5 + 9 + #633; both umbrella bodies' shape; no private name in the new
text; the models and headless cells; table widths. After the folds, `lanes` over a rebuilt draft still reads
every pair FREE and `unplaced` prints only #633.

None of the findings is a stored-data or scope fork for this sweep; the questions it added belong to move 44's
own plan gate and are written there.

## Files the plan names

```
planning/backlog.md
R/lnk_presence.R
R/lnk_barrier_rules.R
R/lnk_scenario_export.R
R/lnk_tiles_build.R
R/lnk_catalog.R
R/lnk_publish.R
data-raw/habitat_publish.R
inst/extdata/tiles_habitat_v1.yaml
inst/extdata/configs/default/parameters_barrier_rules.csv
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/dictionary_presence_groups.csv
research/barrier_rules.md
```
