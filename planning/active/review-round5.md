# Code-check round 5 (#585): findings and enumeration

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: by heading. Read: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take no `info` argument", "`clusterApply()` returns `NULL` for no tasks, not an empty list", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…", "`tryCatch()` nests its handlers…", "`tryCatch(warning = )` DISCARDS the value…", "`on.exit()` at a script's top level never fires" (9). The rest were not read because no tool, shape or pattern in this diff matches them.
- `code-check-shell.md`: by heading. Used the index lines for `&` binding, background jobs and `sh -c`; no full section read. The test's `sh -c '… & echo $! > f'` with `wait = TRUE` was checked directly instead (see A19).
- `code-check-spatial.md`: none read. The diff has no spatial code.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, with `|` rows and evidence blocks skipped.
- Index, diff and changed files read from file.

## Findings

All four are prose in `research/species_presence.md`. Each is a sentence the #582 rewrite compressed, where a qualifier the old text carried was dropped (the mechanism round 4 named).

- **[severity: fragile]** research/species_presence.md:94: "then the cells rainbow trout's return raised on 2026-11-23 (`presence_check_501/`)" says the 2026-11-23 decisions were cells raised by rainbow trout's return. That holds for at most 8 of the 16 cells decided that day:
  - the 5 rows the re-run seeded: FINA ST, MFRA BT, UFRT ST, TUTR RB, UFRT RB;
  - VICT DV, re-flagged by its ADV record;
  - LPRO RB and UPET RB, deferred until RB's return.

  The 8 BT cells on DV records (CHIL, CLWR, EUCH, LKEC, LSAL, MUSK, SALR, STUL) and CT in FINL and LOMI are the first review's pending rows. `presence_check_402/decision_session/decisions.md` line 27 lists them as "Pending, to look into", and `presence_check_501/README.md` counts them in "Before: … 13 others on #402". The old text said the 2026-11-23 session "decided every row outside kokanee's".
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (compression runs both ways: a sentence that gained a causal link is unsupported until checked against its source).

- **[severity: fragile]** research/species_presence.md:50: "A promoted absent cell has its barrier positions break the streams but the species is not classified." This is stated for every promoted absent cell. Two of the 114 promoted absent cells at the first run (`summary.csv`: CT `absent_recorded_promoted` 2) are CT, in FINL and LOMI. `default` does not model CT, so their promotion breaks nothing. The section's own second bullet says promotion acts "only for species the bundle models", and both tracker stories say "The ct_dv_rb (DV, RB) group makes it present, which changes nothing: the bundle does not model CT." The old sentence was already wrong for these two (it counted "and 2 CT"), but the rewrite turned it into a general rule.
  - **Rule:** code-check.md, "A guard that fails toward pass" ("Where the guard sits": a comment stating a property must be executed over the population it quantifies over).

- **[severity: fragile]** research/species_presence.md:50: "Kokanee are 92 of the 156 large cells (recorded in 137 groups, …)". KO has counting records in 140 groups at the first run: the 137 absent cells plus KOTL (147), NATR (5) and PARS (18), from `presence_check_402/cells.csv`. The file's own measures table says "in 15 of 140 KO cells". The old wording, "marked in four groups and recorded in 137 more", was right. Dropping "more" makes the count false as written.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (compression dropping the condition that made a figure true).

- **[severity: fragile]** research/species_presence.md:117: "Cells marked present without a counting record (24, 2026-11-01)." The partition that follows accounts for only 22 of the 24:
  - 9 removed;
  - VICT DV;
  - 9 kept: KTSU CH and ST, UEUT BT, UEUT DV, GUIC DV, UEUT CT, DRIR CH, BBAR SK, TAYR ST;
  - CARP KO;
  - LPRO RB and UPET RB.

  CT in CLRH and DUNC are among the 24 (`presence_check_402/disagreements.csv`, `present_unsupported`). They were held on 2026-11-01 (decisions.md line 23) and kept present on 2026-11-29. The old text named them ("held, CT in CLRH and DUNC"). The new paragraph drops them, and the "Cutthroat kept present" bullet does not say they are among the 24. This is a copy of a changed fact left behind, as in round 4's kokanee finding.
  - **Rule:** code-check.md, "Written data outlives the fix" (when a derived value changes, enumerate every artifact quoting it).

No defect found in the code. `test-lnk_publish.R` at HEAD: 20 tests, 0 failed, 0 errors, 0 skipped (macOS).

## Enumeration (84 items)

(A) Every sentence or code message the diff wrote or changed in non-planning files. (B) Copies elsewhere in the repo, outside `planning/archive/`, of a fact the diff changed.

