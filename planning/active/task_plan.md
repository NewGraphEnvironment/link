# Task: Backlog move 40: The misc crossings in the union, or out of the bundles (#617)

**If we do it:** the misc crossings in `overrides/user_crossings_misc.csv` either reach the model as crossings or barriers, or leave the bundles, so no bundle declares a file that changes nothing. **If we never do:** four bundles declare it and four more inherit it, every run loads it, and its rows reach no output while they read to a user as part of the model.

One batch (54), one member (#611), one pull request.

## Decided at the gate

Owner's answers, #617's body, "Answered at the plan gate, 2026-12-17" (the last subsection), recorded at the resume 2026-12-17. The options as they were put, with their measured sizes, are in this file at `2c34747e`.

1. **Should the 42 misc crossings reach the model? b: No.** The file leaves the four bundles that declare it, and link stays short of crossings bcfishpass counts (14 of them in the Upper Skeena group, which holds 129 crossings in link).
2. What the ten natural obstructions are in `default`: does not apply, decision 1 is b.
3. Whether the Burrell Creek weir counts: does not apply, decision 1 is b.
4. Which ids the misc crossings take: does not apply, decision 1 is b.

Mechanisms, decided in the plan:

- **No output token moves.** No token spec reads the file; `config_hash` moves for the four bundles that declared it and the five that extend `default` (the issue says four: `default_minimal_mad` arrived with move 37).
- **The gate's map keeps a row for the deleted file** (corrected at the resume). The gate diffs a range of commits, so the deletion itself is a changed file, and an unmapped one refuses the gate. The map already keeps such `none` rows for files deleted in 0.93.0.
- **`default_extrabreaks` and `default_rearbreaks` lose their older 26-row copies too:** they declare the file and its rows reach no output.
- **`NEWS.md` is the only plan file that moved on main since the park** (0.112.1's entry on top); nothing else in the plan changes.

## Phase 1: Take the file out of the bundles

- [x] `members_check.sh origin 617 … --batch 54` before building: `FREE #611` (2026-12-17)
- [x] The owner's answers read and recorded above
- [x] Tests first: no shipped bundle declares the file, lists it in its provenance, ships a copy or loads it (`test-lnk_config.R` or beside it); seen to fail on main's bundles
- [x] `files:` and `provenance:` entries out of `bcfishpass`, `default`, `default_extrabreaks` and `default_rearbreaks`, by hand (not `regen_provenance.R`, which re-dates `rules.yaml`); the four copies deleted
- [x] `NOTICE.md`; `test-lnk_csv_sync.R`'s list; `test-lnk_pipeline_load.R`'s stub; the gate's map row reworded for a deleted file and `test-pretest.R` following it

## Phase 2: Prove nothing moved

- [x] `data-raw/logs/crossings_misc_611/`: for all nine bundles, main against this branch, the tokens are equal, the loaded tables are identical but for `user_crossings_misc`, and `config_hash` moves in every one
- [x] The union's output on a group that holds misc rows (USKE, 14) is equal under `default` and `bcfishpass`, in schemas of this issue's own
- [x] The measurement of what is left out (`misc_reach.R`) moves there, reading the file at the commit that last held it
- [x] README with the numbers, stamps and commands

## Phase 3: Documents

- [x] `research/bcfp_table_map.md` (the misc row, link's crossings build), with what link leaves out and its size
- [x] `RUNBOOK.md` §2a (the line on the `1200000000` offset, and that the misc crossings are left out)
- [x] `data-raw/crossings_parity.R` says the reference's misc rows are expected to be missing from link
- [x] `NEWS.md`; `CLAUDE.md` status block, and its lines saying the misc file is loaded
- [ ] Full test suite, lint against main, `R CMD check`, `/code-check branch`

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changes), which re-models at the new `config_hash`; move 17 and move 25 no longer wait on this move

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: for each bundle the only difference between main and this branch is the missing file, shown on tokens, loaded tables and a built crossings table; the new test fails on main's bundles.
