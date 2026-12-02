# Code-check round 9: merge d4fb144e (origin/main into #551's branch)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped), with particular attention to "A fix lands in one of two callers that share a harness" (its merge paragraph) and "Written data outlives the fix". The other H3s of the file were not read (the standalone rules: none name a tool or shape this merge uses).
- code-check-r.md: read "A `data-raw/` script must load the source tree, not the installed package", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"; 132 headings not read.
- code-check-shell.md: read by index line only; no section read in full (76 headings not read), since the merge changes no shell code and main's side changes none.
- code-check-spatial.md: none read (100 headings), as neither side's changes since the merge base touch a spatial call.

## What was checked

Main's changes since the merge base (7e254fd8) are: `data-raw/vocabulary_version_fill.R` sourcing `R/lnk_vocabulary.R` in place of `load_all()`, its tests, DESCRIPTION 0.101.1, a csv-sync of `user_modelled_crossing_fixes.csv` and `cabd_additions.csv` in both bundles with their provenance checksums, a ledger row, and CLAUDE.md / RUNBOOK / backlog text.

- **Main's added lines name none of the branch's changed invariants** (`.lnk_log_recompute_finish(notes =)`, `.lnk_wsg_run_unread(added =)`, the third argument of `study_area_lines_check.R`, `LNK_LINE_ADDED` / `LNK_RUN_WSGS`): grep of `git diff 7e254fd8 d4fb144e^2` added lines found no hit.
- **The branch does not touch `R/lnk_vocabulary.R` or `inst/extdata/vocabulary.csv`**, so main's `source()`-only fill still finds every internal it calls; the merged vocabulary holds no `next` cell, and the release's fill will print `FILLED 0 0.102.0` once NEWS's development heading becomes `# link 0.102.0` and DESCRIPTION is bumped (the script checks both, and DESCRIPTION is main's 0.101.1, untagged as 0.102.0).
- **No version string is hard-coded on the branch** that main's 0.101.1 release could have taken.
- **cabd_additions' new row is `feature_type = waterfalls` with an empty name**: `.lnk_dams_usa_sql()` filters `feature_type = 'dams'` before its `row_number()`, so placeholder dam ids do not move, and `.lnk_dams_edit_values_sql()` writes an empty name as `NULL`, so the branch's narrow check (`.lnk_wsg_check_added()` through `lnk_wsg_downstream_check()`) builds valid SQL from the merged CSV.
- **Every shipped config resolves on the merged tree** (`lnk_vocabulary_resolve()`): `default` and `default_tuned` / `default_parent` / `default_minimal` at `acc-v9` with their cut and grad tokens, `bcfishpass` at `cut-full-ssf-all-4 acc-bcfp-6`.
- **The merged ledger reads cleanly**: `lnk_baseline_read()` returns every row at 8 columns; the pin's ledger tier is scoped to this host's `snapshot-` rows with `--with-bcfp-views`, so main's `csv-sync-20261202` row cannot relabel a build.
- **Tests on the merged tree** (`NOT_CRAN=true`, `test_file()` after `load_all()`): test-lnk_vocabulary 133 passed, test-lnk_wsg_downstream_check 117, test-lnk_log 357, test-study_area_lines 51, test-study_area_finish 371, test-study_area_hosts 178, test-host_speeds_calibrate 58; 0 failed, 0 errors, 0 skipped in each.
- Main's csv-sync moves `config_hash` for the `default` family and `bcfishpass`, so builds made before the merge read as another bundle to the readers check and to the variants base's resume test; both re-model rather than misread, which is their designed behaviour, not a clash.

## Clean

No issues found.

index, diff and changed files read from file
