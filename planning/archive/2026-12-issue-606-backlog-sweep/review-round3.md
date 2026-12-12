## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), table rows skipped. No heading under `## Rules that stand alone`, `## Security` or `## Spreadsheets and PDFs` names a tool or shape this diff uses (planning markdown only); index only for those.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no index line names a tool, shape or pattern this diff uses (no R, shell or spatial code changes); 0 headings read in each, index only.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:1010 (batch 52; the same sentence in planning/active/findings.md:121 and :193, task_plan.md's batch 52 bullet, and #609's body, Batch 52) — "the batch maps its gate row to `none`" (task_plan: "`user_crossings_misc`'s gate row moves to `none`"). `user_crossings_misc` has no gate row of its own: `data-raw/pretest_inputs.csv` line 129 is one alternation row, input `crossings`, covering `user_modelled_crossing_fixes*`, `user_pscis_barrier_status`, `pscis_modelledcrossings_streams_xref` and `user_crossings_misc`. Two ways a session building move 39 (`sonnet`, no gate) goes wrong reading it literally: (a) mapping row 129 to `none` takes the modelled fixes, the PSCIS status overrides and the xref off the pre-run gate, though batch 52 itself says their staging tables stay and are what the union reads, so they still move output; nothing catches it, because `data-raw/pretest.R` (lines 24-26) checks `none` rows against the R call graph only, not bundle CSVs; (b) adding a separate `none` row for the misc file does nothing, because the gate takes the union of every matching row's inputs (`pretest.R` line 181, "every input the hits name except any and none"), so the file still maps to `crossings`. The sentence should say the misc file comes out of row 129's alternation into a `none` row of its own. Round 2 reported the same line independently.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Claims checked (verdicts)

