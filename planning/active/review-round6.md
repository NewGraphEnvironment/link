# Code check, round 6 (closing the enumeration): branch `617-backlog-move-40-the-misc-crossings-in-th` against `51c8cac4`

## Checklist read

- `code-check.md`: the prose of the H3s under `## Mechanisms` (table rows skipped), all but part of the longer ones' last paragraphs.
- `code-check-spatial.md`: "FWA `upstream_route_measure` misses the next segment's start", in full. The other files not read beyond the index.

## Enumeration

115 rows: 66 of (a), 19 of (b), 6 of (c), 24 of (d). 113 hold, 0 are FALSE, 2 are UNVERIFIABLE (rows 49 and 58). "As row N" means the same check; in (c) and (d) the number in brackets is round 5's row. Evidence README is `data-raw/logs/crossings_misc_611/README.md`, and the scripts are beside it.

**Own query.** Read-only on the same build, all three kinds. It places each crossing on `fresh_default.streams` itself, takes what is upstream by a rule of its own on the watershed codes (no call to `fwa_upstream()`), counts a line's segments from the higher of the crossing and the segment's start, and keeps the longest piece per kind and segment with `max()`. It gives every figure in the first table of `misc_reach.txt` for the nine species measured.

**Rerun.** On a detached copy of HEAD, `Rscript misc_reach.R` gave `misc_reach.txt` byte for byte in 3 s.

