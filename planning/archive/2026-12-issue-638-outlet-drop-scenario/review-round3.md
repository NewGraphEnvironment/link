# Review round 3: branch diff against origin/main at 97cf037c

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: by heading, 9 sections opened, the long ones cut at about 2,500 characters; the rest not read: "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "A database driver's value is not a base R type — and it fails twice"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`"; "`read.delim()` quotes by default, so a `"` in a field silently swallows rows".
- `code-check-shell.md`: no section read beyond the index. The diff holds no shell code.
- `code-check-spatial.md`: by heading, "A name is not a key: `GNIS_NAME` matches features all over BC" and part of "FWA `upstream_route_measure` misses the next segment's start"; the rest not read.
- `code-check.md`: the prose of the headings under "## Mechanisms" (table rows and evidence skipped), "A link to a repo-hosted artifact must be *tracked*, not merely present" and "An assertion that matches an interpolated value cannot see the claim around it". The rest not read.

index, diff and changed files read from file

The index was opened but seen mostly through the headings of the full texts. The diff was read in parts; `measure.R`, `check_tiles.R`, the README and the planning files were read in the worktree.

## What each token stands for

| token | computed from | what the guarded code also reads, not covered | can it fail today? |
|---|---|---|---|
| tiles fingerprint (v2 pinned) | contract YAML bytes, feature SQL for a fixed table and two species, tippecanoe arguments | how the export derives each column (`split_part` on the mapping code), the bundle's token rules, `.lnk_tiles_barrier_check()`, tippecanoe's version | no: no wrong file found. A changed token meaning would keep the same key and fingerprint |
| manifest md5s (parts, group parts, tiles) | each file's bytes | whether the rows were right when exported | yes, finding 3: a stale code is hashed faithfully |
| `log.streams_md5` | the persisted `streams` only | `streams_access`, `streams_habitat_<sp>` and, new here, `streams_mapping_code` | same gap as finding 3 |
| the four output tokens | cuts, access, gradient, discharge | the crossing-barrier rules. `default_tuned` and `default_tuned_xing` share all four, and the export now carries a column in which they differ | no failure found in link: exports and manifests key on `config` and `config_hash`. Disclosed in the bundle's README. A reader that files builds by the four tokens alone would merge the two |
| `config_hash` | the bundle's files, `config.yaml`'s description included | nothing found | finding 4: a wording edit moved it after the proof |

## The mechanism behind the earlier findings

A narrower set stands for the wider one a sentence names, and the check is written over the same narrow set, so the two agree. Earlier: two groups for 13, `log` for `log_recompute`, a present column for every column. Places it reaches now:

| sentence | the set it names | the set that was read | |
|---|---|---|---|
| README, "rearing km ... all km" | link's rearing km | the `rearing` flag, lake connection lines in | finding 1 |
| research, "134 of the 226 ... a PSCIS crossing's exact measure" | every PSCIS crossing | PSCIS crossings that are barriers | finding 2 |
| export docs, "NULL where the build wrote no codes" | this build's codes | whatever rows the table holds | finding 3 |
| README, `rule_proof/` | a result | a script and two unrelated tables | finding 4 |
| README, barriers "over the 13 groups" | both bundles | eight groups seeded from `default` | holds: the README says "hold" and names the seeding |
| README, "what is equal" | 13 groups | five, and 13 for barriers and lifts | holds: stated |

## Findings

