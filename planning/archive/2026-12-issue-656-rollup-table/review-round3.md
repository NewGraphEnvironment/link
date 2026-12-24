## Checklist read

- `code-check-python.md`: in full (no Python in this diff).
- `code-check.md` (39 headings): the prose of all 14 headings under `## Mechanisms`, tables skipped, plus "Documentation Staleness". 24 not read.
- `code-check-r.md` (137 headings), the opening of each: "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "A database driver's value is not a base R type — and it fails twice", "`paste()` with a zero-length argument returns length ONE, not zero", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `function(...)` mock hides arguments the real callee no longer accepts", "`data.frame()` recycles a scalar against a zero-length column", "Tests that silently do not run", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA", "duckdb larger-than-memory dedup: shard the work — settings won't save you". 127 not read.
- `code-check-shell.md` (77 headings): the opening of "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count". 76 not read (the diff has no shell).
- `code-check-spatial.md` (103 headings): "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place". 101 not read.

index, diff and changed files read from file. Exceptions: the index was matched by its headings; `R/lnk_tiles_build.R`, `test-lnk_scenario_export.R`, `test-lnk_publish.R`, `test-lnk_catalog.R` and `helper-export.R` were read through their diff hunks; `R/lnk_scenario_export.R` and `R/lnk_publish.R` were read in the parts the roll-up touches or reads from.

## Tokens: what each covers, against what the guarded code reads

| Token | Computed from | Read by the code it stands for, and not covered | Matters? |
|---|---|---|---|
| Roll-up contract fingerprint, pinned by version | the contract YAML's bytes, the line lookup's SQL, the sums' SQL, the scenario text of a fixed id set and of the built-in rule | `.lnk_rollup_keys_no_polygon` and the refusal query | No: they decide whether a table is written, not what it holds. The 12 keys already class as `stream` in the lookup's SQL |
| | | `.lnk_rollup_write()` and the row order | No: the YAML states both, and values do not change |
| | | which rules file is picked for a hash | No: found by `config_hash`; none or two is a refusal |
| The entry's `sources` | key and md5 of every part in the manifest | the atlas the building database held | Little: a missing line, another edge type and an unmatched key are refused, and RUNBOOK says the entry does not name the atlas |
| | | the runs' `config_hash` and the rules files | No: only an export changes them, and every export drops the table |
| `key_no_polygon` outside the 12 listed keys, for "polygons not all loaded" | the line's `waterbody_key` against four polygon tables, less the list | an atlas release with other gaps than the one listed | No: it refuses, and the message says what to do. Over the whole local atlas the unmatched keys are exactly the 12 |
| A bundle copy with no `parameters_barrier_rules.csv`, for "ran the built-in rule" | the file's base name under the hash's prefix | a bundle that declares its rules under another file name | No: an export copies shipped bundles only. Of the ten, eight declare the file under that name (five by inheritance) and two declare none |

## Table A: every refusal

"Province" is the 241-group build in the local database, read only. "Exception groups" is an export of CHWK, OKAN, REVL and SHUL from it into a scratch root (12 parts, 337,651 rows, the dependency map stubbed), rolled up by the shipped code.

