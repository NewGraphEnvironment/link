# Code-check round 6 (#644): Phase 5, the pin of fresh v0.61.3, and the merge of main

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen), table rows skipped.
- code-check-r.md: "Two repos pinning the same remote at different tags is an unsolvable install", "Reproducibility", "pak Behavior"; the other headings not read (none names a tool or shape this diff uses).
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question"; the other headings not read.
- code-check-spatial.md: no heading read (the diff touches no spatial code).

Index, diff and changed files read from file.

## What was checked, and held

1. DESCRIPTION: `fresh (>= 0.61.3)` and `NewGraphEnvironment/fresh@v0.61.3`; `Version: 0.112.4` from main, with `# link (development version)` above `# link 0.112.4` in NEWS.md.
2. fresh: `v0.61.3^{commit}` is `50b4ba7c…`, on the remote too (`ls-remote`); `9c47113c` is its ancestor; `git diff 9c47113c v0.61.3 -- R/ inst/extdata/` is empty; `git diff v0.60.1 v0.61.3 -- R/` is the `AS MATERIALIZED` keyword with its 7-line code comment plus one roxygen example comment (lines 226-229). Between v0.60.1 and v0.61.3 fresh's `inst/extdata/` also moved (`parameters_habitat_rules.yaml`, two `.rds`); all three map `none` in `data-raw/pretest_inputs.csv` (rows 218, 220), so the gate's fresh range does not refuse on them, and RUNBOOK's sentence is scoped to `R/`, so it holds.
3. Dictionary: each `fresh/R/frs_habitat.R:<n>` (1443, 1447-1451, 1470, 1482, 1485, 1520, 1522) is, at v0.61.3, the line reading the column it names; `R/lnk_pipeline_connect.R:133` is `params_fresh = loaded$parameters_fresh,`. The README rows equal the CSV rows (the test compares the README with `.lnk_dictionary_readme()`). No other non-archive file cites a `frs_habitat.R` line.
4. `R/lnk_preflight_fresh.R`: at v0.61.3 `.frs_habitat_models(wsg_codes, params_method)`, `.frs_near_river_specs(params, species, models = "cw")`, `.frs_sql_num(x)`, equal to `.lnk_fresh_required_internal_formals()`.
5. Prose: no sentence in NEWS.md, RUNBOOK.md, CLAUDE.md, README.md, research/, the evidence directory or planning/backlog.md says the fix is unreleased, that link pins v0.60.1 now, or that move 45 waits; the remaining "v0.60.1 (link's pin)" mentions sit in dated records (CLAUDE.md's #584 status, backlog's 2026-12-18 `**Verified:**` record). RUNBOOK line 2837's "at v0.60.1" replaces "at the pin" correctly. No other local repo pins fresh with `@` (wet v0.4.7, crate and gq declare none), so the new pin cannot collide.
6. Merge: `git diff d0ede5ad HEAD -- planning/backlog.md` is empty (the tree holds main's backlog, move 45 `open`); NEWS.md against main adds only the development section; the branch deletes lines against main only in the six files it means to change.

## Findings

- **[severity: fragile]** data-raw/logs/kokanee_connect_636/README.md:27 — the sentence says fresh v0.61.3 "has the same `R/` and `inst/extdata/` (`git diff 9c47113c v0.61.3`, empty)". The command as quoted is not empty: it lists `DESCRIPTION` and `NEWS.md` (4 lines each). Only `git diff 9c47113c v0.61.3 -- R/ inst/extdata/` is empty. A reader re-running the evidence's own command gets a non-empty diff and reads the claim as false. Mechanism: a scoped claim compressed into a command that dropped its pathspec (the commit message `ac1b8d7b` and RUNBOOK keep the scope; only this README carries the command). Write it with `-- R/ inst/extdata/`. This sentence is new in Phase 5, not one of the earlier rounds' edits.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Verdict: one prose finding; nothing in DESCRIPTION, R/, the dictionary or the merge.