| # | set | where | claim | checked against | verdict |
|---|---|---|---|---|---|
| 1 | a | CLAUDE.md:28 | the plan at `2c34747e` holds the sizes of each option | `git show 2c34747e:planning/active/task_plan.md`: km in options 1a, 2b, 2c, 3a and 3b; ids in 4; what 1b leaves out | HOLDS |
| 2 | a | CLAUDE.md:28 | those sizes run up to 17 km short | each plan size against own query (above): 259 to 275.9 (16.9, the most), 678 to 687.3, 431 to 439.9, 283 to 289.5, 14 to 20.1, 307 to 312.3, 327 to 327.1; 18 is 17.6 both ways | HOLDS |
| 3 | a | CLAUDE.md:28 | the corrected figures are in `misc_reach.txt` | all eight of the plan's km have a cell there | HOLDS |
| 4 | a | R/lnk_crossings_union.R:49 | the union skips the misc crossings that `load_crossings.sql` inserts | `load_crossings.sql` at `3bd2824` read with `gh` (the insert at line 471); the function's SQL has three branches | HOLDS |
| 5 | a | R/lnk_crossings_union.R:49 | by decision (link#611) | body of #617, "Answered at the plan gate", decision 1 b, which is #611's option 2 | HOLDS |
| 6 | a | RUNBOOK.md:2087 | fourteen known copies | `stems` in `test-lnk_csv_sync.R`, counted: 14 | HOLDS |
| 7 | a | RUNBOOK.md:2087 | the presence table is among them | `wsg_species_presence` is the fourteenth of `stems` | HOLDS |
| 8 | a | RUNBOOK.md:2087 | all are targets in both bundles | `.lnk_sync_targets()` run on both `config.yaml`: the same 14 each; the test file passes (52) | HOLDS |
| 9 | a | evidence README:20 | the segment a crossing sits on counts from the crossing up | the script's `lateral` and own query (above). Read per crossing, before the union the sentence before it names: in the union, culvert 4's segment also lies above culvert 3 and counts whole, and natural rows 12 and 17 share one segment, counted from 12 | HOLDS |
| 10 | a | evidence README:20 | with that segment's marks | `a.*` is joined on the segment's own key | HOLDS |
| 11 | a | evidence README:24 | 31 culverts: 1,093.0 km | own query (above): 1093.0 | HOLDS |
| 12 | a | evidence README:24 | 31 culverts: 275.9 with no human-made barrier below | own query (above): 275.9, none of it a NULL mark | HOLDS |
| 13 | a | evidence README:25 | 10 natural obstructions: 958.6 km | own query (above): 958.6 | HOLDS |
| 14 | a | evidence README:25 | 10 natural obstructions: 289.5 with none below | own query (above): 289.5 | HOLDS |
| 15 | a | evidence README:26 | weir: 1,125.3 km | own query (above): 1125.3 | HOLDS |
| 16 | a | evidence README:26 | weir: 327.1 next below a dam | own query (above): 327.1 | HOLDS |
| 17 | a | evidence README:41 | after `d28097b8` only a comment changed under `R/` | `git diff d28097b8 HEAD -- R`: one roxygen line of a `@noRd` block | HOLDS |
| 18 | a | evidence README:41 | under `inst/`, two line numbers in a dictionary | `git diff d28097b8 HEAD -- inst`: `dictionary_presence_groups.csv`, 157 to 161 and 158 to 162 | HOLDS |
| 19 | a | evidence README:41 | and the README rendered from it | same diff: the same two rows in `configs/README.md`; `test-dictionaries.R` passes (464) | HOLDS |
| 20 | a | misc_reach.R:29 | `fwa_upstream()` takes the segments that start above a crossing | queried: no segment it returns on a crossing's own line starts at or below the crossing; its 9,182 (crossing, segment) pairs equal the set from my own ltree rule, none on one side only | HOLDS |
| 21 | a | misc_reach.R:30 | `holds` is the segment the crossing sits on | queried on `fresh_default.streams`: one segment for each of the 42 | HOLDS |
| 22 | a | misc_reach.R:30 | counted from the crossing up | the `case`: top of the segment minus the crossing's measure; measure length equals `length_metre` within 1e-9 m on all 42 | HOLDS |
| 23 | a | misc_reach.R:31 | with that segment's own marks and access | the join to `streams_access` is on the segment | HOLDS |
| 24 | a | misc_reach.R:32 | code: half-open `holds` predicate | gives exactly one segment per crossing, crossing 16 (at a segment's start) included | HOLDS |
| 25 | a | misc_reach.R:39 | code: `up or holds` | the two are disjoint for a crossing (queried), so no segment is lost or halved | HOLDS |
| 26 | a | misc_reach.R:40 | code: the length of a held segment | as row 22; 27.5 m to 2.57 km | HOLDS |
| 27 | a | misc_reach.R:43 | code: longest piece kept per kind and segment | pieces of one segment share its top, so the longest is their union; met by crossings 4 and 12/17, and own query (above) (a `max()`) agrees | HOLDS |
| 28 | a | misc_reach.txt:15 | km: 1093.0 / 958.6 / 1125.3 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 29 | a | misc_reach.txt:16 | no barrier below: 275.9 / 289.5 / none | rerun byte-identical; own query (above) gives the same | HOLDS |
| 30 | a | misc_reach.txt:17 | next is a dam, weir: 327.1 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 31 | a | misc_reach.txt:19 | bt: 579.9 / 687.3 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 32 | a | misc_reach.txt:20 | bt code 2: natural 8.4 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 33 | a | misc_reach.txt:21 | ch: 184.6 / 312.3 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 34 | a | misc_reach.txt:22 | ch code 2: natural 0.1 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 35 | a | misc_reach.txt:23 | cm: 7.7 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 36 | a | misc_reach.txt:25 | co: 184.6 / 2.0 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 37 | a | misc_reach.txt:26 | co code 2: 3.9 / 0.2 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 38 | a | misc_reach.txt:27 | pk: 120.2 / 2.0 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 39 | a | misc_reach.txt:29 | sk: 147.4 / 439.9 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 40 | a | misc_reach.txt:30 | sk code 2: 0.8 / 20.1 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 41 | a | misc_reach.txt:31 | st: 279.3 / 38.0 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 42 | a | misc_reach.txt:32 | st code 2: 7.6 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 43 | a | misc_reach.txt:33 | wct: 2.8 / weir 322.6 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 44 | a | misc_reach.txt:34 | wct code 2: weir 111.9 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 45 | a | misc_reach.txt:35 | gr: 42 | rerun byte-identical; own query (above) gives the same | HOLDS |
| 46 | a | planning/active/findings.md:5 | corrected 2026-12-17 | commit date of `246932a4` | HOLDS |
| 47 | a | planning/active/findings.md:5 | the figures left out the stretch between each crossing and the next cut | the script at `2c34747e` joins on `fwa_upstream()` alone; the held stretches, each counted once, sum to 17.10 km (culverts) and 9.01 (natural), the two differences. Read per crossing: culvert 4's 0.64 km was already in the union, through culvert 3 | HOLDS |
| 48 | a | planning/active/findings.md:5 | the figures put to the owner: 259.4, 282.8 and 326.9 | options 1a, 2b and 3a at `2c34747e` (about 259, 283 and 327) | HOLDS |
| 49 | a | planning/active/findings.md:5 | the figures put to the owner: 1,075.9, 949.6 and 1,125.0 | not in the options at `2c34747e`; they were in this file's table in the same commit, and nothing in the repo records what the owner was shown | UNVERIFIABLE |
| 50 | a | planning/active/findings.md:5 | each old figure is tied to its kind | `git show 246932a4~1:…/misc_reach.txt`: the six agree | HOLDS |
| 51 | a | planning/active/findings.md:12 | culverts 1,093.0 / 275.9 | as rows 11 and 12 | HOLDS |
| 52 | a | planning/active/findings.md:13 | natural obstructions 958.6 / 289.5 | as rows 13 and 14 | HOLDS |
| 53 | a | planning/active/findings.md:14 | weir 1,125.3 / 327.1 | as rows 15 and 16 | HOLDS |
| 54 | a | planning/active/findings.md:17 | accessible km above the natural ten: BT 687.3, SK 439.9, CH 312.3, ST 38.0, CO 2.0, PK 2.0 | own query (above): the six agree; CM, GR and WCT are none | HOLDS |
| 55 | a | planning/active/findings.md:17 | of those, code 2: SK 20.1, BT 8.4, CO 0.2, CH 0.1 | own query (above): the four agree; ST and PK none | HOLDS |
| 56 | a | planning/active/findings.md:17 | several of the rows' notes call the obstructions impassable | the file at `51c8cac4`: 7 of the 10 notes say "Impassable" | HOLDS |
| 57 | a | planning/active/findings.md:17 | KO and RB were paused in that build | `species_modelled.csv` at `v0.78.2`: both `f`; their cells are empty | HOLDS |
| 58 | a | planning/active/progress.md:92 | full suite on `8bb647ad`: 8,209 expectations, 0 failed, 11 skipped | no output is committed, and the suite writes to the database, so it was not rerun. Three files run on HEAD: 861 pass, 0 fail | UNVERIFIABLE |
| 59 | a | planning/active/progress.md:93 | round 5: 111 claims, six false, three defects | `review-round5.md` parsed: 111 rows, 6 FALSE, three findings | HOLDS |
| 60 | a | planning/active/progress.md:93 | the km left out the stretch between each crossing and the next cut | as row 47 | HOLDS |
| 61 | a | planning/active/progress.md:93 | culverts 259.4 to 275.9, natural 282.8 to 289.5, none below | the old and new `misc_reach.txt`; own query (above) | HOLDS |
| 62 | a | planning/active/progress.md:93 | the script gives the reviewer's independent figures | round 5's table against `misc_reach.txt`: nine cells of nine | HOLDS |
| 63 | a | planning/active/progress.md:93 | RUNBOOK's count and the union's list corrected | as rows 4 and 6 | HOLDS |
| 64 | a | research/bcfp_table_map.md:37 | 275.9 km above the culverts read no human-made barrier | own query (above) | HOLDS |
| 65 | a | research/bcfp_table_map.md:37 | 289.5 km above the natural obstructions read none | own query (above) | HOLDS |
| 66 | a | research/bcfp_table_map.md:37 | in link's 0.78.2 `default` build | newest finished `fresh_default.log` row: 0.78.2, `acc-v5`, 241 groups of 241 | HOLDS |
| 67 | b | planning/active/review-plan.md:11 | 0.5, 17.6 and 326.9 km whose next barrier below is a dam | a record of the 2026-12-16 plan review: what the script printed then. Today's 327.1, and the correction naming 326.9, are in `findings.md` beside it | HOLDS |
| 68 | b | planning/active/task_plan.md:11 | the options with their measured sizes are at `2c34747e` | they are, uncorrected; CLAUDE.md:28 and `findings.md:5` say so | HOLDS |
| 69 | b | RUNBOOK.md:135 | how much stream lies above the rows is in the evidence directory | it is, corrected | HOLDS |
| 70 | b | NEWS.md:6 | the 42 crossings and the pointer; no km | read: no old or new figure in it | HOLDS |
| 71 | b | issue bodies #617, #611 | no km figure, old or new | read with `gh` | HOLDS |
| 72 | b | rest of the repo | no other copy of the km, old or new, rounded or not | every tracked text file outside the exclusions, searched for each figure, its rounding and the plan's; the hits left are other quantities | HOLDS |
| 73 | b | tests/testthat/test-lnk_csv_sync.R:35 | "the copies the sync must cover are all targets in both bundles"; 14 stems | as row 8 | HOLDS |
| 74 | b | RUNBOOK.md:2081 | every CSV under `overrides/` is a copy except link's own four files | the 14 targets against both listings | HOLDS |
| 75 | b | rest of the repo | no other count of the sync copies | same files, searched for a number word or 10 to 19 before copies, CSVs, files, stems, targets and overrides; the sync script prints `length(targets)` | HOLDS |
| 76 | b | R/lnk_crossings_union.R:4 | emits only the columns `lnk_barriers_emit()` consumes; drops road, rail and UTM metadata | the `CREATE TABLE` columns | HOLDS |
| 77 | b | R/lnk_crossings_union.R:9 | sources are PSCIS, CABD, modelled | the function | HOLDS |
| 78 | b | R/lnk_pipeline_crossings.R:8 (and `man/`) | union of PSCIS, CABD and modelled | the function; `man/` needs no change, the edited block is `@noRd` | HOLDS |
| 79 | b | RUNBOOK.md:130 | bcfishpass's misc crossings are left out (link#611) | the function; no bundle holds the file | HOLDS |
| 80 | b | research/bcfp_table_map.md:37, :62, :86 | misc crossings left out; three branches; 14 of them in USKE | the function; the reference view holds 42, 14 in USKE | HOLDS |
| 81 | b | CLAUDE.md:22, :77, :1000 | link stays short of the misc crossings; the file left the bundles | as row 79; `lnk_load_overrides()` returns no such key for three bundles | HOLDS |
| 82 | b | data-raw/crossings_parity.R:13 | the misc crossings are expected on bcfishpass's side only | as row 79 | HOLDS |
| 83 | b | tests/testthat/test-lnk_config.R:914 | link's crossings are PSCIS, CABD dams and modelled; the rows reached no output | the function; the file passes (345) | HOLDS |
| 84 | b | planning/backlog.md:129, :1068, :1094 | the union has no misc branch | the function | HOLDS |
| 85 | b | planning/active/findings.md:26 | the union has three branches | the function | HOLDS |
| 86 | c | research/bcfp_table_map.md:37 (round 5 row 43) | 259 and 283 km read no human-made barrier; now 275.9 and 289.5 | as rows 64 and 65 | HOLDS |
| 87 | c | evidence README:24 (row 63) | culverts; now 1,093.0 / 275.9 / 0.5 | own query (above) | HOLDS |
| 88 | c | evidence README:25 (row 64) | natural obstructions; now 958.6 / 289.5 / 17.6 | own query (above) | HOLDS |
| 89 | c | evidence README:26 (row 65) | weir; now 1,125.3 / 0 / 327.1 | own query (above) | HOLDS |
| 90 | c | RUNBOOK.md:2087 (row 90) | the known copies; now fourteen with the presence table | as rows 6 to 8 | HOLDS |
| 91 | c | R/lnk_crossings_union.R:46 (row 93) | the list of what is skipped; now with the misc crossings | `load_crossings.sql`'s five inserts against the function: steps 1 and 2 (PSCIS), 3 (dams) and 5 (modelled) are built, 4 (misc) is the only one skipped, and listed. The list does not name every column dropped (stream order, dam owner and the like) and does not say it does; "Output columns" above it says what is kept | HOLDS |
| 92 | d | CLAUDE.md:28 (row 19) | the plan is at `2c34747e`, reachable | `git merge-base --is-ancestor 2c34747e HEAD` | HOLDS |
| 93 | d | CLAUDE.md:28 (row 20) | it holds ids, placement, rules, tokens, proof groups | the file read: decisions 1 to 4, "Decided at the gate", Phases 2 and 3 | HOLDS |
| 94 | d | CLAUDE.md:22 (row 11), NEWS.md:6 (33), RUNBOOK.md:134 (38), research/bcfp_table_map.md:86 (44) | link stays short of the rows, so codes and marks above one can differ | the union's three branches after the edit; 275.9 and 289.5 km read no barrier where bcfishpass holds a crossing below | HOLDS |
| 95 | d | NEWS.md:5 (row 30) | no output and no token moves | the `R/` change since is a comment; `compare.R` rerun, output unchanged | HOLDS |
| 96 | d | NEWS.md:6 (row 34) | the evidence directory lists the 42 | the last table of `misc_reach.txt`: 42 ids | HOLDS |
| 97 | d | RUNBOOK.md:135 (row 40) | which rows, and how much stream | both there, corrected | HOLDS |
| 98 | d | research/bcfp_table_map.md:37 (row 41) | 42 rows by kind in 14 groups; the owner's decision | the file at `51c8cac4`, counted; #617's body | HOLDS |
| 99 | d | research/bcfp_table_map.md:37 (row 42) | bcfishpass reads a crossing below where link may read none | `has_barriers_anthropogenic_dnstr` in own query (above) | HOLDS |
| 100 | d | data-raw/pretest_inputs.csv:131 (row 48) | a range spanning the deletion models nothing new | true of the file the row maps; the comment edit in `R/` maps to `crossings` by line 61, as any edit there does | HOLDS |
| 101 | d | evidence README:11 (row 58) | `51c8cac4` against `d28097b8`, link 0.112.1, fresh 0.60.1 | `stamp_*.csv`; what changed since is named at line 41 (rows 17 to 19) | HOLDS |
| 102 | d | evidence README:13, :14 (rows 59 to 62) | 198, 249 and 517 equal; 49 and 45 tables; 129 crossings | `compare.R` rerun on a copy of HEAD: the same counts, no file changed | HOLDS |
| 103 | d | evidence README:18 (row 66) | 42 rows, 14 groups, the five subtypes, 26 `POTENTIAL`, 16 `BARRIER` | the file at `51c8cac4`, counted | HOLDS |
| 104 | d | evidence README:20 (row 68) | link's `default` build, 0.78.2, `acc-v5` | as row 66 | HOLDS |
| 105 | d | evidence README:20 (row 69) | each kind's union counted on its own; not to be summed | `distinct on` still leads with the kind | HOLDS |
| 106 | d | evidence README:24, :25, :26 | unchanged cells: 0.5, 17.6 and the weir's 0 | own query (above): the same | HOLDS |
| 107 | d | evidence README:28 (rows 70, 71) | codes and marks can differ there; a crossing never blocks access | the union; classify labels a crossing `barrier`, `potential`, `passable` or `unknown`, and blocks on `blocked` only; the access views leave crossings out | HOLDS |
| 108 | d | evidence README:29 (rows 72, 73) | two modelled crossings fixed to `NONE` in both bundles | both fixes files hold both ids, `NONE`, with the reviewer's note | HOLDS |
| 109 | d | evidence README:34 (row 74) | the commands | `compare.R` and `misc_reach.R` rerun as written: no committed file changed | HOLDS |
| 110 | d | misc_reach.R:1 (row 84) | what lies above and below each misc crossing; read-only | read; the session is set read-only | HOLDS |
| 111 | d | misc_reach.R:4 (row 85) | the file from main at `51c8cac4`; the provincial `default` build | the script's `git show`; as row 66 | HOLDS |
| 112 | d | misc_reach.txt, the two tables below the first | groups above each row, and barriers below | rerun byte-identical | HOLDS |
| 113 | d | R/lnk_crossings_union.R:9, R/lnk_pipeline_crossings.R:8, R/lnk_barrier_rules.R:121, R/lnk_barriers_unify.R:22, research/bcfp_table_map.md:62 (rows 94, 95, 97, 98, 104) | three crossing sources | the function after the edit | HOLDS |
| 114 | d | RUNBOOK.md:119 (row 92), research/bcfp_table_map.md:53 (103), data-raw/crossings_parity.R:13 (45) | bcfishpass numbers the misc rows from 1,200,000,000 | `load_crossings.sql`, read again | HOLDS |
| 115 | d | planning/active/findings.md:16 | no stream above any row reads a remediated crossing next below | own query (above): none of any kind, the held segments included | HOLDS |

## Clean

No issues found.

Neither UNVERIFIABLE row is a defect: one asks what the owner was shown beyond the options' text, the other is a test run whose output is not committed. Not run: the full suite, `side.R`, `test-pretest.R` and `test-lnk_pipeline_load.R`, which write to the database. Rows 9, 47 and 60 hold read per crossing: in the unions, culvert 4's own stretch was counted before the fix too, through culvert 3 below it, so no printed figure is affected. No host, address, home path or credential in the lines the last commit added.
