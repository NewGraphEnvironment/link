# Code-check round 1 of #730

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped; paragraphs read to their first 600 characters), and "Do not edit files a long test run is reading", "Documentation Staleness", "Secrets in Committed Files", "Firewall Defaults", "Credentials". 18 other headings not read.
- `code-check-r.md`: 20 headings read: `on.exit()` at top level, `data-raw/` loads the source tree, pak Behavior, Reproducibility, A database driver's value, A value compared as `::text`, `identical()` on two reader results, Two repos pinning the same remote, Postgres row order, `information_schema` lookup, Rscript reads a script as it runs, `system2(stdout = TRUE)`, `clusterApply()` returns `NULL`, `read.delim()` quotes, `load_all()` refuses below the floor, `nzchar(NA)`, `paste()` with zero length, `sort()` and `order()` collate, `match()` and NA, R processes side by side. Long lines were read to 420 characters, and the last two may have been cut. About 100 not read.
- `code-check-shell.md`: "git diff a..b", "Two bash 3.2 traps", "Quoting", "Paths", "Parallel writers", "BSD vs GNU sed/grep" (long lines to 420 characters), and "`wait` with no argument", "`if ! cmd; then rc=$?`", "A failed `cd`", "`a && b || c`", "`pipefail` fails", "A value validated with one numeric grammar" (to 900). The other 60 or so not read.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start" and "Canonicalize geometry before hashing it" read, the second to its first 40 lines. The rest not read.

index, diff and changed files read from file (the build logs in the diff were skimmed: one tail, and a search of all 14 for errors, warnings and the `done` line).

## What each token stands for, against what link persists

| persisted | covered by | what the token reads |
|---|---|---|
| `streams`, `streams_habitat_<sp>`, `streams_access`, `streams_mapping_code`, `barriers`, `barrier_overrides`, `barrier_override_evidence`, `pscis`, `streams_near_river` | `compare.csv` | row count, column count, md5 over the sorted row md5s, columns in name order. Column names and types are not in the token |
| `log` | `log_compare.csv` | newest finished row, 31 of its 45 columns; the 14 left out name the run, the moment, the code or the schema. Failed rows are not read |
| `log_input` | `inputs.csv` | 8 of its 18 columns (identity and source). `row_count`, `size_bytes` and the load stamps are not read |
| `log_dimensions`, `log_parameters_fresh`, `log_parameters_habitat_thresholds`, `log_parameters_barrier_lifts`, `log_parameters_barrier_rules` | **nothing** (`config_hash` stands in for them) | `digest.R` drops every table named `log_*` |
| `log_recompute` | **nothing** | empty in all 14 schemas, as no recompute ran |
| `streams_habitat_long_vw` | **nothing** | a view; `digest.R` reads base tables only |
| column names, types, order, and indexes | **nothing** | |

I read each uncovered item in all 14 schemas. The five config tables, the view, the column names, types and positions, and the index definitions are equal in all seven pairs. `row_count`, `size_bytes` and the load stamps of `log_input` are equal in all seven pairs, taking the finished run's rows where one arm also holds a failed attempt's (ADMS and BABL `default`). **So the gaps hide no difference that I found.**

## Findings

- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:28 — "The fresh files it calls are the same at both tags" is false of the recompute. It calls `frs_network_features()`, which calls `.frs_db_execute()` and `.frs_validate_identifier()` in fresh's `R/utils.R`, and that file has 591 changed lines between the tags. The conclusion holds by function: I walked the call graph from `frs_network_features()`, `frs_db_conn()`, `frs_wsg_drainage()` and `frs_wsg_outlets()`, and all 15 functions reached are the same at both tags. It matters because this sentence is the only evidence for the one step no build ran. Say "the fresh functions it calls".
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** NEWS.md:3 and data-raw/logs/fresh_pin_730/digest.R:17 — NEWS says the builds "are identical in every persisted table". `digest.R` leaves out every `log_*` table, five of which hold the bundle's parameters, and `log` itself differs by its stamps. The README does not say what was left out. The five are equal (above), so either compare them or word the claim as every table but the run logs.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:11 — "217 columns of the run log" is not a count of columns. `log_compare.csv` holds 31 distinct columns for each of seven pairs, which makes 217 comparisons; the log has 45 columns. `planning/active/progress.md` ("217 log columns") and `compare.R`'s closing message carry the same wording.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:23 and compare.R:194, 207 — `exercised.csv` is said to count "what each changed path did", and two of its paths are not counted that way. The known-spawning rows count segments that lie in a known range and are not modelled as spawning, which is what the trigger is given: the counts (13, 127, 68) would be the same if the trigger did nothing. The filled-discharge row is 1 because the log's flag is TRUE, not a count of lines filled. The digests still compare both paths' output. Only the claim that these two were seen to act is unsupported.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/run.sh:82 — the README (line 37) says `run.sh` "now keeps" a failed attempt's stall samples. It does so only if the retry succeeds. A retry that also fails moves its log to the same `_failed.log`, over the first one, so the samples are lost again in the case where they matter most. Name the file by attempt.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found true

- **Pins:** the four commits in the README match their tags, and the two build libraries hold only fresh and crate at those commits. `ef562092` changes `DESCRIPTION` alone. crate's `R/` is the same at both tags; one schema is added and one reworded.
- **Counts:** 130 digests, 100 with rows, none FALSE; 564 cases (141 bundle and species pairs by four); 13 groups per config in `pick.csv`; every minute and load figure against `status.tsv`.
- **The stalls:** the committed files do not show which statement was cancelled. The database server's log does: six statement timeouts at the six failed builds' end times, each on `frs_near_river_walk`.
- **`reach.md`:** re-run at both tags, the same 20 files.
- **RUNBOOK's account of 0.64.0, 0.66.0, 0.67.0 and 0.68.0** agrees with fresh's diff and NEWS, with one looseness: fresh's NEWS bounds the links that stop to v0.56.0 to v0.115.0, where RUNBOOK says any link older than 0.115.1.
- **Known habitat overlay acted:** ADMS, BABL and BULK hold spawning segments steeper than 6 % inside known ranges. None of ADMS's 26 near-river chinook segments lies in a known chinook rearing range.
- **Private text:** searched the added lines for home paths, host names, network addresses and private repository names; none found. The only password is the local container's published default.

## Not findings, but due before the merge

- README.md says the scratch schemas "were dropped after the comparison". All 14 are still there, and the plan's box for it is open.
- `origin/main` has moved past 7075cdba to a release, v0.129.2, so NEWS.md's development heading has to end up above it.