| # | Refusal | Reads | Means to detect | A legitimate input that trips it | A defect that passes it | Verdict |
|---|---|---|---|---|---|---|
| 1 | contract lacks a field | the YAML's names | a broken contract file | none | a wrong value: caught by 3 | sound |
| 2 | version has no released fingerprint | the pin table | a new version with no row | none | none | sound |
| 3 | contract is not the one released | fingerprint against its pin | YAML or SQL edited under v1 | none | see the token table | sound |
| 4 | needs duckdb | the installed package | a missing Suggests package | none | none | sound |
| 5 | checkout moved since the caller's read | `link_state$sha` | a commit during the build | none | none | sound |
| 6 | catalog holds no parts of a listed config | configs in the catalog against the manifest | a filtered catalog | none | a catalog filtered by species or group. Probe: one species of two gives a short table with no refusal, and `.lnk_manifest_rollup_set()` then refuses the entry ("other parts"). The argument's documentation asks for every part, and the driver passes them all | sound with 25 |
| 7 | no `mapping_code_barrier` column | the manifest's columns | a root exported before the token | none; an export refuses to mix column contracts in one root | none | sound |
| 8 | a part differs from its md5 or size | bytes on disk or fetched | a changed part | none | none | sound |
| 9 | columns are not the manifest's | names in the file | a part of another export | none | a type change under the same names: link writes the types and the md5 pins the bytes | sound |
| 10 | row count is not the manifest's | `count(*)` | a wrong manifest | none | none | sound |
| 11 | a group with no one run with a `config_hash` | `configs[].runs` | a group nobody can name the build of | none: an export writes one run per group and skips a group with no hash. Exception groups: 4 runs, 4 groups | none | sound |
| 12 | no copy of the build's bundle | `files[]` by hash prefix | rules that cannot be read | a build exported after its bundle changed. Probe: the exception groups' root is refused for this. It is the plan's settled decision, and the message says it | none | as decided |
| 13 | two rules files in one copy | base names under the prefix | an ambiguous scenario | none: every shipped bundle resolves to one or none | none | sound |
| 14 | a rules file not matching its md5 | `.lnk_part_fetch()` | a changed copy | none | none | sound |
| 15 | no usable `rule_id` | the column, by the pattern the package requires of a bundle | a broken rules file | none: same pattern as `.lnk_barrier_rules()`. A byte-order mark is read correctly | none | sound |
| 16 | the lookup answered a line twice | duplicates in the lookup | a join that fans out | none: 0 in 4,907,441 lines | none | sound |
| 17 | unmatched `waterbody_key` | see the token table | part-loaded polygons | none now: 19 lines over the 12 listed keys, the exception groups build | a database whose lines carry no `waterbody_key`: not one the local loader makes | sound |
| 18 | a waterbody the contract lacks | the lookup's classes | a changed class rule | none: four classes over the whole atlas | none | sound |
| 19 | `no_access` | `access IS NULL` | access not built | none: 0 in the province | a code outside 0, 1, 2 with habitat builds (probe with -9). Province: only 0, 1 and 2 occur in the nine species | sound on real data |
| 20 | `no_token` | access 1 or 2 and a NULL token | codes not built | none: 0 in the province | an empty string builds (probe). The export writes NULL, never `""`. Province: every accessible segment has one of the five tokens, every blocked one none | sound on real data |
| 21 | `no_length` | NULL length or flag | a broken part | none: 0 | NaN or a negative length builds (probe). Province minimum is 0.014 m | sound on real data |
| 22 | `no_line` | no lookup row for the line in the root's groups | an atlas that lacks lines | a segment filed under another group than its line: 0 of 5,546,370 | none | sound |
| 23 | `edge_type` | part against atlas | another atlas vintage | none: 0 | none | sound |
| 24 | `repeated` | the key within a config and species | a segment counted twice | none: 0 repeated keys over the province | none | sound |
| 25 | the entry's file or sources do not match (`_rollup_set()`) | file md5, every part's key and md5, the fingerprint | a table that is not of this root | none | none | sound |
| 26 | a cell with a comma, quote or line end | every written cell | a field needing quotes | none | none | sound |
| 27 | rename failed; the checkout or contract changed during the build | the file system; sha and fingerprint | a half-written or mixed build | none | an uncommitted edit to other code during the build: the dirty flag is read at the start | sound |
| 28 | driver: another argument beside `--rollup` alone | every argument but three forms | an argument that would be ignored | none: `--report` passes | a misspelled `--rollup` after `--configs`: PUBLISH then refuses the dropped table | sound |
| 29 | driver: no `manifest.json` | the root | a root not built | none | none | sound |
| 30 | driver: root no longer matches its manifest | every entry's size and md5, less the old table | a changed root | a root seeded without its tiles; documented | none | sound |
| 31 | `.lnk_publish_refusals()`: dirty, stale, other contract | the entry | a table nobody can rebuild | none; an unrecorded dirty flag refuses, as for tiles | none | sound |
| 32 | PUBLISH: a live table dropped or redefined | live and new keys and fingerprints | a page losing its file | the republish commands the finish script prints; documented, with the remedy | none | sound |
| 33 | PUBLISH: a later contract's table dropped | the version in the key | an older link removing newer work | none | a key with no version number reads as an earlier contract; link writes none | sound |
| 34 | PUBLISH: no VersionId; read-back differs | put replies, the listing, the live manifest | a publish that did not land | none | none | sound |
| 35 | the export's drop of `rollup/` | `rollup/v*` under the root | a table short of the new parts | none: any export makes it stale | a root whose path holds `[` keeps the file (probe: the glob matches nothing), but its entry goes, so nothing publishes it | sound |

## Table B: every claim

