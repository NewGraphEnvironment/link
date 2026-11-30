# Code-check round 3, #533 (fresh 0.57.0 pin, `.lnk_yaml_read()`), 2026-11-29

## Checklist read

- **code-check.md** (14 read, 24 not read): the prose of every H3 under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice"), table rows and evidence blocks skipped.
- **code-check-r.md** (11 read, 123 not read): "as.POSIXct on character infers ONE format for the whole vector"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`read.delim()` quotes by default, so a `"` in a field silently swallows rows"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "A library call that dispatches on a global option is not a pure function"; "`paste()` with a zero-length argument returns length ONE, not zero"; "Tests that silently do not run"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent".
- **code-check-shell.md** (4 read, 71 not read): "A failed `cd` lets every later command run in the directory you were already in"; "Quoting"; "Paths"; "`a && b || c` runs `c` when any step before the `||` fails".
- **code-check-spatial.md** (0 read, 99 not read): the diff uses no spatial tool; one read-only query against the local FWA tables checked the reservoir claims.

## The mechanism behind rounds 1 and 2

Every earlier finding is one shape: **a check or a sentence whose population was the author's hand enumeration, not the population the system defines, so the check and its own fixture agree by construction.**

| Round | What was enumerated by hand | What actually defines the population |
|---|---|---|
| R1 | call spelling `read_yaml(...)` | every parse-tree reference (`lapply(ps, yaml::read_yaml)`, `do.call`, formals) |
| R2 | unquoted symbol text | the parser's spellings of a name (backticks) |
| R1 | "29 rules files" (remembered) | `git ls-files` (28) |
| R1 | a run planned as done | the files on the branch |
| R1 | `paste(constant, x)` over a set assumed non-empty | the empty change set |
| R2 | the wait loop's exit read as "quiet reached" | two exit conditions, quiet or timeout |

The same mechanism reaches three more places in this diff (findings 1-3 below): a third spelling of the name, the file population the scan walks, and one prose generalisation from the rules files to every YAML file.

