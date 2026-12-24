## Checklist read

- `code-check-python.md`: in full (no Python in this diff).
- `code-check.md` (39 headings): the prose of all 14 headings under `## Mechanisms`, tables skipped, plus "Documentation Staleness". 24 not read.
- `code-check-r.md` (137 headings): "Tests that silently do not run", "`paste()` with a zero-length argument returns length ONE, not zero", "A database driver's value is not a base R type — and it fails twice", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`data.frame()` recycles a scalar against a zero-length column", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "Postgres row order is never fixed unless the query fixes it…", "A `function(...)` mock hides arguments the real callee no longer accepts". 129 not read.
- `code-check-shell.md` (77 headings): "An S3 multipart ETag depends on the uploader's part size…". 76 not read (the diff has no shell).
- `code-check-spatial.md` (103 headings): "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "An ogr2ogr load's column order depends on whether it was the database's first". 99 not read.

index, diff and changed files read from file. Exceptions: the index was matched by its headings, not read line by line; `R/lnk_scenario_export.R`, `R/lnk_tiles_build.R`, `test-lnk_scenario_export.R`, `test-lnk_catalog.R`, `test-lnk_publish.R` and `helper-export.R` were read through their diff hunks only.

## Tokens: what each covers, against what the guarded code reads

| Token | Computed from | Read by the code it stands for, and not covered | Matters? |
|---|---|---|---|
| Roll-up contract fingerprint (`.lnk_rollup_fingerprint()`, pinned by version) | the contract YAML's bytes, the line lookup's SQL, the sums' SQL, and `.lnk_rollup_scenario_text()` on one fixed id set and on NULL (so the built-in rule's id too) | which rules file `.lnk_rollup_scenario()` picks, and its trimming of ids | Little: the pick is by `config_hash`, and two candidates are refused |
| | | `.lnk_rollup_write()` (number format, blanks) and the row order | Little: values do not change, and the YAML states both |
| | | the refusals (`.lnk_rollup_check_sql()`, the NULL-waterbody stop) | No: they decide whether a table is written, not what it holds |
| The entry's `sources` | key and md5 of every part in the manifest | the atlas the building database held | Partly: a missing polygon is now refused, and RUNBOOK says the entry does not name the atlas. That refusal is finding 1 |
| | | the runs' `config_hash` and the rules files | No: only an export changes them, and every export drops the table |
| NULL `waterbody` from the lookup, standing for "this database's polygons are not all loaded" | the line's `waterbody_key` being in none of the four polygon tables | whether the Freshwater Atlas itself has a polygon for that key | Yes: 19 of its lines have none. Finding 1 |

## Findings

- **[severity: bug]** `R/lnk_scenario_rollup.R:298-304`, with the lookup at `:73-87`: the refusal added by round 1's fix stops a roll-up of any root holding REVL, OKAN, CHWK or SHUL, on a database whose atlas is loaded. The province root is one, so it can never get a table. This hits the line lookup and NULL-waterbody refusal that an earlier round already changed.
  - The check reads "key in no polygon table" as "polygons not loaded". For 19 of the atlas's lines the key is in no polygon table at all.
  - Probe, all 246 groups of the local atlas (4,907,441 lines; 386,025 lakes, 375,178 wetlands, 37,083 rivers, 1,812 reservoirs): lines with a `waterbody_key` in none of the four tables are REVL 15, OKAN 2, CHWK 1, SHUL 1, over 12 keys. They are edge types 1450 (15 lines), 1400 (3) and 1000 (1). None of the 12 keys is a glacier polygon, and none is in `fwa_waterbodies` (538,743 rows), so there is nothing to load and the message's remedy ("load them") cannot be followed.
  - Probe, the shipped function with the real lookup, on a helper root of 200 lines that all have no `waterbody_key`: REVL is refused ("15 line(s) of these groups name a waterbody that is in none of …"), CHWK is refused (1 line), BULK builds. At the commit before the fix the same REVL root builds, 2 rows. So one such line anywhere in a group stops the root, whether or not a part holds it, and `--rollup` has no way past.
  - Checking only the lines the parts hold would not be enough: `fresh_default` here holds the CHWK, REVL and SHUL ones (17 segments), and in the `fresh` schema 5 of REVL's are BT habitat.
  - `lnk_rollup_wsg()` counts these lines as `stream`, so a table that agrees with it has to as well. A check that separates the two cases needs something other than one unmatched line: the known keys, or a polygon table that is empty or matches almost nothing.
  - The tests cannot see it: the lookup is mocked everywhere but in the live tests, and those read BULK, which has no such line.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `RUNBOOK.md:1956`, `CLAUDE.md:24`, and the comment at `R/lnk_scenario_rollup.R:66-71`: three sentences are false as the code stands.
  - RUNBOOK: "A full one has none (BULK, MORR, NATR, LFRA, PARS: 56,186 keyed lines …)". The count is right for those five groups (re-run: 56,186), but the general claim is not: a full atlas has 19, by the probe above.
  - CLAUDE.md: "the province's published root gets a table after its next export". It would be refused.
  - The comment: a NULL waterbody means "its polygons are not all loaded". For those 19 lines the atlas has no polygon.
  - RUNBOOK's roll-up section was already changed by an earlier round.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Checked, no finding

- Round 1's other fixes hold. `--rollup` alone names and refuses a misspelled `--configs` and a stray word (`test-lnk_publish.R`), and the fingerprint moves when the scenario text or the built-in rule id does (`test-lnk_scenario_rollup.R`).
- In a detached worktree: `test-lnk_scenario_rollup.R` 118 expectations, `test-lnk_catalog.R` 30, `test-lnk_publish.R` 189, with no failure, error or skip. `test-lnk_scenario_export.R` was not run (its schema names collide with other runs).
- The trial root, summed into a scratch folder at this commit: 1,078 rows. `check.R` passes on it (2,373 comparisons, 0 differ, largest difference 2.7 mm), and all seven of its edited copies fail.
- "One root and one atlas give the same bytes": the lookup has no `ORDER BY`, so its rows were shuffled four ways on the trial root. All four tables have the md5 of the unshuffled one.
- The republish commands `study_area_finish.sh` prints do not pass `--rollup`, as RUNBOOK and CLAUDE.md say.
- Private text in the added lines: searched for home paths, IP addresses, email addresses, access keys, private keys and passwords. The only hits are the local development database's default login, at three places, which round 1 already recorded.
