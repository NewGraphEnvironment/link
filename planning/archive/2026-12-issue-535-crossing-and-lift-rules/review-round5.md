# Code-check round 5 — branch 535-backlog-move-23-which-crossing-and-lift

## Checklist read

- **code-check.md.** I read the prose (not the `|` rows) of every H3 under `## Mechanisms`. I read these in full: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "One fact derived twice". I read the opening paragraphs of the rest: "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is". I did not read "A shared working tree…", "Written data outlives the fix" or "Serialization loses meaning silently" past their first lines, nor the 25 H3s outside Mechanisms, none of which names a tool or shape this diff uses.
- **code-check-r.md.** I read "`stats::aggregate()` has three separate silent behaviours…", "Verify a float-formatting fix in its consumer, not through `as.numeric()`", "`on.exit()` at a script's top level never fires", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "`system2(stdout = TRUE)` warns on a non-zero exit…" and "Postgres row order is never fixed unless the query fixes it…". I did not read the other 128.
- **code-check-spatial.md.** None read this round; round 4 read the three FWA headings and the diff since then touches no SQL. I did not read the other 99.
- **code-check-shell.md.** None read; the diff since round 4 has no shell. I did not read the other 76.

## Mechanism this round

The mechanism is the same one, met through a class label. `records.R` sorts each count-2 lift into a class:

- `salmon` when `n_salmon >= 2`;
- `steelhead_adults` when `n_salmon + n_steelhead_adult >= 2`;
- otherwise `steelhead_other`.

So `steelhead_other` means "the lift needs a record that is not salmon and not an adult steelhead". It does not mean "every steelhead record under the lift is juvenile, other or unstaged". The prose writes the class as the second population.

Four of the 20 such lifts that open BT water are nested in HOMA. Each rests on one adult steelhead record (counted adult by its activity, "Spawning location") and one stageless record. That record is one of the 3 adult or spawning records the same paragraphs count under the 21.

## Enumeration

Every sentence or cell the branch added that states a number, count, quantifier or scope. I focused on what 4e78e70e rewrote and its copies. Where a row was settled in round 4 and nothing it reads has moved, I re-read it against the same source.