Verified paragraph (planning/backlog.md:112-124; findings.md draft is the same text without the owner suffix):
- 7887c429 is link 0.108.0 — holds (DESCRIPTION at that commit).
- three open issues the file did not place (#605, #604, #603), none with comments — holds (0 comments each).
- `test-lnk_wsg_deps.R` reads `pg_class` for `lnk_deps_%` with no `relnamespace` test — holds (line 31).
- `.lnk_pipeline_load_crossings()` reads fresh's `crossings.csv`, appends misc crossings to the table it writes — holds (lines 104-137).
- `.lnk_pipeline_apply_fixes()` (UPDATE) and `.lnk_pipeline_apply_pscis()` (`lnk_override()`) update that table; `.lnk_crossings_union()` drops and rebuilds it — holds (load.R 160, 189; union.R 120).
- staging tables `crossing_fixes`, `pscis_fixes` are what the union's overrides read — holds (union reads `crossing_fixes`; `.lnk_crossings_apply_overrides()` reads both).
- `pretest_inputs.csv` maps the CSV to `none` — holds (line 213, fresh row).
- `default` sets no `habitat_range_mode`, which `test-lnk_config.R` pins to `contain` — holds (only `bcfishpass` sets it; lines 759, 825).
- open fresh work on the overlay; none in fresh or knowledge on the crossings CSV — holds (fresh#355, fresh#351; fresh `crossings.csv`/`crossings csv` empty; knowledge#4 is its own per-group file).
- research check, 1 file flagged — not re-run; consistent with every earlier pass.
- two umbrellas filed for moves 38 and 39 — holds (#608, #609 open, `umbrella`; bodies equal to findings.md's drafts with the numbers in).
- owner's answer (#606, 2026-12-12) — holds (#606 body, "Answered at the plan gate, 2026-12-12": move 17 waits on move 39 only).
- #591, #596, #600 closed by PR #607 (move 36) between report and go — holds (closed 2026-12-12T03:08Z; PR #607 merged 03:08:28Z; v0.108.1 = 456021b3).
- 34 open issues — accepted by design; frozen set equals today's open list minus #608, #609 plus #591, #596, #600.

Moves rows:
- move 38: #608, batch 51, lane E, waits 29 and 37 — holds (batch 38 and 49 Touches carry `default`'s `config.yaml`, `test-lnk_config.R`, `RUNBOOK.md`; batch 50 carries `test-lnk_config.R`, `RUNBOOK.md`).
- move 39: #609, batches 52 and 53, lane L, no waits — holds (no other row uses L).
- move 17 waits gain 39 — holds, and matches batch 25's prose.

Batch 25's rewritten sentence:
- `R/lnk_pipeline_load.R` is on the gate's `crossings` input — holds (pretest_inputs.csv line 63).
- "as batch 38 does" — holds (batch 38: "It lands before move 17 where it can").
- a wait on 38 would hold the runs on moves 29 and 37 — holds (38 waits on both; 17 waits on neither).
- No other statement in backlog.md (earlier Verified paragraphs, How-to-use, batches 38, 39, 43, 49, 50) is contradicted by move 17's new wait; the How-to-use rule ("skipping a move whose `waits on` names a move not yet ticked") is consistent with 39 being free.

Order rows 51-53: gate/headless cells consistent with the sections (51 has a gate, `—`; 52 and 53 none, `likely`).

Batch 51:
- BABL 96.64 / 97.73 / 97.76 of 97.76 km — holds (#603's table; round 1 matched the log README).
- move 34 left `default` at `contain` at its plan gate — holds (#603 body; CLAUDE.md 2026-12-07 status).
- `provenance:` checksums data files only, no checksum moves — holds (config.yaml's provenance lists data files and `rules.yaml`).
- README carries a list of departures from bcfishpass — holds (README line 5).
- `config_hash` moves for the family; no output token moves — holds (`R/lnk_vocabulary.R` does not read `habitat_range_mode`; no test pins a `config_hash` literal).
- "Five tests use `default` as the bundle with no key" — holds: test-lnk_config.R 759 and 825, test-lnk_habitat_gate.R 192, test-lnk_pipeline_classify.R 335, test-lnk_pipeline_connect.R 127 (five).
- neither standalone copy has a vocabulary row — holds (no row; both `extends: ~`).

Batch 52:
- sixteen Touches paths — holds (15 existing + the new log directory).
- misc append, UPDATE and `lnk_override()` write the dropped table; staging tables stay — holds.
- misc crossings have no staging table and the union no misc branch; `user_crossings_misc` read by nothing after — holds (no other reader in `R/` or `data-raw/*.R`; `research/bcfp_table_map.md` line 37).
- bcfishpass inserts them — holds (`research/bcfp_table_map.md`, step 4 of bcfishpass's five inserts).
- "maps its gate row to `none`" — wrong in shape (finding above).
- `\dontrun` examples of break, classify and connect and `data-raw/exp_gradient_extra_breaks.R` run load and break with no crossings step — holds; the other non-archive callers (`data-raw/logs/*`) call `lnk_pipeline_crossings()` or rebuild on built schemas; prepare's example runs no break and prepare reads no `<schema>.crossings`.
- "the two tests that match the removed SQL" — holds loosely: test-lnk_pipeline_load.R line 53 matches the UPDATE SQL; line 134 counts `lnk_override()` calls rather than SQL. Not a finding.
- `lnk_pipeline_load()`'s own `@examples` query `%s.crossings` (load.R line 73) and would fail after the change; the file and its Rd are in Touches, so covered.
- BULK (fixes, PSCIS overrides) and USKE/QUES (misc rows) — accepted from round 1's counts.

Batch 53: the fix is #605's own (`AND relnamespace = pg_my_temp_schema()`); "as it did during move 34's build" — holds (#605: "During #584's build").

Closed lines: #600 move 36's merge; #591 batch 47 (free port); #596 batch 48 (`--out`) — hold (Order rows 47, 48; both carry lines ticked with PR #607).

Public-repo scan of the added lines: no host names, ports, tunnels, local env files, private repos or home paths.
