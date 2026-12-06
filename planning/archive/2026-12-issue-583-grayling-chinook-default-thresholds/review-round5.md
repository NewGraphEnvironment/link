# Code-check round 5 (enumeration): #583

## Checklist read

- `code-check-python.md`: read in full. Nothing in the diff is Python, so no rule applies.
- `code-check.md`: the prose of every H3 under `## Mechanisms` read, table rows skipped (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies, in full; A fix lands in one of two callers; Restore the bug and prove the guard fires; A shared working tree; A wrapper's exit is not the work, first half; Zero-length, empty, and unset; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice, first half). Rules that stand alone, Security, and Spreadsheets and PDFs: index headings only.
- `code-check-r.md`: headings read from the index. Sections read in full: "A `data-raw/` script must load the source tree, not the installed package" (config_check.R and rules_check.R use `load_all()`) and "Postgres row order is never fixed unless the query fixes it" (km.sql, trace.sql, ch_other_waterbody.sql). The other sections were not read; none names a pattern this diff uses.
- `code-check-shell.md`, `code-check-spatial.md`: headings read from the index, no section read in full. The diff has no shell script; the SQL's FWA placement is covered under "FWA `upstream_route_measure` misses the next segment's start" (index line), which ch_other_waterbody.sql handles with a 1 mm tolerance on the start measure.

## Method

Every number below was recomputed from the CSVs in `data-raw/logs/grayling_default_580/` with Python, not copied from another sentence. `config_check.R` was re-run against a worktree of `ea11aec8` and one of HEAD: config_hash and tokens match `config_before.csv` and `config_after.csv`. `rules_check.R` was re-run: all three bodies identical. `thresholds_knowledge_fill.R` was re-run to a temp file: byte-identical to `default_tuned`'s committed file. `ch_other_waterbody.sql` was re-run on the local fwapg: rows identical to the CSV. `test-lnk_config.R` and `test-thresholds_knowledge_fill.R` pass at HEAD. The register was read with `gh api` at `cd0208c4` (12 rows: GR 6, CH 6).

Derived totals used below (six focal groups, km.csv):
GR cw rearing +934.53, GR cw spawning +276.30, GR mad rearing +712.58, GR mad spawning 0.00, CH mad rearing −217.09, CH cw 0, BT/RB 0 in every column. trace.csv: GR cw rearing in band 693.99 (+), other +246.01 / −5.47; GR cw spawning width band 276.32 (all of it); CH mad band −214.96 / +0.56, other −2.82 / +0.13 (loss 217.78, gain 0.69, net 217.09). GR spawning over the six groups: mad_after 2,468.98 against cw_after 2,790.95 (11.5 % below); before #583, 2,468.98 against 2,514.65 (1.8 %). PARS BT rearing mad/cw 1.138, RB 1.124. trace_other.csv: 1,065 rows; GR stream rows are edges 1000 and 1100 only, every one gradient ≤ 0.0349 and width ≥ 1.5 (cw) or MAD ≥ 0.021 (mad); GR lake_rearing rows edges 1200/1450; all 14 CH rows MAD < 0.28, all 14 in wetland polygons. trace_wsg sums equal trace.csv in every class; trace_other counts equal trace.csv's `other` rows.

## Statement table

| # | Where | Statement (short) | Verdict | Checked against |
|---|---|---|---|---|
| 1 | CLAUDE.md:20 | heading | no claim | |
| 2 | CLAUDE.md:22 | lands batch 43: #580, #588 | holds | planning/backlog.md:160 |
| 3 | CLAUDE.md:22 | from baselines.csv at cd0208c4: GR rear grad 0.0349→0.0549, spawn width 4→3, CH rear MAD 0.28→0.5, GR spawn MAD 0.2 kept | holds | thresholds diff; register rows |
| 4 | CLAUDE.md:22 | default_tuned re-filled; only GR spawning width moves there | holds | default_tuned diff (1 cell); fill re-run byte-identical |
| 5 | CLAUDE.md:22 | no output token moves; config_hash moves for the five | holds | config_before/after.csv, re-run |
| 6 | CLAUDE.md:22 | a test pins both rows to the register | holds | test-lnk_config.R:503–521 against register |
| 7 | CLAUDE.md:22 | habitat_thresholds.md at the research check's 3,000-word limit | holds | research_check.sh: words=2999, WORDS_MAX=3000 |
| 8 | CLAUDE.md:24 | owed items; vignette's default panel prints GR 0.0349 and 4 | holds | vignettes/pars-habitat-connectivity.Rmd:99–100 |
| 9 | CLAUDE.md:27 | owner's gate answer read "spawning MAD floor"; owner chose rearing at resume, spawning 0.46 kept | holds | planning/active/findings.md:73, task_plan.md:56–58; CH spawn_mad_min 0.46 unchanged |
| 10 | CLAUDE.md:28 | under cw only GR moves; under mad GR and CH rearing move, GR spawning does not | holds | km.csv |
| 11 | CLAUDE.md:28 | every changed GR stream segment outside its band passes both values' tests | holds | trace_other.csv (0 failing of 765 GR stream rows) |
| 12 | CLAUDE.md:28 | GR lake lines rear through the lake rule (no size or gradient test) | holds | rules.yaml GR rear L rule `thresholds: false` (its lake_ha_min sizes the lake, not the line) |
| 13 | CLAUDE.md:28 | CH segments lie in wetland polygons with flow below both minima | holds | ch_other_waterbody.csv (14/14 wetland), trace_other MAD ≤ 0.1307 |
| 14 | CLAUDE.md:29 | 940 km rearing: 3 where 21.8 (0.14); 276 km spawning: 1 where 22.6 (0.04) | holds | model_verdict.csv default_before GR any removed |
| 15 | CLAUDE.md:29 | as #480's 0 of 48 in PARS | holds | default_tuned_480/model_verdict.csv (n_band 0, expected 48.25) |
| 16 | CLAUDE.md:30 | a scratch bundle extending a shipped one by relative path is a valid variant | holds | variants_583.csv; build logs ran it |
| 17 | CLAUDE.md:31 | fill test reads default's real file | holds | test-thresholds_knowledge_fill.R:15–19 |
| 18 | NEWS.md:3 | entry heading with issue links | no claim | |
| 19 | NEWS.md:4 | three cells move, from cd0208c4 | holds | thresholds diff; register |
| 20 | NEWS.md:4 | catch rate in electrofishing records holds to 5.49 % | holds | register note; #580 body ("FDIS electrofishing records") |
| 21 | NEWS.md:4 | one constructed channel of 3.0 m drew spawners | holds | register note (row 1203) |
| 22 | NEWS.md:4 | CH 0.5 stream-type, Woll 2015, in place of an ocean-type model's | holds | register note |
| 23 | NEWS.md:4 | GR spawn_mad_min stays 0.2, converted from 4 m, placeholder | holds | thresholds; register `placeholder` |
| 24 | NEWS.md:4 | reach default, default_minimal, default_parent, default_mad | holds | those bundles `extends: default`, no thresholds of their own |
| 25 | NEWS.md:4 | default_tuned: only GR spawning width moves; CH keeps 0.75 | holds | default_tuned diff |
| 26 | NEWS.md:5 | no token moves; config_hash moves for the five; rules files unchanged | holds | config CSVs; no rules.yaml in diff; rules_check.log |
| 27 | NEWS.md:6 | cw: only GR moves, rearing +934.5, spawning +276.3 | holds | km.csv |
| 28 | NEWS.md:6 | each traced to its band or to connectivity | holds | trace.csv / trace_other.csv |
| 29 | NEWS.md:6 | mad: GR rearing +712.6, CH rearing −217.1 | holds | km.csv (net) |
| 30 | NEWS.md:6 | "the GR habitat added under cw holds 3 grayling locations where 21.8 were expected" | FINDING 5 | model_verdict: those are the rearing band's figures; the spawning band holds 1 where 22.6 |
| 31 | NEWS.md:7 | owed | holds | |
| 32 | README.md:41 | printed GR row 0.0249, 3, 0.0549, 1.5 | holds | default thresholds |
| 33 | RUNBOOK.md:2263–2266 | #307 conversions; GR spawning 0.20 converted from 4 m, kept at 3 m; default_tuned the same but BT rearing | holds | thresholds (BT/GR/KO/RB MAD cells equal but BT rear) |
| 34 | RUNBOOK.md:2275 | agreed within ~5 % on #307's build | holds | history, scoped to #307 |
| 35 | RUNBOOK.md:2276–2277 | in PARS mad reads BT and RB rearing 12–14 % above cw (km.csv) | holds | 13.8 %, 12.4 % |
| 36 | RUNBOOK.md:2277–2278 | over PARS and TESR's Yukon groups GR spawning 11.5 % below since #583 | holds | 2,468.98 / 2,790.95; 1.8 % before |
| 37 | RUNBOOK.md:2279 | salmon minima never converted | holds | pre-existing, default_mad_389 |
| 38 | ev README:1–6 | the move's cells, from cd0208c4, owner's answers 2026-12-06 | holds | |
| 39 | ev README:10–11 | fill log: default_tuned moved only GR spawn width | holds | diff; fill re-run |
| 40 | ev README:12–15 | config_check vs ea11aec8; verify clean for eight bundles; tokens unchanged; hash moved for five only | holds | re-run; verify_drift_rows 0 for all 8 |
| 41 | ev README:16–17 | three rules bodies rebuild identical | holds | rules_check re-run |
| 42 | ev README:21–22 | m4, fresh 0.58.0 @ 6b13be42, link 0.106.0 on this branch | holds | stamp_build/score; c2f22fe8, c728d26e ancestors of HEAD |
| 43 | ev README:22–24 | closure of PARS and TESR's groups (TESR, GLAR, SWIR, JENR, UJER) plus one level of line rule | holds | closure.txt (10), line_added.txt (4), log line 1 |
| 44 | ev README:24 | "into score583_default, 61.4 min (build_583.log, variant_timing.csv)" | FINDING 2 | 61.4 min is `build all done` (base plus three variant passes); the base ran 10:50:35–11:41:17, about 50.7 min |
| 45 | ev README:24–29 | four bundles; default_before = branch default + main's thresholds, sha256 29afa9c2 | holds | shasum; variants_583.csv |
| 46 | ev README:28–29 | madb pass's base re-classify matched the base digest | holds | build_583_madb.log default habitats = base_habitat_digest.csv (6/6) |
| 47 | ev README:29–31 | focal groups "picked as the cheapest holding GR and CH outside the Peace, priced from the 0.78.2 run's minutes (findings.md)" | FINDING 1 | findings.md:101–106 |
| 48 | ev README:31–33 | 12 BLOCKED lines are "the closure groups'" warn-mode checks | FINDING 3 | 8 on closure.txt groups, 4 on line_added.txt groups |
| 49 | ev README:32–33 | focal groups re-settled in error mode | holds | habitat_variants_build.R:926 `on_fail = "error"`; base_recompute.csv |
| 50 | ev README:35–36 | km.csv; under cw only GR, under mad GR and CH rearing, not GR spawning | holds | km.csv |
| 51 | ev README:37–38 | PARS 1,481.84 vs 1,482; 1,588.12 vs 1,588; 1,828.18 vs 1,828 | holds | default_tuned_480/km_pars_bulk.csv equal to 0.01 km |
| 52 | ev README:39–42 | trace outputs and band definitions | holds | trace.sql lines 36–40 |
| 53 | ev README:42–44 | every "other" GR stream segment (edges 1000, 1100, 2000, 2300) passes at both values | holds | trace_other (only 1000/1100 occur; 0 failing; the list is the rule's edge set) |
| 54 | ev README:43–44 | GR lake lines (1200, 1450) rear through the lake rule | holds | rules.yaml; trace_other edges |
| 55 | ev README:44–47 | every "other" CH segment below both minima, in a wetland polygon; placed back on FWA by line and measure | holds | trace_other; ch_other_waterbody re-run |
| 56 | ev README:48–51 | score outputs; variants compared with the base; every role in sample | holds | score_583.log; wsg_roles_583.csv |
| 57 | ev README:53–54 | schemas dropped; NOTICE and blank lines stripped | holds | no `%583%` schema in local fwapg |
| 58 | ch_other_waterbody.sql:1–4 | the 14 CH 'other' segments, placed by line and start measure | holds | 14 rows = trace_other CH rows; SQL takes the FWA segment at or below the start |
| 59 | config_check.R:1–4 | what it does | holds | code read and re-run |
| 60 | default_before/config.yaml | branch default with main's (ea11aec8) thresholds; its values | holds | ea11aec8 file sha 29afa9c2; cells |
| 61 | default_mad_before/config.yaml | default_mad with main's thresholds | holds | same |
| 62 | km.sql:1–4 | spawning/rearing km per group and species under four bundles | holds | SQL |
| 63 | rules_check.R:1–4 | builds each rules file to tempfile, compares body without Generated line | holds | code, re-run |
| 64 | trace.sql:1–8 | flags differing per segment, classed by band; mad_m3s from working network | holds | SQL; trace sums reconcile |
| 65 | query_width_mad_equivalent.R:6–14 | GR 4 m at #307; since #583 3 m; script reads widths from default's file; default --out is #307's dir | holds | script lines 61, 73–74 |
| 66 | default/README.md:14 | MAD minima converted (#307); GR spawning 0.2 from 4 m, so cw/mad no longer one size for GR spawning | holds | thresholds |
| 67 | default/README.md:15 | GR 5.49 % and 3 m placeholder; CH 0.5 Woll 2015 in place of 0.28 ocean-type; register records standing | holds | register |
| 68 | default/README.md:31 | conversions; GR spawning 0.20 from 4 m; GR/CH values from the register | holds | thresholds |
| 69 | default/config.yaml:244 | provenance source text | holds | thresholds; register |
| 70 | default/config.yaml:249–250 | synced 2026-12-06, checksum 43e2f0e6… | holds | shasum |
| 71 | default_mad/README.md:14 | default converts 2 m→0.041, 1.5 m→0.021; GR 0.20 kept at 3 m; salmon/WCT bcfishpass's but CH rear 0.5 | holds | thresholds |
| 72 | default_mad/config.yaml:5–8 | BT, GR, KO, RB converted but GR spawning's; CH rearing from register; rest bcfishpass's | holds | thresholds |
| 73 | default_tuned/README.md:26 | GR spawning: width 3 m not read; MAD 0.2, spawning fit no_response | holds | default_tuned file; fill log |
| 74 | default_tuned/config.yaml:16–17 | GR spawning keeps default's (3 m; 0.2) | holds | file |
| 75 | default_tuned/config.yaml:67–68 | synced, checksum 699ef96d… | holds | shasum |
| 76 | research/README.md:43 | index row | holds | |
| 77 | habitat_baselines.md:3 | Verified/Issues/Produced by | holds | |
| 78 | habitat_baselines.md:3 | Status: "the register's other species not read" | FINDING 4 | register at cd0208c4 holds GR and CH only (12 rows) |
| 79 | habitat_baselines.md:5 | register columns: value, source, purpose (biological/screening), standing (grounded/placeholder/borrowed) | holds | register header and value sets |
| 80 | habitat_baselines.md:7 | three cells from register at full sha; reach four bundles and default_tuned where the fill takes default's cell | holds | gh api resolves sha; bundles |
| 81 | habitat_baselines.md:11 | GR rear grad row: grounded; holds to 5.49 %, falls at 5.49–8 % (2 of 152); not independent | holds | register note |
| 82 | habitat_baselines.md:12 | GR spawn width row: placeholder; one 3.0 m channel | holds | register |
| 83 | habitat_baselines.md:13 | CH rear MAD row: grounded; Mat-Su stream-type; 0.28 ocean-type northern California; Woll's a regression, not wet's | holds | register note (it says "a regression", "not wet's model") |
| 84 | habitat_baselines.md:15 | GR spawn MAD 0.2 kept; register flows 0.21/0.25 are spawning-time, not MAD; retired 0.96; default_tuned keeps 0.75 and 0.0549, takes 3 m | holds | register; habitat_discharge.md table; default_tuned file |
| 85 | habitat_baselines.md:17 | #480: 0 where 48 expected in PARS | holds | default_tuned_480/model_verdict.csv |
| 86 | habitat_baselines.md:19 | cw: GR rearing +934.5 (694.0 in band), lake lines through lake rule; spawning +276.3 all in [3,4) | holds | km.csv; trace.csv |
| 87 | habitat_baselines.md:19 | mad: GR rearing +712.6, GR spawning 0; CH loses 217.8 gains 0.7 (net 217.1); 215.0 in band; rest wetland, below both minima | holds | trace.csv; ch_other_waterbody.csv |
| 88 | habitat_baselines.md:19 | no other species moves; PARS reproduces #480 to the km | holds | trace.csv (only GR, CH); km_pars_bulk.csv |
| 89 | habitat_baselines.md:21 | 940 km: 3 of 21.8 (0.14); 276 km: 1 of 22.6 (0.04); "not habitat"; 224→227 of 244; 206→207 | holds | model_verdict.csv; totals.csv buffer 0 |
| 90 | habitat_baselines.md:21 | CH band holds no chinook location; 19 in the core, underpowered | holds | n_core 19; n_rearing 19 in both mad variants |
| 91 | habitat_discharge.md:3 | Verified/Issues line | holds | register holds GR spawn_mad_min 0.2 (placeholder) and CH 0.5 |
| 92 | habitat_discharge.md:11, 15 | table header; GR spawn MAD row | holds | thresholds; default_tuned |
| 93 | habitat_discharge.md:21 | default CH/CO/ST rear minima 0.5, 0.03, 0.02; tuned 0.75, 0.1, 0.5 | holds | both files |
| 94 | habitat_discharge.md:21 | CH 0.5 since #583; Woll; Agrawal via Sheer; acts only under mad; 215 km in [0.28, 0.5) on TESR's Yukon groups; no chinook location, underpowered | holds | register; km.csv (cw CH unchanged); trace.csv 214.96; model_verdict |
| 95 | habitat_discharge.md:27 | GR spawning no longer one size two ways since #583; 0.96 above | holds | |
| 96 | habitat_thresholds.md:3 | Verified/Issues | holds | |
| 97 | habitat_thresholds.md:21, 28 | CH 0.5 (0.28 until #583); GR 0.0549 (0.0349 until #583) | holds | thresholds |
| 98 | habitat_thresholds.md:41 | built before #583 with GR 0.0349 / 4 m, CH 0.28 | holds | #480 build (link 3eda2d94) predates the branch |
| 99 | habitat_thresholds.md:74, 191 | default took GR's gradient; index row | holds | |
| 100 | test-lnk_config.R:464 | default-vs-tuned CH,rear_mad_min,0.5,0.75; no GR row | holds | full cell diff of the two files (16 differences, no GR) |
| 101 | test-lnk_config.R:480–484 | title and comment: width minima converted, GR spawning's kept from 4 m | holds | passes |
| 102 | test-lnk_config.R:503–521 | GR's six and CH's six = register; each grounded/placeholder/borrowed | holds | register 12 rows equal `want`; passes |
| 103 | test-thresholds_knowledge_fill.R:166–171 | GR's fitted 0.0549 is default's own since #583, so no changed cell | holds | passes |

103 statements: 98 holds, 5 findings (the headings and code with no claim are inside rows 1 and 18; SQL and R bodies are covered by rows 58–65).

## Copies elsewhere

Searched every tracked file outside `planning/`, `data-raw/logs/` and the frozen `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` bundles for `0.0349`, `3.49`, `0.28`, `width-converted`, `converted from its/the width`, GR within 60 characters of `4 m`, `within about 5`, `two ways`, `one/same stream size`, and GR rearing gradient / spawning width wording. Current statements outside the diff stating an old fact: none.

- History, left alone: CLAUDE.md:41 (2026-12-05 block, GR gradient among knowledge's picks link disagreed with), CLAUDE.md:1082–1094 and 1191 (2026-10 blocks), NEWS.md:803–809 (0.6x release), research/habitat_discharge_scoring.md:15 (`4 m ≈ 0.20`, #302's table), research/habitat_thresholds.md:41–60 (the #480 build, labelled "Built before #583").
- Present tense but still true: research/habitat_discharge.md:33 (the literature check's "converted 0.20" is still the value converted from 4 m); data-raw/query_habitat_thresholds_mad.R:5 ("#307 since gave `default` width-converted ranges"); research/README.md:44 (habitat_discharge.md covers `default`'s width-converted minima); default_tuned/README.md GR rearing row (lists gradient 0.0549 as filled, which it is, now equal to `default`'s).
- Owed, as accepted: vignettes/pars-habitat-connectivity.Rmd:99–100, README.md's PARS rollup.

## Findings

- **[severity: fragile]** data-raw/logs/grayling_default_580/README.md:29-31 — "The focal groups were picked as the cheapest holding GR and CH outside the Peace, priced from the 0.78.2 provincial run's minutes (the move's archived `findings.md`)." The cited findings.md (lines 101–106) prices SWIR's closure at 2 groups / 2.8 min and CAMB's at 1 / 3.0 min, both cheaper than TESR's 6 / 11.5, and records that TESR's closure was chosen because the Yukon records are thin (it pools TESR, GLAR, SWIR, JENR and UJER's locations). PARS, in the Peace, was picked as the vignette's and README's group, not for cost. The sentence gives a selection rule the record does not show. Suggested: "PARS (the vignette's group) and TESR's closure, chosen over cheaper single groups (SWIR, CAMB) because the Yukon groups' GR and CH records are thin; priced from …".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression runs both ways: a sentence that gained a claim the source does not hold)
- **[severity: fragile]** data-raw/logs/grayling_default_580/README.md:24 — "into `score583_default`, 61.4 min (`build_583.log`, `variant_timing.csv`)" gives the base 61.4 min. In build_583.log that figure is `build all done in 61.4 min`, the `--step=all` run: the base (10:50:35 to its last recompute at 11:41:17, about 50.7 min) plus the `default`, `default_before` and `default_mad` passes (3.2, 3.2 and 4.1 min). Wrong scope for the number.
  - **Rule:** code-check.md "A proxy is not the property" (a sentence describing a figure is a claim about what the figure stands for)
- **[severity: fragile]** data-raw/logs/grayling_default_580/README.md:31-33 — "The 12 `BLOCKED` lines in the build log are the closure groups' warn-mode downstream checks". In the same paragraph the closure (`closure.txt`, 10 groups) is kept apart from the line rule's additions (`line_added.txt`). 8 of the 12 BLOCKED lines are on closure groups; 4 are on the line-added groups ATLL, FINA, LBTN and NAHR. Say "the base groups'".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a quantifier over a member list it does not match)
- **[severity: fragile]** research/habitat_baselines.md:3 — the Status says "the register's other species not read". At the cited commit `cd0208c4`, `inst/method/baselines.csv` holds 12 rows, GR's six and CH's six (`gh api …/contents/inst/method/baselines.csv?ref=cd0208c4`), so there are no other species to leave unread. The phrase implies rows that do not exist. Drop it, or say the register holds only GR and CH at that commit.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a claim about an external system settled by reading that system)
- **[severity: fragile]** NEWS.md:6 — "In sample, the GR habitat added under `cw` holds 3 grayling locations where 21.8 were expected at the core's rate". The figures are the GR **rearing** band's (model_verdict.csv, `default_before`, GR rearing any, removed: n_band 3, expected 21.85). The spawning band the move adds holds 1 where 22.6 were expected, and the two bands overlap, so "the GR habitat added" is wider than the number. CLAUDE.md:29 and habitat_baselines.md:21 say rearing. Write "the GR rearing added under `cw`".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restatement whose population is wider than its source's)

index, diff and changed files read from file
