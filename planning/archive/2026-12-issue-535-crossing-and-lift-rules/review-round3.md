# Code-check round 3 — branch 535-backlog-move-23-which-crossing-and-lift

## Checklist read

- code-check.md: read the prose (not the `|` rows) of every H3 under `## Mechanisms`. Read in full: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "A guard's scope, escape hatches, and remedies", "One fact derived twice", "Verification that reads its own output", "Written data outlives the fix", "Zero-length, empty, and unset are three different things". The other mechanisms were read from their prose only as far as their index line. Not read: 31 of 39 H3s, stand-alone rules and Security among them; none names a tool or shape this diff uses.
- code-check-r.md: "`on.exit()` at a script's top level never fires", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "Postgres row order is never fixed unless the query fixes it…", "`system2(stdout = TRUE)` warns on a non-zero exit…", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "Verify a float-formatting fix in its consumer, not through `as.numeric()`" (its CSV paragraph). 128 of 134 not read.
- code-check-spatial.md: "FWA `upstream_route_measure` misses the next segment's start". 98 of 99 not read.
- code-check-shell.md: none read in full; the diff's shell surface is `psql -f` usage lines only, which none of the 76 headings' index lines names (`\quit`/`:'var'` not used). 76 not read.

## Mechanism

Every earlier finding was a number computed over one population and written about another
population that sounds the same: lifts the candidate *adds* written as lifts it *lifts*;
records by *run code* written as records by *life stage*; BT-blocking *positions* written as
positions that *open water*; rows whose *current result equals the original* written as all
rows. The shared assumption is that the noun in the sentence ("records", "positions", "the
barrier set", "no other species' … moves") names the population the producer counted. It
did not, because each producer's unit is set by its join or its scope (a per-lift
aggregate, a whole-view query, a check over identical segments only), and that unit is not
visible in the CSV column or log line the sentence was written from. Round 3 finds the same
mechanism three more times: per-lift record counts summed into "records" (a record under
nested lifts counted once per lift), a check scoped to identical segments written as
covering all segments, and the raw PSCIS current result written as "default's barrier
set".

## Enumeration

Every added sentence or cell stating a number, a quantifier or a scope, in the files named.
"pairs" = one row per (lift, record) in `added_lifts_records.csv`.

