# Code check, round 2 (#535)

## Checklist read

- code-check.md: every H3 under `## Mechanisms` was read as prose, table rows skipped. In the full text, the opening of "A guard that fails toward pass" and "A fixture that cannot reach the failure mode" were read closely. The other headings ("Rules that stand alone", Security, Spreadsheets and PDFs) were not read: none matches what the diff does.
- code-check-r.md: read "`stats::aggregate()` has three separate silent behaviours…", "Postgres row order is never fixed unless the query fixes it…" and "An `information_schema` lookup by the literal table name misses what Postgres resolves". Others were read by index line only, among them "`on.exit()` at a script's top level never fires", "`clusterApply()` returns `NULL` for no tasks", "`system2(stdout = TRUE)` warns…", "`tryCatch()` nests its handlers…" and "A `data-raw/` script must load the source tree". About 165 headings were not read in full.
- code-check-spatial.md: read "FWA `upstream_route_measure` misses the next segment's start". About 115 headings were not read in full.
- code-check-shell.md: no heading was read in full, because the diff adds no shell. The psql `:'var'` heading was checked against its index line only (`protocol.sql` and `province.sql` use no variables). 0 read, about 95 not read.

## Round 1 fixes, checked

- NEWS steelhead set: the 21 steelhead-resting lifts stand on 69 steelhead records, 12 counted adult (count2_lifts.csv). This is correct as computed.
- 253 / 102: count2 lifts with ≥2 salmon = 253; of these, 102 open water; only_salmon.csv has 253 rows; the subset totals give 102 lifts and 1,401.945 km. The numbers are right, but see finding 1 on the verb.
- The count README gives 69 to 125 s a group with a median of 85. count_seconds.csv agrees: 69.0, 125.2 and 84.9.
- count.R calls stopCluster after clusterApplyLB and has no top-level on.exit. It is fixed.
- Other figures checked against the committed CSVs and outs, all of which match: 963, 334, 123 lifts in 20 groups, 1,626.235 km, the per-group km, LNIC's four Clapperton falls, 105 already lifted by a salmon rule, 22 with char upstream, 36 falls of which 13 rest on two records (12 of them salmon), 800 = 16 + 681 + 103, 1,918 / 17,309, 11,033, 35 and 20, ADMS -0.09 %, the PSCIS 11,963 / 2 / 1,792, 9,429 / 41 / 1,667, 90 / 87, and the provenance checksum (sha256 of the current CSV = b292521e…). lnk_vocabulary_resolve() gives acc-v9 for default, default_tuned, default_parent and default_minimal, and acc-bcfp-6 for bcfishpass.

## Findings

- **[severity: fragile]** inst/extdata/vocabulary.csv:33 (the acc-v9 definition) and inst/extdata/configs/default/parameters_barrier_lifts.csv:2 (notes). Both say the rule "lifts 253 positions that block BT". 253 is what the rule *adds*: the count-2 set is `lift_cand EXCEPT lift_own` for BT. Read from zz535, the salmon-only rule is met (≥2 distinct salmon records in `ev_cand`) at 267 BT-blocking positions the holding group holds, and 14 of those are already lifted by BT's own rule. The round 1 fix added the number with the wrong verb. The definition ships in the package and is read as a description of the token. Write "adds 253 BT lifts at positions that block BT".
  - **Rule:** none

- **[severity: fragile]** These lines report steelhead records as "adult or spawning", and lifts as resting on adult steelhead:
  - data-raw/logs/lift_rules_520/README.md:53 and :62
  - research/barrier_rules.md:43 ("16 are adult or spawning"; "7 rest on adult or spawning steelhead (117 km more)")
  - NEWS.md:4 ("12 of them adult or spawning")

  records.R:39 (`adult_sql`) counts every `SST` and `WST` record as adult by its species code alone, whatever its stage or activity. Its own header (records.R:10) says the test reads "each steelhead record's life stage and activity". The committed records show the effect:
  - Of the 12 "adult" records under the 21 steelhead-resting lifts, 6 are WST with no adult stage and no spawning activity. 4 of those 6 are recorded at a "Rearing location", which describes juveniles, not adults.
  - 6 of the 7 lifts said to rest on adult or spawning steelhead reach two records only through these code-only WST records: both SQAM lifts on blue line 360854359, and the four HOMA lifts on 360886250. Only the LNIC lift at Shakan Creek rests on staged adults.
  - The province-wide 1,918 counts every SST and WST record the same way.

  The adopted rule leaves steelhead out, so no shipped behaviour moves, but the write-ups state an adult split the data do not support. Either say that a WST or SST code is counted as adult, or count adults by stage and activity alone.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/logs/lift_rules_520/README.md:62 and research/barrier_rules.md:43 say "681 juvenile". 681 is every steelhead record that is neither adult nor unstaged, which records.R and context_stage_mix.csv call "juvenile or other". It includes 8 "Catchable" records and 1 "Yearling". "Catchable" means catchable size, so those 8 are not juveniles, and the argument the number supports is about juveniles.
  - **Rule:** none

- **[severity: fragile]** research/barrier_rules.md:65 says "No file under `inst/extdata/` changed, and no output moves". data-raw/logs/barrier_rules_535/README.md:28 says "No bundle file changed". This same branch changes `inst/extdata/configs/default/parameters_barrier_lifts.csv`, `config.yaml` and `vocabulary.csv`, and moves `default`'s acc token. Both sentences sit in the crossing decision's context, but each reads as a statement about the release. NEWS has the accurate form, "No crossing rule file changed".
  - **Rule:** none

- **[severity: fragile]** research/barrier_rules.md:61 says every scored assessment's original result is its score's class, and lists "10,330 `BARRIER` at 20 to 42, 1,667 `POTENTIAL` at 15 to 19, 865 `PASSABLE` at 0 to 14". Those are only the rows whose current result equals the original (province.out §1). The scored original results are BARRIER 10,411 and POTENTIAL 1,672, which include 81 and 5 now PASSABLE. The listed counts sum to 12,862, not to the 12,948 the sentence speaks for.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/lift_rules_520/proof/build.R:19-20. The header says the log rows carry the label `link479-proof`. The code writes `link535-proof` (lines 66 and 89). A reader looking up the proof builds' log rows by the documented label finds none.
  - **Rule:** none

index, diff and changed files read from file