| # | Where | Claim | Verdict and evidence |
|---|---|---|---|
| A1 | CLAUDE.md:127 | #534 status cites "The decisions in force" for the six #515 cells | holds: heading at species_presence.md:92; the six values match the copy (RB absent in CRYL/UFRT/TUTR, ST absent in TURN, CT present in CLRH/DUNC) |
| A2 | CLAUDE.md:493 | 2026-11-01 write-up cites "The decisions in force" | holds: heading exists and holds the record rules |
| A3 | NEWS.md:1 | "# link (development version)" heading | holds (structural) |
| A4 | NEWS.md:3 | parallel picks the master port at random in 11000–11999 and does not check it | holds: `parallel:::initDefaultClusterOptions` sets `11000 + 1000*((ran1 + time/300) %% 1)` once per session; `makePSOCKcluster` calls `serverSocket(port)` with no check |
| A5 | NEWS.md:3 | macOS: a listener on 127.0.0.1 alone (11434 in range) is reached by the workers; PUBLISH stalls four minutes, then fails | holds: findings.md Batch 45, A1 run 3: 240 s, "2 of 2 workers failed to connect"; macOS |
| A6 | NEWS.md:3 | Linux: the same port fails the bind at once | holds: round 3 table, Linux container EADDRINUSE |
| A7 | NEWS.md:3 | "as does a port a second pool holds" | holds: A2 run 5 "creation of server socket failed: port 11434 cannot be opened" (macOS); a second bind fails on both platforms |
| A8 | NEWS.md:3 | Either failure stopped PUBLISH before its manifest | holds: `.lnk_publish_run()` stops before the manifest put (RUNBOOK §6d; habitat_publish.R header step 3) |
| A9 | NEWS.md:3 | takes the first of 50 random ports in range that binds and refuses a `localhost` connection | holds: R/lnk_publish.R:196–207 |
| A10 | NEWS.md:3 | both failures occurred unforced within ten runs | holds: A1 run 3 and A2 run 5, neither port pinned |
| A11 | R/lnk_publish.R:183 | title: a port the master can listen on and the workers will reach | holds: workers connect to "localhost" (`parallel:::workerCommand`), as the probe does |
| A12 | R/lnk_publish.R:185–186 | random port, unchecked (link#575) | holds (as A4) |
| A13 | R/lnk_publish.R:186 | taken by another pool, the master's bind fails | holds (as A7) |
| A14 | R/lnk_publish.R:187–190 | 127.0.0.1-only listener: bind fails on Linux; on macOS the wildcard bind succeeds, workers reach the listener, setup stalls four minutes | holds: rounds 3/4; 240 s at the default `setup_timeout` of 120, which PUBLISH does not change |
| A15 | R/lnk_publish.R:190–191 | each candidate must bind, then refuse a `localhost` connection | holds: code order |
| A16 | R/lnk_publish.R:191–192 | bind tested first, so the probe never connects to another pool's master | holds: a pool's wildcard bind makes ours fail on both platforms, so `next` comes before the connect |
| A17 | R/lnk_publish.R:193–194 | `@param` / `@return` | holds |
| A18 | R/lnk_publish.R:206 | "no free port for the aws pool among N tried" | holds: N = `length(candidates)`; `sample.int` draws without replacement |
| A19 | test-lnk_publish.R:177–178 | helper: listener on 127.0.0.1 alone, OS-chosen port, killed when `env` ends | holds: python binds `('127.0.0.1', 0)`; `sh -c '… & echo $! > pid'` under `wait = TRUE` returns once sh exits; `withr::defer(pskill)` |
| A20 | test-lnk_publish.R:180 | skip "python3 not on PATH" | holds (`Sys.which`) |
| A21 | test-lnk_publish.R:203–204 | held port, as another pool's master would hold it | holds: a `serverSocket` held to `env` |
| A22 | test-lnk_publish.R:213 | skip "no port to hold" | holds |
| A23 | test-lnk_publish.R:216 | test name: the pool's port is one no other listener holds | holds: asserts `lo` and `held` are passed over; ran green |
| A24 | test-lnk_publish.R:219–220 | free port checked, not assumed | holds: `open_now()` repeats the function's two tests |
| A25 | test-lnk_publish.R:232 | skip "no free port in the range to test with" | holds: `Filter(...)[1]` is NA when none passes |
| A26 | test-lnk_publish.R:238 | test name: pool starts where parallel's own port is taken | holds: sets `defaultClusterOptions$port <- lo`; restored by `defer` |
| A27 | test-lnk_publish.R:241–243 | default port taken: stall `setup_timeout` then "workers failed to connect" on macOS, bind fails at once on Linux | holds: round 4 verification; `setup_timeout` pinned to 10 |
| A28 | test-lnk_publish.R (7 sites) | `info = r$out` on `expect_equal` / `expect_false` | holds: both accept `info` (testthat 3.3.2, probed with a multi-line vector); no `expect_gt`/`lt` |
| A29 | presence_range_515/README.md:7 | write-up cites "The decisions in force" | holds |
| A30 | wsg_species_presence_map.R:19 | rules the review chose: "The decisions in force" | holds: the record rules sit there |
| A31 | research/README.md:50 | row lists first run's 351 flags, codes, measures, decisions in force (eleven waiting, #590), tracker, lifts | holds: matches the file's sections; #590 is titled "Settle eleven salmon and steelhead presence cells…" |
| A32 | species_presence.md:3 | Verified 2026-12-06; record counts dated 2026-10-31, 2026-11-23, 2026-12-04 | holds: stamp.txt of 402, 501/after, 542 |
| A33 | species_presence.md:3 | Issues list (#497/#501 RB and ST; #515/#590 literature; #582) | holds |
| A34 | species_presence.md:3 | bcfishobs 375,962 rows at the first run | holds: 402 stamp |
| A35 | species_presence.md:3 | 121 added, 11 removed, 86 kept, 138 pending | holds: tracker `table(decision)` |
| A36 | species_presence.md:3 | of 223 flagged on 2026-12-04, 85 kept and 138 kokanee | holds: 542 disagreements (223) merged with the tracker: keep 85, pending 138 (all KO) |
| A37 | species_presence.md:7 | overlay 136 = 119 added, 11 removed, LARL GR and UTRE CH kept absent where the copy marks them, 4 `ko` | holds: overlay reasons; copy has `gr=t` LARL and `ch=t` UTRE |
| A38 | species_presence.md:7 | a `t` puts a modelled species in the model (KO paused) | holds (substance unchanged) |
| A39 | species_presence.md:16 | first answer five records, revised before any code | holds (base text) |
| A40 | species_presence.md:16 | each flag carries record, year and source counts | holds: cells.csv columns |
| A41 | species_presence.md:23 | 74,495 by source, 75,739 with `source_ref` | holds: numbers unchanged from base |
| A42 | species_presence.md:31 | 351 of 3,198 flagged, 2026-10-31 | holds: 402 stamp |
| A43 | species_presence.md:48 | 12 with no record, incl. UDEN's six and KTSU CH/ST | holds: 402 disagreements (DRIR CH, KTSU CH/ST, BBAR SK, TAYR ST, CARP KO, UDEN ×6) |
| A44 | species_presence.md:48 | other 12: releases 8 (LPRO RB 90) or undated 4 | holds: releases VICT DV, CLRH/DUNC/LNTH/THOM CT, BULL GR, LPRO/UPET RB; undated UEUT BT/CT/DV, GUIC DV |
| A45 | species_presence.md:50 | 82 / 89 / 156; 238 since 1990 | holds: 156 recomputed; others unchanged from base |
| A46 | species_presence.md:50 | KO 92 of the 156 large cells | holds: 92 KO absent cells with ≥ 5 counting records |
| A47 | species_presence.md:50 | KO "recorded in 137 groups" | **false**: 140 groups hold counting KO records (137 absent + KOTL, NATR, PARS); the measures table says 140 |
| A48 | species_presence.md:50 | median 11; 52 of the 137 hold releases | holds: median 11, 52 |
| A49 | species_presence.md:50 | a promoted absent cell breaks streams but is not classified | **false** for the 2 CT promoted cells (CT not modelled; tracker "changes nothing") |
| A50 | species_presence.md:50 | no group promotes ST; 17 of 34 single-record | holds: presence_groups lacks ST; summary.csv ST 34 / 17 / 0 |
| A51 | species_presence.md:50 | Mackenzie's 29 flags, 7 salmon or steelhead | holds: numbers unchanged from base |
| A52 | species_presence.md:54 | 132,502 records; 157 codes at the first run | holds: 402 stamp |
| A53 | species_presence.md:67 | alias rows read since #470; the decisions settle all four | holds: FINA ST keep, UFRT ST keep, MFRA BT add, VICT DV add |
| A54 | species_presence.md:71 | operator's first look; Bonnington before the end of the last ice age | holds: base wording (round 1 fix) |
| A55 | species_presence.md:71 | measures, judges none; rules set from these numbers | holds |
| A56 | species_presence.md:90 | range sources read for six cells; McPhail 2007 not held; Watersheds not read, codes overwritten; neither layer independent; E-Fauna not done; no table | holds: presence_range_515 README; base "Not yet done" |
| A57 | species_presence.md:94 | 2026-11-23: "the cells rainbow trout's return raised" | **misattributed** for 8 of 16 (8 BT on DV, CT FINL/LOMI were first-review pending rows) |
| A58 | species_presence.md:94 | six confirmed from the literature 2026-11-29 (#515) | holds: 6 `#515` keep rows dated 2026-11-29 |
| A59 | species_presence.md:94 | provisional; five-record bar dropped | holds (base) |
| A60 | species_presence.md:97 | barrier rule: 216 records, 5 of 37; 50 past a thin falls; 1,004 (613 coho); 36 of 37 | holds: base numbers, wording only tightened |
| A61 | species_presence.md:98 | elevation: 19 = 16 Sustut + 3 data errors in the link exclusions file | holds: observation_exclusions_link.csv, 3 rows with matching notes |
| A62 | species_presence.md:99 | ST/SST/WST count as RB where RB present; RB never ST; 58 %, 348 | holds: CLAUDE.md #501 status; base numbers |
| A63 | species_presence.md:101–104 | 168 cells; strong 39, some 55, one site 50 (17/10/23) | holds: base; 39+55+50+20+4 = 168 |
| A64 | species_presence.md:105 | CMY 20 unmarked; eleven on #590 named | holds: tracker stories; #590 table lists the same 11 |
| A65 | species_presence.md:106 | 4 with no records; TURN ST absent from the literature | holds: TURN ST keep #515, "steelhead do not reach the Mackenzie" |
| A66 | species_presence.md:107 | FINA/UFRT ST stay absent 2026-11-23; WST counts as RB where present | holds: tracker stories |
| A67 | species_presence.md:110 | GR LARL and ten WCT unmarked 2026-11-01 | holds: 10 WCT keep rows + LARL GR |
| A68 | species_presence.md:111 | BT added 2026-11-23 (8 on DV; MFRA on one sea-run record) | holds: tracker; ABT 2001 |
| A69 | species_presence.md:112 | CT FINL/LOMI kept absent 2026-11-23 | holds |
| A70 | species_presence.md:113 | RB removed LPRO/UPET; LPRO DV promotes RB for breaks | holds: copy LPRO `dv=t` |
| A71 | species_presence.md:114 | RB kept absent CRYL/UFRT/TUTR; key vs layer; 35 Liard groups, 15 in the copy | holds: tracker stories; CLAUDE.md #534 facts |
| A72 | species_presence.md:115 | CT kept present CLRH/DUNC; DUNC WCT 9 to 10; CT rests on copy and literature | holds: 501/after DUNC WCT `n_kept` 9, 542 10 ("link survey (1)"); DUNC CT 1 record, 1 release |
| A73 | species_presence.md:117 | the 24 present-without-record cells, partitioned | **incomplete**: accounts for 22; CT CLRH and DUNC omitted |
| A74 | species_presence.md:119 | six #515 cells keep the copy's values, no overlay row, no token | holds: copy check, no overlay rows for those keys |
| A75 | species_presence.md:119 | 223 flagged: 85 keep (79 + 6), 138 pending | holds (as A36) |
| A76 | species_presence.md:123 | 356 rows; refresh rules; a decision agreeing with the copy has no row (QUES ST, VICT DV) | holds: 86 agreeing decisions have no row, 132 disagreeing all have one; the only add/remove without a row are QUES ST and VICT DV |
| A77 | species_presence.md:125 | no run reads the tracker; not under `files:` | holds (base) |
| B1 | repo outside planning | citations of removed headings ("The first review", "The second review", "The six cells left to the literature", "Not yet done", "Not carried out") | holds: `git grep` finds none outside `planning/`; all 5 quoted citations name existing headings |
| B2 | repo | copies of the stall/bind behaviour | holds: NEWS, roxygen and test comment all qualify macOS vs Linux; RUNBOOK §6d and the habitat_publish.R header never name the port |
| B3 | CLAUDE.md #472 status | overlay "122 departures" | holds as dated history (2026-11-18) |
| B4 | repo | 223 / 85 / 138 split | holds: only in species_presence.md |
| B5 | NEWS #515 bullet; CLAUDE.md #534; presence_check_501/README | kept and removed cells | holds: NEWS and #534 agree; the 501 README's "6 on #515" is dated |
| B6 | CLAUDE.md 2026-11-01 Owed | TURN ST, CT CLRH, DUNC to the literature | holds as dated, superseded by the #534 status |
| B7 | data-raw/habitat_variants_build.R:1110 | same unchecked port | accepted tradeoff (#591), out of scope |

Size: 77 (A) + 7 (B) = 84 items; 4 fail (A47, A49, A57, A73).
