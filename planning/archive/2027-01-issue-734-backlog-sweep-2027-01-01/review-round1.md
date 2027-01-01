# Code-check round 1, branch 734-backlog-sweep-2027-01-01 (at d7cf7d5c, base origin/main 9557e8be)

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". 23 of its 39 H3 headings not read.
- `code-check-shell.md`: none of 81 headings read in full; index lines only. The diff changes no shell.
- `code-check-r.md`: none of 144 read in full; index lines only. The diff changes no R.
- `code-check-spatial.md`: none of 103 read in full; index lines only. The diff changes no spatial code.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:2020 (batch 80's gate; the same sentence is in #736's body) — "`RUNBOOK.md` §6d says that they are left out on purpose" is false. §6d (lines 1572 to 2209) never mentions the lift records: its only two uses of "evidence" are pointers to proof folders (2160, 2193). `barrier_override_evidence` occurs once in the whole file, at line 816 in §5, which says how it is persisted and nothing about the export. No sentence anywhere in `RUNBOOK.md` gives a reason for leaving it out. #725 says the opposite: the export's contents should become "a decision and not an accident", and #473, which was to carry the table, closed without it. This matters because the sentence is given to the owner as a reason for the recommended answer (a), and because it tells the builder that answer (a) is already written down. What holds: the export lists two tables (`.lnk_export_group_tables()`), and §6d does not mention the third. Under (a) the batch has to add that sentence to §6d (`RUNBOOK.md` is on its Touches line already).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1994 and 2010 to 2011 (batch 80 (4)) — "where a page gives one to run again, it gains the flag" names edits that the Touches line does not hold. Outside `planning/archive/`, the pages that write the scoring command with no `--floor` are `data-raw/logs/default_tuned_480/README.md:13` and `data-raw/logs/grayling_default_580/README.md:47`. Every other page that names the script either gives `--floor=expected` or gives no command. Neither README is on Touches. Both are records of what was run, so it is also open whether the clause means them. If they are meant, add both paths and say they gain `--floor=found`. If they are not, the clause has no object and a builder will search for one.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/backlog.md, batch 80's opening line and (2), batch 79's opening paragraph (and the same text in #736) — three sentences describe #725 and #723 as they read before this pass edited them:
  - "Its first two boxes wait for a book and are #735 now; the other six are this batch." #725 now holds six boxes in all, and its first two are the export decision and the release hook. Read against the issue, the sentence hands those two to #735 and leaves four.
  - "#725 names three files the model reads by path ... A fourth is read the same way." #725's box now names all four.
  - "#723 already names two sentences of it." #723 now takes in the whole file and lists three stale passages.

  The batch text covers every item by name, so a careful builder recovers, but the first sentence points at the wrong boxes. Wording that holds: "The two boxes that waited for a book are #735 now; its six are this batch."
  - **Rule:** code-check.md "Written data outlives the fix"

## Claims checked

Sources are the checkout at d7cf7d5c, GitHub read 2027-01-01 about 05:20 UTC, and `origin/502-backlog-move-17-province-wide-builds-at` at 2ef9b9ec.

### Verified block

| claim | source | verdict |
|---|---|---|
| 24 open issues; four unplaced, no comments | 26 open now, less #735 and #736; `comments=0` on #723, #725, #731, #732 | held |
| the token check reads one file | `data-raw/study_area_run.sh:1452` to 1456 | held |
| `recompute_parity.sh` takes three functions; its test copies the driver | `recompute_parity.sh:73` to 75; `test-recompute_parity.R:18` | held |
| the merge procedure supports the release hook | the merge skill's hook script: `run:`, `writes:`, `{version}` | held |
| four files are read by path | `R/lnk_config.R:145`, 385, 403; `R/lnk_mapping_code_rules.R:39`; no fifth in `R/` | held |
| one live join on `id_segment` alone, in a script of views for QGIS | #203's grep re-run, each hit read with its next lines: `build_species_views.R:135`. The others add the group, join a working schema, or read one group | held |
| three research files flagged, for the reasons given | the research check: two on age, the 2026-05-11 record on sections | held |
| open requests in two other repositories, one waiting on #731 | organization search; the waiting request names #731 | held |
| fresh pin v0.68.1 | `DESCRIPTION:33`, 45 | held |
| waits of moves 15 and 25 and of #366 still open | both upstream issues open; the map not checked | held for two, the map unchecked |
| move 17 claimed, both pre-run gates passed, no run started | its `progress.md` and plan: gates for `default_minimal` and `default` passed, launch boxes open. Gates for its later bundles are still to come | held, for the first two runs |

### Moves row, Order rows, tracks, singles, closed lines

