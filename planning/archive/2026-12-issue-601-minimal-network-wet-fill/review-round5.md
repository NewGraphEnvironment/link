## Checklist read

- code-check.md: `## Mechanisms` heading list read (14 H3s); prose of "A guard's scope, escape hatches, and remedies" read (the compressions and restatements part); the other 13 Mechanisms H3s and every `## Rules that stand alone` H3 by heading only. "Documentation Staleness" by heading.
- code-check-r.md, code-check-shell.md, code-check-spatial.md, code-check-python.md: 0 headings read (no claim in the population turns on them).
- planning/active/review-round4.md read in full (the previous enumeration).
- index, diff and changed files read from file.

## Method

Population built by construction from `git diff c53bfc39...HEAD` (the diff file): every added or changed sentence and table cell in CLAUDE.md (2026-12-14 block), NEWS.md, RUNBOOK.md (§6b 1141 and the `min` row, §7 2136-2139, 2292, 2317, 2369-2376), research/minimal_network.md (header, new section, "not measured" line), research/habitat_discharge_models.md (header, lines 60 and 62), data-raw/logs/minimal_wet_598/README.md, both bundle READMEs, default_minimal_mad/config.yaml (description, comments, provenance), the `.lnk_discharge_fill()` roxygen, fact-stating comments in run.sh, measure.R and the two test files. Then copies grepped across the repo (`default_tuned` and `default_mad` as the fill / mad set, "three deep" / depth-3, "holds no stream habitat", the #389 build commits). Evidence read with no database: the committed CSVs, status.tsv, data-raw/logs/default_mad_389/ (README, km.csv), the bundles, R/, `git log` on origin/main, `gh issue view 601` (read only). Percentage-point gaps recomputed unrounded in R from both km.csv files.

## Claim table

Sentences rounds 3 and 4 changed are marked (r3/r4).

| # | Location | Claim (brief) | Verdict | Evidence |
|---|---|---|---|---|
| 1 | CLAUDE.md, NEWS, RUNBOOK 2136, bundle README, test comment | first shipped bundle three deep | TRUE | `grep extends:` over the nine config.yaml: only default_minimal_mad extends a bundle (default_minimal) that itself extends |
| 2 | CLAUDE.md | move 37 (#601) lands batch 50: #598 | TRUE | round 4 #2 (planning/backlog.md) |
| 3 | CLAUDE.md, NEWS, RUNBOOKs, both READMEs, config.yaml provenance | method table a byte copy of default_mad's, every group on mad | TRUE | test md5 compare; round 4 #3 (sha256 baad3ec2…, 246 rows all mad) |
| 4 | CLAUDE.md, NEWS, README table | discharge_source wet, discharge_fill true, schema fresh_default_minimal_mad | TRUE | config.yaml:22-29 |
| 5 (r4) | CLAUDE.md | "owner, plan gate 2026-12-14: decision 1 b, `default_mad`'s table; decision 2 a, a new child" | TRUE | `gh issue view 601` body, "Answered at the plan gate, 2026-12-14": "1 … : b", "2 A new bundle, or the two keys on: a"; task_plan.md:669-670 gives the option meanings |
| 6 | CLAUDE.md, NEWS, both READMEs, RUNBOOK §6b | resolves cut-min-2 acc-v10 grad-seg q-wet-fill from existing rows; shares cut/acc/grad with default_minimal | TRUE | log.csv token columns; vocabulary.csv not in diff; test-lnk_vocabulary.R new test |
| 7 | CLAUDE.md, NEWS | no other bundle's token or config_hash moves | TRUE | only other bundle file touched is default_minimal/README.md, which config_hash does not hash (round 4 #7) |
| 8 | CLAUDE.md, NEWS | mechanics RUNBOOK §6b, §7; write-up minimal_network.md | TRUE | diff hunks at RUNBOOK 1141/1146 (§6b) and 2136-2376 (§7) |
| 9 | CLAUDE.md Owed | after move 38, alongside move 17's default_minimal and default_mad runs | TRUE | backlog.md:201 (38 waits on 29, 37); :270 (move 17's runs wait on move 38's rule) |
| 10 | CLAUDE.md Owed, bundle README | gate borrows default_minimal's history (--history-schema / --history-config) | TRUE | round 4 #10 |
| 11 | CLAUDE.md Owed | repeat or name the wet load once wet's blended build is uploaded | TRUE (plan record) | task_plan.md:688; not independently checkable here |
| 12 | CLAUDE.md fact 1, NEWS, RUNBOOK 2373-2376, research, bundle README | fill reaches a group only where classification reads discharge; a child with only the two keys on default's all-cw table would fill nothing / read wet unfilled under q-wet-fill | TRUE | R/lnk_discharge.R:289-290 (`fill && read`); flow spec reads only the two keys; round 4 #11 |
| 13 | CLAUDE.md fact 2, data README, research | fill values 10 edge 1250 segments (0.6 km): 4 / 0.25 km BULK, 6 / 0.34 km PARS, all fill_upstream | TRUE | tiers.csv rows fill_upstream 4 0.25, 6 0.34 |
| 14 | CLAUDE.md fact 2, data README, research | wet values nearly every main stem; fwapg values none of BULK's (1,118 segments, 436.2 km) | TRUE | tiers.csv: wet BULK 1114/1118, PARS 1898/1904; fwapg BULK none 1118 / 436.23 |
| 15 (r3/r4) | CLAUDE.md fact 3 | "On the minimal network the switch to mad moves BT, RB, CM, PK and ST as it did on the full network …; segments and accessible km do not move" | **UNSUPPORTED as scoped** | measured on two groups only (BULK, PARS; CM, PK, ST, CO, SK in BULK alone, km.csv). The other copies scope it (NEWS "Measured on BULK and PARS", README and research sections name the two groups); this one, in the block's "Facts not worth re-deriving", does not. Finding 1 |
| 16 | CLAUDE.md, NEWS, README, research | BT, RB, CM, PK, ST within 0.5 pp of #389's change | TRUE | recomputed unrounded: largest gap ST BULK rearing 0.483 pp; others ≤ 0.27. CM and PK have no rearing (NA both sides), so "spawning and rearing" is spawning only for them |
| 17 | same | CO rearing and SK by more; CO rearing −21.0 vs −24.1; SK spawning −25.7 vs −29.4; SK rearing −8.9 vs −25.5 | TRUE | km_change.csv; unrounded gaps 3.09, 3.69, 16.60 pp |
| 18 | README, research | BT PARS rearing +14.2 vs +14.0; PK BULK spawning −43.1 vs −42.9 | TRUE | km_change.csv |
| 19 (r3/r4) | CLAUDE.md, NEWS, README, research | #389's builds predate #553, acc-v10 and fresh 0.60.1 | TRUE | default_mad_389/README.md: default at f17f3ec0 (2026-12-04), default_mad at 0c539e27 (2026-12-05); both on main before b81c98c4 (#584, fresh 0.60.1, 2026-12-06), e57e2077 (#583, 2026-12-06), 00d52558 (acc-v10, #553, 2026-12-12) |
| 20 (r4) | NEWS, README, research | "so the comparison is across those changes too / as well as the network" | TRUE | the only output-moving merges between 0c539e27 and 1a8681f6 for the quoted species are #584 (fresh 0.60.1; default sets neither key) and #553/#590; #583 moved CH and GR only (round 4 #20) |
| 21 (r4) | README | "km_change.csv lists CH and GR too, but #583 moved their values after #389's builds, so the text quotes neither" | TRUE | km_change.csv has CH and GR rows; #583 (e57e2077, 2026-12-06) after 0c539e27 (2026-12-05); the text quotes no CH or GR figure |
| 22 (r4) | research | "CH and GR are not quoted, #583 having moved their values" | TRUE | as 21; the section quotes none |
| 23 | measure.R comment | CH and GR values moved since those builds, #583 | TRUE | as 21 |
| 24 | README | "Most species move as default_mad moved default" | TRUE | 5 of the 9 species with values on both sides (BT, CM, PK, RB, ST) within 0.5 pp |
| 25 | README | KO spawning and rearing do not move in either group | TRUE | km.csv KO rows equal |
| 26 | CLAUDE.md, NEWS, README, research, RUNBOOK 2373 | segments and accessible km identical / equal | TRUE | segments.csv (36,371 / 41,977, 0 unmatched, 0 id differs); km.csv accessible_km equal per species |
| 27 | NEWS, README | logs wet, filled, BULK 440 of 26,099 and PARS 490 of 31,095 with no flow; default_minimal fwapg, no fill, 0 of 0 | TRUE | log.csv |
| 28 | README | one commit 1a8681f6, clean tree, fresh 0.60.1 scratch library, m4, one at a time, no recompute, model-time gate settles | TRUE | log.csv (link_sha, link_dirty FALSE, fresh_version, run_id prefix m4); status.tsv sequential; run.sh; round 4 #25 |
| 29 | README | wet load built 2026-10-24, wet b4bbc50 | TRUE | wet_load.csv |
| 30 | README file table | tiers joined by linear_feature_id as the export joins; km via lnk_rollup_wsg defaults; km_change beside #389's | TRUE | measure.R steps 3, 4, 6; round 4 #27 |
| 31 | README | filled segments hold the same spawning and rearing in both arms; under mad "they hold it there through the fill" (unfilled build not made) | TRUE as hedged | filled_km.csv identical across arms. The inference holds for BT, CM, RB in BULK and BT, RB, GR in PARS, which carry no known-habitat rows; for CH, CO, PK, ST in BULK the overlay could hold it (see finding 2). The text states it was not shown |
| 32 | research header / status | produced by minimal_wet_598 at 1a8681f6, fresh 0.60.1; proved on two groups | TRUE | log.csv |
| 33 | research "not measured" | #415's proof groups all on cw; default_minimal_mad's two groups the only mad builds on the minimal network; no filled/unfilled mad comparison | TRUE | round 4 #32 |
| 34 | RUNBOOK 2369, bundle README, config.yaml, research | knowledge's flow thresholds tuned on a default_minimal build (fwapg, unfilled, every group cw) | TRUE | research/habitat_thresholds.md:35 (fwapg on `cut-min`, run 20261102_203300-60ab009d, the default_minimal provincial run) |
| 35 | NEWS, bundle README, config.yaml | default_tuned and default_mad classify on wet's annual pick with the fill | TRUE | `grep discharge_fill: true` / `discharge_source: wet`: exactly default_tuned, default_mad, default_minimal_mad |
| 36 (r4) | research/habitat_discharge_models.md:60, header | fill set in default_tuned, default_mad, default_minimal_mad; default, default_minimal, bcfishpass set none; header "Verified 2026-12-14 (which bundles set the fill, read against their config.yaml)" | TRUE | same grep; default_parent, default_extrabreaks, default_rearbreaks also set none (list not stated as exhaustive) |
| 37 (r4) | research/habitat_discharge_models.md:62 | default_tuned, default_mad and (since #598) default_minimal_mad put every group on mad, so a filled main stem above a finite cap can pass it | TRUE | all three method tables all mad; default's thresholds carry the same finite maxima the sentence lists for default_tuned (CH 100, CO 40, ST 60, WCT 40 rearing; WCT 59.15 spawning) |
| 38 | RUNBOOK 2292, 2317, roxygen | the same fill / mad sets; default, default_minimal, bcfishpass and extends: ~ keep raw | TRUE | grep above |
| 39 | RUNBOOK 2136-2139 | cfg$chain lists three dirs; provenance points lnk_config_verify() at its own copy | TRUE | test-lnk_config.R new block (chain, `.lnk_provenance_path`) |
| 40 | RUNBOOK §6b 1141 | same network on mad and wet filled, shares cut, acc, grad, reads q-wet-fill | TRUE | log.csv tokens |
| 41 | bundle README | "holds one file of its own" | TRUE (convention) | same phrasing as default_mad/README.md:3; the one data file beside config.yaml |
| 42 | bundle README | cuts default_minimal's; everything else inherited from configs/default/ | TRUE | default_minimal dir holds only config.yaml and README.md |
| 43 | bundle README | on mad the fill reaches every group wet covers, each run logs coverage | TRUE | `.lnk_discharge_fill_applied()`; test asserts TRUE for every presence group |
| 44 | bundle README, config.yaml description | "a line with no wet value after the fill holds no stream habitat" / "every MAD test fails and the line holds no stream habitat" | **FALSE as absolute (code)** | known-habitat overlay forces spawning/rearing after classify (R/lnk_pipeline_classify.R:150-160, `frs_habitat_overlay()`, default applies it) and the gate keeps them (RUNBOOK:497-498); BULK holds 229 overlay rows (CH 27, CO 96, PK 39, SK 25, ST 42). Whether any no-flow line lies in a range is unmeasured. Finding 2 |
| 45 | bundle README | MAD maxima cap the largest rivers | TRUE | default thresholds rear_mad_max CH 100, CO 40, ST 60, WCT 40; WCT spawn 59.15 |
| 46 | bundle README | every host needs wet's table; lnk_preflight_discharge() reports it | TRUE | round 4 #39 |
| 47 | bundle README | vocabulary names segments, access, gradient, discharge source, not the size model; a default_minimal child with default's table and the two keys resolves the same four; config_name and config_hash tell them apart | TRUE | flow spec reads only the two keys (R/lnk_vocabulary.R); round 4 #11, #40 |
| 48 | bundle README Running it | study_area_run.sh / wsg_run_one.R forms | TRUE | run.sh uses the same wsg_run_one.R form |
| 49 | default_minimal README | its child is this network on MAD with wet filled | TRUE | as above |
| 50 | config.yaml comments | edge 1250 fill (#305); wet annual pick (#331); hosts need wet's table | TRUE | match default_tuned/config.yaml |
| 51 | test comments | shares default_minimal's cut and default_tuned's flow; unlisted group falls back to cw; on default_minimal the fill reaches none | TRUE | default_tuned resolves q-wet-fill; RUNBOOK; the test's own assertion |
| 52 | run.sh / measure.R comments | serial because working_<wsg> shared; BULK Skeena, PARS Peace; mad_m3s not persisted | TRUE | round 4 #45 |
| 53 | measure.R step 5 comment | "the fill reached classification where the mad arm holds habitat there" | TRUE for non-overlay species | as #31; unhedged here, but a comment in an evidence script |

## Findings

1. **CLAUDE.md, 2026-12-14 block, "Facts not worth re-deriving", third bullet: "On the minimal network the switch to `mad` moves BT, RB, CM, PK and ST as it did on the full network … segments and accessible km do not move" states as a general fact what was measured on two groups.** The evidence is BULK and PARS only (km.csv), and CM, PK, ST, CO and SK in BULK alone. Every other copy scopes it (NEWS: "Measured on BULK and PARS"; data-raw/logs/minimal_wet_598/README.md and research/minimal_network.md name the two groups); this one, in the list future sessions read as settled, drops the scope. Fix: "In BULK and PARS, on the minimal network the switch to `mad` …", as the bullet above it does. Rule: "A guard's scope, escape hatches, and remedies" (a compression dropped a condition).

2. **inst/extdata/configs/default_minimal_mad/README.md ("What changes against `default_minimal`") and config.yaml's description: "a line with no wet value after the fill holds no stream habitat" is contradicted by the code where known habitat applies.** `lnk_pipeline_classify()` runs `fresh::frs_habitat_overlay()` after classify (R/lnk_pipeline_classify.R:150-160; `default`, so this bundle, applies it), which sets `spawning` / `rearing` on segments inside a `user_habitat_classification` range regardless of the MAD test, and `lnk_habitat_gate()` keeps those flags (RUNBOOK:497-498). BULK alone holds 229 such rows (CH 27, CO 96, PK 39, SK 25, ST 42). How many no-flow lines fall in a range is unmeasured, so the size is unknown, but the absolute does not hold. The sentence copies one that predates this diff in default_mad/README.md:16 and default_mad/config.yaml:10 (and default/README.md:31's "keeps no stream habitat"); fixing this one alone leaves those. Fix: "holds no stream habitat outside known-habitat ranges". The same overlay is why README's "they hold it there through the fill" (filled_km.csv) is supported only for BT, CM, RB in BULK and BT, RB, GR in PARS; the hedge already says it was not shown. Rule: "A proxy is not the property" (none closer).