| file:line | claim | checked against | verdict |
|---|---|---|---|
| CLAUDE.md:22 | the rule's values; three bundles inherit it; acc-v9 `next`; bcfishpass keeps acc-bcfp-6 | lift CSV; read-only `lnk_vocabulary_resolve()` on all five bundles (default_parent and default_minimal also acc-v9) | holds |
| CLAUDE.md:22 | 241 groups at 0.99.0; lifts at 253 BT-blocking positions; 102 open 1,402 km | `split_rests_on.csv` salmon 253; `subset_salmon/candidate_totals.csv` 102, 1401.945; `zz535.a_count2` 253 rows, 253 distinct | holds |
| CLAUDE.md:22 | six groups: 73 lifts; 1,073.10 against 1,073.19 | `overrides_moved.csv` (2+8+14+6+16+27); `bt_accessible_km.csv` sums | holds |
| CLAUDE.md:22 | no crossing rule file changed; the result is the protocol | diff (no crossing CSV); `protocol.out` | holds |
| CLAUDE.md:27 | 963 / 334 / 123; #479's two ADMS lifts are 15 % and 20 % | `candidate_totals.csv`; `added_lifts.csv` ADMS held_as GRADIENT:1500 and GRADIENT:2000 | holds |
| CLAUDE.md:28 (4e78e70e) | "some" SST/WST records sit at rearing locations | read-only query: 50 SST/WST records carry a rearing activity | holds |
| CLAUDE.md:28 (4e78e70e) | 1,586 of 17,309 adult or spawning by stage or activity | `context_stage_mix.csv` (1586+4377+11346 = 17,309); query count 17,309 | holds |
| CLAUDE.md:29 | 800 pairs; 402 distinct under the 123 | recomputed from `count2_lifts.csv` and `added_lifts_records.csv`: 800 and 402 | holds |
| CLAUDE.md:30 (4e78e70e) | stored scores put each bound in the higher class and need both 30 cm and 20 %; the text puts the middle class's upper bound in the middle class and embedment at 30 cm or 20 %; 1,792 of 11,963 against 2 | `protocol.sql` both CASE blocks; `protocol.out` (1792; complete 11963; 2) | holds |
| CLAUDE.md:31 | build.R match wording | build.R `post` | holds |
| NEWS.md:4 | values; three bundles inherit; 1,626 km, 123 lifts, 20 groups; 102 → 1,402 km; 21 lifts on 28 records, 3 adult | as above; `steelhead_records_distinct.csv` (28, 3) | holds |
| NEWS.md:4 | the rule matches `default`'s salmon species lift (count, floor, buffer, control) | `default/parameters_fresh.csv` rows CH, CM, CO, PK, SK: 2, 1990-01-01, 20, TRUE | holds |
| NEWS.md:5-6 | acc-v9 for four bundles; 2 of 11,963 | resolve; `protocol.out` | holds |
| RUNBOOK.md:760-762, 1729 | default declares BT `salmon`; inherited; bcfishpass none | test; resolve | holds |
| barrier_rules_535/README.md:3-5 | m4, 2026-11-30, 19,905 rows, md5 | `province.out` §0 | holds |
| barrier_rules_535/README.md:17-18 | 12,948 of 12,949; one UNKNOWN at 34 | `province.out` §1-2 | holds |
| barrier_rules_535/README.md:19-22 | 1,792 of 11,963, at a bound or on embedment; 2 | `protocol.out` component table (every difference is a middle-class upper bound or embedment) | holds |
| barrier_rules_535/README.md:23-28 | 9,429 of 11,997; 41; 41; 1,667; correction file 34 out and 243 in | `province.out` §5; read-only join of `user_pscis_barrier_status.csv` to the view (1,383 of 1,387 matched; 34, 243) | holds |
| province.sql:7-10 | correction file 34 out, 243 in, not applied here | same join | holds |
| protocol.sql:4-14, 210-211 | Table 2 values; the view's reading of the bounds | code; `protocol.out` | holds |
| lift_rules_520/README.md:3-7 | the candidate's values equal steelhead's own rule | `parameters_fresh.csv` ST row | holds |
| lift_rules_520/README.md:9-13 | m4, `153f6154` (0.99.0), fresh 0.57.0, obs `1795714122218`; 241 of 241; 69 to 125 s, median 85 | `zz535.run`; `zz535.done` (241); `count_seconds.csv` (69.0, 125.2, median 84.9) | holds |
| lift_rules_520/README.md:26-36 | ADMS 34/2, BULK 200/0; 7,245,091 twice; −0.09 % | `candidate_province.csv`; `candidate_totals.csv`; `validate_ADMS.csv` | holds |
| lift_rules_520/README.md:40-48 | 963 / 334 / 123 in 20; 1,626; per-group km; 13 groups under 42 km | `candidate_totals.csv`; `candidate_province.csv` | holds |
| lift_rules_520/README.md:52 | 102 → 1,402 | subset totals | holds |
| lift_rules_520/README.md:53 | "+1 lift resting on adult or spawning steelhead" → 1,443 | `subset_salmon_adults/candidate_totals.csv` 103, 1442.996 | number holds; label see F1 |
| lift_rules_520/README.md:54 | "+20 lifts resting on juvenile, other or unstaged steelhead" → 1,626 | `count2_lifts.csv`: 4 of the 20 (HOMA) each rest on 1 adult steelhead record + 1 stageless | **wrong** (F1) |
| lift_rules_520/README.md:56-61 | 105; 22; 36 falls, 13 on two records, 12 of them two salmon | recomputed from `count2_lifts.csv` | holds |
| lift_rules_520/README.md:62-66 (4e78e70e) | 402 distinct, 6 adult; the 21 stand on 28, 3 adult | `steelhead_records_distinct.csv`; recomputed (adults: CHWK, COWN, HOMA, LNIC ×2, PARK) | holds |
| lift_rules_520/README.md:67-70 (4e78e70e) | per-lift columns count pairs; a run code is not adult; 1,586 of 17,309 | records.R; `context_stage_mix.csv` | holds |
| lift_rules_520/README.md:71-72 | 35 data-error exclusions, 20 citing rainbow or residents | `context_steelhead_exclusions.csv` (15+20; 20) | holds |
| lift_rules_520/README.md:73 | "The one lift resting on adult steelhead is on Shakan Creek (LNIC, 41 km)" | `count2_lifts.csv`: the HOMA lifts also rest on an adult steelhead record | **wrong as worded** (F1) |
| lift_rules_520/README.md:80-92 | proof groups are the top five salmon-only km groups; no cross-group opening; JERV retry | `subset_salmon/candidate_province.csv`: JERV, LNIC, COWN, PARK, SQAM top five; round 4 `a_region` | holds |
| lift_rules_520/README.md:97-99 | 73 lifts; all evidence `salmon`; nothing lost | `overrides_moved.csv`, `evidence_added.csv`, `diff.log` | holds |
| lift_rules_520/README.md:100-103 (4e78e70e) | 10 lines re-cut; no other species' accessible km moves; habitat moves up to 1,047 m a species | `recut_lines.csv` (10); `diff.log`; `recut_habitat_other_species.csv`. ST and RB: 266 + 781 = 1,047 m; CH 449; CO 349; CM 266. A per-line read-only query shows every move is a loss, so net equals gross | holds |
| lift_rules_520/README.md:103-104 | identical segments: no other species' access, habitat or mapping code moves; BT on 5,237 | `diff.log` | holds |
| lift_rules_520/README.md:105-110 | per-group km; 1,073.10 vs 1,073.19; one log row | `bt_accessible_km.csv`; `diff.log` | holds |
| research/barrier_rules.md:3 | header dates, issues, producers | directories exist | holds |
| research/barrier_rules.md:37, 39 | ADMS 34 / 3 / 2; candidate = steelhead's rule; bcfishpass counts salmon and steelhead, one record, pooled, any date, no control | round 3; `parameters_fresh.csv` | holds |
| research/barrier_rules.md:41-42 | 963 / 334; the rest are 15 % or 20 % positions; 123, 1,626, 20 groups; per-group km; within 0.1 % | `added_lifts.csv` (629 non-blocking = 402 GRADIENT:1500 + 227 GRADIENT:2000); `candidate_province.csv`; `validate_ADMS.csv` | holds |
| research/barrier_rules.md:43 | 102 → 1,402; "1 rests on adult steelhead (41 km more), 20 on juvenile, other or unstaged steelhead (183 km more)" | km hold (41.05; 183.24). Label: 4 of the 20 rest partly on an adult steelhead record | **wrong** (F1) |
| research/barrier_rules.md:43 (4e78e70e) | 402 distinct, 6 adult; 1,586 of 17,309; 35 exclusions, 20 citing rainbow | as above | holds |
| research/barrier_rules.md:44 | 105 / 22 / 36 / 13 | recomputed | holds |
| research/barrier_rules.md:46 (4e78e70e) | adopted values; 102 and 1,402; 73 lifts, 1,073.10 (1,073.19); identical segments unchanged; 10 re-cut lines, accessible km unchanged, habitat up to 1,047 m a species (ST and RB) | as the README rows | holds |
| research/barrier_rules.md:59 | Table 2 scores and classes | `protocol.sql` header | holds |
| research/barrier_rules.md:61 | 10,411 / 1,672 / 865; 86; one UNKNOWN at 34; 5,320 open-bottom | `province.out` §1 (10330+81; 1667+5; 865; 81+5) | holds |
| research/barrier_rules.md:62 (4e78e70e) | the province's reading; 2 of 11,963; the text's reading (middle-class upper bound, embedment 30 cm or 20 %); 1,792, each at those bounds or on embedment | `protocol.sql`; `protocol.out` | holds |
| research/barrier_rules.md:63 | 90 differ; 87 score ≥ 15 and are now PASSABLE | `province.out` §1, §4 (81+5+1 = 87, all within the 90) | holds |
| research/barrier_rules.md:65 | 11,997; 9,429 (7,772 + 1,657); 41; 41; 1,667; 34 / 243 | `province.out` §5; correction join | holds |
| research/barrier_rules.md:67 | 489,660 positions; PSCIS 10,121 | round 4 query | holds |
| vocabulary.csv acc-v9 | salmon count, floor, control; 253 positions; 102 → 1,402 km | as CLAUDE.md:22 | holds |
| vocabulary.csv acc-v8 | retired `next` | convention | holds |
| parameters_barrier_lifts.csv:2 | source cell; notes 253 / 102 / 1,402 | round 3; subset totals | holds |
| config.yaml:201-205 | checksum | `shasum -a 256` = fee1b340…, matches | holds |
| analyze.R header | three counts; S_before/S_after; `--only` | code | holds |
| count.R header | candidate values; four lift tables and the held table copied; done-skip | code | holds |
| records.R:4-19, 39-41 | a lift with fewer than two salmon rests on steelhead; run codes sit at rearing locations "too" | code; query | holds |
| records.R:45 (4e78e70e) | `--only` leaves a subset in `a_count2`; the guard reads only the full set | `zz535.a_count2` = 253 against `a_added WHERE blocks_bt` = 334 now, so the guard refuses as intended | holds |
| proof/diff.R:7-22 | checks 1-5; re-cut lines are where a lift removes a BT cut or exposes barriers above it | `recut_lines.csv` | holds |
| proof/build.R:1-6 | copied with one change | code | holds |
| test-dictionaries.R:410-413 | the loop holds every declaring bundle's CSV to the dictionary | loop at lines 248-270 (`declaring()`, `expect_gt(length(bundles), 0)`) | holds |
| test-lnk_observation_records.R:360-380 | salmon only; no other species gains a rule; bcfishpass none | asserts | holds |
| test-lnk_vocabulary.R:115-116 | a branch's own `next` rows are counted, not assumed | code | holds |

