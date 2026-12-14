# Code-check round 5 (closing enumeration), #584

## Checklist read

The index at the scratchpad `ck/index` (headings and first sentences of `code-check.md`,
`-r`, `-shell`, `-spatial`, `-python`), with `code-check.md`'s mechanisms ("A proxy is not the
property", "One fact derived twice", "A guard's scope, escape hatches, and remedies") and the
writing rules on claims (`writing.md`: "State each claim by the code's definition", "Check that
each guard covers the set its sentence names") read for this round's purpose. Sources checked:
every file in `data-raw/logs/known_habitat_573/`, the R code and tests at HEAD (`c04cf4c1`), fresh
at `6e016767` (v0.60.1, and its tags v0.55.1 to v0.60.1 for the internals), bcfishpass at
`7bafb952` (local clone), `data-raw/pretest_inputs.csv`, and three read-only SELECTs on the local
fwapg (stamp columns on the persisted tables; MORR barrier rows in `zz584_bcfp_after` against
`zz584_bcfp_arm`).

## Enumeration

| # | file | line(s) / first words | claim | source checked | verdict |
|---|---|---|---|---|---|
| 1 | NEWS | 4 "Known habitat reaches…" | pin v0.60.1; issues | DESCRIPTION, fresh tag | holds |
| 2 | NEWS | 5 `habitat_range_mode` | three modes, `contain` absent; reaches overlay, gate, connect | `R/lnk_config.R`, `lnk_pipeline_classify.R:158`, `lnk_pipeline_connect.R` | holds |
| 3 | NEWS | 5 gate keeps own copy held equal by a test; rule from `.lnk_habitat_gate_overlay()`, no caller changes | `test-lnk_habitat_gate.R`; callers `lnk_pipeline_run.R:415`, `wsg_recompute_one.R:218`, `habitat_variants_build.R:922,1075` | holds |
| 4 | NEWS | 6 `known_spawning_connect` hands known spawning as a trigger | `lnk_pipeline_connect.R` | holds |
| 5 | NEWS | 6 calls exported fn in every bundle; pins three internals, not four | `R/lnk_preflight_fresh.R` list; no `.frs_run_connectivity` call in R/ | holds |
| 6 | NEWS | 7 bcfishpass bundle sets `contain_round`; species/upstream lists | `bcfishpass/config.yaml` | holds |
| 7 | NEWS | 7 BABL CH +15.5, CO +2.6, ST +18.0; MORR ST +5.9; ELKR WCT +1.4; BULK CO +0.1; ADMS nothing | `km_bcfp_before_vs_after.csv` | holds |
| 8 | NEWS | 7 "Every change is the trigger" | `cmp_bcfp_trigger_contain_vs_after.csv` (0 of 22), `round_only_matches.txt` | holds |
| 9 | NEWS | 7 MORR ST 0.8 under, from 6.6; April ~50 closed | `morr_st_bcfp_before/after.csv` | holds |
| 10 | NEWS | 8 `default` keeps contain, no trigger (owner, plan gate) | `task_plan.md:24`; `test-lnk_config.R` | holds |
| 11 | NEWS | 8 BABL SK 96.6 → 97.7 / 97.8 of 97.8 km | `babl_sk_default_*.csv` (sums 96.641 / 97.730 / 97.760; on-segment 97.760) | holds |
| 12 | NEWS | 8 trigger changes nothing under overlay | `cmp_default_branch_vs_trigger_*.csv` (0 differ); fresh overlay is FALSE→TRUE only | holds |
| 13 | NEWS | 9 MORR/BABL equal row for row with neither key set, both bundles | `cmp_bcfp_before_vs_keysabsent.csv`, `cmp_default_before_vs_branch.csv`; R/ between `b81c98c4` and HEAD differs in comments only | holds |
| 14 | NEWS | 9 no 0.60.1 build holds a duplicate | `dupkeys.csv` | holds |
| 15 | NEWS | 9 no token moves; `config_hash` moves for `bcfishpass` only | `vocabulary.txt`; only `bcfishpass/config.yaml` changed among bundles; no bundle extends `bcfishpass` | holds |
| 16 | NEWS | 10 owed: shared library, pre-run gate (`R/`, `inst/extdata/`, `DESCRIPTION` changed) | `git diff --stat` | holds |
| 17 | CLAUDE.md | 15 lands batch 44, pin, mode reaches three places | code | holds |
| 18 | CLAUDE.md | 15 `.lnk_range_pred()` held equal; rule as `attr(, "range_mode")` | `R/lnk_habitat_gate.R:221-227`, test | holds |
| 19 | CLAUDE.md | 15 connect calls `frs_habitat_connect()` in every bundle; three internals remain | code | holds |
| 20 | CLAUDE.md | 15 bundle settings; `default` neither; token/hash; RUNBOOK §3, §7, §8d | config, RUNBOOK headings (496 in §3, 2214–2395 in §7, 2738 in §8d) | holds |
| 21 | CLAUDE.md | 17 owed: `pretest_inputs.csv` maps fresh `inst/extdata/crossings.csv` to `none` while `.lnk_pipeline_load_crossings()` reads it | `pretest_inputs.csv:213`, `R/lnk_pipeline_load.R:104-105` | holds |
| 22 | CLAUDE.md | 17 a link test reads `.frs_range_pred()` | `test-lnk_habitat_gate.R` | holds |
| 23 | CLAUDE.md | 20 under bcfishpass every change is the trigger; `contain_round` adds nothing in the five groups; BULK/ELKR arm equal; BABL and MORR CH/ST no round-only segment; MORR CO 11, does not move | `round_only_matches.txt`, `cmp_bcfp_trigger_contain_vs_after.csv`, `cmp_bcfp_before_vs_after.csv` | holds |
| 24 | CLAUDE.md | 20 rearing only; BABL CH +15.5, ST +18.0; MORR ST 0.8 from 6.6 | km and morr_st files | holds |
| 25 | CLAUDE.md | 21 trigger a no-op under overlay, identical in MORR and BABL | cmp trigger files | holds |
| 26 | CLAUDE.md | 22 near-river key without `species_code`; `streams_habitat`'s key | fresh `R/frs_near_river.R:504`, `R/utils.R:181` | holds |
| 27 | CLAUDE.md | 22 link writes each once with `overwrite` TRUE and drops near-river table, so neither raises | `lnk_pipeline_prepare.R:933-934` (habitat dropped), `lnk_pipeline_classify.R:116-117`, fresh default `overwrite = TRUE` | holds |
| 28 | CLAUDE.md | 23 two `default` walks at once, 3.8 h and 0.75 h when ended, no waits/blocker; one at a time 4.7–5.9 min; "Run scratch default builds one at a time" | `stall_near_river_20261207.txt`, `glog_*`, `run_serial.log`, **`stream_morr.log`** | FAILS |
| 29 | CLAUDE.md | 24 BABL bcfishpass ~70 min every build; 5.7–6.9 under default | `build_before.log` 73.2, `stream_babl.log` 71.1/6.9, `run_serial.log` 70.2 and 5.7–5.9 | holds |
| 30 | RUNBOOK | 27-30 matched as the overlay matched; three modes described | fresh `.frs_range_pred()` | holds |
| 31 | RUNBOOK | 30-32 gate's own copy held equal; mode from the helper every caller gets | as rows 3, 18 | holds |
| 32 | RUNBOOK | 33 spawning anchor is fresh's first rear L/W rule in `frs_habitat_connect()` | fresh `R/frs_habitat.R` (connect runs the waterbody check) | holds |
| 33 | RUNBOOK | 34 connectivity reads no size model | `frs_habitat_connect()` formals (no `params_method`) | holds |
| 34 | RUNBOOK | 35-37 fresh 0.59.0; `.frs_run_connectivity` now a wrapper | fresh `R/frs_habitat.R:1567-1572`, NEWS 0.59.0 | holds |
| 35 | RUNBOOK | 37-42 passes known table; trigger for `species:`; each needs `cluster_rearing` or connect stops; upstream check for `upstream:` (all when absent); never sets `spawning`; range rule | `lnk_pipeline_connect.R`, fresh `frs_habitat_connect()` | holds |
| 36 | RUNBOOK | 42-46 bcfishpass reads `streams_habitat_known` for BT, CH, CO, ST, WCT; upstream BT; `default` neither, overlay already wrote spawning | bcfishpass `load_habitat_linear_{sp}.sql` at `7bafb952` (bt/ch/co/st/wct read it, sk/cm/pk not); fresh docs | holds |
| 37 | RUNBOOK | 47-51 three internals, all positional; fourth left | `R/lnk_config.R:428`, `lnk_discharge.R:505-506`, `lnk_persist_write.R:377` | holds |
| 38 | RUNBOOK | 52-58 pin since #584; 0.59.0 added `range_mode`, `frs_habitat_connect(known =)`; 0.60.0 keys; refusals | fresh NEWS 0.59.0/0.60.0 | holds |
| 39 | RUNBOOK | 59-62 written once into an emptied table; persist key stricter per group; identical builds | code, `cmp_*` files | holds |
| 40 | research/dimensions_audit | 65 re-measured 6.6 km under (1,169.4 vs 1,176.0, ref `v0.7.15-59`), 0.8 after | `morr_st_bcfp_*.csv`, `ref_morr_st.csv` | holds |
| 41 | research/dimensions_audit | 66 table row parenthetical (6.6, 0.8) | same | holds |
| 42 | research/bcfishpass_comparison | 68 6.6 under, 0.8 under; net totals in which lines of both signs cancel | `morr_st_bcfp_after.csv` (gaps −2.524 … +1.213) | holds |
| 43 | evidence README | 72-76 built 2026-12-07; stamps in `stamps.csv` from each `log`; seeded from persisted builds leaving out targets | `stamps.csv`, `seed.R` | holds |
| 44 | evidence README | 77-78 `schema_groups.csv` lists built/copied | file | holds |
| 45 | evidence README | 78-80 BULK built in before/after, copied in keysabsent (61,198 vs 61,197) | `schema_groups.csv` | holds |
| 46 | evidence README | 78, 80-81 "The rows a group read differ between arms: … MORR is built in `zz584_bcfp_after` and copied in `zz584_bcfp_arm`" | `schema_groups.csv` (39,325 both); DB query | FAILS |
| 47 | evidence README | 83-88 arm table: trees, shas, fresh, schemas | `stamps.csv` | holds |
| 48 | evidence README | 90 reference `v0.7.15-59-g7bafb952`, run 151 | `ref_morr_st.csv` | holds |
| 49 | evidence README | 94-98 pin moves nothing; 22 and 28 table-groups; tables, keyed on line and start, geometry by md5 | cmp files, `compare.R`; persisted tables carry no stamp column (DB) | holds |
| 50 | evidence README | 98-100 negative control 9 of 11 differ | `cmp_negative_control_bcfp_vs_default_MORR.csv` | holds |
| 51 | evidence README | 101-105 0 duplicate keys and 0 NULL at 0.60.1; fresh refuses a duplicate itself; 0.58.0 counts failed; build.sh edited during the run | `dupkeys.csv`, `build.sh`, fresh `.frs_unique_key_ensure()` with habitat dropped in prepare | holds |
| 52 | evidence README | 106-109 bcfishpass rearing km only; values; 10 of 55 | `km_bcfp_before_vs_after.csv`, `cmp_bcfp_before_vs_after.csv` | holds |
| 53 | evidence README | 110-114 every change the trigger; arm equals after; BABL (CH, CO, ST) and MORR (CH, ST) no round-only; MORR CO 11 | `cmp_bcfp_trigger_contain_vs_after.csv`, `round_only_matches.txt` | holds |
| 54 | evidence README | 115-116 ELKR's 9 segments on lines with one known WCT `1`, no negative row | `elkr_wct_changed.txt` (all WCT rows listed) | holds |
| 55 | evidence README | 117-121 MORR ST 1,169.4/1,176.0/−6.6; 1,175.3/−0.8; 17 segments the trigger; 33 known rows equal | morr files, cmp (17), `known_rows_morr_st.txt` | holds |
| 56 | evidence README | 122-128 BABL SK union 100.47; 2.7 in BABR (rows there 2.77); 97.76 on segments; 96.64 credited (96.43 matched); 97.73 round (1.09, two segments); 97.76 overlap (one more); every contained segment credited | `babl_sk_default_*.csv`, `babl_sk_outside_babl.txt` | holds |
| 57 | evidence README | 129-133 default arms spawning only; each figure; trigger arm equals `default` | `km_default_arms.csv`, cmp trigger files | holds |
| 58 | evidence README | 134 bcfishpass BABL SK spawning does not move | `babl_sk_bcfp_*.csv`, km table | holds |
| 59 | evidence README | 138-143 the stall: two walks 3.8 h / 0.75 h, no wait, no blocker; each build then ran again one at a time, `default` builds 4.7–5.9 min | stall txt, `glog_*`, `run_serial.log`, **`stream_morr.log`** | FAILS |
| 60 | evidence README | 147-153 Files: what each script produces; category rename | scripts, `babl_sk_bcfp_*.csv` | holds |
| 61 | evidence README | 154-162 `stamps.csv`, `schema_groups.csv`, bundles, `ref_morr_st.csv` read once, `reach.md`, `vocabulary.txt`, logs | files | holds |
| 62 | bcfishpass config.yaml | 164-170 bcfishpass rounds to the metre in `load_habitat_known.sql` at `7bafb952`; overlay off so reaches only connect | bcfishpass `load_habitat_known.sql:103-104`; `.lnk_habitat_gate_overlay()` returns NULL when overlay off | holds |
| 63 | bcfishpass config.yaml | 172-179 bcfishpass rearing models read `streams_habitat_known` (bt, ch, co, st, wct); upstream BT; never sets spawning; no BT rows today | bcfishpass SQL; `overrides/user_habitat_classification.csv` (no BT) | holds |
| 64 | R/lnk_config.R | 185-196 roxygen: modes; map of `species:`/`upstream:`, "each a list of alphabetic species codes" with `upstream:` within `species:`; refused without a known file | `.lnk_known_spawning_connect_check()` (`^[A-Z]+$`, distinct), `test-lnk_config.R` (`[bt]` refused) | FAILS |
| 65 | R/lnk_config.R | 197-198 pipeline check never sees `files` | code | holds |
| 66 | R/lnk_config.R | 199-209 one key serves three; absent is contain; returned as character vectors, `upstream` NULL when absent | code | holds |
| 67 | R/lnk_habitat_gate.R | 211-224 match is the overlay's; modes; default from the attribute, else contain; direct table carries none | code | holds |
| 68 | R/lnk_habitat_gate.R | 225-230 forced first; helper sets attribute; NULL bare (`attr<-` on NULL errors) | code; R semantics | holds |
| 69 | R/lnk_habitat_gate.R | 231-237 text for text with fresh (0.59.0, `R/utils.R`), three spaces; would pin a fourth internal; test holds equal every mode | fresh `R/utils.R:1857-1872`, `v0.59.0:R/utils.R:1698`; test | holds |
| 70 | R/lnk_pipeline_classify.R | 240-242 overlay matched by the bundle's mode | `lnk_pipeline_classify.R:158` | holds |
| 71 | R/lnk_pipeline_connect.R | 244-258 roxygen: calls `frs_habitat_connect()`; known table written by prepare; species need `cluster_rearing`; upstream; never sets spawning; under overlay the trigger adds nothing | code, `lnk_pipeline_prepare.R:253-258`, fresh overlay (additive) | holds |
| 72 | R/lnk_pipeline_connect.R | 259-263 `@param schema`; fresh drops a listed species silently | fresh `sp_known` intersect | holds |
| 73 | R/lnk_preflight_fresh.R | 265 link calls each of the three positionally | call sites | holds |
| 74 | R/lnk_preflight_fresh.R | 266-271 overlay/connect formals of 0.59.0; 0.60.0 changes no formal | fresh tags | holds |
| 75 | R/lnk_preflight_fresh.R | 272-275 internals identical v0.55.1 to v0.60.1; link passes every one; fourth left | `git grep` at each tag v0.55.1–v0.60.1 | holds |
| 76 | R/lnk_preflight_fresh.R | 276 `query_habitat_thresholds_mad.R` reaches another internal | file | holds |
| 77 | R/lnk_rules_build.R | 278 anchor in `frs_habitat_connect()` | fresh | holds |
| 78 | babl_sk_outside_babl.R / elkr_wct_changed.R / round_only_matches.R | 280, 299, 331 headers: run from branch tree, print the `.txt` | scripts and `.txt` | holds |
| 79 | build.sh | 283-289 groups in order given (downstream first); working schema kept until dupkeys appended, then dropped; seed "-"; near-river only where made | `build.sh`; call orders (BULK before MORR) | holds |
| 80 | compare.R | 292-297 keyed on line and start, never id_segment; stamps only in log tables | `compare.R`; DB columns | holds |
| 81 | km_tables.R | 302-305 the two derived tables | script | holds |
| 82 | known_rows_diff.R | 307-309 header | script | holds |
| 83 | measure.R | 312-329 outputs; ten largest gaps; BABL categories; ref read once | script | holds |
| 84 | run_arm.sh | 334-338 "for BULK and ELKR only (the groups with segments that match a known spawning range under rounding alone, round_only_matches.txt)" | `round_only_matches.txt` (MORR CO: 11) | FAILS |
| 85 | run_arm.sh | 336-338 written after the build from the commands; log and cmp files its output | script, files | holds |
| 86 | run_serial.sh | 341-346 one at a time; 30 min bound in default builds; bcfishpass walks none; BABL 71 min; retry once; seeds stand | script; logs (70.2–73.2) | holds |
| 87 | run_streams.sh | 349-353 two streams, B = BABL, M = others; never same group at once; seeded up front | script | holds |
| 88 | seed.R | 356-363 line rule; copied from a persisted build; targets left out; `barriers_seed.R` refuses on `config_hash` | `seed.R`, `barriers_seed.R:153-158` | holds |
| 89 | test-lnk_config.R | 365-369 absent is contain; `~` removes; no upstream = all; default keeps contain | tests, fresh `known_upstream = NULL` | holds |
| 90 | test-lnk_habitat_gate.R | 371-377 fixture description (segments 1–9) | test data frames | holds |
| 91 | test-lnk_pipeline_connect.R | 381-384 mock returns args; bcfishpass-like bundle; fresh drops silently | test, fresh | holds |
| 92 | test-lnk_preflight_fresh.R | 386-388 fresh 0.58.0's overlay had no `range_mode`; `frs_habitat_connect` arrived in 0.59.0 | `git show v0.58.0:R/frs_habitat_overlay.R`; `git grep` at v0.58.0/v0.59.0 | holds |

**92 rows; 88 hold, 4 fail.** Other copies of the changed facts agree: the km figures, the MORR
gap and the BABL sockeye figures read the same in NEWS, CLAUDE.md, the evidence README and both
research files; no prose outside history (older NEWS and status blocks, archived plans) still says
link reaches `.frs_run_connectivity` or four internals.

## Findings

- **[severity: fragile]** `CLAUDE.md:23` and `data-raw/logs/known_habitat_573/README.md:138-143` — the stall account is incomplete against a committed log. `stream_morr.log` records a third slow `default` build that neither text names: MORR's `default_before` build (main, fresh 0.58.0), which ran 05:17 to 09:32 UTC and finished "done in 255.3 min" (`[build] default_before MORR 255 min`). For about 70 min of that (05:24 to 06:35) the other stream was building BABL under `bcfishpass` (`stream_babl.log`), which walks no near-river pair. So the evidence holds three slow `default` builds, not two, and whether the third was waiting on a concurrent walk is not shown (no `[wsg_stall]` samples for it were kept). CLAUDE.md's "Two `default` builds' near-river walks, running at once" and its advice "Run scratch `default` builds one at a time" are drawn without it; the README's "Each build then ran again one at a time" also reads as though every serial build had stalled, while `bcfp_after` and the three `default` arms ran there for the first time (`run_serial.log`). Name the 255-minute build and its log, and say what is and is not known about it.
  - **Rule:** none (`agent-operations.md` §3, "A real bug is not necessarily the reported bug", in spirit: the account does not cover every slow build the logs show)

- **[severity: fragile]** `data-raw/logs/known_habitat_573/README.md:78-81` — "The rows a group read differ between arms: … MORR is built in `zz584_bcfp_after` and copied in `zz584_bcfp_arm`." The cited file gives no difference for MORR: `schema_groups.csv` shows 39,325 barrier rows in both schemas, and no committed file compares them. The claim is true (a read-only `EXCEPT ALL` on source, subtype, passability, `blocks_species`, line and measure to the mm finds one MORR row only in each schema), but its producer is not committed, so as written it rests on nothing a reader can check. Give the measured difference and its producer, or say only that the rows come from different builds.
  - **Rule:** `code-check.md`, "One fact derived twice" (the README states a fact its cited file does not hold)

- **[severity: fragile]** `R/lnk_config.R` roxygen (enumeration line 194, "each a list of alphabetic species codes") — the check `.lnk_known_spawning_connect_check()` refuses anything but distinct upper-case codes (`^[A-Z]+$`, `anyDuplicated`), and `test-lnk_config.R` pins `species: [bt]` and `[BT, BT]` as refused. The documentation describes a looser rule than the code applies (fresh's own check is `^[A-Za-z]+$`, so "alphabetic" is fresh's rule, not link's). Write "distinct upper-case species codes", as the error message does.
  - **Rule:** `writing.md`, "State each claim by the code's definition"

- **[severity: fragile]** `data-raw/logs/known_habitat_573/run_arm.sh:2-4` — "for BULK and ELKR only (the groups with segments that match a known spawning range under rounding alone, round_only_matches.txt)". `round_only_matches.txt` names three such groups: BULK (CH 1, CO 29), ELKR (WCT 24) and MORR (CO 11). MORR was left out because its coho did not move in the after-build, which the README says correctly (lines 113-114); the header gives the set wrongly. Say "BULK and ELKR, the groups whose round-only segments moved" or name MORR's exclusion.
  - **Rule:** `writing.md`, "Check that each guard covers the set its sentence names"

planning/active/review-round5.md
