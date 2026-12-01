# What blocks access at a barrier: copies, lift rules and barrier rules

**Verified:** 2026-11-24 against link 0.93.0 on m1's local fwapg; "Which crossings are human-made barriers" 2026-12-01 against link 0.99.0 on m4 · **Issues:** #479 (backlog move 11), #386, #236, #341, #520, #535 (backlog move 23); split out: #201 and #83 · **Produced by:** `data-raw/logs/barrier_copies_386/`, `data-raw/logs/lift_rules_236/`, `data-raw/logs/barrier_rules_341/`, `data-raw/logs/barrier_rules_535/`

What a barrier does to access is decided in three places. A gradient barrier, its lifts and their evidence are held by one group; a species' barrier is lifted where any of its observation-lift rules is met; and which crossings are human-made barriers is a rules table. Which barriers block which species (a dam for some species and not others) is not built: it is #201 and #83.

## Copies of one barrier

A group finds gradient barriers along the whole of every line it has a segment of (`streams_blk`, edge type 6010 aside), because `fresh::frs_break_find()` reads each line whole. Until 0.93.0 every group scanning a line persisted every position on it.

On `fresh_default` at 0.78.2 (241 groups, `before_fresh_default/`):

- 259 lines touch more than one group, and every gradient position on them was held by every built group scanning them: 1,224 positions, 3,087 rows, up to 13 holders (the Fraser main stem). 1,864 rows were held by a group that does not own the segment.
- No two copies differed in subtype or species list. One position was missing from its owner: LSAL's control row on the Salmon River (67492, `GRADIENT`, `barrier_ind` false, "an odd point that looks like a data error") pruned LSAL's copy, while SALR and TABR kept theirs and lifted them for eight species. The position still blocked GR and KO in the access view, whatever the control said. That is the defect #386 describes.
- 7 of `default`'s 238 control rows are filed under a group that does not own their position. All 7 are `FALLS` rows with `barrier_ind` false, and no natural barrier sits within 1 m of any, because fresh's `falls.csv` already leaves those falls out. They did nothing before the change and do nothing after.
- Falls (3,294 with `barrier_ind` true) and user-definite rows (227) are filed by their files' groups, which own every one.

bcfishpass applies its control table by position, with no group filter, and files each gradient barrier under the group of the segment it sits on (`model/01_access/sql/barriers_gradient.sql` at `smnorris/bcfishpass@3bd2824`).