## Findings

- **[severity: bug]** data-raw/logs/lift_rules_520/README.md:54, :73; research/barrier_rules.md:43 — The `steelhead_other` class is written as "the lifts resting on juvenile, other or unstaged steelhead" (README table row; research: "20 on juvenile, other or unstaged steelhead"). The class is not that.
  - **What the class is.** `records.R:96-98` puts a lift in `steelhead_other` when `n_salmon + n_steelhead_adult < 2`, so the class allows one adult steelhead record.
  - **Which lifts it catches.** Four of the 20 opening lifts are nested in HOMA (`count2_lifts.csv`: `n_salmon` 0, `n_steelhead` 2, `n_steelhead_adult` 1, `n_steelhead_stage_unknown` 1; 2.134 km each). Each rests on one adult steelhead record (stage NULL, activity "Spawning location") plus one stageless record.
  - **It is counted adult elsewhere.** That HOMA record is one of the "3 adult or spawning" the same paragraphs count under the 21 (the other two are Shakan Creek's).
  - **Three claims are wrong as written.**
    - The README row says these 20 lifts rest on juvenile, other or unstaged steelhead.
    - research:43's "20 on juvenile, other or unstaged steelhead" says the same.
    - README:73, "The one lift resting on adult steelhead is on Shakan Creek", reads as though no other lift rests on an adult.
  - **Why the numbers still hold.** The km (41, 183) and the counts (1, 20) are right because they follow the class.
  - **Fix.** Name the class by its rule. For example: "1 needs only salmon and adult steelhead records (Shakan Creek, 41 km); 20 need a juvenile, other or stageless steelhead record (183 km more), 4 of them (HOMA) also resting on one adult."
  - **Rule:** code-check.md "One fact derived twice"

Code: no bug found in the 4e78e70e guard or the rest.

- **The guard.** It sits after `q()` is defined and before every read of `a_count2`. It compares `a_count2` with `a_added WHERE blocks_bt`, which `--only` cannot narrow. In the current `zz535` state (253 against 334) it refuses, which is the purpose. A full `analyze.R run` makes the two equal again. `--validate` exits before `a_count2` is touched.
- **`proof/diff.R` has no matching guard.** In the full state its check 4 would compare against the with-steelhead estimate. LNIC alone would be 41 km over, so check 4 fails loudly rather than passing.
- **`analyze.R --only` matches measures exactly after a CSV round trip, and nothing counts unmatched rows.** On this run `only_salmon.csv` holds 253 rows and `a_count2` holds 253 after the filter, so nothing was lost.

index, diff and changed files read from file
