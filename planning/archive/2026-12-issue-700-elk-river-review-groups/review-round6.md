# Code-check round 6 (enumeration): what changed between `f314b65f` and `5806a702`

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python; nothing applies).
- `code-check-r.md`: read by heading: "A `data-raw/` script must load the source tree, not the installed package", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words", "A value compared as `::text` in SQL has PostgreSQL's spelling", "Postgres row order is never fixed unless the query fixes it", "A database driver's value is not a base R type", "Base name shadowing in formal args", "Numeric routines that err at their edge, and `round()`". 135 of 142 not read.
- `code-check-shell.md`: none read; the diff changes no shell. 79 of 79 not read.
- `code-check-spatial.md`: read by heading: "FWA `upstream_route_measure` misses the next segment's start", "A point on a polygon edge can test outside on arm64", "FWA main flow is not edge type 1000 alone". 100 of 103 not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (tables skipped), and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". 23 of 39 not read.
- index, diff and changed files read from file

## Enumeration

Set size: **66 members** = 10 ways `rearing` is set (A), 12 questions on the check (B), 30 sentences and rows (C), 8 evidence files (D), 6 kinds of private text (E). **F1** and **F2** mark the members with a finding.

### A. Every way `rearing` is set in this build (10)

Walked in `lnk_pipeline_classify()`, `lnk_pipeline_connect()`, `lnk_habitat_gate()`, `lnk_persist_write()` and fresh 0.62.0, where every function that issues an `UPDATE` was listed.

| # | source | sets TRUE | covered |
|---|---|---|---|
| 1 | rear rule 1: edge types 1000, 1100, 2000, 2300, limited | yes | yes |
| 2 | rear rule 2: river polygons, limited (its width range is dropped under `mad`, so it takes the flow range) | yes | yes |
| 3 | rear rule 3: edge types 1050, 1150, limited | yes | yes |
| 4 | rear rule 4: 1000, 1100 in wetlands of 1 ha or more, no limits | yes | yes |
| 5 | rear rule 5: nine edge types in lakes and reservoirs of 10 ha or more, no limits | yes | yes |
| 6 | a near-river pair | none for WCT: all pair cells are empty | nothing to cover |
| 7 | known habitat (`frs_habitat_overlay()`) | yes, whatever the access | yes |
| 8 | the stream-order exception (`frs_order_child()`) | no: skipped for a `mad` group, and WCT's rules carry none | nothing to cover |
| 9 | connection (`frs_habitat_connect()`: clusters, buckets) | no: it only sets `rearing` FALSE. The one step setting a flag TRUE sets spawning, for species with a waterbody-connected spawning rule | nothing to cover |
| 10 | gate and persist | no: the gate only blanks, the write copies | nothing to cover |

No source is left out. Rules 1 to 5 set the flag only on a segment that is `accessible`, and connection then keeps it only in a cluster that reaches spawning. The check tests neither condition: 2,184 inaccessible segments pass the compiled rules, and a copy with a gain moved to one that touches the new rearing passes both `gained` checks. Not a finding: no rearing segment in ELKR is inaccessible (0 of 8,422), `accessible` is held equal by another check, and no sentence claims more than the rules and known habitat.

### B. The check itself (12)

| # | question | verdict |
|---|---|---|
| 1 | are the new limits what fresh inherits | yes: `frs_habitat_predicates()` on the bundle's own thresholds and rules gives the same SQL, character for character |
| 2 | and the old limits | yes: the same for `default_tuned_parent` |
| 3 | is ELKR on `mad` | yes, by the bundle's method table |
| 4 | are the rules read the built ones | yes: no rule or threshold file of a config, and no file under `R/`, changed since `ca2a9ba1` |
| 5 | the known-habitat match against `contain_round` | equal on all 38,402 segments (266 known by both). The script rounds doubles and leaves the range unrounded; every WCT range is a whole number and no measure rounds differently as `numeric` |
| 6 | known rows: which count as rearing | right: only `1`. The table also holds `-4`, `-1` and empty, which fresh reads as not known too |
| 7 | is the known table empty or filtered wrongly | no: refused when empty; matched by stream line, as the overlay does |
| 8 | can a NULL pass | no: a NULL flow (70 segments), size or waterbody ends FALSE; a segment with no kept row fails its own check |
| 9 | does the check hold for the rearing it does not name | yes: all 8,422 segments of the new build and all 6,149 of the control meet a rule or are known |
| 10 | can it fail on a segment outside the limits | yes, shown on a copy of the script limited to lines rule 1 reads: 1 by neither. The shipped `--alter=gain` does not show it: **F1** |
| 11 | `--alter=edge` | fails with 1 by neither, on a segment inside the limits |
| 12 | `--alter=gain` | fails, on the same segment as `edge`: **F1** |

### C. Sentences and rows changed, and other copies of their facts (30)

