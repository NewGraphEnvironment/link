# Code-check round 4, link#480 (HEAD 7d7a4980, base b424bbdf)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all 14), with table rows skipped. From "Rules that stand alone" onward: index lines only (about 75 headings not read).
- code-check-r.md, by heading: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package" (index line), "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`paste()` with a zero-length argument returns length ONE, not zero" (index line), "`bind_rows()` of all-`NULL` is a 0 x 0 tibble…" (index line). About 198 headings not read.
- code-check-shell.md: index lines only. No shell changed in round 3. About 140 headings not read.
- code-check-spatial.md: index lines only. No spatial code in scope. About 130 headings not read.

index, diff and changed files read from file

## The code change (data-raw/barriers_seed.R:177-207): holds

- **Loads the same rows as before for a good root.** `lnk_downstream_load()` returns one row per `sort(unique(ex$wsg))` of the files it is given (R/lnk_downstream.R, `rep`). It loads all of them or stops, and `ff` holds only `exported` rows. So `claimed` (`ff$wsg`) is the old `done` (`r$wsg`) in every loop iteration, and each target receives the same `ff` it did before.
- **Attribute copy** is unchanged from the old loop. `inputs` still covers every exported group of `f`, as before.
- **No target reads anything.** `do.call(rbind, list())` is `NULL`, which the `is.null()` branch handles. `names(plan)` is `NULL`, so the loop does not run. The final message names the unread groups.
- **NA handling.**
  - `keep` restricts rows to `groups`, and every group has a `src` row (the `miss` check at 145), so `match()` never returns NA.
  - `log.run_id` is never NA.
  - A manifest part with no `run_id` makes the comparison NA. `stale` then holds NA and the script stops (fails closed; the message reads "holds other builds of NA").
- **A note, not a finding.** `lnk_downstream_load()`'s own refusal (the target schema holds a group built there, or rows with no recorded load) still runs per target, after earlier targets have loaded. The header's "before writing anything" list does not name that refusal, so it does not contradict it. The comment at 177 ("so a refusal comes before any load") is about the stale check only.

## Findings

1. **[bug] research/habitat_thresholds.md:33.** Inside a round 3 fix: yes.
   - **The new sentence.** "GR rearing and BT spawning were fitted on width; under `mad` they run on `default`'s MAD floors (0.021 and 0.041 m³/s) with the published gradient".
   - **Why it is wrong.** BT spawning does not run on the published gradient. The table eleven lines above (line 19) says `spawn_gradient_max` "0.0549, **kept** (published 0.25)". The bundle README (line 22) and `config.yaml:9-10` say the same, and the CSV holds 0.0549.
   - **How it happened.** The fix added BT spawning to a sentence written for GR. GR's clause, "with the published gradient", came along with it.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ("Compression runs both ways": a sentence that gained a member is unsupported until the source is checked for that member).

2. **[bug] research/habitat_discharge_models.md:129.** Inside a round 3 fix: yes.
   - **The new parenthetical.** "(knowledge's table fills only the rearing MAD minima and near-river pairs of CH, CO and ST)".
   - **Why it is wrong.** The table also fills CH `rear_gradient_max`, from 0.0549 to 0.09: `default_tuned/parameters_habitat_thresholds.csv` against `default`'s, and `research/habitat_thresholds.md:24`. CO's and ST's gradients are filled too, at values equal to `default`'s. So "only" is false.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a quantifier added in a fix is unsupported until checked).

3. **[bug] R/lnk_discharge.R:267.** Inside a round 3 fix: no. This is a miss in the enumeration.
   - **The roxygen.** `.lnk_discharge_fill()` says "Absent means `FALSE`: only `default_tuned` sets it".
   - **Why it is wrong.** This branch adds `inst/extdata/configs/default_mad/config.yaml`, which sets `discharge_fill: true`. The branch also edits `R/lnk_discharge.R` (+97 lines) but left this line.
   - **Why the enumeration missed it.** The enumeration's row for this fact ("which bundles set `discharge_fill`") searched for `default_tuned only` and left `R/` out of scope. The phrasing "only `default_tuned` sets it" defeats that pattern.
   - **Rule:** code-check.md "Written data outlives the fix" ("When a derived value changes, enumerate every artifact quoting it").

4. **[fragile] inst/extdata/configs/default_tuned/config.yaml:15-16.** Inside a round 3 fix: no. It is the sibling of round 3's finding 3.
   - **The description.** "Every group is on `mad` …, so the published MAD floors size the streams; GR rearing, fitted on width, runs on default's MAD floor."
   - **Why it is wrong.** BT spawning was also fitted on width and also runs on `default`'s floor (0.041). So it is not true that the published MAD floors size every filled rule.
   - **How it happened.** Round 3 fixed this fact in `habitat_thresholds.md:33` only. `config.yaml` was inside the enumeration's scope, but this fact was not one of its six.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness".

5. **[bug] research/habitat_scoring.md:5.** Inside a round 3 fix: yes.
   - **The new sentence.** "At HEAD the harness scores bundle variants; the model-only and #364 structure inputs need a commit before #480".
   - **Why it is wrong.** The sentence names bundle variants as the only kind that builds at HEAD. #327's structure variants also build and score at HEAD:
     - `variants_327.csv` uses base `default`;
     - its `dims` rows differ from `default`'s (for example `rear_near_river=both` for CH against `wetland_flow`, and `rear_stream_order_bypass=yes`);
     - the README this sentence cites lists them under "What they still build and score" (`data-raw/habitat_score/README.md:27-30`).
   - **How it happened.** Round 3's fix to the README bullet narrowed only #364's rows. This restatement then dropped #327's as well.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a member-list restatement executed against its source).

6. **[fragile] planning/active/review-enumeration.md.** Inside a round 3 fix: yes; it is the new file. Its closing line, "Nothing left above its source of truth", is not supported, for three reasons.
   - **Its fact set leaves out facts this branch changed whose restatements round 3 found itself:**
     - which filled rules were fitted on width;
     - the MAD maxima list;
     - which cells knowledge's table fills;
     - "tune in `default_tuned`";
     - "beside `default_tuned` … thresholds alone";
     - the `bundle_cfg()` parity;
     - which harness inputs build at HEAD.

     Findings 1, 2, 4 and 5 fall in that gap.
   - **Its scope leaves out `R/`, `tests/` and every `data-raw` script but four headers.**
   - **Its patterns depend on word order.** `default_tuned[^.]*(<values>)`, `calibrat…default_tuned` and `default_tuned only` each need the bundle name on one side of the value. Rephrasings that put the bundle name on the other side, or that say "only `default_tuned` sets it", are missed:
     - `R/lnk_discharge.R:267` (finding 3);
     - `tests/testthat/test-lnk_config.R:542`, "default_tuned's own carry calibrated CH/BT values (#284)", now knowledge's values;
     - `data-raw/species_pooling_evidence.R:347`, figure label "rule gives 0.1349\n(default_tuned)", which a re-run would print as a present fact.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ("Terminating means enumerating every claim … A restatement names its population six ways") and "A proxy is not the property" (a coverage sweep that asks the checker's own question agrees by construction).
