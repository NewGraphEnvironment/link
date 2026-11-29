# Claim ledger: parity files (#536, Phase 3, first four files)

Checked 2026-11-29 at link `3bf81c3e`. Verdicts: held, corrected, deleted, not checkable (here: needs a re-run or a source outside the repo, so the claim keeps its own date and producer).
Not run: any model build, any `tar_make()`, any re-score. Read-only checks: scripts, R functions, bundle CSVs, the local bcfishpass checkout at `620dbe4`, and the committed logs.

## research/bcfishpass_parity.md

| old heading | claim | checked against | verdict |
|---|---|---|---|
| Where parity stands | 48 of 50 pairs within tolerance; BULK SK spawning +10.99 % and rearing +7.39 % over | `data-raw/logs/parity_0.78.0/parity_annotated.csv`: 47 WITHIN_TOLERANCE, 1 class C, 2 UNEXPLAINED (BULK SK rearing, ELKR WCT spawning). BULK SK spawning is class C `sk-lake-clustering-divergence` and parked (`hab_parked` in `parity_crosssection.R`) | held; wording clarified: the "over" pairs are the parked one and one UNEXPLAINED, the other UNEXPLAINED pair is ELKR WCT spawning inside 5 % |
| Where parity stands | accessible within 0.11 % on all 17 pairs | table values | held |
| Where parity stands | every cell of the 17-row table | a script compared link value, reference value and ratio of each cell with `parity_annotated.csv`: 0 mismatches over 50 cells read | held |
| Where parity stands | parked under #130; carried from fresh#190 | `gh issue view 130`: "SK upstream-spawning over-credits multi-lake drainages", open | held |
| Where parity stands | five pairs bcfishpass reports and the config does not model are left out (CM and PK in ADMS and BABL, CM in BULK) | not re-derived (annotated CSV holds the 50 scored pairs only) | not checkable, kept with its date |
| Where parity stands | bracketed km change since 0.68.0 | `pair_moves.csv` of 0.78.0: 50 rows, 40 with a link change of 0.1 km or more (the file says "about 40") | held |
| The build (in Where parity stands) | 17-group closure into a scratch schema from a worktree at `34c4c598`; primitives = `fresh_parity361`'s load; reference did not move | `parity_0.78.0/README.md` stamp and `pair_moves.csv` (`ref_km_change` 0 on 50 pairs, per README) | held; host label (m1) restated as "one development machine" |
| Crossings, and habitat upstream of each crossing | crossing counts (9,173 on both sides, 27 on one side, 42 CABD dams), 98 to 100 % within 0.1 km, totals, cost | `data-raw/logs/crossings_parity_232/`, `crossings_upstream_478/` exist (files named in text present); the numbers were not recomputed | not checkable without the reference and the scratch schema; kept with its 2026-11-17 date and producers |
| same | `lnk_aggregate()` stops at the barriers its table holds, bcfishpass's set is province-wide | RUNBOOK and `lnk_aggregate` docstring ("Barriers outside the table do not stop the walk") | held |
| same | "the defect it fixes: `main`'s `lnk_aggregate()` summed only the crossing's own stream" | CLAUDE.md status 0.92.0 (rebuilt on `fresh::frs_aggregate()`) | corrected: reworded as the earlier version replaced in 0.92.0 |
| same | first version took 15.4 / 91.5 min; the fixed one 0.13 / 0.3 | `stamp.csv` cited; not re-opened | not checkable, kept as dated; the "as committed in `4cf02d7a`" detail deleted (a commit reference nobody needs) |
| What moved at v0.78.0 | per-pair moves, "eight pairs moved away", `expected.txt` wrong on three of four bounds | `pair_moves.csv` (40 of 50 moved); README states the expected-bounds result | held for the count; the rest as README states; folded into "What moves a score" |
| What moved at v0.78.0 | `default` at the same code identical on KETL, KOTL, BULK, MURT | `data-raw/logs/test_builds_440/identical.csv` exists; contents not recomputed | not checkable, kept as dated |
| What moved at v0.68.0 | three CO rearing pairs moved (ADMS -0.3, BULK -1.3, BABL -1.4) | `parity_0.68.0/pair_moves.csv`: exactly those three have a link change of 0.25 km or more | held |
| What moved at v0.68.0 | cause: #364's CO gradient test on through-wetland lines, 52 edge 1050 lines and 5 main-stem lines | `parity_0.68.0/README.md` is the source; not re-derived | not checkable, kept as dated |
| What moved at v0.66.6 | BT rearing -0.269, -0.325, -0.633 km | `parity_0.66.6/pair_moves.csv`: BULK, BABL and ELKR BT rearing change -0.3, -0.3, -0.6 (rounded) | held |
| What moved at v0.66.6 | ADMS CH +0.088 / +0.167 km, 8 lines, tie in the PSCIS pick; 51 of 86 mapping rows; 349 segments on 75 lines | README and CSVs named exist; not recomputed. `R/lnk_pipeline_pscis_build.R` exists | not checkable, kept as dated |
| What is not yet explained | two UNEXPLAINED pairs, one class C; three pairs cleared since 0.68.0 | `parity_annotated.csv` counts above; the cleared three not re-compared (old annotated file vs new) | held for the two; the three kept as dated |
| What is not yet explained | tolerances 2 % | `parity_crosssection.R` `tol_acc <- 1.0`, `tol_hab <- 5.0`; `lnk_parity_annotate()` default 2 | corrected: accessible 1 %, habitat 5 % in the validator; 2 % is the annotator's default (both stated) |
| What these four groups cannot show | TURN BT behind a UKEC falls; bcfishpass models neither group | `parity_0.66.6/turn_bt.txt` exists; not re-queried | not checkable, kept as dated |
| Re-scoring | the command block | every flag of `study_area_run.sh` named in it (`--focal --config --schema --run-label --recompute-jobs --cy-workspaces --pretest-note --preflight-note --refresh-primitives`) occurs there; `study_area_verify.sql` takes `-v schema`, `run_uid`, `expected_n`; `parity_crosssection.R` reads `LNK_LOAD`, `LNK_SCHEMA`, `LNK_CONFIG`, `LNK_PARITY_OUT`, positional groups | held (read, not run); the text says so |
| History | table of earlier records | all paths exist | held |

