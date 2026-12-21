# Review round 4: the fixes after round 3, 97cf037c..4ddbac3f

## Checklist read

- `code-check-python.md`: in full. The diff holds no Python.
- `code-check-r.md`: by heading, 5 sections opened, the first 3,500 characters of each: "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "A `function(...)` mock hides arguments the real callee no longer accepts". The rest not read beyond the headings seen.
- `code-check-shell.md`: no section read. The diff holds no shell code.
- `code-check-spatial.md`: no section read. The diff's one spatial step is link's own polygon join, read in `R/lnk_rollup_wsg.R`.
- `code-check.md`: the prose under "## Mechanisms" (table rows and evidence skipped, very long lines cut at 900 characters) and "Documentation Staleness". The rest not read.

index, diff and changed files read from file

The index was opened in part; headings were otherwise taken from the full texts.

## Findings

- **[severity: bug]** research/barrier_rules.md:73 (the same count in planning/active/findings.md:27) — **1. "57 of them one that counts as a barrier" is true under `default` and `default_tuned` only; under the scenario the section is about, it is 9.** Inside fix 3. The sentence closes the section on `default_tuned_xing`, speaks of "the 13 groups built here", and names no rule set, though which crossings count is the one thing the two bundles differ in. Joining user-definite barriers to each schema's own rows on line and exact measure:

  | schema | user-definite | at a placed PSCIS crossing | at one that counts as a barrier |
  |---|---:|---:|---:|
  | `zz638_default` | 87 | 84 | 57 |
  | `zz638_default_tuned` | 87 | 84 | 57 |
  | `zz638_default_tuned_xing` | 87 | 84 | 9 |

  All 87 are in BULK; the other 12 groups hold none. Say "57 of them one that counts as a barrier under `default_tuned`, 9 under the scenario". The pair also makes the paragraph's point: 48 of these crossings stop counting, and the user-definite barrier still blocks.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** data-raw/logs/crossing_rule_630/rule_proof/proof_compare.R:1-3 and :11, :16-17 — **2. The comparison can pass when main and the branch differ, if main's file lacks a bundle.** Inside fix 4. The header says it stops if `default` or `default_tuned` gives any crossing another rule. Both the rows compared and the row count are taken from the bundles main's file happens to hold, so a missing one is never compared. Run on made-up files: main with `default` only, against a branch whose every `default_tuned` rule was changed, exits 0 with "0 differ" and labels those rows "not on main"; a main file with no rows exits 0 with "compared 0". A lost rule, a gained rule, a missing, extra or swapped crossing, and a bundle missing from the branch file all stop it, as they should. The committed result is not affected: re-run on the two original outputs it compares 14,366 rows of both bundles and reproduces `proof_counts.csv` byte for byte. Require both names: `stopifnot(setequal(unique(m$bundle), c("default", "default_tuned")))`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_pipeline_run.R:61-65 and :91-100 (and `man/lnk_pipeline_run.Rd`, RUNBOOK.md §7 "A full build clears what it no longer classifies") — **3. The help for an exported function does not say that its default call now deletes persisted mapping codes.** From fix 1. Step 11 lists what is deleted after the first persist (habitat rows of species not classified), and `mapping_code` says only that `TRUE` produces the table. With the default `FALSE`, and through `lnk_compare_run()`, whose default is also `FALSE`, the group's `streams_mapping_code` rows now go and nothing writes new ones, so the QGIS views, the vignette data and `lnk_compare_mapping_code()` find none. The deletion is right, since those rows describe the old segments; only NEWS and one clause in RUNBOOK §6d tell a user of it. Add it to step 11 and to the `mapping_code` entry.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** NEWS.md:10 — **4. "keeps them until it is modelled again" is not so: a recompute replaces them too.** Inside fix 1. `data-raw/wsg_recompute_one.R` calls `.lnk_mapping_code_persist()`, which deletes and rebuilds the group's rows from the persisted access and habitat whatever the model run did. A reader with stale codes is sent to re-model groups when a recompute is enough. Write "until it is recomputed or modelled again".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

None of these changes a build, the published trial or a number in the evidence tables.

## Checked and sound

**Fix 1, the delete.**
- One caller, `lnk_pipeline_run()`, after the first persist has replaced the group's `streams`, so the rows removed always belong to segments already replaced.
- With `mapping_code = TRUE` the codes are written later from persist. A group with only paused species gets its one row per segment there. The second `lnk_persist_write()` touches the table only when the working schema holds one.
- A failure between the delete and the assembly leaves no codes, where it used to leave an earlier build's. `host_complete()` in `data-raw/study_area_hosts.sh` reads missing codes as an unfinished group, so it now judges a failed re-model correctly.
- The variants harness passes `FALSE` for its base and never builds codes; its variant passes call `lnk_persist_write()`, not this function.
- The recompute deletes and inserts the codes itself in one transaction. `wsg_run_one.R` always passes `TRUE`, so a consolidate source holds them, and the destination's rows are deleted per group either way.
- `study_area_verify.sql` makes no check on mapping-code rows. `lnk_compare_run()` reads the table only when it passed `TRUE`.
- The three mocked tests of the function pass (run alone, no database); the new one compares the exact statement, so it fails if the delete is removed.

**Fix 2, the rearing km.**
- The predicate and join are link's own. The polygon join does not fan out: 71,402 rows and 71,402 distinct segments for the species in both groups, 42,534 for the two in BULK only.
- Every spawning and rearing cell of the README table equals the sum of `tokens_km.csv` as printed, connection lines included.
- The rearing and connection totals of the CSV, under both configs, equal my own query on the database within 2 m, and so do the `ASSESSED` rearing km.
- The script counts only accessible segments. For rearing that drops nothing here, so "as link's `rearing_km` does" holds; for spawning it drops 0.04 km of SK.
- No other file still quotes the old rearing km, apart from round 3's record of them.

**Fix 3, the rest.** 87, 84 and 57 hold under `default_tuned`. 375 of the 870 have a recorded drop of exactly 0 in `crossings.csv`.

**Fix 4, the rest.**
- `bundles_state.R` run on this branch reproduces `bundles_branch.csv` byte for byte, the scenario's hash `55b69d4b…` included.
- The committed scripts and `bundles_main.csv` are the ones that were run.
- No rule code and no rule file changed after the proof was run; only the bundle's description did.
- The rule counts for `default` also equal those stored in #480's own working tables.
- Not checked: that the main output came from a tree at main. Nothing in the directory records the commit of either side.
- `bundles_state.R`'s first line promises a `barrier_rule_id` digest the script does not write. The README describes it correctly.
