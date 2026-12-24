## Checklist read

- `code-check-python.md`: in full (no Python in this diff).
- `code-check.md` (39 headings): the prose of all 14 headings under `## Mechanisms`, tables skipped, plus "Documentation Staleness", "Fetch an expiring credential just before its first use, not at job start", "An assertion that matches an interpolated value cannot see the claim around it", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it previews". 20 not read.
- `code-check-r.md` (137 headings): "`$` on a list partial-matches…", "A database driver's value is not a base R type…", "duckdb larger-than-memory dedup…", "`paste()` with a zero-length argument…", "`sort()` and `order()` collate by `LC_COLLATE`…", "Rscript reads a script as it runs…", "Postgres row order is never fixed…", "A `function(...)` mock hides arguments…", "Tests that silently do not run", "`clusterApply()` returns `NULL` for no tasks…" (in part), "`file(open = "wb", encoding = )` does not re-encode on write" (first half), "Verify a float-formatting fix in its consumer…", "`data.frame()` recycles a scalar against a zero-length column". 124 not read.
- `code-check-shell.md` (77 headings): "An S3 multipart ETag depends on the uploader's part size…", "`aws s3 cp` cannot tell a missing key from a missing bucket". 75 not read (the diff has no shell).
- `code-check-spatial.md` (103 headings): "FWA main flow is not edge type 1000 alone", "An ogr2ogr load's column order depends on whether it was the database's first", "A relation between FWA watershed codes is not a place". 100 not read.

index, diff and changed files read from file. Exceptions: `test-lnk_scenario_export.R` was read only through its diff hunks, and part of `test-lnk_publish.R`'s and `helper-export.R`'s unchanged text was not read.

## Tokens: what each covers, against what the guarded code reads

| Token | Computed from | Read by the code it stands for, and not covered | Matters? |
|---|---|---|---|
| Roll-up contract fingerprint (`.lnk_rollup_fingerprint()`, pinned by version) | the contract YAML's bytes, the line lookup's SQL, the sums' SQL | `.lnk_rollup_scenario()`, which writes the whole `barrier_scenario` column (separator, order, the built-in id) | Yes, finding 4 |
| | | `.lnk_rollup_write()` (number format, blanks) and the row order | Little: the values do not change |
| | | the refusal query, `.lnk_rollup_check_sql()` | No: it decides whether a table is written, not what it holds |
| The entry's `sources` | key and md5 of every part in the manifest | the building database's Freshwater Atlas lines and lake, reservoir and wetland polygons, which decide `waterbody` and so which km are `lake_connection` | Yes, finding 2 |
| | | the runs' `config_hash` and the rules files behind `barrier_scenario`. Probe: a run's `config_hash` changed with the parts unchanged gives 0 stale lines | No: only an export changes them, and every export drops the table |

## Findings

- **[severity: fragile]** `data-raw/habitat_publish.R:470-473` and `RUNBOOK.md:1958`: `--rollup` turns a misspelled `--configs` from an error into a success that exports nothing, and the RUNBOOK's "stops on any flag it would ignore" is false. Roll-up-only mode is chosen when `--configs=` is absent, and the check knows five flag names only (`tiles`, `tiles-diff`, `wsgs`, `species`, `replace`). Probe, on a scratch root built with the test helper and real atlas lines:
  - `--rollup --config=default:fresh_default --tile --wsg=BULK` exits 0. It prints "BUILD the roll-up table of …" and "holds 1 parts … all verify". Nothing was exported and no flag was named.
  - The same `--config=` typo without `--rollup` exits 1 with "--configs=<config>:<schema>[,...] is required".
  - Control: `--rollup --tiles` is refused, as documented.

  An operator who meant to export and then roll up gets a green run over the old parts, and a PUBLISH after it has nothing to object to. Refusing every flag but `--root`, `--rollup` and `--report` in this mode makes the sentence true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/lnk_scenario_rollup.R:66-84` with `:374-376`, `RUNBOOK.md:1954-1955`, `data-raw/habitat_publish.R:278`: a database whose lake, reservoir or wetland polygons are empty or partly loaded gives a wrong table with no refusal, and nothing records it. The line lookup reaches the polygons by outer join, so a line with no polygon match is classed `stream`. The refusals cover a missing line and a different `edge_type`, not a missing polygon. Probe: the helper's root built twice, the second time with the line lookup mocked to return `stream` for every line, as unmatched polygons would.
  - Both builds succeed, with the same `sources` and the same fingerprint but different md5s.
  - The second has no `lake_connection` rows, so connector km count in what the documents call `rearing_km`.
  - `.lnk_manifest_rollup_stale()` and `.lnk_manifest_rollup_contract_stale()` both return nothing, so PUBLISH would take it.

  The entry's `build` records link's version, sha, dirty flag and contract, and nothing about the atlas. So "one root gives the same bytes" and "the same bytes from the same parts" hold only for one state of the database, and the function does write a table it cannot explain. This was shown with a mock, not a partly loaded database. The local database classes lines sensibly (see Checked).
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `CLAUDE.md:22`: the status says the table is "Published there", at the trial prefix, and nothing at this commit supports it. In `planning/active/task_plan.md:59-65` every build, check, publish and read-back box is unticked. The local copy of the trial root has a manifest with no `rollup` entry (read with `lnk_catalog()`). The evidence directory the status cites holds only `check.R`, with no output of a run. The bucket was not looked at, because this review makes no `aws` calls. If the publish happens before the merge, the sentence becomes true. If it does not, the file tells the next session that the work is done.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `R/lnk_scenario_rollup.R:47-58` and `RUNBOOK.md:1928-1930`: the fingerprint is documented as "what a roll-up key's contents are defined by", and a change to what the key holds is said to need a new version, but one of the table's columns is outside it. Probe: with `.lnk_rollup_scenario()` mocked to return another string, the fingerprint is unchanged, and the build succeeds and writes that string in every row's `barrier_scenario`. So a later edit to how the ids are chosen, sorted or joined, or to the built-in id, refills `rollup/v1/` with other values, and neither the build's nor PUBLISH's contract check objects.
  - **Rule:** code-check.md "A proxy is not the property"

## Checked, no finding

- `test-lnk_scenario_rollup.R` (111 expectations), `test-lnk_catalog.R` (30) and `test-lnk_publish.R` (187) pass in a detached worktree with no skip.
- The trial claim's numbers hold. A table built from the trial root into a scratch folder has 1,078 rows, and `check.R` passes on it: 2,373 comparisons, 0 differ, largest difference 2.7 mm. All seven of its hand-edited copies fail as it says.
- On five persist schemas and six groups, habitat with `access` 0 always has an empty token, and no other code outside 0, 1 and 2 occurs.
- The water classes of the 1050, 1150, 1200 and 1450 lines of three groups in the local atlas are plausible: 1450 is lake or stream, 1050 and 1150 are wetland.
- Private text in the added lines: searched for home paths, IP addresses, email addresses, access keys, tokens and passwords. The only hits are the local development database's default login, at three places (`R/lnk_scenario_rollup.R` and its man page's example, and `check.R`), a pattern the package's other examples already carry.
