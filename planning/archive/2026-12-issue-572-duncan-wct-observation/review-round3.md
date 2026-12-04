## Checklist read
code-check.md: Mechanisms (A proxy is not the property; Verification that reads its own output; One fact derived twice; A guard's scope, escape hatches, and remedies), writing.md (State each claim by the code's definition; Check that each guard covers the set its sentence names), code-check-r.md (CSV/testthat headings).

## Enumeration (sentence or figure -> committed backer)
| Claim | Where | Backer |
|---|---|---|
| bk 356561251, 780 m, DUNC, WCT, 2009-02-01 | CSV, test, RUNBOOK, NEWS, CLAUDE, research | the CSV row itself; test pins it |
| checksum 1dfe0a3e... | config.yaml | hash of the CSV (re-derivable) |
| 39 segments, no falls row, first 749 m edge 1450 | CLAUDE, README | place.txt (748.7, 1450, "falls.csv rows: 0", 39) |
| 910 / 920 / 955 m, 955 blocks every species | CLAUDE, README, CSV notes | place.txt (copy from 2026-11-03 build, flagged in README, not in RUNBOOK/NEWS/CSV) |
| 73 provincial records on line | README | place.txt |
| "Duncan Lake" (connector in) | CLAUDE, README | NOT backed: place.txt gives only waterbody_key 329120714 |
| one cut at 780, segment [748.7,801) | CLAUDE, NEWS, README | moved.txt (branch-only 780-801), place.txt (748.7 start) |
| access_wct on 2 segments, 0.780 km | CLAUDE, NEWS, RUNBOOK, README | moved.txt |
| no lift/barrier/other species/habitat/mapping code moves | same | equal_default_digests.csv (barriers, overrides, evidence, pscis equal), moved.txt (no other NOTICE), see finding 2 |
| 19 of 19 rerun digests | README, CLAUDE | equal_main_rerun_digests.csv |
| 3.0 to 3.1 min | README | "done in" lines in the three build logs |
| WCT cell 9 to 10, source "link survey (1)" | CLAUDE, research, README | presence_check_402/cells.csv and 501/cells.csv (9) vs 542/cells.csv (10) |
| CT cell unchanged (present_unsupported, 1 release) | README, story | 542/cells.csv |
| "estimate", 2009-02-01 consistent | CSV notes, test, all prose | consistent in every copy |
| 780 m vs 0.780 km | all | different quantities, both consistent |

## Findings
- **[severity: fragile]** CLAUDE.md (new "Little Glacier Creek has no falls row" bullet), data-raw/logs/observations_link_572/README.md — "Duncan Lake" as the waterbody the edge 1450 connector sits in has no committed backer; place.txt/place.sql carry only `waterbody_key` 329120714 (the other prose says "Duncan Reservoir floodplain", from the owner's account). Name it by key, or add the waterbody-name lookup to place.sql/place.txt.
  - **Rule:** code-check.md, "A proxy is not the property" / "Verification that reads its own output" (a figure or name in prose with no committed producer).
- **[severity: fragile]** NEWS.md, RUNBOOK.md, CLAUDE.md, README — "no habitat flag or mapping code moves" is backed only for matched segments. moved.sql excludes the branch-only segment [780, 801) from its comparison, and the habitat/mapping-code digests are FALSE on row count alone, so no committed output shows the new upper piece carries the same BT/RB/WCT flags and mapping code as its parent in main. Reword ("on every matched segment") or add that comparison.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (a quantifier wider than the check).
- **[severity: fragile]** RUNBOOK.md, NEWS.md, CSV notes — "below the line's first gradient barrier (910 m)" is stated flatly; its only backer (place.txt) reads a copy of the 2026-11-03 build's barriers, not this build's (the README says so, the other copies do not). Acceptable if read as a position claim, but the copies differ in caveat.
  - **Rule:** code-check.md, "One fact derived twice".

No bug or security issue found. Checksum, CSV row shape, test, tracker story, 9 to 10, 0.780 km, 19 of 19, build minutes and link_check output all trace to committed files.
