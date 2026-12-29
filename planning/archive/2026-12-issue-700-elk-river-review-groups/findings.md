# Findings — Add the Elk River to the habitat review groups, so westslope cutthroat's tuned rule can be seen beside default (#700)

## Measured while planning, 2026-12-28

- **The issue changed during planning** (23:55 UTC): from adding an area to also drawing the tuned WCT rule. The plan is drafted from the new body.
- **What `default` holds in ELKR** (a province-wide build of 2026-11-03, older than the published one): 38,525 segments, 12,487 km. Bull trout draws 2,126 km. WCT rears on 2,042 km and rears or spawns on 2,050, with 3,760 km accessible. Every segment has grayling access 0, so grayling draws nothing.
- **The published `default` export holds 38,402 segments in ELKR** (12,487 km; WCT rearing 2,049 km and spawning 1,596, connection lines included), run `20261225_090537-5117538f`. The review set needs both sides cut alike, so this is the count to expect.
- **What the tuned WCT rule reaches,** on the 2026-11-03 build, each segment's own slope and the discharge table: 2,043 accessible segments (570 km) pass it that `default_tuned`'s limits refuse, before connectivity. At slopes of 20 to 25 %, 828 km are blocked and 11 km open, since WCT's access limit is 20 %. 85.2 km of accessible river is above 40 m³/s and 10.8 km above 59.15, WCT's spawning maximum; `default`, by width, draws spawning on all of the 10.8.
- **Atlas lines with no local watershed code,** which link models none of: MORR 352.3, BULK 280.1, PINE 386.5, SETN 88.0 km, which is the contracts' 1,107 of 65,617. ELKR adds 169.3 of 12,656.2: 1,276 of 78,273.
- **Discharge covers ELKR:** 10 modelled lines (0.8 km) have none.
- **What ELKR's walk reads,** by the line rule: BULL CANO CLRH COLR KHOR KOTL KOTR LARL REVL SMAR UARL. Those read DUNC, KETL and SLOC besides, and the rule closes there. None of the four review groups reads any of the 15. In `fresh_default_tuned`, CANO CLRH COLR KHOR LARL REVL UARL are held at the config hash from before #690 (`eb25da85…`; now `d330ef6d…`), and `barriers_seed.R` refuses another hash. The 15 took 56 min in the last provincial `default` build.
- **The held groups outside the 15 that read them** are FRCN, OKAN and SIML: named by the driver, at the old hash, so not recomputed.
- **The parent judge needs no new full build for the review bundle:** it compares tokens, species, fresh commit and the parent table's run ids, never a config hash or a config's name (`.lnk_gradient_parent_judge()`). `barriers_seed.R` leaves the habitat thresholds out when it compares two bundles.
- **Nothing on the modelling path changed** between `5c875557`, where the four groups were last built, and `282578b9`.
- **Inputs match:** this database's observations (`1797917929634`), modelled crossings (`1797972699907`), dams (`9c1a9af3…`) and PSCIS (`6e8ddfbf…`) are those of the live `default` entry (run `20261225_090537-5117538f`). The reference database and its files are rebuilt on Tuesdays, so the input check may call them old from 2026-12-29 on.
- **ELKR's `default` part was built on another machine type.** Snapped barrier positions can differ by up to 4e-9 m between machine types, and cuts are rounded to the metre; the `cuts` step checks it early.
- **The grading script** (the knowledge repository, `f6167078`):
  - takes one run of exactly the groups asked for;
  - stops on a key that is not fitted and does not draw `default` ("neither tuned nor link's default"), so WCT rearing under the review bundle is refused today;
  - `STAGE=published` stops with "no stretch in common" where nothing is accessible in both sets. The published grayling grades hold 31,315 ELKR segments, none accessible;
  - WCT rearing's grade record is withheld, so its key reads `withheld` and its rows carry no grade.
- **Bull trout spawning and grayling rearing are not drawn as published either.** Bull trout's 25 % slope is held at 5.49 % (owner, #480, 2026-12-04, until it is refitted), and both are sized by flow where the published rules use width. The key table says so in words. Only the slope is one cell; the first is the open decision.
- **The knowledge repository's large-river count** (its pull request 552) was open, with conflicts, on 2026-12-28. Its page says young chinook and coho were caught above the old limits, steelhead on none of 177 visits, and that two reports describe young steelhead in the Bulkley and Morice main stems.

