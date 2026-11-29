# Review round 1: habitat evidence and species files (fresh-eyes, read-only)

## Checklist read

Read in full: the ten new files (`habitat_thresholds`, `habitat_scoring`, `habitat_discharge`, `habitat_discharge_scoring`, `habitat_discharge_models`, `habitat_rearing_rules`, `habitat_rearing_km`, `habitat_validation`, `species_pooling`, `species_presence`), their old versions on origin/main (full text for validation, pooling, presence; token-diff of every number in the old `habitat_thresholds.md` against the six new files, plus a read of its #305 section), `planning/active/ledger_habitat.md` and the task plan's rules. Probed against code/config/logs: both bundles' `parameters_habitat_thresholds.csv`, `parameters_fresh.csv`, `dimensions.csv`, `species_pooling.csv`, `species_modelled.csv`, `presence_groups.csv`, `rules.yaml` (BT block), `default_tuned/config.yaml`; `R/lnk_aggregate.R`, `R/lnk_discharge.R`, `R/lnk_species_pooling.R`, `R/lnk_habitat_validate.R`; `habitat_thresholds_284/{candidates,selection,quantiles,bridge_bt,obs_status}.csv`; `habitat_score_{284,302,331}/verdict.csv`, `habitat_score_284/habitat_change.csv`, `habitat_thresholds_302/{candidates,quantiles,fiss_share_below_candidate,coverage}.csv`, `discharge_wet_331/*`, `wetland_door_364`, `order1_327`, `lake_connection_{317,319}` READMEs/CSVs, `habitat_validate_283/{misses,totals_shared,stamp}`; wsg role CSVs; and a live `load_all()` count of BT (167) and DV (194) presence cells. Private-reference grep over all added lines. Not checked: literature quotations, observation percentiles not in a committed CSV.

Probed and held (6 or more per file): thresholds verdict table (11 values), CH/BT candidate n and P95, bridge 62 of 4,275, selection ratios 0.7 / 0.41 / 0.24; scoring verdict rows (46/76/0.60, 21/29/0.71, 8/25/0.32), +1,105 km and the 12-group table, roles, power windows, 23-group closure, `--floor` default; discharge values in force, P10 0.0439 / 0.0839, coverage shares, GR P95 114 / P99 131, 145.3 min, role lists; discharge_scoring ladder table (all 7 steps) and Build A rows; rearing_rules dimensions, thresholds, rules.yaml, wetland-door table, order-1 table; rearing_km distances, ADMS/NATR rows, BULK SK 59 %, parity table, `lnk_aggregate` split; validation labels, buffer, misses, baseline totals; pooling resolution rules, 167 / 134 / 33 counts and regional table sum; presence tracker counts (356 rows: 121/11/80/144), overlay 136 rows, species modelled, lift thresholds.

## Findings

### 1. `habitat_thresholds.md`, "Bull trout" spawning paragraph and its lead-in: pre-Hazelton counts presented as current, contradicting the committed log (real, medium)

Claims: "The only staged char evidence comes from the DV records: 82 spawning and 1,042 rearing on accessible segments, of which 76 and 991 sit on a stream edge or river polygon where gradient is tested"; "The 76 gradient-tested DV spawning records give a P95 of 0.196 ... 46 (61 %) sit at or below 5 %, and the median is 0.031 ... 17 at 5-10 %, 7 at 10-15 %, and 6 above 15 %"; "DV spawning records are mostly in MORR, ZYMO and BULK"; "`spawn_gradient_min` ... DV spawning selection is 2.2 in the flattest bin".

Evidence (the producer's committed output under the adopted tracker, the same set the file's own Verdict table and BT rearing table use): `data-raw/logs/habitat_thresholds_284/candidates.csv` row `BT_spawn_dv spawn_gradient_max`: n **59**, P95 0.19539, rule 0.1949. `quantiles.csv` `BT_spawn_dv,all,gradient`: n 59, median **0.0322**. `quantiles.csv` `BT_rear_dv,all,gradient`: n **587** (the file's own table says 587; the paragraph says 991). `selection.csv` `BT_spawn_dv,gradient,[-Inf,0.0025]`: ratio **2.04**; the 2.20 value is the (0.01, 0.02] bin. ZYMO is one of the four lower-Skeena groups whose DV records the adopted split drops, so it cannot hold spawning evidence now. The 76 / 991 / 46-17-7-6 breakdown is the S0 (whole-Skeena) set (`species_pooling.md` itself gives S0 spawning n 76 and S1 59). Spawning width in the next paragraph uses n 40 (post-split, matches `candidates.csv`), so the section mixes two evidence sets. The ledger marks the BT section "held (log) for the table; rest carried", which hides this; the Verified line says only that "2026-09-29 observation percentiles carried", not that the BT prose predates the split. The verdict (keep 0.0549; keep 0) does not change; the numbers a reader would quote do.

### 2. `species_presence.md`, "What the check does not count" table: `DV/BT` row contradicts the tracker (real, low-medium)

The table row "DV/BT | either, suspected DV | 52 | DV" and the next paragraph ("the tracker's alias rows count the first seven as the right-hand species where stated") disagree with `default/species_pooling.csv`, which has only `BT <- DV/BT` (regional rows, BT only where DV pools into BT) and no DV row; `species_pooling.md` in the same branch says "`BT/DV` and `DV/BT` as BT only where DV pools into BT". The consolidation updated the `RB/CT` row ("counts as neither") but left `DV/BT` as DV.

### 3. Deleted current statements (lifts and reproducibility) (real, low)

- `species_presence.md`, "Lifts are a separate threshold": the old text's still-true comparison with bcfishpass was cut: bcfishpass has no GR or KO access model, lifts RB in its CT/DV/RB model with no threshold row, and counts BT, salmon and steelhead records for a BT lift where `default` counts BT and DV. `bcfishpass/parameters_fresh.csv` still has RB `NA`, GR and KO absent, so the first two points hold today. Also dropped: "561 of 569 salmon/steelhead records dated exactly 1990-01-01 count in link and not in bcfishpass" (still the `default` 1990-01-01 inclusive vs `bcfishpass` 1990-01-02 difference, now unquantified).
- `habitat_*` (old `habitat_thresholds.md`, #307 "Not done" list): "#302's ladders (`--base=default`) reproduce their committed bundles byte for byte only at v0.58.0 (`8cb4822`) ... since #331 the build drops the cell and builds on today's `default`. Their scores are unaffected." The new files keep only the clause that Build A's harness drops an already-carried `*_mad_max` cell; the byte-reproduction pin (the version at which the committed bundles regenerate) is gone from `research/`. CLAUDE.md still carries it, but the research file is where a re-scorer looks.
- `habitat_validation.md`: dropped the measured line "with the defaults, the bcfishobs path reproduces this baseline exactly (120 of 120 summary rows, 5 WSGs)" and "the UHC flags test the same window" (buffer). Both were stated as current.
- `habitat_discharge_models.md` fill section: dropped the split of the NULL-value km reached (223 km by `fill_downstream`, 6 by `fill_tributary_max`), "the line itself never qualifies" for `fill_upstream`, and the `model_fill.csv` pointer.

### 4. Verified lines that claim slightly more than checked (low)

- `habitat_validation.md` header: "link @ `0c19e0a`" for `habitat_validate_283/`, but `stamp.txt` there reads `link 0.52.0 @ 911bed3` (the file predates the branch, but a Verified line over a log should name the stamp it has).
- `habitat_thresholds.md` Verified: "values in force read" is true; the BT prose beyond the Verdict and rearing table was not matched to `candidates.csv` (finding 1), and the line does not say so.

### 5. Pre-existing arithmetic that the consolidation re-dated without catching (low)

`habitat_discharge.md`: the nine Skeena groups "BULK 468, MORR 357, KISP 195, MSKE 69, USKE 32, KLUM 30, ZYMO 19, LSKE 8, LKEL 1" sum to 1,179, against the stated 1,178 (`discharge_wet_331/source_vs_coverage.csv` row 1,178; `source_vs_coverage_groups.csv` sums to 1,179). One-location mismatch in the source log; the file should say "1,178 (1,179 by group)" or drop one of the numbers.

### 6. Public-text check

No private repo name, ssh alias, host name, address or home path added in the ten files or `ledger_habitat.md`. `knowledge#28`, `knowledge @ 4fb1575` and the fresh-repo note path name public repos (knowledge public since 2026-11-01) and were already present.

## Not problems (checked, held)

The corrections the ledger lists (wetland floor, `lnk_aggregate` split, 167/134 pooling counts, Skeena-above-Hazelton, MAD values P10 vs P05, lift thresholds 2 and 5) each hold against the cited source.
