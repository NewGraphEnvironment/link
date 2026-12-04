# Review round 4 (#572)

## Checklist read
Read the index and the code-check mechanisms ("A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "One fact derived twice", "A fixture that cannot reach the failure mode") and the R traps on identical()/text compare. Checksum check: sha256 of `inst/extdata/configs/default/overrides/observations_link.csv` is f5c12c548d2b0303ce5ab6c630aa9606d850fc67d7bb5bb272885a163d4724e6, equal to the `config.yaml` entry for that file. The CSV row has 18 fields, as the header does.

## Findings
- **[severity: fragile]** CLAUDE.md (new status block, first paragraph), NEWS.md (first bullet's "below the line's first gradient barrier"), RUNBOOK.md §7 — the "first gradient barrier (910 m)" is stated flatly, but its only committed backer is `place.txt`, a query of the persisted `fresh_default.barriers` copy from the 2026-11-03 build, not of the main or branch DUNC build (the README does say "a copy from the 2026-11-03 build"; the CSV note qualifies it). The barriers digests are equal between main and branch, so the two builds agree with each other, but no committed output shows 910 m in either.
  - **Rule:** a figure carries the artifact it was taken from (agent-operations §3); add "(read from the 2026-11-03 build's copy)" to the three places, or add a barriers query against `zz572_default_main` to `place.sql`.

No other unbacked claim found.

## Enumeration
| Claim (where) | Backing |
|---|---|
| lnk_000001, WCT, 2009-02-01, blue_line_key 356561251, 780 m, DUNC, observer Allan Irvine (CLAUDE, NEWS, RUNBOOK, research, CSV, test) | CSV row; test asserts each |
| estimate entered as first of month | CSV notes; test `expect_match "estimate"` |
| night snorkel, red slashes under jaw, Duncan Reservoir floodplain, "owner's account" | owner's account, labelled as such in the CSV; not checkable |
| line has 39 segments, first 749 m edge 1450 lake connector in Duncan Lake | place.sql / place.txt (waterbody 329120714 = Duncan Lake, 7299 ha) |
| no falls row on the line | last line of place.txt (grep of falls.csv, 0 rows) |
| first gradient barriers 910, 920, 955 m; 955 blocks every species | place.txt (the 2026-11-03 copy); finding above. The 955 list holds all 13 modelled species |
| 73 provincial records on the line | place.txt |
| presence-check: row placed, no provincial match, none naming a provincial key | link_check.txt |
| DUNC WCT 9 to 10 counting records, source "link survey (1)" | after: presence_check_542/cells.csv line 573; before: presence_check_402/cells.csv and 501/cells.csv (9, no link source) |
| CT cell unchanged (present_unsupported, 1 release) | presence_check_542/cells.csv line 565 |
| check re-run 2026-12-04 (research Verified line) | presence_check_542/stamp.txt, link 0.104.0 @ e761eb26, 2026-12-04 05:55 UTC |
| one segment cut at 780 m, [748.7, 801.0) split | moved.txt ("branch only 780 to 801"), place.txt first segments; "WCT's observation parameters" is parameters_fresh WCT (buffer 20 m, threshold 1) |
| only access_wct moves, 2 segments, 0.780 km; streams gradient/length/upstream measure change only on the cut segment (0.031 km) | moved.txt |
| no habitat flag or mapping code moves "on every matched segment" (BT, RB, WCT, mapping code); new piece not compared | moved.sql covers streams_habitat_bt/rb/wct and streams_mapping_code on 25,993 matched segments; moved.txt shows no row for them |
| no lift or barrier moves | equal_default_digests.csv: barriers, barrier_overrides, barrier_override_evidence, pscis equal TRUE |
| other species' access unchanged | moved.txt lists only access_wct; other species' habitat tables are empty (n 0, equal) |
| second main build equals first in all 19 digests | equal_main_rerun_digests.csv: 19 TRUE, 0 FALSE |
| 3.0 to 3.1 min per build | the three `done in` lines in build_*.log |
| BT flips were a join artifact, exact keys show none | README prose; the exact-key result is moved.txt. The artifact itself has no committed output (a retraction note, not a finding) |
| checksum rewritten by hand, not regen_provenance.R | sha256 equal to config.yaml, verified |
| no token moves | test compares `.lnk_vocabulary_specs` and `lnk_vocabulary_resolve` with and without the row; accepted as passing trivially |
| config_hash moves for the default family | the file is declared in config.yaml `files:` |
| tracker story (DUNC CT row): WCT counts, CT does not; 1 CT record, a release | cells.csv line 565; the 1913 release is cited in research from observations_link_542/standin_trace_DUNC.csv (pre-existing) |
| "CT presence rests on copy and literature" | the tracker and research text already carry McPhail and Carveth 1993 and the range layer |
| Owed: pre-run gate (inst/extdata changed) | consistent with CLAUDE.md's gate rule |
| CLAUDE.md status heading dated 2026-12-04 | date of the evidence; no issue |
