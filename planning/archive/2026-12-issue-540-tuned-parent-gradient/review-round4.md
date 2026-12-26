# Code-check round 4 (#540): changes since ec033c70

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: all of `## Mechanisms`, prose of every H3, table rows skipped. The H3s under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" (25) were read as index lines only.
- `code-check-shell.md` (77 headings), read: "Reading a file line-by-line drops the last line without a trailing newline", "Two bash 3.2 traps under `set -u`", "Paths", "On this Mac `stat` and `date` are GNU, so the same flag letter means something else", "`gh` CLI", "`wait` with no argument waits for every background job in the shell", "`if ! cmd; then rc=$?` captures the negation, not the command", "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count", "psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0", "`grep -c` prints the count AND exits 1 when it is zero", "A failed `cd` lets every later command run in the directory you were already in", "`for x in $(cmd | grep … || true)` hides a failing `cmd`". The start of "A Python CLI redirected to a log…" too. The other 62 not read, "`a && b || c`…", "`aws s3` progress lines…" and "`pipefail` fails `cmd | head -N | grep -q`…" among them (my print stopped before them).
- `code-check-r.md` (138 headings), read: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "`$` on a list partial-matches…", "A database driver's value is not a base R type…", "A value compared as `::text` in SQL…", "`nzchar(NA)` is TRUE…", "`identical()` on two reader results…", "`sort()` and `order()` collate by `LC_COLLATE`…", "`vapply(..., USE.NAMES = FALSE)`…", "`match()` treats NA as a matchable VALUE…", "`[[` on a named ATOMIC vector…", "`data.frame()` recycles a scalar…", "`tempfile()` lives in the session tempdir…", "Postgres row order is never fixed…", "An `information_schema` lookup…", "Rscript reads a script as it runs…", and the start of "A range total taken as the difference…". The other 121 not read.
- `code-check-spatial.md` (103 headings): read "FWA `upstream_route_measure` misses the next segment's start" and "`arrow::write_parquet()` of a geoarrow table is not GeoParquet"; 101 not read.

Index, diff and changed files read from file.

## Claims checked

Recomputed from the committed CSV/TSV unless the row says otherwise. "root" is the published local root, which the readback found byte-equal to the bucket's manifest; "DB" is a read-only query.

### Evidence README

| claim | source | verdict |
|---|---|---|
| all builds at `ec033c70`, clean, fresh 0.62.0, one host | `builds.csv`, `recomputes.csv` | true for all 12 builds and 8 recomputes. The seed's statistics and `random_page_cost` came from a wrapper outside the repo, because `ec033c70`'s `run.sh` has neither; HEAD's `step_seed` holds the same settings but has not been run as written |
| minutes 36 / 255 / under 1 / 7 / 38 | `steps.tsv` | true |
| run_uids; 49 groups = the four + those below + the line rule's | driver logs | true: 11 in the closure, 38 added |
| 27 seeded | `run.sh`, DB `log_downstream_load` | true: 27 |
| 21 overridden, all line-rule groups; the four overridden in the minimal run | `verify/` | true: none of the 21 is in the closure of 11 |
| the four pass their downstream check in both schemas | `recomputes.csv` | true |
| 12 builds, 8 recomputes; segment counts | `builds.csv`, `recomputes.csv`, `segments.csv` | true: 42,534; 28,868; 46,777; 81,010 |
| gradient changed on 11,646 of 64,510 km, equal to the parent's on every segment | `gradient.csv` | true: 11,645.7 of 64,510.1; 0 mismatches |
| access 0 differences, every column | `access.csv` | true |
| 3,159 / 585 / 0 | `habitat_classes.csv` | true; sums to `habitat.csv`'s 3,744 |
| habitat table, 10 species, 36 km values and 18 changes | `habitat.csv` | true, every cell |
| "for all but three" spawning under 0.3 % | same | true pooled: GR, KO, SK are the three; BT is −0.29 |
| "rearing rises for most species" | same | true pooled: 7 of 8, KO unchanged |
| **"by 2.7 % at most (coho)"** | same | true only of the four groups summed: finding 5 |
| GR in PINE only | `habitat.csv`, manifest | true |
| near-river 175.0 / 105.8 / 91.3 / 35.9 let in; 1.1 dropped; the q and distance values | `near_river.csv` | true: 174.965, 105.816, 91.337, 35.939; 1.072 |
| #462's one pair gave 0 km | `research/minimal_network.md` | true |
| **"each species' parts equal the database both ways"** | `check_export.R` | overclaims: finding 2 |
| dependency map holds the live one's pairs | `check_export.R`, manifests | true: 2,211 rows, 246 groups |
| every entry of `default` has its content unchanged | seeded against published manifest | true: 622 of 622 part entries by md5, all 2,273 files |
| fails on four altered manifests | none | not checkable: no committed file says which four or shows the refusals |
| 2,974 entries hold their md5 | `publish/readback.log` | true: 161 + 490 + 2,322 + 1 |
| `default`'s 140 segment parts put again, version ids moved | manifests | true: 140, none kept its id |
| BBAR 31 min; ZYMO at a 10 min bound; 23,859 segments read as 1 | findings.md; DB | 23,859 true (DB). `steps.tsv` holds only the second stall; the first is the gap 00:19:53 to 00:51:48 |
| **"bring every group to about 2 s"** | findings.md | wrong unit: finding 4 |
| what `check_export.R` first refused (three things) | local build log | true |
| Limits: four groups' barriers only; `acc-v10` against `acc-v11` | root | true: 8 per-group parts |

