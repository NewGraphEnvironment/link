## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows and evidence blocks skipped. No heading under `## Rules that stand alone`, `## Security` or `## Spreadsheets and PDFs` names a tool or shape this diff uses (it changes planning markdown only); not read beyond the index.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading's index line names a tool, shape or pattern this diff uses (no R, shell, or spatial code changes); 0 headings read in each, index only.

index, diff and changed files read from file

## Clean

No issues found.

What was checked, each against the tree at HEAD (merge of origin/main ea197d82) or GitHub:

- Parser: `backlog_moves.sh list`, `lanes`, `next` run on `planning/backlog.md`. Every Moves row parses to seven cells (moves 38 and 39 included; move 17's waits gain 39). The three new `## Order` rows (51, 52, 53) have the table's seven columns and no stray pipes. `lanes` prints `CLASH 29 38` and `CLASH 37 38` and nothing new for 39; move 38's `waits on` (29, 37) covers both clashes.
- Issue numbers: #603, #604, #605 are the range-rule, crossings-CSV and temp-table issues; #608 and #609 are the move 38 and move 39 umbrellas (open); #591, #596, #600 closed 2026-12-12 03:08 UTC with PR #607 merged at the same minute; 0.108.1 is PR #607's release (`456021b3`). No #9038/#9039 left in `planning/backlog.md` or the two umbrella bodies.
- Verified paragraph: 7887c429 is link 0.108.0. `test-lnk_wsg_deps.R` line 31 queries `pg_class` for `lnk_deps_%` with no `relnamespace` test. `.lnk_pipeline_load_crossings()` reads fresh's `crossings.csv` and appends misc crossings; `.lnk_pipeline_apply_fixes()` (`UPDATE`) and `.lnk_pipeline_apply_pscis()` (`lnk_override()`, which updates `cols_update`) write `<schema>.crossings`; `.lnk_crossings_union()` drops it (`DROP TABLE IF EXISTS`, line 120) and reads `crossing_fixes`; `.lnk_crossings_apply_overrides()` reads both staging tables. `pretest_inputs.csv` line 213 maps fresh's `crossings.csv` to `none`. `default` sets no `habitat_range_mode`; `test-lnk_config.R` pins it to `contain`. The fresh searches return fresh#355 (an open backlog move) and fresh#351 (indicator matching); the knowledge repository's one hit for `crossings.csv` is its own `data/<wsg>/crossings.csv`, not fresh's. `research/provincial_parity_2026_05_11.md` exists. No file a batch touches changed between 7887c429 and origin/main.
- Batch 51: every Touches path exists; the five keyless-`default` tests are test-lnk_config.R lines 759 and 825, test-lnk_habitat_gate.R 192, test-lnk_pipeline_classify.R 335, test-lnk_pipeline_connect.R 127; `default`'s `provenance:` block lists data files and `rules.yaml`, not `config.yaml`; `default_extrabreaks` and `default_rearbreaks` are `extends: ~`; the BABL km (96.64, 97.73, 97.76 of 97.76) match `data-raw/logs/known_habitat_573/README.md` lines 55-58.
- Batch 52: all sixteen Touches paths exist; the `\dontrun` examples of break, classify and connect and `data-raw/exp_gradient_extra_breaks.R` run load, prepare and break with no `lnk_pipeline_crossings()`; prepare reads no `<schema>.crossings`; break's `crossings_breaks` reads it; `research/bcfp_table_map.md` line 37 states the misc rows never reach `<schema>.crossings`; `user_crossings_misc.csv` holds USKE (14) and QUES (3) rows, and BULK has modelled fixes (524) and PSCIS overrides (589).
- Batch 53: Touches path exists; the named predicate is the issue's.
- Move 17 prose: batch 38 (move 29) does say it lands before move 17 where it can; move 38 waits on 29 and 37, so "a wait on it would hold the runs on moves 29 and 37" holds.
- Public-repo scan of added lines: no host names, ports, tunnels, local env files, private repos or personal paths.
- `planning/active/` files agree with the backlog (moves, batches, lanes, waits, counts: 3 + 30 + #606 = 34; batch 52's sixteen paths).