Deleted from this file, and why: the three issue-headed "What moved at ..." sections as headings (folded into one "What moves a score", numbers kept with their dates); the `4cf02d7a` commit detail; the phrase "(`fresh_parity361` before it)" and the host name (not needed by a reader; local schema names stay where a command needs them).

## research/bcfp_segmentation_parity.md

| old heading | claim | checked against | verdict |
|---|---|---|---|
| How bcfishpass breaks streams | five models, `01_model_access_natural.sh` | `smnorris/bcfishpass@620dbe4` (local checkout holds the commit): `ng-prod.yaml` line `./01_model_access_natural.sh bt ch_cm_co_pk_sk ct_dv_rb st wct` | held |
| same | steps 1 to 3 (per-model barriers, delete non-minimal after lifts, `break_streams()`) | `01_model_access_natural.sh` at 620dbe4: per-model SQL, then "remove non-minimal barriers" delete, then break; order read | held |
| same | table of five scripts: gradient classes, species lists, 1990 date | `model_access_*.sql` at 620dbe4: classes (bt 25/30; ch... 15/20/25/30; st 20/25/30; wct 20/25/30; ct_dv_rb 25/30), obs species lists, `obs_dt > date('1990-01-01')` for ch_cm_co_pk_sk and st, none for bt | held |
| same | groups built in; ct_dv_rb fixed list of 14 | bt: presence `bt is true` (read); ct_dv_rb: list of 15 entries with LDEN twice, 14 distinct | held |
| same | observation counts (>= 1, >= 5) and habitat-lift columns | comments in the SQL ("> 5 observations", BT no minimum) and the bundle's thresholds; the lift column of each script was not read line by line | held for thresholds; habitat-lift column not re-read, kept |
| same | "CWF test workflow runs four, without ct_dv_rb" | not re-read | not checkable, kept |
| How link breaks them today | `.lnk_pipeline_prep_minimal()` in `R/lnk_pipeline_prepare.R`, then `lnk_pipeline_break()` | both exist (prepare line 726; break file) | held |
| same | step 1, lifts per script in `parameters_fresh.csv` | `bcfishpass/parameters_fresh.csv`: BT 1 / 1900-01-01 / BT;CH;CO;SK;PK;CM;ST / control FALSE; CH, CM, CO, PK, SK 5 / 1990-01-02 / salmon / TRUE; ST adds ST; WCT 1 / WCT / FALSE; CT, DV, RB NA | corrected: the file carries the BT, salmon, ST and WCT rows; CT, DV and RB have no observation columns, so nothing lifts for them in that bundle; lift reading is `.lnk_lift_rules()` since 0.93.0 |
| same | step 2, presence-driven break sets, no ct_dv_rb model | `.lnk_pipeline_prep_minimal()` loop over `cfg$species` with `lnk_presence()` (read) | held |
| same | step 3, post-lift reduction per species with `fresh::frs_barriers_minimal()` | prepare line 852 | held |
| same | step 4, `observation_breaks` all against `top_per_species`; BULK and PARS bcfishpass builds unchanged | `.lnk_observation_breaks()` default `"all"`; `default/config.yaml` `observation_breaks: top_per_species`; bcfishpass `config.yaml` leaves it out; unchanged-builds claim not re-run | held for the setting; not checkable for the builds |
| same | two residuals (cross-group lifts, classify scope) measured 0 | RUNBOOK §5 "One holder per position" (0.93.0) changed the first by construction | corrected: stated as measured 2026-10-27, not re-measured, and closed mostly by 0.93.0 |
| Measured since #326 (kept, heading unchanged less nothing) | table of 11 groups and the bullets | `data-raw/logs/segmentation_326/` exists; counts not re-run | not checkable (needs the 2026-10-27 schemas); date and producer in the header |
| Where they differ, and since when | six-row table | CLAUDE.md status entries for #96, #223, #324, #326 agree; counts not re-run | held as history |
| Where they differ | #223's comment "matching bcfishpass" | the comment is gone from `R/lnk_pipeline_prepare.R` (grep: no "segments at every" in R/) | corrected: "a comment ... before #326" |
| Why the parity numbers never showed it | exact-key inner join in `lnk_compare_mapping_code()` | `R/lnk_compare_mapping_code.R`: `merge(by = blue_line_key, downstream_route_measure)` on measures rounded to 3 decimals | held; rounding added |
| The question / Method / Result | PCEA +1.87 %, overlap-join method, mechanism table, sliver rule | `data-raw/habitat_diff_segments.R` exists with the described interface; numbers from `data-raw/logs/rearing_diff_324/*_bt_mechanism_net.csv` not re-run | not checkable (needs the 2026-10-11 schema), kept dated; section renamed so its heading carries no issue number |
| Segmentation is the cause | break counts, 15/20/25/30 % extras, presence-filtered models | counts as logged; the presence filter at 620dbe4 `model_access_*.sql` (`wsg_species_presence` filters) read for bt and ch_cm_co_pk_sk | held for the mechanism; counts not re-run |
| How finer segments moved habitat | gradient flips, spawning `>` against `>=`, connectivity examples | `>` rule: upstream `load_habitat_linear_bt.sql` read for the width test (not each line); examples not re-run | held in part; line numbers replaced ("lines 90 to 97 at the pinned commit") and `.frs_rules_to_sql()` pointer dropped |
| Two smaller mechanisms | order-1 exception, access residual | `bcfishpass/dimensions.csv`: `rear_stream_order_bypass` yes for BT, CH, CO, ST, WCT; `default/dimensions.csv` no for all; taxonomy line 114 says the entry is retired | held; the "taxonomy still calls this fresh-deferred" sentence deleted (retired in the taxonomy itself) |
| What this means | the bullets on segment-level parity and `default` sharing the break set | superseded by #326 (both configs now break where bcfishpass does) | deleted; one closing sentence about the four-group result kept |
| Decided (2026-10-11 ...) | decisions in force | `dimensions.csv` of both bundles (above); `default_vs_bcfishpass.md` §6 exists | held; heading renamed "Decisions in force" (no issue number) |
| What #223 matched, and what it asserted | #223 measured only accessible km and LKEL | folded into "Where they differ" paragraph; archive cited by #223's own README | held; section deleted as a section, content kept in the paragraph |