- **[severity: bug]** data-raw/logs/crossing_rule_630/README.md, the table "Spawning and rearing km whose named barrier is an assessed crossing" (from measure.R:285-296, `tokens_km.csv`) — **1. The rearing km include lake connection lines, which link's rearing km leave out.** Since #319 `rearing_km` excludes FWA connection lines (edge 1450 in a lake or reservoir) and reports them apart; `research/habitat_rearing_km.md` calls this "one meaning". `measure.R` sums the `rearing` flag and neither it nor the README says so. Measured on `zz638_default_tuned`, BULK and MORR, with link's own predicate (`.lnk_sql_lake_connection()`):

  | species | README all km | connection lines | link's rearing km | README `ASSESSED` | without connection lines |
  |---|---:|---:|---:|---:|---:|
  | BT | 2,729.7 | 423.5 | 2,306.2 | 143.3 → 89.1 | 126.2 → 81.1 |
  | CH | 2,517.0 | 360.6 | 2,156.4 | 104.0 → 41.5 | 93.6 → 38.9 |
  | CO | 3,305.7 | 404.3 | 2,901.4 | 235.1 → 122.0 | 223.6 → 118.9 |
  | KO | 64.6 | 37.8 | 26.8 | 7.0 → 7.0 | 4.4 → 4.4 |
  | RB | 5,300.2 | 439.3 | 4,860.9 | 819.2 → 361.5 | 790.0 → 352.2 |
  | SK | 471.4 | 334.4 | 137.0 | 18.5 → 0.0 | 12.7 → 0.0 |
  | ST | 2,558.3 | 377.7 | 2,180.6 | 114.6 → 46.6 | 101.0 → 46.6 |

  A reader comparing this table with `lnk_rollup_wsg()`, or with #631's table (decision 9 puts connection lines in their own rows), finds sockeye 3.4 times too high. Split the lines out, or say the column is the flag's total. The finding in `research/barrier_rules.md` quotes accessible km only and is not affected.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** research/barrier_rules.md, the paragraph after the three bullets of "Outlet drop alone, at 0.5 m" (the same sentence in planning/active/findings.md) — **2. "134 of the 226 ... sit at a PSCIS crossing's exact measure" counts only PSCIS crossings that are barriers.** On that build, joining user-definite barriers to persisted `barriers` with source PSCIS gives exactly 134 of 226, and that table holds no passable or unknown crossing. The build has no `pscis` table, so it cannot answer for every crossing. The 13 groups built here can: of their 87 user-definite barriers, 57 sit at a PSCIS barrier (57 on the province build too) and 84 at a placed PSCIS crossing. The 27 others are 24 crossings with result `UNKNOWN` and 3 `PASSABLE`. So the province figure is at least 161 if the rest is right, and 134 is an undercount as worded. Write "at the exact measure of a PSCIS crossing counted as a barrier", or give 84 of 87 for the 13 groups.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** R/lnk_scenario_export.R:148-150 and :183-186 (the same claim in NEWS.md and RUNBOOK.md §6d) — **3. A build that wrote no mapping codes does not always export NULL; it can export an earlier build's.** `lnk_pipeline_run()` defaults to `mapping_code = FALSE`. That path replaces the group's `streams` and `streams_access`, but nothing deletes its `streams_mapping_code` rows: `lnk_persist_write()` touches that table only when the working schema holds one, and `.lnk_mapping_code_persist()` runs only when the flag is TRUE. The export then joins the old rows on `id_segment`, which a re-model can renumber, so a segment can carry another segment's token. `.lnk_tiles_barrier_check()` refuses only an accessible segment with no token, so a wrong one passes. The log row records `arg_mapping_code`, and the export does not read it. From reading; not reproduced, as the database was read only. The trial is not affected: `wsg_run_one.R` always passes TRUE, and each schema was built once and recomputed.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** data-raw/logs/crossing_rule_630/README.md:3 and :95, with rule_proof/ — **4. The rule proof's evidence is not in the directory, and the scenario's row there is for another version of the bundle.**
  - The README says `rule_proof/` holds "the rules on real BULK and MORR crossings". It holds `rule_proof.R` and two tables of tokens and hashes. The script's output, behind progress.md's "equal under main's code and this branch's ... 14,366 rows", is not committed.
  - `bundles_main.csv` and `bundles_branch.csv` are not written by `rule_proof.R`, which writes crossings and rule ids, and no committed script is named for them.
  - `bundles_branch.csv` gives `default_tuned_xing` the hash `c3fcb100…`. Every build's log row, the published manifest and the branch today give `55b69d4b…`. The description in `config.yaml` was reworded after the table was written. The other nine rows agree between the two files, and `default` and `default_tuned` still compute to their listed hashes, so "no other bundle moves" stands for those two as checked.

  Commit the output or a count of it, name what wrote the bundle tables, and regenerate the branch one.
  - **Rule:** code-check.md "Written data outlives the fix"

None of the four falls on text or guards that rounds 1 and 2 changed.

## Checked and sound

- Recomputed from the CSVs: 870 leaving (791 and 79), 726 `BARRIER` and 144 `POTENTIAL`, 375 with a drop of 0, 1,158 leaving and 1 joining over 13 groups, every accessible-km cell, every moved-segment count and share, every spawning and rearing cell as the sum it is, and the 55 %.
- Every segment whose token moves read `ASSESSED` before.
- Segments with a human-made barrier below, from the database: 22,066 → 18,880 and 5,482 → 4,926.
- The three schemas' logs: 13, 5 and 13 groups, all finished and clean at `62271aba`; every group recomputed. Their logged inputs agree per table; only the stream network differs, and that is one object per group.
- Between `62271aba` and `6921a152` no file a build reads changed.
- The published root's 27 parts, 12 group parts and 3 tiles files match the manifest's md5s, and `report/parts.csv` and the tiles version ids match it.
- The cell count per file (584,882) follows from seven species in both groups and two in BULK only. I did not re-run `check_tiles.R` or `measure.R`, and did not read the bucket.
- The run minutes match the phase files.
- No address, home path or private repository name found in the new evidence, bundle or planning files by search.