| # | where | claim | verdict |
|---|---|---|---|
| 1 | `CLAUDE.md:22` | underpowered, so no other bundle takes it | true |
| 2 | same | withheld because the curve predicts no better than no rule | true, as in both contracts and the README |
| 3 | `RUNBOOK.md:1374` | known habitat too can be a gain outside the limits, on any line type | true: the three gains are on edge type 1410 |
| 4 | README, runs | FRCN, OKAN and SIML read rebuilt barriers and were not recomputed | true, `_outside_readers.tsv` (`refused`, another config and code) |
| 5 | same | their access is from before this run | true: last recomputed 2026-12-25 |
| 6 | README, gains | 99.4 km a rule admitted under the old limits too, or known | true: 98.303 + 1.075 km, 376 and 3 segments |
| 7 | README, proofs | five altered copies each fail | true, all five run again |
| 8 | same | `gain`: moved "to a segment outside the limits" | false: **F1** |
| 9 | same | `edge`: within the limits, "on a line type no rule reads" | false: **F1** |
| 10 | README, first run | six gains, wetlands of 2.3 to 6.4 ha, under the minimum flow | true: 0.0006 to 0.0127 m³/s, 2.32 to 6.42 ha, slopes to 5.6 % |
| 11 | same | the check now tests every rearing rule and the known table | true, A and B1 |
| 12 | same | three gains, 1.07 km, one line, a type no rule reads, known habitat | true: 1,074.9 m of one line, edge type 1410, in no water body |
| 13 | same | joined by the new rule | true: 0 alone |
| 14 | README, tiles | five screens on four keys, each segment equal | true, `tiles/screens.csv` |
| 15 | README, files | `elk.csv` has every species and stage with a key | true: the six rows the Elk models |
| 16 | same | rainbow trout and kokanee are modelled and have none | true: 38,402 rows each in the build |
| 17 | `minimal_network.md:110` | segments and access hold; 11,455; +19.7, +1.1, −5.8 | true, `parent/` |
| 18 | same | 7 segments in a cluster with no changed gradient | true: 5 WCT and 2 bull trout |
| 19 | `tiles_screens.R:3` | five screens on four keys | true |
| 20 | `proof.R` header, `gained` | what stops it | true. It says width is read; the column is there and no compiled rule uses it. Harmless |
| 21 | header, `--alter` | `edge`: within the limits, no rule reads it | no rule admits it; one lists its line type: **F1** |
| 22 | same | `gain`: a segment that fails the tuned rule | true of the rule, but set against `edge` it names the same segment: **F1** |
| 23 | comment, sources | a rule under each pair of limits, or the known table | true, A |
| 24 | comment, `mad` | sized by flow; width read only under `cw` | true |
| 25 | comment, clusters | which gains must share a cluster | true of the SQL |
| 26 | check name, `gained` | a rule admits every gain, or it is known | true, and it is what the SQL tests |
| 27 | copies of the withheld reason | contracts, README, `CLAUDE.md` | agree |
| 28 | same, elsewhere | `planning/active/findings.md:91`, `NEWS.md:4` | the first gives the old cause: **F2** |
| 29 | copies of the check's description | `planning/active/findings.md:53` | describes the check before this rebuild: **F2** |
| 30 | copies of "no tuned limit", "five keys", "one screen per key", the old check name | the tracked files searched | none left outside the review files; the last is in `first_run.csv`, which is that run's record |

### D. Evidence files against the current `proof.R` (8)

| # | file | verdict |
|---|---|---|
| 1 | `review/checks.csv` | byte-equal to a new run |
| 2 | `review/`: `habitat`, `builds`, `ids`, `wct_km`, `wct_gains`, `wct_spawning` | byte-equal; `verdict.csv` differs in its run time only |
| 3 | `altered/gain.csv` | byte-equal to a new run, and to `edge.csv`: **F1** |
| 4 | `altered/edge.csv` | byte-equal to a new run |
| 5 | `altered/elkr.csv` | byte-equal |
| 6 | `altered/pine.csv` | byte-equal |
| 7 | `altered/spawn.csv` | byte-equal |
| 8 | `parent/`: `checks`, `habitat`, `habitat_classes`, `builds` | byte-equal |

### E. Private text in the added lines (6 kinds)

Home or scratch paths, host addresses and names, private repository names and URLs, e-mail addresses, credentials, connection details; planning files included. Nothing found.

## Findings

- **[severity: fragile]** `data-raw/logs/elk_review_700/proof.R:283` (header 50-52; `README.md:53`; `altered/gain.csv`) — F1. `--alter=gain` and `--alter=edge` now alter the same segment, so there are four altered copies and not five, and none shows the gain check refusing a segment outside the limits. `pass_new` reads line types and water bodies since this rebuild, so "the first segment that fails" is a line inside the limits: `id_a` 9, edge type 1300, slope 0, flow 0.40 m³/s. `edge` picks it as well, and `gain.csv` and `edge.csv` are byte-identical. The README's "moved to a segment outside the limits" is therefore false. Its words for `edge`, "on a line type no rule reads", are false too: the lake rule lists 1300, and the line fails because its lake is 0.53 ha, under that rule's 10 ha. The check itself is sound: with the pick limited to lines rule 1 reads (edge types 1000 and 1100 in no water body) whose flow or slope is outside the limits, it fails with 1 by neither. Give `gain` that condition, run it again, and say of `edge` that no rule admits the line. This hits the check and the README bullet that round 5 had changed.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"
- **[severity: fragile]** `planning/active/findings.md:91` and `:53` — F2. Two copies of facts this diff corrected still hold the old ones. Line 91: "The rule rests on six groups, so its grade is withheld", the cause round 5 found wrong in `CLAUDE.md` (its F5). Line 53, whose first sentence was corrected, still ends "It now asks fresh which rules take no limits", which was the check before this rebuild; it now tests every rearing rule and the known-habitat table. Both files are committed and go to the archive as the record. `NEWS.md:4` ("too few to trust, so no other bundle takes it, and its grades are withheld") can be read the same way; round 5 let it stand, and it is the copy users read.
  - **Rule:** code-check.md "Documentation Staleness"