Deleted: the "Status" tail of the header ("#326 breaks where bcfishpass does" kept in short); the upstream-draft sentence about NewGraphEnvironment/fwapg#45 (a fork stub, not needed in a public record); the two "second half" paragraphs that restated the table (superseded by it).

## research/bcfishpass_comparison.md

| old heading | claim | checked against | verdict |
|---|---|---|---|
| (header) fresh 0.14.0 + link 0.4.0 vs bcfishpass ea3c5d8 | version line | superseded; tree is 0.95.1 | deleted (old versions line, "Versions" section too) |
| 2026-04-29, parity claim retracted | the retraction, class table (subsurface, falls, dams not modelled) | the gaps are closed: `subsurfaceflow` in the bcfishpass `break_order`; dams table in prepare; falls a break source | deleted as superseded; a sentence in "Where the results are" keeps the fact of the retraction and its cause |
| Subsurfaceflow fix, 10-WSG validation | NATR figures, 10-WSG summary table, 7 outliers | per-group results are in `bcfishpass_parity.md` and the dated provincial files; the NATR before/after pair kept as one sentence | deleted (per-WSG tables), NATR pair kept dated April 2026 |
| 2026-04-30, MORR ST segment diff | phase-1 exclusion plus confluence boost | fresh's `frs_cluster` not re-read; the finding is fresh's | kept as one bullet stating it is not re-checked; the long trace deleted |
| How bcfishpass classifies segments (tiers) | arrays, codes, anthropogenic classes | `model/01_access/*` at 620dbe4: `barriers_*.sql` filters (`barrier_status IN ('BARRIER','POTENTIAL') AND blue_line_key = watershed_key`), `load_streams_access.sql` columns and the -9/0/1/2 `case`, `load_habitat_linear_bt.sql` `barriers_bt_dnstr = array[]::text[]` | held; the -4 class confirmed in `load_habitat_known.sql`, -5 not re-read (said so) |
| Implication for the dams work | dams do not change `habitat_linear` parity | RUNBOOK §3 (dams not in `barriers_per_sp`) | held, folded |
| Dams design (link#103) | `prep_dams`, four CABD edits, lateral snap <= 65 m, parallel data | `R/lnk_pipeline_prepare.R` line 1054 ("lateral snap ... within 65 m"); the tunnel short-circuit is stale (`conn_tunnel` is still a parameter at line 114 but the data comes from local `cabd.dams`) | corrected: tunnel and `lnk_source.R` text deleted; HARR on/off and LFRA byte-identical results not re-checkable, deleted with the section |
| Correctness bar (historical, retracted) / Results (2026-04-22) incl. ADMS, BULK, BABL, ELKR, DEAD tables | per-WSG results | superseded by `bcfishpass_parity.md` | deleted; DEAD's purpose kept in "Rules the comparison taught link" |
| DAG (mermaid) | the pipeline diagram | stale (observations, gradient, habitat endpoints, crossings x4 only; no falls, no prep_minimal, no access/mapping code); `R/lnk_pipeline_run.R` phase order read | corrected: replaced by "The pipeline a run follows" |
| Targets orchestration | `_targets.R` runs 5 WSGs, serial | `data-raw/_targets.R`: 15 groups, two configs, `wsg_pipeline_run()`/`wsg_compare()`, serial comment | corrected (15 groups, two configs, wrappers named); not run |
| Pipeline operations | non-minimal removal 27,443 to 677; sequential breaking x4; 1 m guard | superseded (#223 then #326); see segmentation file | deleted |
| Key fixes during comparison | table | ST `observation_species`, WCT threshold 1, BT `cluster_rearing` TRUE checked in the bundle CSV; SK fixes were fresh code, not re-checked | held for the three cells; fresh-side rows deleted |
| barriers_definite_control wiring (#44) | per-species, `NOT EXISTS`, habitat path untouched; DEAD is the test | `R/lnk_barrier_overrides.R` (NOT EXISTS at line 241, `observation_control_apply`); bundle CSV values; DEAD control row at 356361749 / 45743 in `bcfishpass/overrides/user_barriers_definite_control.csv`; `tests/testthat/test-driver_config.R` mentions DEAD (not as the control test) | held; DEAD numbers deleted |
| user_barriers_definite bypass (#48) | not unioned into `natural_barriers` | `R/lnk_pipeline_prepare.R` comment "intentionally NOT unioned" (line 572) | held |
| falls in break_order (#96) | falls a break source | `.lnk_break_order()` default and both bundles' `config.yaml` list `falls` | held; heading kept less `(#96)` |
| Remaining gaps (BT rearing -2.2 % BULK; spawning +1-4 %) | | superseded (order-1 exception adopted; breaks aligned) | deleted, one bullet records the supersession |
| Break sources | table (crossings.csv in fresh, falls.csv in fresh) | stale: crossings come from primitives (CLAUDE.md 2026-07-11 note) | deleted; the current list is `break_order` |
| Versions | | superseded | deleted |

Needed by citers, kept findable: "falls in break_order" (NEWS), DEAD as the control-table test, the pipeline and where per-group results are (bundle READMEs).

## research/bcfp_compare_mapping_code.md

| old heading | claim | checked against | verdict |
|---|---|---|---|
| Status (post-link#152), table of 6 groups | PARS BT 60.64 to 98.63 %, 6-group match table | NEWS line for #152 carries 60.64 to 98.63; the table was a May 2026 log (`202605111557_phase_a_FINAL_link152.txt`, absent from the tree) | PARS figures kept (NEWS); table deleted (superseded; log absent) |
| Status (post-link#154), shipped issues table, composition snippet | #154 composition; bcfishpass `02_pscis_streams_150m.sql` | `R/lnk_pipeline_pscis_build.R` exists and the pick is described in `research/crossing_snap.md`; snippet superseded | deleted |
| bcfp parity, Goal | token format; eight species | `R/lnk_pipeline_mapping_code.R` doc block; upstream `load_streams_mapping_code.sql` columns (bt, ch, cm, co, pk, sk, st, wct, salmon) | held; `salmon` aggregate added |
| History | v0.30.0 to v0.32.0 releases | NEWS entries; superseded by RUNBOOK §4 | deleted (history kept in NEWS) |
| Tunnel state vs upstream fix | #892 merged; tunnel rebuilt Tuesdays | upstream clause at 620dbe4: `x.pscis_status = 'REMEDIATED' and x.barrier_status = 'PASSABLE'` (the contradictory clause is gone) | corrected: stated as corrected upstream in May 2026; "expect convergence after Tuesday" deleted |
| Pipeline call sequence | the call block with `lnk_pipeline_access(... barriers_<sp>_min ...)`, `dbReadTable("streams_habitat")` | stale: `lnk_pipeline_run(mapping_code = TRUE)` does it; names differ (`barriers_<sp>_access`, RUNBOOK §3) | deleted; pointer to RUNBOOK §4 |
| Comparison vs bcfp tunnel | SQL join on `blue_line_key`, `downstream_route_measure`, `length_metre` | `R/lnk_compare_mapping_code.R`: join on rounded measure, no `length_metre`; reference is the local snapshot by default | corrected |
| Expected results (ADMS run 121, anatomy of diffs) | expected 99.81 % etc.; REMEDIATED residue | superseded by the bcfishpass fix and by the parity files | deleted |
| How to run | `Rscript compare_bcfp_mapping_code.R --wsgs=ADMS` | `data-raw/compare_bcfp_mapping_code.R` does not exist; callers are `wsg_compare.R` and `study_area_compare.R` | corrected |
| Persistence model, where link is today, two-phase plan | Phase A / B | superseded (0.40.0 persists both tables and the long view; `build_species_views.R` makes the views) | deleted; short paragraph on views and tables kept |
| Learnings (live log) incl. 2026-05-09 bring-up, Phase A first run, 2026-05-10 root cause | defects, driver workaround, tunnel audit | the defects were fixed (crossings CASE, presence helper) and the driver is gone | deleted (learnings log) |
| Diagnostic workflow, Steps 1 to 5, PARS BT 56 % | recipe, themes, causes | the recipe is current in outline; the tunnel queries were not re-run; the PARS cross-group finding is in NEWS #152 | held as a recipe (kept, shortened); the PARS 56 % story reduced to one sentence in "Where it stands" |
| Phase A post-link#154 / Phase A baseline tables | match tables | May 2026 logs, superseded | deleted |
| Fix decisions (pending) | CABD text translation | decided long ago (`lnk_crossings_union.R` holds the CASE) | deleted |
| Open questions | `streams_access` parity document; per-token breakdown | still unmet (no such file; function reports the commonest mismatch only) | held, kept as "Open" |

Deleted (list): the 4,469-word learnings log and phase tables, the call-sequence code block, the expected-results tables, the two May status tables, the CABD text-translation decision list, the retired driver path (`data-raw/compare_bcfp_mapping_code.R`) and `data-raw/wsgs_run_host.R` references, and every "tunnel" host/port detail (public repo).

## Dead paths and links

Checked all four files with the dead-path scan: no missing `data-raw/`, `R/`, `research/`, `inst/`, `tests/` or `planning/` path remains; every relative link resolves. Removed: `data-raw/logs/20260429_01_tar_make_10wsg.txt`, `data-raw/logs/20260429_02_tar_make_subsurf.txt`, `data-raw/compare_bcfp_mapping_code.R`, `data-raw/wsgs_run_host.R`, `data-raw/logs/202605111220_phase_a_post_link154_v7_xref.txt`, `data-raw/logs/202605111557_phase_a_FINAL_link152.txt` (none exist in the tree).

## Not checked (for the PR's Verified lines)

Segment counts, break censuses and km tables of `bcfp_segmentation_parity.md` and `bcfishpass_parity.md` beyond the 50-cell table; the per-crossing parity numbers; the April 2026 comparison figures; the MORR cluster trace against current fresh; `_targets.R` (not run); the bcfishpass `habitat lifts` column of the five-script table and the CWF workflow sentence.
