# `default`'s adopted values: knowledge's baselines register, the owner's bull trout gradient, and cutthroat's open flow limit

**Verified:** 2026-12-30 (WCT's limit against knowledge's `research/large_rivers.md` of that day and the builds held; BT's row against NewGraphEnvironment/knowledge@9abbe38e and two builds, link 0.127.0, fresh 0.62.0); 2026-12-06 (GR's and CH's rows against NewGraphEnvironment/knowledge@cd0208c4 `inst/method/baselines.csv`; one build on m4, link 0.106.0, fresh 0.58.0) · **Issues:** #717; #712 (backlog move 53), #697; #583 (backlog move 33), #580, #588 · **Produced by:** `data-raw/thresholds_knowledge_fill.R`; `data-raw/habitat_variants_build.R` / `_score.R` with `variants_583.csv`, `wsg_roles_583.csv`, `km.sql`, `trace.sql` → `data-raw/logs/grayling_default_580/`; the same with `variants_697.csv`, `wsg_roles_697.csv`, `km.R`, `trace.sql` → `data-raw/logs/bull_trout_default_697/`; `above_limit.R` → `data-raw/logs/cutthroat_limit_717/` · **Status:** `default` takes the three GR and CH cells that differed from the register at `cd0208c4`, and departs from its proposal on BT's rearing gradient; WCT rearing has no upper flow

The knowledge repository keeps a baselines register: one row per species, stage and threshold, with the value it proposes, its source, its purpose (biological or screening) and its standing (grounded, a placeholder, or borrowed). `default` takes a row from it only on the owner's word; [`habitat_thresholds.md`](habitat_thresholds.md) holds what `default_tuned` reads from knowledge's separate tuned table.

Since #583 (the owner's answers at its plan gate, 2026-12-06), three of `default`'s cells come from the knowledge repository's baselines register (`inst/method/baselines.csv` at `cd0208c48773e531941cf227bfc6959d1608a900`), which records each value's source, purpose and standing. They reach `default`, `default_minimal`, `default_minimal_mad`, `default_parent`, `default_mad` and `default_xing`, which read `default`'s file, and `default_tuned` where the fill takes `default`'s cell.

| Species | Cell | Was | Now | Standing in the register | What it rests on |
|---|---|---|---|---|---|
| GR | `rear_gradient_max` | 0.0349 | 0.0549 | biological, grounded | the grayling catch rate in electrofishing records holds to 5.49 % and falls at 5.49–8 % (2 of 152 visits); partly the visits the tuning scores, so not independent of it (#580) |
| GR | `spawn_channel_width_min` | 4 | 3 | biological, placeholder | one constructed channel averaging 3.0 m drew spawners; no source gives a minimum (#580) |
| CH | `rear_mad_min` | 0.28 | 0.5 | biological, grounded | mean annual flow under 0.5 m³/s rates no rearing potential for juvenile chinook in the Mat-Su, whose chinook are stream-type (Woll 2015); 0.28 was a model of ocean-type fall-run chinook in northern California; Woll's flows are a regional regression, not fwapg's or wet's (#588) |

GR's spawning MAD minimum stays 0.2 (the owner, decision 2): converted from the earlier 4 m width (#307), now a kept placeholder, because the register's flows (0.21 and 0.25 m³/s in that 3 m channel) are spawning-time flows, not MAD, and link's retired observed floor (0.96 m³/s) sits far above it. The other cells of both rows are as they were. In `default_tuned` the fill keeps knowledge's fitted CH rearing MAD (0.75) and GR rearing gradient (0.0549, the same value), and takes `default`'s 3 m GR spawning width, which `mad` does not read.

Against the gradient: in #480's build the GR rearing `default_tuned` added in PARS over `default` (the gradient band mixed with the switch to `mad`) held no GR locations where 48 were expected at the core's rate ([`habitat_thresholds.md`](habitat_thresholds.md), "link's use rate beside the table's picks"). Adopting 0.0549 in `default` takes knowledge's reading of the electrofishing catch rate over that in-sample one.

**What it moves**, on one base (`default` over PARS and TESR's Yukon closure, with `default_before` and `default_mad_before`, which carry main's thresholds, classified on its segmentation; `data-raw/logs/grayling_default_580/`). Under `cw` only GR moves: rearing +934.5 km over the six groups (694.0 km in the new gradient band; every other changed stream segment passes the rearing size and gradient tests at both values, and the lake lines, edges 1200 and 1450, rear through the lake rule, which reads neither, so those moved through connectivity to the spawning and rearing that changed) and spawning +276.3 km, all in the new width band [3, 4). Under `mad` GR rearing gains 712.6 km and GR spawning does not move (its 0.2 m³/s minimum is kept); CH rearing loses 217.8 km and gains 0.7 (net 217.1): 215.0 km of the losses on lines whose flow lies in [0.28, 0.5), the rest on lines in wetland polygons whose flow is below both minima, so no minimum decides them and they moved through connectivity (`ch_other_waterbody.csv`). No other species moves. PARS reproduces #480's build to the kilometre.

**Its use rate**, size-adjusted and in sample (`model_verdict.csv`): the 940 km of GR rearing the move adds under `cw` hold 3 grayling locations where 21.8 were expected at the core's rate (0.14), and the 276 km of spawning 1 where 22.6 were expected (0.04), both read "not habitat"; grayling locations on rearing go from 224 to 227 of 244 accessible, on spawning from 206 to 207. That agrees with #480's 0 of 48 in PARS alone, now in the Yukon groups too, and is the reading the owner's decision weighed against knowledge's catch rate. The CH band holds no chinook location, but with 19 in the whole core it is underpowered.

## Bull trout's rearing gradient: 13.49 %

`default` draws bull trout (BT) rearing in streams up to 13.49 % steep (`rear_gradient_max` 0.1349, from 0.1049, which had no recorded source). The value is the owner's professional judgement from field experience with bull trout in British Columbia, taken with link's held-out check against fish records (2026-12-31, #712's plan gate). It is not the register's: that proposes 0.15 (`inst/method/baselines.csv` at `9abbe38e`, the row marked `proposed`, which its tests do not compare with `default`), so nothing there flags the difference. BT's rearing width (1.5 m) and MAD minimum (0.021 m³/s) stay, as the register's placeholders; it has no BT spawning row. The value reaches `default`, `default_xing`, `default_mad`, `default_minimal`, `default_minimal_mad` and `default_parent`; the `default_tuned` family keeps knowledge's fitted 0.1049.

**What was weighed.**

- *link's check* ([`habitat_scoring.md`](habitat_scoring.md), step 5) took both steps from 10.49 to 13.49 % (0.60 and 0.71 of the core's rate) and not the next (8 locations found, about 25 expected). It counts bull trout and Dolly Varden together. Without the two Babine groups, where the records are nearly all Dolly Varden, the two steps read 0.49 and 0.40, under the bar of 0.5, so for bull trout alone it does not settle going past 10.49 %.
- *For a higher limit:* Isaak et al. (2015) cut their network at 15 %, with under 1 % of species occurrences steeper; bull trout were found to 14.5 % in the Morice, 15.6 % in Montana and about 16 % in Idaho; Washington's 2019 manual gives 20 %, as expert judgement.
- *For a lower one:* two papers read Idaho's bull trout as rare or absent above 10 %, a limit neither original study states; in one Northwest Territories watershed fitted juvenile occupancy nears zero at 10 %; about 95 % of Isaak et al.'s juvenile sites are at 12 % or less; studies in Montana, Glacier National Park and Alberta found bull trout less often in steeper reaches, where two in Idaho and one in British Columbia found no relation. Sources and rows: the knowledge repository's `research/habitat_literature.md`, "Bull trout rearing's baselines".

**What it moves**, under `cw`, each group's two values on one segmentation (`km.csv`). Only BT rearing moves: no other species, no spawning, no access.

| Group | Before (km) | After (km) | Added |
|---|---|---|---|
| ELKR | 2,112.5 | 2,312.8 | +200.3 (9.5 %) |
| KOTL | 1,848.3 | 2,026.4 | +178.1 (9.6 %) |
| PARS | 2,623.0 | 2,778.3 | +155.3 (5.9 %) |
| BULL | 1,132.2 | 1,233.9 | +101.7 (9.0 %) |
| UARL | 928.7 | 1,008.9 | +80.2 (8.6 %) |
| CLRH | 1,247.4 | 1,318.5 | +71.1 (5.7 %) |
| REVL | 701.4 | 739.9 | +38.5 (5.5 %) |

Of the 825.1 km, 640.4 km is between the two limits, 184.4 km is gentler stream that the change joins to spawning, and 0.3 km is a lake, reservoir or wetland line. None is lost. What the value moves under `mad` is not measured: `default_mad` and `default_minimal_mad` read wet's flow, and their provincial runs will show it.

**Its use rate, read again** (`columbia/model_verdict.csv`). Five of the groups (ELKR, BULL, REVL, UARL, CLRH) are held-out groups of the earlier check, so this is largely the same fish records a second time, not new evidence. The 491.8 km added there hold 38 bull trout and Dolly Varden locations. At the core's overall rate 80 were expected (0.47, under the bar). At its rate in streams of the same order 37 were (1.03, over it): the added streams are small, and small streams hold fewer records per km. 25 of the 38 are in UARL; the other four groups hold 13. PARS and KOTL, in sample, hold 8 and 4, too few to read by stream order. So the check supports the value where stream size is allowed for, rests much on one group, and does not settle it alone.

## Westslope cutthroat's upper flow on rearing: open

`default` sets no upper limit on the flow westslope cutthroat (WCT) rear in (`rear_mad_max` 9999, from 40 m³/s; the owner, 2026-12-31, #717). The ground is steelhead's in `default_tuned` (#690): no fish record set the limit. It came with bcfishpass's example parameter file. Every bundle that reads `default`'s file or fills from it takes the open value, `default_tuned` and those that extend it included; `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` keep 40. WCT spawning's 59.15 m³/s stands: nothing here tested it.

**What the fish records say** (the knowledge repository's `research/large_rivers.md`; electrofishing visits to rivers it counts as unregulated, above 40 m³/s; the Elk is among them because the dam records behind that flag hold no reservoir at Elko Dam):

- *Against the limit, on one river.* Cutthroat were caught on 9 of 28 visits to the Elk River where it carries 45 to 55 m³/s: 5 of 21 in the pond above Elko Dam, 4 of 7 at three places on the open river. 19 of the 20 fish measured were 109 mm or shorter.
- *Hardly tested elsewhere.* None were caught on the other 71 visits. 62 of those are in groups where visits below a natural barrier caught cutthroat never or hardly ever; the other 9, on the Kootenay, could have shown them. On regulated rivers 693 visits caught none, but there the modelled flow is not the one the fish meet.
- *Under the bar* #690's limits were read against (a catch on 10 visits, 5 rivers and 3 groups): chinook and coho met it, steelhead did not and was opened all the same.

So the records do not show that cutthroat rear in large rivers generally; they contradict the limit where they test it best. As for the other species, rearing drawn on a large river is the whole channel line, and the catches are from its margins.

**What it moves.** Nothing `default` draws: every group there is sized by width, and the limit was never read. Under `mad`, `default_tuned` leaves out 896.2 km of accessible line above 40 m³/s in the 14 cutthroat groups it is built for (Kootenay River 282.2, Columbia 224.8, Kettle 77.5, Elk 74.3), and could leave out up to 144.5 km in SHUL and USHU (`above_limit.csv`, lines with a flow of their own; a main-stem line without one takes a flow along the network in `default_tuned`, and those are not counted). The open limit can add no more of those lines than that: slope and connection to spawning still decide. A smaller stream could come in too where a new reach connects it to spawning, though none did when #690 opened the other three limits. Lake and reservoir lines above 40 m³/s were drawn already, since their rule reads no flow. No build has been run at the open value but the review map's bundle, which on the Elk River gains all 74.3 km.