## Measured at the resume, 2026-12-29 UTC

- All of ELKR above 40 m³/s is the Elk River itself: 85 km, up to 73 m³/s, 10.8 km of it above 59.15. No ELKR segment has grayling access other than 0.
- Lines with no local watershed code, counted again on the atlas: 1,276.2 of 78,273.3 km over the five groups.
- The closure of ELKR and the 11 groups it reads resolves to those 12 groups, so the driver's own addition makes the 15.
- **The knowledge repository's count on large rivers** (its #549, merged 2026-12-29): young chinook caught on 61 of 172 visits above 100 m³/s, coho on 95 of 224 above 40, steelhead on none of 177 above 60, which its page reads as not settling it; two reports describe young steelhead in the Bulkley and Morice main stems. Westslope cutthroat was not part of it.

## Checked before the build, 2026-12-29 UTC

- **The two sides are built from the same inputs.** This database's fish observations (version `1797917929634`), modelled crossings (`1797972699907`), dams (content md5 `9c1a9af3…`) and PSCIS assessments (`6e8ddfbf…`) are the ones the published `default` (run `20261225_090537-5117538f`) and `default_tuned_parent` (run `20261228_165453-72817119`) name. The flow table is still the load built 2026-10-24.
- **No other bundle's `config_hash` moves:** the 11 bundles hash the same on this branch and on main at `8accc414`; `default_tuned_review` is new.
- Published `default` in ELKR for westslope cutthroat, connection lines included: accessible 3,760.3 km, rearing 2,049.3, spawning 1,596.0. On the 2026-11-03 build, 631 km of accessible stream passes the tuned limits and is not drawn by `default`.
- **The grading code already takes a group with nothing accessible:** grayling in ELKR on the published network gives 31,315 rows, all `not_accessible`. What stopped was the comparison with the published grades.

## To carry into the later phases, 2026-12-29 UTC