### CLAUDE.md, NEWS.md, RUNBOOK.md, research

| claim | verdict |
|---|---|
| tokens `cut-full-top-5 acc-v11 grad-parent-2 q-wet-fill`; run id; address | true |
| no other bundle's tokens or `config_hash` move, no vocabulary row | true: the only change under `inst/` is the new bundle |
| CLAUDE, NEWS, RUNBOOK: rearing "rises by up to 2.7 % (CO)" | finding 5 |
| 175 / 106 / 91 / 36 km in CLAUDE, NEWS, RUNBOOK, research | true |
| RUNBOOK: four pairs, on more lines; a build persists only its own pairs and drops `mad_m3s` | true |
| research: CO 2.7, SK 2.2, GR 1.8, CH 1.4, ST 1.2, BT and RB 0.2, KO 0; GR −1.0, SK +1.5, KO 41 to 45 km | true, pooled ("over the four" is not said there either) |
| CLAUDE: "2 s a group, against over 31 min" | finding 4 |
| CLAUDE: an export clears `version_id` on "every manifest entry" | finding 6 |
| CLAUDE: PUBLISH re-uploads every config's segment parts | true: 161 of 161 |
| CLAUDE: live root exported 2026-12-25 by 0.115.3, 241 groups, `acc-v10` | true |
| CLAUDE: the 2026-11-14 export is "the one before it" | false: finding 3 |
| CLAUDE: a column change stops the scheduled publish of `default` | true: `.lnk_manifest_previous()` stops when kept parts have other columns |
| CLAUDE: `default` does not fill | true |

### What an export writes against what `check_export.R` compares

| written | compared? |
|---|---|
| other configs' `parts`, `group_parts`, `configs` | yes, whole entry less `version_id` |
| `files` | md5 of each seeded key |
| `dependencies` | groups, row count, pairs |
| `tiles`, `tiles_diff`, `rollup` | yes, whole (all empty here) |
| `datasets` (the column contract) | no. The published manifest cites crate v0.26.0 where the live one cited v0.27.0, for `default`'s parts too. Harmless: the contract file is byte-identical at both tags |
| new config: groups, tokens, species | yes |
| new config: 21 segment parts, 28 columns | 12 columns yes, 16 no |
| new config: 8 `barriers` / `barrier_overrides` parts | no |

### The two shell steps

- `step_seed`: under bash 5 a failing `ANALYZE` inside the `while read` loop ends the step (a stub of the loop in `( set -e; … )` gave rc 1 and never reached the next line). `psql -c` does not read stdin, so it cannot eat the list. `PGOPTIONS` reaches only `Rscript`.
- `publish.sh` build: both `psql` ends are covered by `pipefail`; the settings match the seed's. `readback`: the first `cmp … && echo` does not stop on a difference, but the loop below compares the same file again and does.
- One real defect, finding 1.

## Findings

The mechanism behind findings 2 to 6 is one: a sentence compresses a measurement and drops the population it was taken over (which columns, which query, pooled or per group, which entries, which exports). I walked every number and quantifier above for it; these are all the places it reaches.