| file:line | claim | checked against | verdict |
|---|---|---|---|
| NEWS.md:4 | salmon rule: CH;CM;CO;PK;SK, two since 1990, 20 m, control | lift CSV row; CH row of default `parameters_fresh.csv` | holds |
| NEWS.md:4 | `default_tuned`, `default_parent`, `default_minimal` inherit it | test-lnk_observation_records.R new test; `lnk_vocabulary_resolve()` gives acc-v9 for minimal and parent (read-only run) | holds |
| NEWS.md:4 | all 241 groups at 0.99.0; 1,626 km through 123 lifts in 20 groups | `run/candidate_totals.csv` (241, 123, 1626.235, 20) | holds |
| NEWS.md:4 | 102 rest on ≥2 salmon records, open 1,402 km | `count2_lifts.csv` rests_on×opens (102); `subset_salmon/candidate_totals.csv` 1401.945 | holds |
| NEWS.md:4 | 21 lifts resting on steelhead stand on 69 steelhead records, 6 adult or spawning | `added_lifts_records.csv`: 69 pairs, 28 distinct records; 6 adult pairs, 3 distinct records | **wrong** (F1) |
| NEWS.md:5 | acc-v9 replaces acc-v8 for four default-family bundles; bcfishpass keeps acc-bcfp-6 | test-lnk_vocabulary.R; resolve for minimal/parent | holds |
| NEWS.md:6 | stored scores match on all but 2 of 11,963 complete assessments | `protocol.out` view reading: complete 11963, complete_but_final_differs 2 | holds |
| NEWS.md:6 | no crossing rule file changed | `git diff --stat` (no parameters_barrier_rules.csv) | holds |
| RUNBOOK.md:760-762 | default declares one rule (BT salmon); inherited by three; bcfishpass declares none | lift CSV; new test | holds |
| RUNBOOK.md:1729 | `default` declares BT's salmon rule | config.yaml `files:` | holds |
| barrier_rules_535/README.md:3-5 | m4, load 2026-11-30, 19,905 rows, md5 23b82a50… | `province.out` §0 | holds |
| barrier_rules_535/README.md:12-13 | `province.out` reproduces the planning probe on every number | findings.md:87-104 | holds |
| barrier_rules_535/README.md:17-18 | original result is the score's class on 12,948 of 12,949; one UNKNOWN scores 34 | `province.out` §2 | holds |
| barrier_rules_535/README.md:19-21 | text reading: 1,792 of 11,963 differ, all at a bound or on embedment | `protocol.out` (1792; complete = 12949 − 986); view reading leaves 2, both embedment | holds |
| barrier_rules_535/README.md:21-22 | province's reading: 2 differ | `protocol.out` | holds |
| barrier_rules_535/README.md:23-25 | 9,429 of the 11,997 in **today's barrier set** leave, 41 join; added 41; score ≥ 20 1,667 leave | `province.out` §5 (numbers hold); "today's barrier set" is the raw view's current result, not default's set after `user_pscis_barrier_status` | numbers hold; **scope wrong** (F3) |
| barrier_rules_535/province.sql:7-8 | the "barrier set" is what default's one rule (the source's own status) puts in it: current result BARRIER or POTENTIAL | default's `overrides/user_pscis_barrier_status.csv` (1,387 rows) against the view: 243 join, 34 leave | **wrong** (F3) |
| barrier_rules_535/protocol.sql:4-14 | five scores, classes 0-14/15-19/20+, the Table 2 values; units in metres | `protocol.out` component tables agree with these bounds | holds |
| lift_rules_520/README.md:3-7 | candidate values are steelhead's own rule cell for cell | default `parameters_fresh.csv` ST row | holds |
| lift_rules_520/README.md:9-13 | m4, 153f6154 (0.99.0), fresh 0.57.0, obs version 1795714122218; 241 of 241, none failed; 69 to 125 s, median 85 | `zz535.run`; `count_all.log` (0 FAILED, "241 of 241"); `count_seconds.csv` (69.0, 125.2, 84.9) | holds |
| lift_rules_520/README.md:27-29 | ADMS 34 own, 2 added; BULK 200, 0 | `candidate_province.csv` | holds |
| lift_rules_520/README.md:29-30 | threshold-99 adds 0 in ADMS, threshold-1 13 | progress.md:65 (mutation schemas since dropped) | holds (record only) |
| lift_rules_520/README.md:31-32 | every held position one holder: 7,245,091 / 7,245,091 | `candidate_totals.csv` | holds |
| lift_rules_520/README.md:33 | every added lift's evidence ≥ 2 distinct records | analyze.R `stopifnot`, run completed | holds |
| lift_rules_520/README.md:34-37 | ADMS 1,225.52 against 1,226.64 (−0.09 %) | `validate_ADMS.csv` | holds |
| lift_rules_520/README.md:40-42 | 963 / 334 / 123 in 20 groups | `candidate_totals.csv` | holds |
| lift_rules_520/README.md:44-46 | 1,626 km; LNIC 351, JERV 333, PARK 220, SQAM 218, COWN 173, BRKS 102, KITR 92, then 13 under 42 km | `candidate_province.csv` (LNAR 41.14 largest of the 13) | holds |
| lift_rules_520/README.md:52-54 | 102 → 1,402; +1 → 1,443; +20 → 1,626 | `subset_salmon*`/`candidate_totals.csv`; only_salmon*.csv equal the c2 sets | holds |
| lift_rules_520/README.md:56-57 | 105 of 123 already lifted for a salmon species | `count2_lifts.csv` salmon_own_lifts | holds |
| lift_rules_520/README.md:58-59 | 22 of 123 have char upstream | `count2_lifts.csv` n_char_upstream | holds |
| lift_rules_520/README.md:60-61 | 36 falls; 13 on exactly two; 12 of them two salmon | `count2_lifts.csv` | holds |
| lift_rules_520/README.md:62-65 | "800 steelhead records under the 123": 10 adult, 681 another stage, 109 no stage; the 21 stand on 69 (6, 31, 32) | `added_lifts_records.csv`: 800 pairs, 402 distinct records (6 adult, 60 unstaged, 336 other); 69 pairs, 28 distinct (3, 9, 16) | **wrong** (F1) |
| lift_rules_520/README.md:66-68 | province-wide 1,586 of 17,309 adult or spawning; 11,346 no stage | `context_stage_mix.csv`; `count(DISTINCT observation_key)` = 17,309 | holds |
| lift_rules_520/README.md:69-70 | 35 steelhead exclusions, 20 naming rainbow or residents | `context_steelhead_exclusions.csv` (15+20; cites 20) | holds |
| lift_rules_520/README.md:72 | one adult-steelhead lift, Shakan Creek, LNIC, 41 km | `count2_lifts.csv` | holds |
| lift_rules_520/README.md:74-75 | per-lift km overlap, do not sum | `split_rests_on.csv` salmon 2,507 vs 1,402 | holds |
| lift_rules_520/README.md:80-87 | proof groups ADMS + the five where the salmon rule opens most km; no lift opens water across a group boundary | `subset_salmon/candidate_province.csv` top 5 JERV, LNIC, COWN, PARK, SQAM (BRKS 102 next); `opened_groups == wsg` on all 123 | holds |
| lift_rules_520/README.md:88-91 | ADMS and LNIC end on the post-condition; JERV's first after attempt hit the 20 min bound, retry 3.3 min | `build_after.log` lines 405, 570, 1240-1242 | holds |
| lift_rules_520/README.md:95-97 | BT gains 73; every added evidence row salmon; nothing lost; no other species' lifts move | `overrides_moved.csv` (2+8+14+6+16+27), `evidence_added.csv`, `diff.log` | holds |
| lift_rules_520/README.md:98-100 | 10 lines re-cut; on them no other species' accessible km moves; identical segments: no other species' access/habitat/mapping code moves; BT access moves on 5,237 | `recut_lines.csv` (10), `diff.log` | holds (scoped) |
| lift_rules_520/README.md:101-104 | per-group BT km and 1,073.10 against 1,073.19 | `bt_accessible_km.csv` | holds |
| lift_rules_520/README.md:105-106 | log table one row for its config_hash | `diff.log` | holds |
| research/barrier_rules.md:3 | header: verified dates/hosts, issues, producers | logs present | holds |
| research/barrier_rules.md:37 | until #535 no shipped bundle declared a further rule; ADMS 34 own, salmon 3, 2 no other lifts | unchanged lift_rules_236 record | holds |
| research/barrier_rules.md:39 | candidate equals steelhead's rule; bcfishpass counts salmon+steelhead, pooled with BT, any date, no control | ST row; findings.md:141 | holds |
| research/barrier_rules.md:41 | 963, 334 block BT, rest are 15/20 % positions; #479's two ADMS lifts of that kind | `added_lifts.csv` held_as of the 629 non-blocking (1500 402, 2000 227); ADMS both 1500/2000 | holds |
| research/barrier_rules.md:42 | 123 of 334; 1,626 km in 20 groups; LNIC (351 km, **four falls on Clapperton Creek**) …; within 0.1 % on ADMS | `candidate_province.csv`; LNIC's 351.21 is six lifts: four Clapperton falls (~309.9), Shakan (41.05), Prospect (0.30) | **wrong** (F4) |
| research/barrier_rules.md:43 | 102 → 1,402; +1 (41 km); +20 (183 km) | subset totals (1442.996 − 1401.945; 1626.235 − 1442.996) | holds |
| research/barrier_rules.md:43 | "800 steelhead records under the 123, 10 adult, 681 another stage, 109 unstaged" | as README:62 | **wrong** (F1) |
| research/barrier_rules.md:43 | province-wide 1,586 of 17,309; 11,346; 35 exclusions, 20 rainbow/residents | context CSVs | holds |
| research/barrier_rules.md:44 | 105 / 22 / 36 / 13 | `count2_lifts.csv` | holds |
| research/barrier_rules.md:46 | adopted: 102 lifts, 1,402 km; differs from bcfishpass (steelhead, one record, pooled) | subset totals; findings.md:141 | holds |
| research/barrier_rules.md:46 | proof: 73 BT lifts, 1,073.10 km (estimate 1,073.19) | proof CSVs | holds |
| research/barrier_rules.md:46 | "and moves no other species' access, habitat or mapping code" | read-only SELECT on `fresh_535_before`/`_after` re-cut segments: CH, CO, ST, RB spawning or rearing differ (e.g. COWN 354154854 CH rearing; SQAM 360774073 ST/RB rearing); diff.R checks only accessible km on re-cut lines | **wrong** (F2) |
| research/barrier_rules.md:57 | Table 2 scores and classes | `protocol.sql` header, `protocol.out` | holds |
| research/barrier_rules.md:59 | 10,411 BARRIER 20-42; 1,672 POTENTIAL 15-19; 865 PASSABLE 0-14; 86 remediated; one UNKNOWN 34; 5,320 open-bottom unscored | `province.out` §1-2 (10330+81, 1667+5, 81+5) | holds |
| research/barrier_rules.md:62 | province's reading: all but 2 of 11,963; text reading 1,792, every one at a bound or on embedment | `protocol.out` | holds |
| research/barrier_rules.md:63 | 90 differ; 87 score ≥ 15 now PASSABLE; the status reads the current result, so they are out of the set | `province.out` §4; none of the 87 is in default's PSCIS status overrides | holds |
| research/barrier_rules.md:65 | of the 11,997 in **today's barrier set**, 9,429 leave (7,772, 1,657), 41 join; added 41; score ≥ 20 takes 1,667 out | `province.out` §5 numbers; set is the raw view, not default's | numbers hold; **scope wrong** (F3) |
| research/barrier_rules.md:65 | no crossing rule file changed, no output moves through the crossing rules | diff stat | holds |
| research/barrier_rules.md:67 | fresh_default barriers at 0.78.2: modelled at 489,660 positions, PSCIS 10,121 | `fresh_default.barriers` on m4 (489,670 rows / 489,660 rounded positions; 10,121) | holds |
| research/barrier_rules.md:69 | POTENTIAL: score 15-19; CABD code 2 | findings.md:109 | holds |
| research/barrier_rules.md:73 | species `*` only, outcome `barrier` only | unchanged rule table | holds |
| vocabulary.csv:33 (acc-v9) | ≥2 salmon records since 1990; salmon count, floor, control; 253 positions that block BT, 102 open 1,402 km | `split_rests_on.csv` (253), subset totals (102, 1401.945) | holds |
| vocabulary.csv:30 (acc-v8) | retired `next` | convention | holds |
| parameters_barrier_lifts.csv:2 source | bcfishpass BT rule counts salmon and steelhead (`model_access_bt.sql` @3bd2824) | findings.md:141 | holds |
| parameters_barrier_lifts.csv:2 notes | default's salmon count, floor, control; 253 / 102 / 1,402 | as acc-v9 | holds |
| config.yaml:201-205 | checksum of the lift CSV | `shasum -a 256` = fee1b340… | holds |
| analyze.R:11-24 | three counts; S_before/S_after definitions; kept-segment rule | code | holds |
| analyze.R:63-65 | BT's access gradient 0.25, so 2500, 3000 and falls block | default `parameters_fresh.csv` BT row | holds |
| count.R:4-31 | candidate values; per-group steps; four lift tables and held table copied; schema dropped | code | holds |
| records.R:4-19 | what each block reads | code | holds |
| proof/diff.R:7-21 | checks 1-5; check 3 on identical segments | code | holds |
| proof/build.R:1-20 | copied from barrier_copies_386 with one change; label link535-proof | code; `fresh_535_before.log` | holds |
| test-dictionaries.R:410-413 | default declares the lifts table; loop holds every declaring bundle | `declaring()` + loop | holds |
| test-lnk_observation_records.R:369,375,378 | salmon only; no other species gains a rule; bcfishpass none | asserts | holds |
| test-lnk_vocabulary.R:115-116 | a branch's own `next` rows are counted | code | holds |