| Where | Claim | Evidence | Verdict |
|---|---|---|---|
| RUNBOOK §6d, tree and deletes | the key; PUBLISH deletes under `rollup/` too | driver's prefix list; stub test deletes a stale key there | true |
| RUNBOOK, opening | one CSV over every config; the fingerprint covers the contract, both queries and the scenario's form; a change is `rollup/v2/` | source; the test moves each input | true |
| RUNBOOK, sums | the three `lnk_rollup_wsg()` totals; n half millimetres; no `accessible_km` | `check.R` on a table built from the trial root; the exception groups' totals agree within 0.0000017 km | true |
| RUNBOOK, zero rows | one row of 0 km; none where not modelled; known habitat at access 0 with no token | tests; province tokens by access | true |
| RUNBOOK, `barrier_scenario` | from `files[]` by hash, never `bundles[].files`; the built-in rule; the refusals; `barrier_rules[]` | source of the export and the roll-up; tests | true |
| RUNBOOK, database | supplies only the waterbody; missing line, other edge type and unmatched key refused; 12 keys, 19 lines, four groups, counted as `stream` | whole-atlas lookup: exactly the 12 keys, 19 lines | true |
| RUNBOOK, bytes | one root and one atlas give the same bytes; the entry does not name the atlas | test; round 2's shuffle; source | true |
| RUNBOOK, `--rollup` | last or alone; exports nothing; stops on any argument but `--report`; the old table left out | source; stub and live tests | true |
| RUNBOOK, drop and PUBLISH | any export drops entry and file; the finish script does not pass it; refused with the remedy; a later version kept past REPLACE; `lnk_catalog()` returns it | source; tests; the script's two printed commands | true |
| RUNBOOK, last bullet | a root from before the token has none until every config is exported again | an export refuses to mix column contracts | true |
| NEWS | the four bullets, and 0.114.0 for the column | source; the 0.114.0 entry | true |
| CLAUDE.md, status | 1,078 rows equal `lnk_rollup_wsg()` in every cell | rebuilt from the trial root at this commit: 1,078 rows, 2,373 comparisons, 0 differ, largest 2.7 mm, all seven edited copies fail | true |
| CLAUDE.md, status | tokens equal #630's measurement | same run; that measurement holds two of the three configs, to three decimals, and `default` is checked against its own codes | true |
| CLAUDE.md, status | `--rollup`, the drop, "as change tiles", the database's part | as RUNBOOK | true |
| CLAUDE.md, owed | the province gets a table once the next provincial run is exported; its parts predate the token | the column is absent from the 2026-12-09 export by the plan's record, not re-read. The first half holds only if the run is exported before its bundle changes (table A, 12) | cannot tell |
| CLAUDE.md, facts | 12 keys, 19 lines, every rollup counts them as `stream` | lookup; `lnk_aggregate()`, `lnk_compare_rollup()` and `lnk_rollup_wsg()` share the class rule | true |
| CLAUDE.md, facts | `bundles[].files`; the finish script | `.lnk_export_bundle()`; the script | true |
| `lnk_scenario_rollup()` roxygen, description, sums, scenario, return | as RUNBOOK; each field returned | source; tests; man pages regenerate with no change | true |
| `lnk_scenario_rollup()` roxygen, refusals | "It refuses ... a line whose waterbody the database has no polygon for" | the exception groups hold 19 such lines and build, 409 rows | **false** for the 12 listed keys: finding 1 |
| `lnk_scenario_rollup()` roxygen, other refusals; the drop | the list; "nothing is written to it" | table A; the trial and exception-group builds ran in a session set read only | true |
| `lnk_scenario_export()` roxygen | tiles and `rollup/` written after; an export drops the named configs' tiles and the whole table | source; test read, not run | true |
| `lnk_catalog()` roxygen | the `rollup` attribute and its fields; an empty list where none | source; tests | true |
| `rollup_habitat_v1.yaml` | file form, order, one row per combination, the sums, zero rows, the group with only connection lines | source; tests | true |
| `rollup_habitat_v1.yaml`, columns | access 0, 1, 2; blank only in a zero row; the five tokens, blank at access 0; the four waters | province counts for the nine species; whole-atlas lookup | true |
| `check.R` header | what it compares, that edited copies must fail, the exit status | read; run, passes | true |
| `habitat_publish.R` header | `--rollup`, the two modes, steps 1 to 7, the refusals | read against the code; stub tests | true |

## Findings

- **[severity: fragile]** `R/lnk_scenario_rollup.R:419` (and `man/lnk_scenario_rollup.Rd:66`): the exported function's documentation says it refuses "a line whose waterbody the database has no polygon for". Since round 2's fix it lets through the 12 keys of `.lnk_rollup_keys_no_polygon` and counts their lines as `stream`. RUNBOOK's sentence was corrected with that fix and this one was not, so a reader of the help page takes a table over CHWK, OKAN, REVL or SHUL to hold no such line. Probe: an export of those four groups from the province build, summed by the shipped lookup and sums (only the scenario stubbed, because the root holds no copy of that build's bundle). The lookup names 19 such lines, the parts hold segments on them for eight species, and the table is written, 409 rows. The sentence came in with round 1's fix, and the refusal it describes is one an earlier round already changed.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, no finding

- In a detached worktree: `test-lnk_scenario_rollup.R` 121 expectations, `test-lnk_catalog.R` 30, `test-lnk_publish.R` 189, `test-pretest.R` 198, with no failure or error; two skips, both in `test-pretest.R`. `test-lnk_scenario_export.R` was not run, as instructed.
- The exception groups' `spawning_km`, `rearing_km` and `rearing_lake_connection_km` equal `lnk_rollup_wsg()` for every species to within 0.0000017 km, so the round 2 fix agrees with the package where the exceptions are. None of the segments on the 12 keys' lines there is spawning or rearing.
- `refusals_province.txt` and `keys_no_polygon.txt` reproduce: segments, missing lines, edge types, null lengths, repeated keys, each species' row count, and the 12 keys with their groups, lines and edge types.
- Private text in the added lines: searched for home and scratch paths, IP addresses, email addresses, access keys, private keys, tokens and passwords. The only hits are the local development database's default login, at the three places round 1 recorded.
