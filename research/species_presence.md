# Species presence: which groups each species is modelled in

**Verified:** 2026-12-25 (tracker and overlay counts re-read; record counts are dated measurements of bcfishobs: 2026-10-31 (`presence_check_402/`), 2026-11-23 (`presence_check_501/after/`), 2026-12-04 (`presence_check_542/`), 2026-12-12 (`presence_check_516/`), 2026-12-13 (`presence_check_516/after/`) and 2026-12-25 (`presence_check_669/`); the pipeline description read against the code on 2026-11-29) · **Issues:** #402 (this), #497 and #501 (rainbow trout and steelhead), #515 and #590 (the literature), #516 (kokanee's return), #542 (link's own records), #431 (the overlay), #470 (the record rule), #425 to #427 (alias codes and lift thresholds), #582 (this consolidation), #669 (coho in the Nazko) · **Produced by:** `.lnk_presence_check()` (`R/lnk_presence_check.R`) and `.lnk_presence_measures()` (`R/lnk_presence_measures.R`) through `data-raw/wsg_species_presence_check.R` (bcfishobs 375,962 rows at the first run); historical zones from `data-raw/presence_evidence_load.R` (retrieved 2026-10-31); range codes from `data-raw/logs/presence_range_515/` (read 2026-11-29) and `data-raw/logs/presence_literature_590/` (read 2026-12-13) · **Status:** provisional: 249 cells added, 12 removed, 96 kept, none pending; the 2026-12-25 check, on the decided tables, flags 96 cells, 95 kept and NAZR coho added

## What a presence cell decides

`default`'s species presence table is 246 groups by 13 species, with a `notes` cell per group. Since #431 it is bcfishpass's copy plus link's overlay (`overrides/wsg_species_presence_overlay.csv`, 263 rows: 120 cells the reviews added and NAZR coho by the rule below, 11 the reviews removed, LARL GR and UTRE CH kept absent where the copy marks them, and the 129 `ko` cells, each with its reason). A cell marked `t` puts a species the bundle models into that group's model. A mark for CT or DV, which `default` does not model, keeps that species' records (DV records feed the BT lifts where the tracker counts them as BT) and promotes the CT, DV and RB group. The pipeline reads the table two ways:

