# Review round 2: branch diff against origin/main at e8094b8b

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: by heading, 20 read and the rest not: "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "A database driver's value is not a base R type — and it fails twice"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "An `information_schema` lookup by the literal table name misses what Postgres resolves"; "`data.frame()` recycles a scalar against a zero-length column"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "Read-back shape must match write-back shape"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "A `skip_if_not()` skips only its own `test_that()` block"; "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`". Evidence blocks skipped.
- `code-check-shell.md`: 1 heading read ("Paths"), the rest not. The diff holds no shell code.
- `code-check-spatial.md`: 3 headings read, the rest not: "tippecanoe stamps its command line into the file and tiles past an input it cannot open"; "FWA `upstream_route_measure` misses the next segment's start"; "A name is not a key: `GNIS_NAME` matches features all over BC".
- `code-check.md`: the prose of all 14 headings under "## Mechanisms" (table rows and evidence skipped), and "Documentation Staleness"; "An assertion that matches an interpolated value cannot see the claim around it"; "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; "A link to a repo-hosted artifact must be *tracked*, not merely present"; "Process Visibility"; "Credentials". The rest not.

index, diff and changed files read from file

The diff was read whole, and `measure.R`, `check_tiles.R`, the barrier-rule code and the publish path in the worktree; the other changed files through the diff.

## How measure.R was tried

A scratch schema stood in for the scenario: views on #593's `default_tuned` build, its own `log` with all 13 groups, and its own `barriers`, in which the PSCIS rows of the five modelled groups were set by the rule (worked out in SQL from the drop, the status and the correction).

| stand-in | right or wrong | measure.R |
|---|---|---|
| A: the five groups' barriers right; no mark and no token moved; the eight line-rule groups still on the status rule | wrong twice | **exit 0, "OK"** (findings 1 and 2) |
| A without PSCIS 3231, which joins in LSKE | wrong | exit 1, the expected set |
| A with 3067 added (0.5 m, corrected to passable) | wrong | exit 1, the expected set |
| A with one MORR barrier of 0.5 m or more removed | wrong | exit 1, the expected set |

So round 1's finding 2 is fixed for the five groups: the expected set is independent of the build and catches a crossing in each direction. `default_tuned`'s own 1,322 barriers equal their expected set with 0 differences.

## Findings

- **[severity: fragile]** data-raw/logs/crossing_rule_630/measure.R:115-136 and :240 — **1. The script passes when the scenario's marks and tokens never followed its barriers, so it can report that the rule changes nothing.** The marks and the mapping code's second token are the result being measured, and `compare()` only records them. Nothing ties them to the barrier set. In stand-in A, 1,000 barriers had left and 1 joined, every mark and second token was still `default_tuned`'s (0 rows differ each way), `tokens_km.csv` gave both configs the same km, and the script printed "OK" and exited 0. A real run gets there if the scenario's recompute is missed or stale. The log check does not cover that: it reads `<schema>.log` only, while `streams_access` and `streams_mapping_code` are last written by the recompute, whose commit, dirty flag and finish are in `log_recompute`. The header's "built clean at one commit" is therefore untrue of the two tables the result comes from. Related, from reading: line 240 looks for a token on a blocked segment in `default_tuned` only (`d$token`, never `d$token.s`), so one in the scenario passes the check whose message names it. Round 1 changed the log check (its finding 3) and left this part. Enough to close it: require `log_recompute`'s newest row per modelled group to be finished, clean and at the same commit, and fail when PSCIS barriers differ and no second token does, or check `has_barriers_pscis_dnstr` against the persisted barriers.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** data-raw/logs/crossing_rule_630/measure.R:9-10, :21-22 and :159-195 — **2. The expected barrier set covers five of the 13 groups, and the header says it covers the build.** `x` and `pb()` both filter on `wm`, the groups both schemas modelled. The scenario models the other eight itself, under its own rules, and `pscis` holds their placements there, so the same check could be made. In stand-in A those eight groups kept all 201 of their status-rule PSCIS barriers, of which 158 have a measured drop under 0.5 m, no correction and a status of `ASSESSED` or `DESIGN` (ZYMO 110, NASR 35, MSKE 11, LKEL 1, LNAR 1). The script exited 0, though the header says it exits 1 "when a build's PSCIS barriers are not the expected set". These are the groups added because BULK's and MORR's closure reads their barrier rows. A fix from round 1 (its finding 2), one scope short. Widening it needs the placements from the scenario for both sides, since `default_tuned` holds no `pscis` rows for seeded groups; otherwise the header should name the five.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/crossing_rule_630/measure.R:11-12 and :196-201 — **3. `crossings.csv` leaves out a crossing that joins, below BULK and MORR.** The header says "PSCIS crossings that leave or join the barrier set, one row each", and the file holds BULK and MORR only. PSCIS 3231 in LSKE (drop 0.6 m, result `UNKNOWN`, `ASSESSED`, no correction) is passable under `default_tuned` and a barrier under the scenario. It joined in stand-in A and is in neither `crossings.csv` nor the printed table, which shows only crossings leaving. LSKE lies downstream of both groups, so a crossing there is the kind that can move a mark on them, and a reader who sees a token move towards a barrier would find no cause in the file. Not a wrong count for BULK and MORR: there 870 leave and 0 join, as planned.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and sound

- **Version 1 tiles text** (NEWS, `lnk_tiles_build()` and its Rd, RUNBOOK §6d): agrees with `habitat_publish.R` and `.lnk_manifest_tiles_lost()`. A dropped v1 key is refused without `LNK_PUBLISH_REPLACE=1`, and the stale step then deletes every `tiles/` key the manifest does not name. Read, not run against a bucket.
- **`tiles_habitat_v2.yaml`**: each remaining sentence holds in the builder, and the pinned fingerprint is the computed one.
- **`check_tiles.R`**: the token column's absence now counts every accessible segment. A species in one group only (CM in BULK, not MORR) reads NULL on both sides, since `streams_access` and `streams_mapping_code` hold NULL there. Not run on a tiles file.
- **"Remediated crossings keep their status"** (NEWS, `config.yaml`): all 114 in the province's table are `PASSABLE`, so it agrees with the rule, which leaves a remediated crossing with a drop passable.
- **No false failure from a right scenario** was found: PSCIS 3231's absence was my stand-in's error, and the script was right to refuse it. `barriers` for LSKE and MORR is identical between #593's `default` and `default_tuned` builds, modelled separately, so equality of the other barriers is a fair demand.
- Tests run from a worktree of the branch head, no failures, errors or skips: barrier_rules, tiles_build, scenario_export. The bundle's checksums verify.
- The scratch schema and worktree are removed. Nothing was written to the running build's schemas or worktree.
