# Code-check round 2, #533 (fresh 0.57.0 pin, `.lnk_yaml_read()`), 2026-11-29

## Checklist read

- **code-check-r.md** (8 read, 126 not read): "A library call that dispatches on a global option is not a pure function"; "Tests that silently do not run"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`identical()` on two reader results tests the reader, not the file"; "R's `yaml` returns a mixed int/float sequence as a list, not a numeric vector" (from round 1's reading, re-checked against the index).
- **code-check-shell.md** (3 read, 72 not read): "A failed `cd` lets every later command run in the directory you were already in"; "Quoting"; "Paths".
- **code-check-spatial.md** (0 read, 99 not read): the diff uses no spatial tool; no spatial claim needed a new probe (round 1's reservoir query stands).
- **code-check.md** (14 read, 24 not read): the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped).

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:68-78 (`yaml_reader_refs()` and the comment above it) — the comment says the token scan catches a reference "however it is written", but `getParseData()` keeps backticks in a symbol's `text`, so a backtick-quoted name escapes the `%in% c("read_yaml", "yaml.load_file")` test. Probed in a scratch worktree by appending to a copy of `R/lnk_parity_annotate.R`: `lapply(ps, yaml::read_yaml)` was caught, `yaml::\`read_yaml\`(p)` was not (token `SYMBOL_FUNCTION_CALL`, text `` `read_yaml` ``). No current R/ code does this, and the string forms (`get("read_yaml", ...)`) are disclosed as out of scope by the comment, but the backtick spelling is neither caught nor disclosed. Comparing `gsub("`", "", pd$text, fixed = TRUE)` would close it.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** data-raw/logs/fresh_pin_511/run.sh:41-50 — the quiet-database wait exits its loop when `QUIET_MAX_MIN` (default 60) runs out with `quiet < 5`, then prints "gate passed (quiet minutes $quiet, ...)" and builds anyway. The plan's rule for this measurement (task_plan.md Phase 2: "if it stays busy, record the measurement as owed, never `--allow-busy`") is not what the script does, and the message reads as a pass when the gate timed out. This run passed honestly (`run_*.out`: quiet minutes 5, waited 17 and 11), so the committed evidence stands; the hazard is the README's re-run command on a busy database, where builds of NARC/CHWK share `working_narc` / `working_chwk` with any concurrent session (CLAUDE.md: "Two builds of different code cannot run at once: they share `working_<wsg>`"). Inherited verbatim from `data-raw/logs/fresh_pin_507/run.sh`. Exit non-zero (or print a distinct "timed out" line and stop) when the loop ends with `quiet < 5`.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Round 1 fixes, checked

- **Token scan.** Runs green on HEAD (6 tests, 0 failed, 0 errors, `NOT_CRAN=true`, `load_all`). Planting `lapply(ps, yaml::read_yaml)` in a copy of R/ is reported with file and line; the fixture test pins the called, function-value and formal-default forms. An empty `pd` gives `character(0)` from `sprintf()`, and the fixture test's expected three hits make a disabled parse-data option loud rather than vacuous.
- **compare.R empty guard.** `moved` is now `character(0)` for an empty `chg`; the remaining uses of `chg` (`bad`, the `write.csv` with `intersect()`, the final `length(unique(chg$waterbody_key))`) are safe on `data.frame()`.
- **28 rules files.** `git ls-files` holds 28 rules YAML; NEWS and CLAUDE.md now say 28. Every species with spawn `requires_connected: rearing` in them is SK (28) or KO (25), and each one's first rear L/W rule is L with `lake_ha_min: 200` (53 of 53).
- **Pick-only citations.** Gone from CLAUDE.md and the evidence README; the Phase 2 box stays unticked.

## Checked and holding

- At `origin/main` (`67e164ae`) under `LC_CTYPE=C`: `bcfishpass`, `default`, `default_extrabreaks` fail "missing required keys", `default_minimal`, `default_parent`, `default_tuned` fail "argument is of length zero", `default_rearbreaks` loads with 0 species: "six bundles failed to load and `default_rearbreaks` loaded with no species" holds.
- `yaml::yaml.load(readLines(f))` without `encoding` also reads `default`'s rules correctly under `LC_ALL=C`, so only connection-encoded reads (`read_yaml`, `yaml.load_file`) are locale-unsafe; the scan's two names cover them. A UTF-8 BOM reads the same through `.lnk_yaml_read()` and `read_yaml()`; no tracked YAML carries one.
- No other YAML parse in `R/`: the remaining `yaml` uses are `as.yaml` (write) and `rules_yaml = cfg$rules` handed to fresh, which reads with the same form at v0.57.0 (`frs_params.R:161`).
- fresh tag commits: `v0.57.0` is `cc56d676…`, `v0.56.0` is `7566f850…`; `gate.csv` stamps match. fresh's NEWS gives CO +24 and BT +20 on CHWK, as the README quotes.
- Evidence: 132 changed rows, all `before` FALSE and `after` TRUE (no NA), on 5 reservoirs (NARC 235.65 and 2.86 ha; CHWK 39.97, 17.04, 4.99 ha); per-species segments and km equal the README table; gate counts identical before and after in all three builds; build minutes 1.68 to 2.82. Lake-hectare rises quoted in the README equal the `reservoir_ha` column; differences of the rounded totals agree within 0.01 ha (CHWK BT 57.02, NARC CO 2.85).
- `.lnk_discharge_join()` roxygen, the RUNBOOK §7 text and the test comment match the code (ALTER ADD, per-`aoi` NULL reset, matched-row UPDATE).
- The long view `streams_habitat_long_vw` carries no `lake_rearing`, so `compare.R`'s `information_schema` lookup of habitat tables cannot pick it up.

index, diff and changed files read from file