**The rule from 0.93.0** (owner's decision): controls apply by position whatever group a row is filed under, and a group persists a gradient barrier only at a position it owns, with overrides and evidence only beside a natural barrier it holds. The owner is the group of the segment the position sits on, picked as the pipeline picks a segment. Where the owner would never hold a position (no modelled species there, or it does not scan the line), the lowest-coded modelled scanner holds it. No position on `fresh_default` needs that fallback.

**What moved, on 11 groups built before and after** (TABR, LSAL, SALR, ADMS, ELKR, BULK, UPCE, PCEA, LPCE, FINA, PARS; `diff_bcfishpass/`, `diff_default/`):

- `bcfishpass`: 118 gradient rows removed (105 at positions owned by a group outside the set, 11 non-owner copies whose owner holds the same row, 2 at control positions) and 81 override rows (63, 4 and 14). No segment cut differently, no access or habitat value moved after the recompute, and no lift lost.
- `default`: the same 118 gradient rows and 114 override rows (90 non-owner copies, 8 owned outside the set, 16 at control positions); no segment, access or habitat value moved, no lift lost.

The LSAL position moved nothing on these builds because every species modelled in LSAL, SALR and TABR was already lifted there. The change is what a control row means; what it opens elsewhere is measured at the next provincial run.

**A one-group run** into a schema without its dependencies no longer holds the copies it used to. Of `fresh_default`'s 1,864 non-owner copies, 72 lay below segments of the group holding them, so a lone run reads those positions as open. The rest are on no downstream path of their holder. Each owner touches the line, so the line rule lists it among the group's dependencies, and loading those dependencies' rows (`lnk_downstream_load()`) from a build at 0.93.0 or later restores every one. A closure run has the same gap, because the outlet closure leaves out a tributary group that owns a stretch of the focal group's line (FINA's copies were owned by INGR, MESI, OSPK and UOMI). `lnk_wsg_downstream_check()` refuses both: it names every modelled group touching a line on the group's downstream paths that holds no barrier rows in the schema.

The owner rule of `data-raw/recompute_deps.R` is complete for a schema built wholly at 0.93.0 or later. The scheduler stays on the line rule until a provincial run has rebuilt every group.

## Several lift rules per species

`.lnk_lift_rules()` reads each species' `parameters_fresh.csv` row as rule `own` and a bundle's `parameters_barrier_lifts.csv` as further rules. A barrier is lifted where any rule is met, and the records of two rules never add together. Under `observation_record_date: lift_floor`, which `default` sets, one rule cannot mix date floors, so "BT on two salmon records since 1990" beside "BT on one BT record of any date" needs two rules.

Until #535, no shipped bundle declared a further rule. A scratch copy of `default` declaring the candidate (BT also lifts on two or more salmon or steelhead records since 1990) runs through prepare and persist on ADMS: rule `own` lifts 34 BT positions, rule `salmon` 3, of which 2 no other rule lifts (`lift_rules_236/prove_ADMS_*.csv`).

**The candidate, province-wide** (2026-12-01, all 241 `default` groups at 0.99.0, `lift_rules_520/`). Its values are steelhead's own rule cell for cell, so the positions it lifts for BT are those steelhead's own observation rule lifts. bcfishpass's BT rule counts salmon and steelhead records too, one of them pooled with BT's own, at any date and with no control (`model_access_bt.sql`, `smnorris/bcfishpass@3bd2824`: "any features passable by salmon/steelhead should also be passable by BT").

- It adds 963 BT lifts, of which 334 sit at a position that blocks BT (gradient 25 % or 30 %, or a falls). The rest are 15 % and 20 % positions, which never block BT; #479's two ADMS lifts are of that kind.
- 123 of the 334 open stream in groups where BT is present that nothing else blocks: 1,626 km of FWA line in 20 groups, most in LNIC (351 km, four falls on Clapperton Creek), JERV (333), PARK (220), SQAM (218), COWN (173), BRKS (102) and KITR (92). It is an estimate at FWA-line resolution, checked against a build to within 0.1 % on ADMS, not habitat.
- 102 of the 123 rest on two or more salmon records and open 1,402 km alone; 1 rests on adult steelhead (41 km more), 20 on juvenile, other or unstaged steelhead (183 km more). Of the 800 steelhead records under the 123, 10 are adult or spawning by their life stage or activity, 681 another stage and 109 unstaged (a summer- or winter-run code names a run, not a stage); province-wide 1,586 of 17,309 steelhead records are adult or spawning and 11,346 carry no stage. A juvenile steelhead is not told from a rainbow trout in hand, and `default` excludes 35 steelhead records as data errors, 20 of them naming rainbow trout or residents. A rule can count salmon records without steelhead; it cannot read life stage.
- 105 of the 123 positions are already lifted for a salmon species by its own rule, so salmon already pass there in `default`. 22 have any bull trout or char record upstream in the raw records. 36 are falls, 13 of them resting on exactly two records, the case the first presence review does not count.

**`default` adopts it counting salmon only** (owner, 2026-12-01, #520; `acc-v9`, from the release after 0.99.0): BT rule `salmon`, CH;CM;CO;PK;SK, two records since 1990, 20 m, control applied. Steelhead are left out because a juvenile steelhead is not told from a rainbow trout in hand, and the rule cannot read life stage. On the count above it is the 102 salmon-resting lifts and their 1,402 km. It differs from bcfishpass's BT rule, which also counts steelhead, needs one record and pools them with BT's own. Built before and after on ADMS, JERV, LNIC, COWN, PARK and SQAM (`lift_rules_520/proof/`), it adds 73 BT lifts and 1,073.10 km of BT accessible km (the estimate: 1,073.19), and moves no other species' access, habitat or mapping code.

## Which crossings are human-made barriers

`parameters_barrier_rules.csv` is evaluated once per group into `crossings.barrier_rule_id`. `default` and `bcfishpass` ship one row, the source's own status, which reproduces the barrier set exactly: on the proof builds the marker sits on the status set in every group, and every persisted table equals the build before the rules (`barrier_copies_386/final_equal_*.csv`).

A rule moves the barrier-below marks, the mapping code's second token and the per-crossing totals' below-barrier km, never access. Two measured rule sets against the province's result on #321's parity groups, ADMS and BULK, under `bcfishpass` (`barrier_rules_341/`):

- **added**: the province's result, or outlet drop above 0.6 m, or slope times length above 120 (the `high` thresholds `lnk_thresholds()` shipped until 0.93.0);
- **in place**: for a PSCIS crossing the measured rules, keeping the province's result only where both measurements are null; every other crossing keeps its status.

Measured against those two thresholds, most crossings PSCIS calls a barrier or potential barrier are neither. In place, BULK's PSCIS crossings go from barrier to not on 779 of 1,564 and the other way on 1; ADMS 27 and 3 of 69. Added, only 1 (BULK) and 3 (ADMS) become barriers. Neither measurement exists for 566 of BULK's assessments and 20 of ADMS's. In place moves BULK's below-barrier totals for 185 to 290 crossings per species and the anthropogenic mark on 3,602 of its 42,988 segments; added moves 2 crossings per species and 10 segments. Modelled crossings and dams are unchanged in both sets. The province's result reads more than outlet drop and slope; why is below.

**What `default` runs (owner's decision, 2026-12-01, #341, #535): the province's result, as its one rule.** That result is already measured rules with a source. PSCIS's result for a closed-bottom structure is its fish passage protocol (BC Ministry of Environment 2011, *Field assessment for determining fish passage status of closed bottom structures*, Table 2): five scores (embedment 0, 5 or 10; outlet drop under 15 cm 0, to 30 cm 5, over 10; culvert slope under 1 % 0, to 3 % 5, over 10; stream width ratio under 1.0 0, to 1.3 3, over 6; length under 15 m 0, to 30 m 3, over 6), summed: 0 to 14 passable, 15 to 19 potential barrier, 20 or more barrier. Province-wide (`barrier_rules_535/province.sql`, 19,905 assessments, the PSCIS load of 2026-11-30 on m4):

- Every scored assessment's original result is its final score's class but one (original `UNKNOWN`, score 34): 10,411 `BARRIER` at 20 to 42, 1,672 `POTENTIAL` at 15 to 19 and 865 `PASSABLE` at 0 to 14 (86 of the first two since remediated or re-assessed to `PASSABLE`). Open-bottom structures (5,320) carry no score and read `PASSABLE`.
- The stored scores follow the protocol as the province applies it (`protocol.sql`): a value on a class bound goes to the higher class (a 3 % slope scores 10, a 30 cm drop 10, a 30 m length 6, a width ratio of 1.3 6), and full embedment needs both 30 cm and 20 % of the diameter. Read that way, recomputing the five scores from the measurements gives the stored final score on all but 2 of the 11,963 assessments carrying every measurement. Read as the document's text says (a bound inclusive in the lower class, embedment at 30 cm or 20 %), 1,792 differ, every one at a bound or on embedment. A later rule written on the measurements should use the province's bounds.
- 90 assessments have a current result that differs from the original (remediated or re-assessed); 87 of them score 15 or more and are now `PASSABLE`. The status reads the current result, so they are out of the barrier set; a rule on the scores would read the original assessment and put them back.

What the two thresholds retired in 0.93.0 do province-wide, in place of the result for assessed crossings (keeping the result where neither measurement exists): of the 11,997 assessed crossings in today's barrier set, 9,429 leave (7,772 `BARRIER`, 1,657 `POTENTIAL`) and 41 join. Added to the result, 41 join. Counting an assessed crossing only at a score of 20 or more takes the 1,667 `POTENTIAL` out. They are two of the protocol's five measurements, at values with no source of their own, and stream width ratio, embedment and length are left out of them; so `default` does not run them. No crossing rule file changed, and no output moves through the crossing rules.

**Unassessed crossings keep their modelled type** (owner, 2026-12-01). A modelled closed-bottom crossing is `POTENTIAL` and in the barrier set, an open-bottom one `PASSABLE`. Nothing else can be read on them: `fresh_default`'s barriers at 0.78.2 hold modelled crossings at 489,660 positions and PSCIS at 10,121.

**`POTENTIAL` stays a status** (owner, 2026-12-01). For an assessed crossing it is already a condition, the province's score of 15 to 19; for a modelled crossing or a dam it is the source's own type (a closed-bottom crossing; CABD passability code 2).

**Our own field assessments as a rule source** are split out to their own issue (owner, 2026-12-01): link holds no field-assessment table, and the rule source registry (`.lnk_barrier_rule_sources`) needs an entry for one.

**Not built.** The rule table carries a `species` column (`*` only) and an `outcome` column (`barrier` only), so later axes are new values and rows, not a redesign. Passability by species is #201 and #83. A condition on segment attributes and time (a 2 m pipe at a June to July discharge of 5 m³/s blocks chinook, with discharge per segment and month from wet) is not built: network traversal and aggregation are fresh's, what a barrier is link's, flows and temperature wet's.

**Does a rule change need a re-model?** Not a full one. The per-crossing totals take one `lnk_aggregate()` call per group (ADMS 11 to 13 s, BULK 20 to 24 s), and the marks one `lnk_access()` pass (6 to 8 s, 28 to 30 s; `timing.csv`). But `crossings` is not persisted, and the persisted `barriers` hold only the crossings today's rules select, so a rule that widens the set needs crossings the persisted table does not hold (3 ADMS and 1 BULK crossings under the added set; `unmeasured_*.csv`). Such a change re-runs the crossings phase for each group, then the recompute.
