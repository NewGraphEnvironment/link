# Code-check round 1, branch 711, diff `c5152d18...18b18f19`

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check-r.md`: read by heading, 17 of its sections, a few cut at 5,000 characters; the rest not read. "A `data-raw/` script must load the source tree", "`on.exit()` at a script's top level never fires", "A database driver's value is not a base R type", "A value compared as `::text` in SQL", "`match()` treats NA as a matchable VALUE", "Postgres row order is never fixed", "`stats::aggregate()` has three separate silent behaviours", "`sort()` and `order()` collate by `LC_COLLATE`", "`ifelse()` with an all-NA test", "`identical()` on two reader results", "`c(name = x)` keeps `x`'s own name", "`paste()` with a zero-length argument", "Verify a float-formatting fix in its consumer", "Under `R CMD check`, tests run from a temp dir", "`$` on a list partial-matches", "A `function(...)` mock hides arguments", "Rscript reads a script as it runs".
- `code-check-shell.md`: read by heading, 16 sections, a few cut at 3,500 characters; the rest not read. "`a && b || c`", "Two bash 3.2 traps", "A second `trap … EXIT`", "`for x in $(cmd | grep … || true)`", "`if ! cmd; then rc=$?`", "psql does not interpolate `:'var'`", "`pipefail` fails `cmd | head -N | grep -q`", "An apostrophe in a comment", "An apostrophe in a `${VAR:?message}`", "A value validated with one numeric grammar", "A `local` statement", "`wait` with no argument", "`exit` inside a loop condition", "Quoting", "A failed `cd`", "Paths".
- `code-check-spatial.md`: read by heading, 8 sections, one cut at 3,500 characters; the rest not read. "FWA main flow is not edge type 1000 alone", "FWA `upstream_route_measure` misses the next segment's start", "GeoJSON in a projected CRS", "A coordinate stored as an attribute", "A name is not a key", "An ogr2ogr load's column order", "A Freshwater Atlas main stem's downstream end", "A relation between FWA watershed codes".
- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, table rows skipped, and 8 of the rest: "An assertion that matches an interpolated value", "Do not edit files a long test run is reading", "Documentation Staleness", "Process Visibility", "Credentials", "An ordered dispatch", "Percent-encode a URL at construction", "Test the cold/create path". The others not read.

## What each short token covers

| token the layer trusts | computed from | what the guarded code reads | not covered by the token |
|---|---|---|---|
| `log.config_hash` | config name, species, every `config.yaml` on the chain, the bytes of every declared file | the barrier rules, the status corrections, the field assessments | nothing: all three are declared files. link's own code is outside it; each build's `link_sha` is recorded in the receipt and not compared |
| `log_input.artifact_content_md5` of the PSCIS table | every row and column of the table, taken at its load | drop, result and status, read live | nothing: the live table is hashed again and must equal the md5 both builds logged |
| newest `log.run_id` per group, finished and clean | one row per model run | `<schema>.pscis`, `.streams`, `.barriers` | a row changed by hand after the run. A changed PSCIS barrier or a placement changed in one schema is refused by its own check; a placement changed alike in both, or `streams.watershed_key`, would not be |
| none | | the Freshwater Atlas lines that give each point | the atlas has no version, and the receipt says so |
| rule ids (`.lnk_crossing_layer_rules()`) | `rule_id` and the one `outlet_drop` row | what each rule decides | the other rows' values. A difference that moves a crossing in these builds is refused by the persisted-barrier check |
| `receipt.json` at PUBLISH | sha256 of `crossings.geojson`, link's commit and dirty flag | the file sent | nothing |
| `run.sh verify`'s input check | version or md5 of the four inputs with a `loader` record | everything the four builds read | the Freshwater Atlas tables (`probe` records) and the discharge table the tuned pair reads |

No input left uncovered above gives wrong published data here.

## Claims checked

- Statuses: the province's table holds ASSESSED, DESIGN and REMEDIATED only, and every REMEDIATED crossing is PASSABLE, so "a remediated crossing keeps its status" and `remediated (passable)` agree.
- Results in BULK and MORR: BARRIER, POTENTIAL, PASSABLE and UNKNOWN, none blank. Holds.
- "An assessment link places on no stream is not in the layer: no build counts it." Holds. The reason is not always distance: about 100 BULK assessments snap to a stream and are then dropped, nearly all by the hand-kept match file.
- "Null where there is none" (`correction`): no crossing placed by `fresh_default_tuned` has a correction filed under another group. Holds.
- "A crossing on a side channel is in neither build's barriers": the barrier query requires `blue_line_key = watershed_key`. Holds.
- Seeding claims in both READMEs match `barriers_seed.R` and the new tests.
- Two header claims do not hold: the findings below.

## Probes

- `test-lnk_crossing_layer.R` (live tests included), `test-lnk_config.R`, `test-lnk_vocabulary.R`, `test-driver_config.R`, `test-pretest.R`, `test-schema_names.R` and `test-dictionaries.R`: 0 failed, 0 errors; one skip, in `test-pretest.R`.
- `.lnk_crossing_layer_read()` on two existing builds of BULK and MORR, both of which take the province's result: every guard before the barrier comparison passes, the province side matches in full, and the rule side is refused for 870 crossings, the 2026-12-19 trial's count.
- `across.R`'s main-stem query runs, tried on an existing schema for three species. Its table comparison was not run: a build is using the database.
- Not run: `measure.R`, `check_rollup.R` and `run.sh` end to end, since the builds are not finished.
- Private text: searched the changed files outside `planning/` and the tests for home paths, internal host names, addresses and passwords. Only the local container's default login, which the repository's drivers already carry.

## Findings

- **[severity: fragile]** data-raw/logs/crossing_rule_711/measure.R:19 (header, `crossings_reason.csv`) — the header says "every placed crossing counted by group", but the table is counted from `x`, which the query at lines 206 to 215 limits to crossings on a main line (`s.watershed_key = s.blue_line_key`). Side-channel crossings are left out. In `fresh_default_tuned`'s BULK that is 3 of 1,564 (MORR 0 of 171), so the table's total will read 1,732 where the crossing layer's `rows` reads 1,735, and the evidence would report two totals for one stated population. Say "every crossing placed on a main line", or count the side-channel ones too.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** data-raw/logs/crossing_rule_711/across.R:16 (header) — "Exits 1 when ... a main stem has no rearing" is wider than the check at line 103, which tests `km_trial > 0` for `ch`, `co` and `st` only. `main_stems.csv` also holds `bt`, `ko`, `rb` and `sk`; one of those at 0 km on the Bulkley or Morice still prints OK. An "OK" must not be cited as showing every species' rearing is back. Name the three species in the header.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

The new files were read whole. The five files this branch only edits (`pretest_inputs.csv`, `default_tuned_xing/README.md` and three existing test files) were read as their diff hunks, the README also whole.

index, diff and changed files read from file