- **As written.** The record rule (`.lnk_observation_species_map()`, [`species_pooling.md`](species_pooling.md)) keeps a record only as a species its own group marks present, and `lnk_pipeline_species()` picks the species to classify. A record of an unmarked species reaches no observation break, no code 2 and no barrier lift, in its own group or any other.
- **Promoted, for breaks only.** `lnk_presence()` makes a whole group present when one member is (the groups are the bundle's `presence_groups.csv`: salmon CH, CM, CO, PK, SK; and CT, DV, RB). Only `.lnk_pipeline_prep_minimal()` reads that, and only for species the bundle models: a promoted species' barrier positions break the streams. Classification, access and mapping code follow the cell as written (an ADMS PK promoted by its salmon had no `access_pk` or `mapping_code_pk` in the 2026-11-03 build).

So a cell can be wrong two ways that matter: a species modelled, or its records kept, where nothing shows it lives there; and a species recorded in a group whose records the pipeline throws away.

## The rule

A cell is supported by **at least one record dated 1950 or later** (operator, 2026-10-30). The first answer was five records, revised before any code: a single fish caught above where the species had been recorded is real evidence, often the only one. Each flag carries its count of records, years and sources, reported, never judged.

**Coho in the upper Fraser enter by a rule of their own** (the owner, 2026-12-24, #669): a group comes in on surveys in two or more years, or on one survey confirmed by a photo, a genetic or an eDNA sample, and a group already in stays ([`coho_upper_fraser.md`](https://github.com/NewGraphEnvironment/knowledge/blob/989af3297a14fe976bbaf696cb712fae8c64c6b0/research/coho_upper_fraser.md#the-rule-for-links-coho-range), in the knowledge repository). By it NAZR is marked, on DFO's Nazko River records of 1999 (present beside a spawner count of 0) and 2001. The check does not read DFO's counts, so it counts no coho record there and flags the cell `present_unsupported`.

A record counts when it:

- is of the species, with `CCT`, `ACT` and `CT/RB` read as `CT`, as the pipeline reads them (bcfishpass's filter tests the raw code and does not admit them);
- is not excluded by `observation_exclusions.csv` or `observation_exclusions_link.csv` (`data_error` or `release_exclude`), the one helper the pipeline and the validator also use (`.lnk_observation_exclusion_keys()`);
- is not a release, tagged as bcfishpass tags one (`smnorris/bcfishpass@620dbe4`, `load_observations.sql`): its `source` up to the first colon is `Releases Database:`, its `source_ref` names the BC release records database or stocking, or its exclusions row sets `release_include`. (74,495 of the 375,962 records by source, 75,739 with the `source_ref` tests);
- is dated 1950 or later (a year before 1850 or after the current year is undated, and an undated record does not count);
- or is a record of another species the tracker counts as it in that group, with the row's year limit. A BT flag resting on DV records alone would, if accepted, model BT in a group with no BT record; its story says so.

The check judges each cell as written and reports, beside it, whether promotion makes the species present and through which members.

## What it found

351 of 3,198 cells were flagged at the first run (`summary.csv`, 2026-10-31):

| species | cells present | present, no record | absent, recorded | of those, one record | of those, present through their group |
|---|---|---|---|---|---|
| BT | 158 | 1 | 8 | 2 | 0 |
| CH | 125 | 3 | 20 | 9 | 12 |
| CM | 55 | 1 | 22 | 12 | 17 |
| CO | 100 | 1 | 21 | 7 | 17 |
| CT | 112 | 5 | 2 | 2 | 2 |
| DV | 194 | 3 | 0 | 0 | 0 |
| GR | 82 | 1 | 1 | 1 | 0 |
| KO | 4 | 1 | 137 | 11 | 0 |
| PK | 60 | 1 | 32 | 5 | 32 |
| RB | 210 | 2 | 1 | 1 | 0 |
| SK | 84 | 2 | 39 | 9 | 34 |
| ST | 79 | 3 | 34 | 17 | 0 |
| WCT | 16 | 0 | 10 | 6 | 0 |

**Present with no record (24).** 12 have no record of the species at all, among them UDEN's six salmon and steelhead ("added as test for Ulkatcho") and KTSU's CH and ST ("updated based on PSE spawning data", evidence the check cannot see). The other 12 rest only on releases (8; LPRO's RB has 90, every one a release) or undated records (4).

**Absent with records (327).** 82 cells have one record, 89 have two to four, 156 have five or more; 238 have a record since 1990. Kokanee are 92 of the 156 large cells (KO is marked in four groups and recorded in 137 more, median 11 records; 52 of the 137 also hold release records that do not count). A promoted absent cell of a species the bundle models has its barrier positions break the streams but the species is not classified (the 2 promoted CT cells change nothing: `default` does not model CT). No group promotes steelhead, and in 17 of its 34 cells a single record is all there is. Of the Mackenzie's 29 flags, 7 are salmon or steelhead on one or two records (1969 to 1998) that the "Mackenzie basin" note leaves absent on purpose.

## What the check does not count

132,502 records sit under codes the table has no column for (157 codes at the first run, per group in `groups.csv`), most of them other fish. Eight name a table species, and at the first run the pipeline dropped them because its filter matched codes exactly:

| code | name | records | counts as |
|---|---|---|---|
| SST | Steelhead (Summer-run) | 404 | ST |
| WST | Steelhead (Winter-run) | 358 | ST |
| ADV | Dolly Varden (Anadromous) | 79 | DV |
| BT/DV | either, suspected BT | 57 | BT |
| DV/BT | either, suspected DV | 52 | BT, only where DV pools into BT (`default`'s `species_pooling.csv`) |
| RB/CT | either, suspected RB | 23 | counts as neither (operator, 2026-11-16) |
| ABT | Anadromous Bull Trout | 12 | BT |
| ` RB` | (leading space) | 1 | nothing reads it |

Since #470 the tracker's alias rows count the first seven as the right-hand species where stated, so the check reads them too (`alias_sensitivity.csv` is the measurement of the four flags that move). Counted that way, FINA ST, UFRT ST and MFRA BT became absent but recorded, and VICT DV became supported; the decisions below settle all four.

## Measures before a record counts

The operator's first look at the flags (2026-10-31) named what a record must survive: a salmon above a never-passable barrier with no lake to rear in is an error (Kootenay Lake, reached above Bonnington Falls before the end of the last ice age, is the counter-example); a lone record means different things by species and place; UTMs are often mistyped; fish rarely live very high or on 25 to 30 % gradients. The check **measures** each record and **judges** none; the rules below were set from these numbers.

What each measure is, per record (`.lnk_presence_measures()`), and what it cannot see:

| Measure | What it is | Limits |
|---|---|---|
| Filed under another group's code | The record's own 50k watershed code runs through no part of the group it is filed under (`fwa_streams_20k_50k`). 2,574 records. | Comparing the record's code with the matched stream's repeats bcfishobs's own matching (A, C and D are matched by that code). A UTM typo large enough to move a record off its stream leaves it unmatched; a UTM zone test is tautological (the 98 records whose zone disagrees with their longitude all sit within about a degree of a zone edge). |
| Elevation | The point's Z, the matched stream's elevation (0 read as NA). | A lake record carries the lake surface; a misplaced record carries the wrong stream's. One ceiling for the province ignores geography; a ceiling from the records' own percentiles flags a fixed share whether or not any are errors. |
| Natural barrier below | For CH, CM, CO, PK, SK, ST and KO: the kind of the nearest falls, gradient or user-definite barrier below that blocks the species, and the counting records of the species' lift pool above it, presence ignored. | Lifts are not read (they count only records of species a group marks present, so cannot judge an absent cell). Bonnington Falls is not a falls row, and barriers outside BC (Kootenai Falls, Grand Coulee) are absent, so historic access needs a native-range table, not geometry. CHUK, HAYR, KCHL, SAHT and SHEK hold no barrier rows. |
| Rearing lake (KO) | The largest lake above that barrier, placed by the stream segments through it (FWA lake polygons carry no local code). Of 3,374 counting KO records above a blocking barrier, 42 have no lake above it, in 15 of 140 KO cells. | The minimum lake size is the operator's, not the data's. |
| Lake, known sockeye lake | bcfishobs matched the record to a lake; its lake is in `dfo_known_sockeye_lakes.csv`. | |
| Main stem | The record's blue line continues upstream outside its group: a fish possibly passing through. | Side channels carry their own blue line and read as tributaries. |
| Historical zone | The record's 50k code carries a "BC Historical Fish Distribution - Zones (50,000)" reach of the species. | Pre-2001 FISS, the same source as bcfishobs's FISS records, so not independent; 49 of the 67 known errors sit on a zoned stream. |
| Sites, waterbodies, years | Distinct per cell. A waterbody is a lake's or wetland's own identifier, else the blue line the record is matched to (bcfishobs gives stream records a group-level `waterbody_identifier`). | Repeat surveys put many records on one site: 375,962 records sit on 179,815 species-locations (cutthroat aliases folded), so a record count overstates the evidence. The last year of many cells is one survey's: 1995 (the FISS synoptic surveys) was the most common among the cells reviewed in November 2026 (34 of 327), and of most of those in the Taku and the Unuk, so many sites can be one crew's work. |

**What the measures see of known errors.** `recall.csv` holds the 67 `data_error` records of `observation_exclusions.csv`. 36 sit above a blocking natural barrier with at most 2 records of their class above it; 21 sit above 1,400 m, 10 of them not caught by the barrier; 6 sit on a segment gradient of 0.25 or more, all already caught. So 46 are caught by the barrier or elevation measure. The other 21 have no geometric tell (steelhead likely misidentified rainbow, and points the source places elsewhere within reachable water: SETN records that belong in the Yalakom or the Fraser delta). Every one of the 67 has its own code in its own group.

**What the flagged cells look like.** Of the 327 absent-recorded cells, 117 rest on a single waterbody and 94 on a single site. Of the 168 anadromous ones, 12 have every record above a blocking barrier (6 with at most 2 records of the class above), 21 are recorded only on a main stem flowing through the group, 59 have no record on a zoned stream, and 22 lie in the Columbia (11), Mackenzie (7) and Yukon (4), where native range decides. Of the 137 kokanee cells, 123 have lake records and none has every record above a barrier with no lake (15 have some). The story of each cell with records of its own species carries its measures: 319 of the 351 rows; the other 32 are the 24 present cells with no counting record and 8 BT cells resting on pooled DV.

**Range sources.** McPhail and Carveth (1993, *Field Key*) and "Provincial Fish Ranges - Generalized" (public WFS) were read for six cells only (#515, `data-raw/logs/presence_range_515/`); McPhail (2007) is not in the library. "Provincial Fish Ranges - Watersheds" is a custom download, not read, whose codes 1, 2 and 8 were overwritten from the records; neither range layer is independent of the records. The E-Fauna probe was not done, and no native-or-introduced table per species by major drainage is built.

## The decisions in force

The operator set the record rules from `measures.csv` and `recall.csv` and decided the cells on 2026-11-01 (`data-raw/logs/presence_check_402/decision_session/decisions.md`), then 16 more on 2026-11-23 (`presence_check_501/`): the ten the first review had left to look into, the two rainbow cells resting on stocked fish, and four the check reads differently since #470 (VICT DV, FINA ST, MFRA BT, UFRT ST); six were confirmed from the literature on 2026-11-29 (#515). Every call is provisional, and each decided tracker row's story opens with its reason. The record count was shown, not used: a five-record bar was picked by eye and dropped.

**Record rules (2026-11-01).**
- **Barriers:** a salmon or steelhead record does not count when the nearest natural barrier below it that blocks it is a mapped falls or a hand-entered barrier with at most one other record of its lift pool above it: 216 records, catching 5 of the 37 known errors that have a count. Only the nearest barrier is read (50 records count past a thin falls further down, in cells the review did not touch). Records whose nearest is a modelled gradient barrier with at most one other record above still count (1,004, 613 of them coho): they are the evidence that could test the 15 and 20 % access gradients. Applying the rule to every barrier would have caught 36 of the 37, by assuming the gradients were right.
- **Elevation:** no rule. 1,400 m was chosen from where the known errors sit, not from biology. Of the 19 records above it that were not known errors, 16 Sustut records count (one lake at about 1,450 m and its streams, four species, 13 surveys from 1975 to 2001, no barrier below); the other three (KOTL ST, likely a rainbow; MESI SK, a Sustut survey placed across the divide; GUIC CH, placed in the headwaters for a salvage near the mouth) are data errors, now in link's own exclusions file (`observation_exclusions_link.csv`, #436). None changes a presence cell.
- **Rainbow trout and steelhead (2026-11-23, #497, #501; RUNBOOK §7, "The record rule"):** a record coded `ST`, `SST` or `WST` counts as rainbow trout where RB is marked present, and an `RB` record never counts as steelhead. They are one species whose juveniles cannot be told apart in the field: 58 % of RB records sit in water steelhead can reach (no unlifted natural barrier to steelhead below; dams, and whether steelhead live there, are not counted), and 348 ST records sit above a barrier no steelhead lift opens (`data-raw/logs/rb_st_497/`).

**Salmon and steelhead marked absent but recorded (168 cells, 2026-11-01),** by the evidence left after the rules:
- **Strong** (3 or more sites, 2 or more waterbodies, a record since 1990, none above a modelled barrier): 39, all added.
- **Some** (2 or more sites): 55, all added; six flagged to recheck (pinks in ADMS and DOGC, sockeye in MCGR, MORK and UFRA, chinook in MUSK).
- **One site:** 50. 17 with a record since 1990 were added; 10 recent ones were not, because the species is unusual that far inland (chum in HORS and STHM, pinks in LSAL and WILL, coho in FRAN, STUR and CHES, sockeye in BONP, LNIC and COTR); 23 with nothing since 1990 stay unmarked.
- **Columbia, Mackenzie and Yukon:** 20, unmarked on 2026-11-01. Dams and falls cut salmon off from the Kootenay and upper Columbia. Eleven were read against the literature on 2026-12-13 (#590, `presence_literature_590/`; McPhail 2007 not held): KUSR CH added, McPhail and Carveth's key naming chinook spawning in Bennett Lake's tributaries; ten kept absent, among them the lower Liard chum (BEAV, LIAR, LMUS), where the key names only "a sporadic run" (owner).
- **No records left after the rules:** 4. BRID ST, STUL CO and MESI SK stay unmarked; TURN ST stays absent from the literature (#515: steelhead do not reach the Mackenzie).
- **Steelhead in FINA and UFRT** (made absent but recorded by the alias codes) stay absent (2026-11-23): single records in the Mackenzie basin. The two winter-steelhead records count as rainbow trout where RB is present.

**Resident species.**
- **Unmarked as outside the native range (2026-11-01):** GR in LARL and all ten WCT cells.
- **Bull trout added (2026-11-23):** CHIL, CLWR, EUCH, LKEC, LSAL, MUSK, SALR and STUL, on DV records the tracker reads as bull trout inland; MFRA, on one sea-run bull trout record.
- **Cutthroat kept absent (2026-11-23):** FINL and LOMI, single records in the Mackenzie basin.
- **Rainbow trout removed (2026-11-23):** LPRO and UPET, resting only on stocked fish. LPRO's DV cell still makes RB present there for breaks through the `ct_dv_rb` presence group.
- **Rainbow trout kept absent from the literature (2026-11-29, #515):** CRYL, UFRT and TUTR. McPhail and Carveth's key calls rainbow trout native on the upper Liard, the generalized layer reads them exotic over all 35 BC Liard groups, and bcfishpass's copy marks RB present in 15, so CRYL, one 1985 lake record, stays absent; UFRT is the lower Liard and TUTR the Yukon, outside the range.
- **Cutthroat kept present from the literature (2026-11-29, #515):** CLRH and DUNC, where westslope cutthroat are core and WCT is also marked. The owner's 2009 snorkel sighting in Little Glacier Creek (`lnk_000001`, `default`'s `observations_link.csv`, #542, #572) is entered as WCT, so DUNC's WCT cell goes from 9 to 10 counting records (`presence_check_542/cells.csv`) and the CT cell rests on the copy and the literature (bcfishobs's one cutthroat record there is a 1913 release).

**Cells marked present without a counting record (24, 2026-11-01).** Removed: the six Upper Dean salmon and steelhead cells added as a test, and three resting only on stocked fish (CT in THOM and LNTH, GR in BULL). DV in VICT was removed for stocked fish and added back on 2026-11-23 on one wild sea-run record (1977). Kept: the PSE-backed Kitasu Bay cells, undated-only BT and DV, CT in UEUT, and three with no records and no evidence of absence. CT in CLRH and DUNC were held, then kept present from the literature on 2026-11-29 (above). CARP's kokanee cell, a test value, was removed on 2026-12-12 (#516); the two rainbow cells (LPRO, UPET) were removed on 2026-11-23 (above).

**Kokanee (2026-12-12, #516; [`kokanee_presence.md`](kokanee_presence.md)):** 129 groups present by the knowledge repository's rule, eleven with records kept absent.

All six #515 cells keep the value bcfishpass's copy gives them, so they have no overlay row. The 2026-12-25 check, on the decided tables, flags 96 cells: 95 decided `keep`, and NAZR coho, decided `add`.

## The tracker

`configs/default/wsg_species_presence_review.csv` holds one row per flagged cell (357 rows): the flag, the rule, a story drafted from the evidence, and a decision (`pending`, `keep`, `add`, `remove`) with reviewer, date and issue. The check refreshes a pending row's story, never touches a decided one, and keeps and reports a row it no longer flags. A decision to add or remove is carried out as an overlay row whose `reason` names the decision and the rule; a decision that agrees with bcfishpass's copy has no row (QUES ST and VICT DV). A moved cell moves the `acc` output token (the presence species columns are in its spec).

No run reads the tracker, and it is deliberately not declared under the bundle's `files:`: a declared file enters `config_hash`, so a review edit would make link read every earlier build as another bundle (`recompute_readers_check.R` refuses to recompute groups that read it, and an export of an earlier build ships without the bundle files).

## Lifts are a separate threshold

A presence cell decides whether a record is seen at all; whether a record seen above a natural barrier lifts it is `parameters_fresh.csv`'s `observation_threshold`. In `default` that is 2 records on or after 1990-01-01 for CH, CM, CO, PK, SK, ST, GR and KO, and 1 for BT, RB and WCT (`pipeline: observation_record_date: lift_floor` holds each species' records to its own date floor). BT has a second rule in `parameters_barrier_lifts.csv`: two salmon records since 1990 (#535). The `bcfishpass` bundle keeps bcfishpass's 5 with its strict date test (`observation_date_min` 1990-01-02), so a single salmon above a falls makes the segment read "observed upstream" (code 2) and does not lift the falls. #427's move from 1 to 2 for `default` added lifts only where at least two records stand above a barrier (SQAM +4 per salmon species and +24 steelhead, LSKE +6, HARR +8), where 1 would have added several times as many, most on a single record (`data-raw/logs/record_rule_470/lifts_427.csv`). BT lifts count DV records only where the tracker pools DV into BT.