## Findings

- **[severity: bug]** NEWS.md:4; data-raw/logs/lift_rules_520/README.md:62-65; research/barrier_rules.md:43 — the steelhead "record" counts are (lift, record) pairs, not records. `records.R` sums each lift's `n_steelhead`, and a record above nested lifts (Clapperton, PARK 354123581, SQAM 360872270 …) is counted once per lift: `added_lifts_records.csv` holds 800 steelhead rows under the 123 but 402 distinct `observation_key`s (6 adult or spawning, 60 unstaged, 336 other), and under the 21 non-salmon lifts 69 rows but 28 distinct records (3 adult, 16 unstaged, 9 other). NEWS's "69 steelhead records, 6 of them adult or spawning" and the README/research "800 steelhead records … 10 … 681 … 109" each about double the records, beside a province-wide 17,309 that is distinct records. Say "402 steelhead records (6 …)" and "28 records, 3 adult", or name the unit as lift-record pairs.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: bug]** research/barrier_rules.md:46 — "and moves no other species' access, habitat or mapping code" is wider than the proof measured. `diff.R` checks other species' access, habitat and mapping code on identical segments only; on the 10 re-cut lines it checks accessible km. Read-only on `fresh_535_before`/`_after`, other species' habitat moves there: COWN 354154854 at 4586 m, CH rearing 82.9 m t + 83 m f before, 165.9 m f after; SQAM 360774073 at 1414.9 m, ST and RB rearing 515 m t before, 611 m f after; over the 10 lines CH spawning −183 m, CH rearing −266 m, ST and RB rearing −781 m. The README (lines 98-100) scopes it correctly; scope the research sentence the same way, or state the re-cut habitat moves.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: bug]** data-raw/logs/barrier_rules_535/province.sql:7-8; data-raw/logs/barrier_rules_535/README.md:23-25; research/barrier_rules.md:65 — "today's barrier set" (11,997) is the PSCIS view's raw `current_barrier_result_code`, but the comment says it is "what default's one rule (the source's own status) puts in it". `default` applies `overrides/user_pscis_barrier_status.csv` (1,387 rows) to PSCIS status first; against the view that override takes 34 of the 11,997 out and puts 243 in. The 9,429 / 41 / 1,667 figures are against the raw result, so they are not default's set. Either apply the override in `province.sql` or say the set is the province's current result before link's status overrides.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: bug]** research/barrier_rules.md:42 — "LNIC (351 km, four falls on Clapperton Creek)": LNIC's 351.21 km comes from six lifts. The four Clapperton falls open about 309.9 km. Shakan Creek's adult-steelhead falls adds 41.05 km and Prospect Creek 0.30 km (`count2_lifts.csv`, `candidate_province.csv`). The parenthetical gives the group total to four lifts that make up part of it.
  - **Rule:** code-check.md "One fact derived twice"

Code: no bug found in count.R, analyze.R, records.R, proof/build.R, proof/diff.R, the SQL probes, the config/vocabulary rows or the tests (checksum verified; tokens resolve to acc-v9 for all four default-family bundles; `--only` matches exactly because every count-2 measure is an integer; the one user-definite barrier `a_ud` drops sits past its line's FWA end and is not in `fresh_default.barriers` either).

index, diff and changed files read from file