- **[severity: fragile]** data-raw/logs/tuned_parent_540/publish.sh:25-38 and 45-46: a failed rebuild leaves the last build's `pass` in place, and `publish` accepts it. Only `check_export.R` removes `export_verdict.txt`, after `load_all()`. So when `seed` replaces the root, or `build` stops in `ANALYZE`, in the export, or in `check`'s own `aws s3 cp`, the old verdict stands and vouches for a root it never read. Shown with stubbed `aws`, `psql` and `Rscript`: old verdict `pass`, `build` exits 1, `publish` then runs PUBLISH and exits 0. PUBLISH's own checks hold the root to its manifest, not to the database. The publish of 2026-12-26 was not affected (its check ran on the root that went up). Remedy: `rm -f "$LNK540_OUT/export_verdict.txt"` first in `seed` and `build`, or write the root manifest's md5 into the verdict and compare it in `publish`. Not inside an earlier fix.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: bug]** data-raw/logs/tuned_parent_540/README.md:67 (also planning/active/task_plan.md, "the parts load back equal to the database", and check_export.R:2-3): "each species' parts equal the database both ways" is wider than the check. It compares 12 of the 28 exported columns. Left out are 16: `linear_feature_id`, `stream_order`, `edge_type`, `channel_width` and its source, `mad_m3s` and its source, `has_barriers_dnstr`, `mapping_code_barrier` and the seven ratios. `mad_m3s` is the column the slow discharge join produces, the one the `random_page_cost` change touches. The eight barrier parts are not compared either. I checked the rest read-only: the first five, `has_barriers_dnstr` and `mapping_code_barrier` equal the database on every row of all 21 parts, `mad_m3s` equals the kept minimal build's by `linear_feature_id` on every row, and the barrier parts match on row count and on sums of line and measure. I did not check `mad_m3s_source` or the ratios. So the data is right and the sentence is not. Name the columns compared, or add the others to `db` and `ex`. The gap was there in the first version (56c121c8), so the rewrite of `check_export.R` did not cause it, and did not close it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** CLAUDE.md:30: "the statements below that name a 2026-11-14 export describe the one before it" is false. A scheduled export of all 241 groups went up on 2026-12-09, between the two: the live manifest lists 723 provenance files for runs of 2026-12-09, as it does for 2026-11-14 and 2026-12-25, with bucket dates of 2026-12-09 19:46 to 19:49 UTC. A reader would take the 2026-11-14 facts (no `access`, no version ids) as true of the root this export replaced. Say "describe an earlier one".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** CLAUDE.md:28 ("2 s a group, against over 31 min"), data-raw/logs/tuned_parent_540/README.md:71 ("bring every group to about 2 s") and run.sh:82-83 ("All 27 groups then read in about 2 s each"): the 2 s is one query, and the export runs one per species per group. The 27 groups hold 165 such queries (3 to 9 a group, from the build log), which at 2 s is most of the seed step's 7 minutes, about 15 s a group. The 31 min was also one query (BBAR, BT; planning/active/findings.md). Someone setting a bound or judging a stall from this is off by 3 to 9 times. Write "2 s a query (one per species per group)". This sits inside the author's fix for the query plan; the fix itself is right.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** CLAUDE.md:22, NEWS.md:4, RUNBOOK.md:1358 and data-raw/logs/tuned_parent_540/README.md:5: rearing "rises by up to 2.7 %" / "by 2.7 % at most (coho)", beside a list of four groups and no word that they are summed. By group the rise goes higher: sockeye in BULK +17.5 % (40.2 to 47.2 km) and coho in BULK +4.0 % (1,785.9 to 1,857.3 km). The README's spawning sentence has the same gap: "under 0.3 % for all but three" is pooled, where BT is −0.58 % in MORR and −0.33 % in PINE, and ST −0.67 % in SETN. A reviewer looking at one group's map would find the statement false. Add "over the four groups together", as NEWS line 5 and RUNBOOK's sentence on `default_parent` already do; research/minimal_network.md:106 needs it too.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:29 and data-raw/logs/tuned_parent_540/check_export.R:8-9: "clears `version_id` on every manifest entry" is not true of tiles. `.lnk_manifest_previous_tiles()` and its change-tiles sibling carry the whole entry of a config the export does not name, version id included; only segment parts, per-group parts and the dependency map are rebuilt without it. Nothing went wrong here, because the live root holds no tiles, and `check_export.R` compares tiles whole, which is right for what the code does. The comment would lead the next reader to strip the id there or expect it gone. Say "on every part and the dependency map". This sits inside the author's second correction (`version_id`).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