| claim | source | verdict |
|---|---|---|
| row 56: umbrella #736, batches 78 to 80, 4 issues, waits on no move | the backlog tool: the list, the members, and a tick on a copy ticks the row and three sections | held |
| lanes | `lanes`: 25 with 56 on two tests and `RUNBOOK.md`; 17 with 56 `FREE` on `CLAUDE.md` | held |
| #736's body agrees with the file | `umbrellacheck 56` prints nothing; every line of the three sections found in the body by script | held |
| #735 and #736 exist and are open | GitHub | held |
| Order 78: the test copies the driver, the script takes its pool from it | as above | held |
| Order 79: both files still call closed issues work to come | `known_suspected_km.md`: #398, #400, #423. `observation_breaks.md` marks #398 to #403 done; it still has "#326's owed re-model", and #326 is closed | held, loosely for the first file |
| Order 80: one gate, needs the same suite run | batch text | held |
| #717 closed by PR #728, in 0.129.0, limit dropped in `default` and `default_tuned` | PR, `NEWS.md` | held |
| #730 closed by PR #733, in 0.129.3, fresh v0.68.1 and crate v0.29.0, no output moved | PR, `NEWS.md` | held |
| #203: pin passed v0.64.0, one live join, still open | `DESCRIPTION`, the grep, GitHub | held |
| #735: eleven calls, split from #725, waits for the book | #735; `presence_literature_590/README.md` | held |

### Batch 78

| claim | source | verdict |
|---|---|---|
| the read is inside `preflight_local()`, which no test runs | driver 1070; `test-driver_config.R` runs the driver only to refusals before it | held |
| `study_area_hosts.sh` is the driver's library, its tests use stub directories | driver 710; `helper-study_area_hosts.R` makes `tf`, set as `CYPHER_TF` | held |
| the three functions are found by their first lines | `recompute_parity.sh:73` to 75 | held |
| 100 tries 0.1 s apart, then the signal is sent anyway | `test-recompute_parity.R:77` | held |
| holds of 1 or 2 s; two tests capped at 18 and 20 s | lines 33, 44, 46, and `"1"` into `slow`; the two `expect_lt` | held |
| move 55 settled the same fault by waits with a deadline | `test-study_area_legs.R:59`, 129 to 132; #707 closed | held |
| move 17 takes nothing from `main` until the last run's checks pass | its plan, Phase 1 | held |
| that branch's driver reads the old place | the branch is cut from 9557e8be and changes no driver line | held |
| #731 has four proposals; the order on where the token is kept is in #731 | its body | held |
| Touches covers every file the text edits | driver, library, its test and helper, the parity test | held |

### Batch 79

| claim | source | verdict |
|---|---|---|
| last verified 2026-10-31; header and "What will move these numbers" have #398 and #400 to come | the file | held |
| both closed 2026-11-17; #423 added the access column | GitHub, `NEWS.md:512` | held |
| `fresh_default` left to "the next provincial run"; the export column still to build | the file | held |
| measurements older than the alias rule of 0.84.0 | dated October; #470 closed 2026-11-17, `NEWS.md:519` | held |
| #723 already names two sentences of it | #723 now covers the whole file | stale, third finding |
| the files to read against exist; Touches complete | checkout | held |

### Batch 80

| claim | source | verdict |
|---|---|---|
| first two boxes are #735, the other six are the batch | #725 as edited | stale, third finding |
| (1) hook form, one argument, refuses a tagged version, ignore rule, `.Rbuildignore` | hook script, `vocabulary_version_fill.R`, `git check-ignore -v`, `^\.claude$` | held |
| (2) two bundles declare the fourth file, neither with an overlay | `bcfishpass/config.yaml:26`, `default/config.yaml:31`; the only overlays are the presence tables' | held |
| (2) no existing test puts an overlay on one of the four | grep of `tests/`; `test-lnk_overlay.R` uses the presence table | held |
| (2) `RUNBOOK.md` §7 and one sentence of `CLAUDE.md` | `RUNBOOK.md:2409`, `CLAUDE.md:240` | held |
| (3) both files void the gate's record | `pretest_inputs.csv` `any` and `unexercised`; `pretest.R:621` counts all but `none`; the driver is in `PRETEST_LINK_PATHS` | held |
| (4) default `found`, both readings written, the research file states the default | script 107, 1226 to 1309; `habitat_scoring.md:5`, 18 | held |
| (4) pages giving a command to run again | two READMEs, not on Touches | second finding |
| (5) KTSU and OKAN measured again; the passage is in §8d | `build_minutes.csv`, 2026-11-02 and 11-03; `RUNBOOK.md:4547` | held |
| (5) §6d's last sentence is out of date since #331 | `RUNBOOK.md:2207`; `.lnk_export_discharge_source()` came with ca3cc53e (#331) | held |
| (6) the join, and the old map helper left | `build_species_views.R:135`, `_lnk_map_compare.R:127`, 144 | held |
| (6) the view then has as many rows as `streams` | both tables are keyed on the pair | held by reading, not run |
| gate: the export carries two tables, one-group runs take the list, an older link refuses a third | `lnk_export_groups.R:17`; `lnk_downstream.R:103`, 121 to 126, 349, 370 | held |
| gate: two `date` columns with no mapping | `lnk_persist_init.R:194`; `.lnk_export_group_col()` | held |
| gate: move 25 may change the table | #678: the evidence table names the kind | held |
| gate: one reader, in the knowledge repository | its open request reads the table from a build | held |
| gate: §6d says they are left out on purpose | no such sentence | **false**, first finding |
| gate: the last seven Touches files are for answer (b) alone | counted; `barriers_seed.R` goes through the reader and needs no edit | held |
| Done when can be met | six boxes, and the view's row count | held |

### The script and the public repository

- `backlog_edits.py` run on a copy of `origin/main`'s file, with the two stand-in numbers replaced, gives `planning/backlog.md` byte for byte.
- Searched the added planning text for host names, addresses, ports, local paths, credentials and private repository names: none found.