- KETL, one of the 15 groups, also reads OKAN's barrier rows, which stand in `fresh_default_tuned`: do not drop them before `tuned` and `verify` finish
- Phase 5: #694's `proof.R` holds no totals or groups, so it proves the five-group tiles as it is; its `run.sh` writes into #694's folder, so copy it with this folder as `ev`. #690's `review_set_proof.R` cached grade files by path, where a later set would meet the old bytes; this folder's copy caches by sha256
- Not run yet: `proof.R`'s three `--compare=review` altered copies, `check_export.R`, `review_set_proof.R`. `proof.R --compare=parent` and its `--alter=spawn` ran on BULK and SETN only
- Phase 4: the knowledge repository's `research/review_grades.md` and its `CLAUDE.md` passage on grading a few groups say four groups, four rules drawn whole, "needs five groups with fish and without, and there are four", and that cutthroat is modelled in none of them. All four change with the new set. Cutthroat rearing stays withheld, so neither its NEWS nor its pull request says the rule is graded
- Phase 6: `CLAUDE.md`'s #690 status says large rivers have not been studied for coho and steelhead; the knowledge repository's `research/large_rivers.md` has studied them since
- Review: `tiles.sh`, `tiles_screens.R` and Phase 6's changes come after the reviewed commit `ec5020db`, so `/code-check branch` needs a fifth round over them (`review-round5.md`) and then its step 4b block again with five rounds, before the pull request
- Two contract phrases round 4 called imprecise and left: "fish records come from the river's margins" holds for the electrofishing records only (`review_segment_v1.yaml`, the fourth limit of `review_tiles_v1.yaml`), and `wct_spawning.csv` names a cause only for rows `default` alone draws
- On the standing builds of BULK, MORR, PINE and SETN, connecting rearing moves whole clusters whose gradient did not change, in every group and species but one (steelhead in MORR, 29 segments on one stream). So neither "touches a changed segment" nor "the whole cluster moved" can judge a rearing difference between a parent-gradient build and its control; `proof.R` counts them by kind instead
- **`bcfishobs.observations` was republished at its source during the build** (after the `tuned` run's check, 05:10 UTC, and before 06:23). Every build here reads version 1797917929634, the one the published `default` read, under `--preflight-note`. Do not reload that table before the review set is published; once `default` is exported from newer records, the two sides are no longer cut alike and the five groups are rebuilt

## Measured on the builds, 2026-12-29 UTC

- **The proof's first run failed one check, and the check was wrong:** six gained segments, short stream lines in wetlands of 2.3 to 6.4 ha, are under the tuned minimum flow. The wetland rule rears such lines whatever their slope and flow (the control build draws 124 of them under the minimum flow, on slopes up to 16 %), and the check named only the lake rule. It now tests each gain against every rearing rule, as fresh compiles it, and against the known-habitat table
- WCT in ELKR, rearing km: `default` 2,049.3, `default_tuned_parent` 1,884.7, the tuned rule 2,514.9 (both `default` and the rule 1,935.6; `default` alone 113.7; the rule alone 579.3). The rule gains 630.2 km over the control and loses none: 74.3 km on rivers above 40 m³/s, 556 km on slopes over 8.49 % and on lines those join, of it 4.8 km above 20 %
- WCT spawning km: `default` 1,596.0, both tuned bundles 1,348.1. `default` alone draws 269.4, all but 6.3 of it on streams under the minimum flow; the tuned side alone 21.5

## Issue context

**If we do it:** the habitat review map shows westslope cutthroat's tuned rearing rule beside link's `default`, as it does for the other tuned species. **If we never do:** the one tuned rule with nowhere to look at it stays that way, since none of the four review groups (Morice, Bulkley, Pine, Seton) holds the species and link's tuned bundle does not draw the rule.

## Problem

The review set and its tiles cover MORR, BULK, PINE and SETN. link models westslope cutthroat in none of them, so `keys.json` gives `WCT_rear_v1` and `WCT_spawn_v1` no groups and the map draws nothing. Every other species in the set has at least one group.

An area alone would not show the comparison. `default_tuned` keeps `default`'s westslope cutthroat rearing values, because the tuned rule rests on six watershed groups, so both sides of the map would draw one rule:

| | size | gradient | upper flow |
|---|---|---|---|
| tuned (knowledge's `thresholds.csv`, `underpowered`) | MAD at least 0.03 m³/s | at most 25 % | none |
| `default`, by channel width | at least 1.5 m | at most 8.49 % | none |
| `default_tuned` today | MAD at least 0.03 m³/s | at most 8.49 % | 40 m³/s |

## Proposed solution

Add the Elk River group, ELKR, as the fifth review group, and draw the tuned westslope cutthroat rearing rule there as the tuned side of the comparison.

**Decided (2026-12-28):** the map is for seeing tuned against `default`, for each species with a tuned rule, in groups that hold it. So the tuned rule is drawn for review with its status beside it (too few groups to trust), whatever `default_tuned` adopts. Drawing it for review does not adopt it: how the review build carries the rule without changing what `default_tuned` promises its other readers is the plan's to settle.

- `default` draws 2,050 km of westslope cutthroat habitat there (rearing or spawning, counted 2026-12-28 on a province-wide build of `default`), beside 2,126 km for bull trout.
- It is one of the six groups the knowledge repository's westslope cutthroat rearing test could score, so it has electrofishing visits with and without the species.

Steps, as for the four groups in #540 and #690:

1. Build ELKR, with the tuned westslope cutthroat rearing rule, under `default_tuned` and `default_tuned_parent`, with the groups below it the build needs. The four groups took about 5.5 hours with the groups below them.
2. Add it to the habitat export, with no change to the four groups already there.
3. The knowledge repository grades it with the published curves and adds it to its key table (bull trout there will be graded).
4. Make the review set and the tiles again with five groups.

Watch for:

- **What the map can say about westslope cutthroat.** The rule rests on six groups, so it is drawn for looking only. Its grade is withheld because its curve predicts no better than no rule does. The page says both beside the lines.
- **The 40 m³/s upper flow limit** `default_tuned` still holds on westslope cutthroat rearing comes from no fish record, like the three #690 cleared, and it is not in the tuned rule. Left on, it would cut the largest rivers off the tuned side.
- The Elk drains to the Kootenay and crosses into the United States, so the groups below it are the Columbia's, none of which the four-group build ran.
- ELKR is listed as holding grayling, and `default` draws no grayling there. Say it as "none drawn", not as a gap in the build.
- The set's text names four groups in several places (`review_segment_v1.yaml`, `review_tiles_v1.yaml`, the check page).

## Not here

Species with no tuned rule (chum, pink, kokanee, rainbow trout and the rest): there is nothing to compare, decided 2026-12-28.

Relates to #332, #694, #690 and NewGraphEnvironment/knowledge#301