## Findings

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:68-79 (`yaml_reader_refs()` and its comment): `yaml::"read_yaml"(p)` and `yaml::'read_yaml'(p)` escape the scan. R's grammar allows a string on the right of `::`. Probed: both parse, both call the reader (`yaml::"read_yaml"(tf)` returned the parsed file), and both give no hit, because the name's token is `STR_CONST`, not `SYMBOL`/`SYMBOL_FUNCTION_CALL`. This is R2's backtick finding again, the same name quoted another way. The comment says a reference "is caught however it is written" and names backtick quoting, so it reads as covering quoted names. Its later "strings ... are not [caught], nor is a name built at run time (`get("read_yaml")`)" sits next to the run-time examples, and `pkg::"name"` is fixed when the file is parsed, like the backtick form. No current R/ code uses this spelling. One way to close it: also flag a `STR_CONST` whose unquoted text (strip `"` and `'`) is a banned name. That catches `yaml::"read_yaml"`, and also the literal-string forms `get("read_yaml")`, `match.fun("read_yaml")`, `do.call("read_yaml", ...)` and `getFromNamespace("read_yaml", "yaml")`. Only a name built with `paste()` would stay out of scope. The comment and the fixture would then change to match.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** tests/testthat/test-yaml_locale.R:85: the scan walks `list.files(file.path(root, "R"), "\\.R$")`, which is not recursive and matches `.R` only. R CMD INSTALL and `pkgload::load_all()` load the code files `tools::list_files_with_type(<R>, "code")` returns. Those are `.R`, `.r`, `.S`, `.s` and `.q` files (`tools:::.make_file_exts("code")`), plus the OS subdirectories `R/unix` and `R/windows`. A reader in `R/foo.r` or `R/unix/x.R` would be loaded into the package and never scanned. Today `R/` holds 83 entries and all 83 are `.R` files, so nothing escapes yet. The scan's file list and the loader's file list agree by coincidence. Using `tools::list_files_with_type(file.path(root, "R"), "code")` would scan the files the loader reads, OS subdirectories included.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:7 and CLAUDE.md:27 (new status block, first "Facts not worth re-deriving" bullet): both say `read_yaml()` under C reads the files as NULL. NEWS: "read the bundles' rules and manifests ... as NULL". CLAUDE.md: "reads a file holding a non-ASCII byte as NULL". Measured under `LC_ALL=C`, only the four `rules.yaml` files read as NULL. The manifests read as **truncated lists**: `bcfishpass`, `default` and `default_extrabreaks` `config.yaml` give 2 of 8 keys, `default_rearbreaks` 7 of 8, `default_tuned` 5 of 6. `default_minimal` and `default_parent` are complete, since neither holds a non-ASCII byte. `R/utils.R:12` and the test header (`test-yaml_locale.R:5`) say "NULL or a truncated list", which is correct. The release text dropped half of that. The dropped half is the dangerous one. A reader who takes the CLAUDE.md fact as "not worth re-deriving" would guard with `is.null()`, and that cannot see a partial manifest. `default_rearbreaks` loaded with no error because its manifest kept 7 of 8 keys while its rules read NULL.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration 1: every way R/ source can reach a locale-unsafe yaml reader

The yaml readers that open a file through a connection, from yaml 2.3.12's exports: `read_yaml` and `yaml.load_file` (identical bodies: `file(input, encoding = "UTF-8")` then `readLines(con)`). `write_yaml` opens a connection but writes. `yaml.load` takes a string and opens nothing. So the scan's name set is complete for this yaml.

Each form was probed by writing it to a file and running the test's own `yaml_reader_refs()` at HEAD (`9cf968ac`).

| Form | Caught? | Verdict |
|---|---|---|
| `yaml::read_yaml(p)`, `read_yaml(p)` (imported) | yes | covered |
| `yaml:::read_yaml(p)` | yes | covered |
| `'yaml'::read_yaml(p)` (string package) | yes | covered |
| `yaml::"read_yaml"(p)`, `yaml::'read_yaml'(p)` | **no** | **finding 1**; the comment's wording does not clearly disclose it |
| ``yaml::`read_yaml`(p)``, ``yaml::`yaml.load_file`(p)`` | yes | covered (R2 fix) |
| `lapply(ps, yaml::read_yaml)`, `Map(...)`, `do.call(yaml::read_yaml, ...)` | yes | covered (R1 fix) |
| `function(p = yaml::read_yaml("x"))` (formal default) | yes | covered |
| `\(p) yaml::read_yaml(p)` (lambda) | yes | covered |
| `(yaml::read_yaml)(p)`, `p \|> yaml::read_yaml()`, `yaml::read_yaml \|> lapply(X = ps)` | yes | covered |
| `f <- yaml::read_yaml; f(p)` (alias) | yes, at the assignment | covered |
| `yaml::read_yaml -> g` | yes | covered |
| `asNamespace("yaml")$read_yaml(p)`, `yaml$read_yaml(p)` | yes (`$` then SYMBOL) | covered |
| `quote(yaml::read_yaml(p))` | yes (a hit on non-executing code; errs safe) | covered |
| `get("read_yaml")`, `match.fun("read_yaml")`, `getFromNamespace("read_yaml", "yaml")`, `do.call("read_yaml", ...)` | no | out of scope, disclosed (accepted) |
| a name built at run time (`paste0("read_", "yaml")`) | no | out of scope, disclosed |
| `r"(read_yaml)"`, a comment | no | not references; correct |
| `yaml::yaml.load(readLines(file(p, encoding = "UTF-8")))` (hand-built encoded connection) | no | not a yaml reader opening a file; it would reproduce the bug, but neither the scan nor the prose claims to cover hand-written connections. Noted, not a finding |
| a reader in `R/*.r`, `.S`, `.s`, `.q`, or `R/unix/`, `R/windows/` | no | **finding 2**; none exist today |
| a parse-data failure (`keep.parse.data = FALSE`) | n/a | loud: the fixture test's expected hits fail. All 83 R/ files give parse data under UTF-8 and under C |
| indirectly, through a dependency R/ calls | not scannable | fresh's `.frs_load_rules()` reads UTF-8 (v0.57.0 `frs_params.R:161`). crate's `crt_schema_read()` (via `crt_ingest`) reads UTF-8 from crate 0.14.1 on, and the installed crate is 0.21.0. Link's `crate (>= 0.0.2)` floor admits a pre-0.14.1 crate that reads its non-ASCII schemas through `read_yaml`. That is outside R/ and not changed by this diff. Noted, not a finding |

## Enumeration 2: other places the mechanism reaches in this diff

| Place | Hand enumeration vs real population | Verdict |
|---|---|---|
| `compare.R` `moved` (R1) | empty set | fixed; `dig_moved`'s `with(...paste(config, table, wsg))` has no constant argument, so an empty set gives `character(0)` |
| `compare.R` lake-hectare `UNION ALL` from `hab_tables(s)` | a schema with no habitat tables | `paste(character(0), collapse=)` is `""`, so the SQL errors (fails toward abort); the status check precedes it. Holds |
| `compare.R` final message, `aggregate` | empty `chg` | guarded |
| `yaml_reader_refs()` `sprintf` | no hits | `sprintf` with a zero-length argument gives `character(0)`. Holds |
| `run.sh` quiet loop (R2) | timeout exit | fixed (exit 3) |
| `run.sh` per-build retry | a build failing both tries | the script still prints `RUN511_<step>_DONE` and exits 0, but `compare.R` refuses any group whose last status row is non-zero. Fails closed. Holds |
| `digest.R` table set | `LIKE 'log%'` excluded; base tables only | `compare.R` checks the group sets and the table-and-group keys on both sides. Holds |
| `bundled_configs()` | configs with a `config.yaml` under `system.file` | all 7 bundles. Holds |
| tokens test `if (is.null(tok)) next` | bundles the vocabulary resolves | 5 of 7 resolve (findings.md). Holds |
| release prose, "NULL" | generalised from the rules files to the manifests | **finding 3** |

## Enumeration 3: every quantified or counted claim the diff writes

| Claim (where) | Evidence | Verdict |
|---|---|---|
| 36 table-group digests identical outside `lake_rearing` (README, NEWS, CLAUDE.md) | `compare.csv`: 36 rows (27 `default`, 9 `bcfishpass`), all `same` | holds |
| tokens identical (NEWS, README) | `compare.R` stops otherwise; `digest_*_tokens.csv` | holds |
| gate counts unchanged (NEWS, README) | `gate.csv`: CHWK 695 / 156.501, NARC 93 / 43.809 (`default`), NARC 98 / 53.639 (`bcfishpass`), equal before and after | holds |
| 132 rows FALSE to TRUE on 5 reservoirs, none on a lake, none under `bcfishpass` | `lake_rearing_changes.csv`: 132 rows, all FALSE to TRUE, 5 `waterbody_key`, config `default` only | holds |
| per-species segments and km (README table) | aggregate of `lake_rearing_changes.csv`: CHWK BT 31 / 10.89, CO 35 / 11.96, RB 31 / 10.89; NARC BT 17 / 8.92, CO 1 / 0.21, RB 17 / 8.92 | holds |
| lake ha: NARC BT and RB +235.65, CO +2.86; CHWK BT and RB +57.01, CO +62.01 | `lake_ha.csv` `reservoir_ha` after: 235.65, 2.86, 57.01, 62.01. Differences of the rounded totals: 235.65, 2.85, 57.02 / 57.01, 62.01 | holds within 0.01 (R2) |
| "No other species moves" (README) | CH, SK, ST equal before and after in `lake_ha.csv` | holds |
| waits 17 and 11 min; builds 1.7 to 2.8 min (README) | `run_*.out` (R1); `builds.csv` range 1.68 to 2.82, 6 builds | holds |
| NARC holds the largest reservoir on a stream line (235.6 ha), OKAN next (231.0) (README, CLAUDE.md) | read-only query on the local FWA: NARC 235.65, OKAN 231.03, then THOM 159.4, BABL 105.3, SIML 103.0 | holds |
| SK's reservoir `lake_rearing` reachable only in OKAN under `default` (CLAUDE.md) | only NARC and OKAN have reservoirs of 200 ha or more on stream lines; `default` presence: NARC has no SK, OKAN has SK; fresh's floor is per polygon (`area_ha >= ha_min`, `frs_habitat_predicates.R` at v0.57.0) | holds |
| CH has no access on NARC's 17 reservoir segments (README, CLAUDE.md) | from the dropped scratch schemas (findings.md); cannot be re-derived from committed evidence, and consistent with CH's unchanged hectares | holds as recorded |
| fresh NEWS: CO +24, BT +20 lines on CHWK (README) | fresh `NEWS.md` at v0.57.0 | holds |
| all 28 rules files load (NEWS, CLAUDE.md) | 28 tracked (R2); `frs_params()` run recorded in findings.md | holds |
| every SK and KO rule declares `lake_ha_min: 200` (NEWS, CLAUDE.md) | 53 of 53 (R2) | holds |
| fresh refuses empty keys and reversed or non-finite ranges for every species in a file (CLAUDE.md) | `.frs_load_rules()` validates `for (sp in names(raw))`; range check at v0.57.0 `frs_params.R:537` | holds |
| six bundles failed under C, `default_rearbreaks` loaded with no species (NEWS, CLAUDE.md) | R2 at `origin/main`; 7 bundles in total | holds |
| read as NULL (NEWS, CLAUDE.md) | rules NULL, manifests truncated | **finding 3** |
| every YAML read in `R/` goes through `.lnk_yaml_read()` (NEWS, CLAUDE.md, roxygen) | grep and token scan at HEAD: 4 call sites, no other parse of YAML in R/ (`as.yaml` writes; `cfg$rules` goes to fresh) | holds |
| "a test refuses a bare one" (NEWS, CLAUDE.md, roxygen) | true for every spelling in Enumeration 1 except finding 1, and for `.R` files only (finding 2) | holds with findings 1 and 2 |
| lake bucket reads reservoirs, each under the rule's `lake_ha_min`; the compiler already did (NEWS, RUNBOOK, roxygen) | fresh v0.57.0 `build_wb_pred()` over `.frs_waterbody_tables("L")`; fresh NEWS | holds |
| `frs_col_join()` types subquery columns from the source and updates matched rows only (roxygen, RUNBOOK, CLAUDE.md) | fresh NEWS 0.57.0; `.lnk_discharge_join()` code (ALTER ADD, NULL reset, UPDATE) | holds |
| `.lnk_yaml_read()` is fresh's form (roxygen, CLAUDE.md) | fresh v0.57.0 `frs_params.R:161`, identical call | holds |
| `read_yaml()` under C: "with only a warning" (roxygen) | `invalid input found on input connection` (findings.md; `suppressWarnings` needed in the probe) | holds |
| fresh stamps `7566f850` / `cc56d676` (README) | `git rev-parse v0.57.0` = `cc56d676…`; `gate.csv` | holds |

## Checked and holding

- `.lnk_yaml_read()` call sites: `lnk_config.R:126`, `:195`, `lnk_scenario_export.R:36`, `lnk_parity_annotate.R:77`. No other YAML parse in R/.
- `digest.R` orders each group's rows by their text `COLLATE "C"`, and `md5_lake_rearing` by `id_segment`, which is unique within a group. Neither depends on row order.
- `compare.R`'s `as.POSIXct(x, "<format>", tz = "UTC")` sends the format through `...` to `format`. `builds.csv` holds parsed minutes, so the parse worked.
- No repo file was edited; probes ran in a detached worktree (removed after) and in the scratchpad.

index, diff and changed files read from file
