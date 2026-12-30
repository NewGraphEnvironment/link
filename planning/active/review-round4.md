## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows and evidence blocks skipped; in the first three, paragraphs over 500 characters cut there), plus "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it"; the other 23 of 39 not read.
- code-check-r.md: "Regenerated binaries churn git even when nothing changed"; the other 141 not read. code-check-shell.md: none of 79 read. code-check-spatial.md: none of 103 read (the diff adds prose and one Python script).
- index, diff and changed files read from file.

## Findings

All three are in the two texts not yet published. The committed files hold: nothing in planning/backlog.md, task_plan.md or findings.md was found false, batch 72 included.

- **[severity: fragile]** drafts `pr_body.md`:9, the #487 bullet: "has happened again on three dates since it was filed" is false. #487's body records three (2026-11-18, 2026-11-24, 2026-12-07), but the repository holds a fourth: on 2026-11-23 `default`'s NASR build stalled twice in the same statement, from 15:54Z and from 22:04Z (`data-raw/logs/snap_tie_478/stalled_before_default_NASR.log` and `stalled2_before_default_NASR.log`; the #478 archive's README names #487 for it). The sentence turned "its body records" into "has happened". `task_plan.md`:34 says "records its failure again", so it holds as written. Say "its body records it again on three dates", or "on at least four dates" and name 2026-11-23.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** drafts `archive_readme.md`:3: "places every issue that was open at the freeze (23) in a move, a batch, a single or a track" is false for one of the 23. The frozen set includes #705, which `planning/backlog.md` names once, at line 358, as the pass's own issue, and puts in none of the four. 22 are placed that way. `task_plan.md`'s "Placed count" has it right ("19 placed before this pass, three placed here, #705 the pass's own"). The next sweep reads this file as the record of the count.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** drafts `pr_body.md`:19, the test plan's line on shared files: "Four pairs of moves share files, each a clash and none a wait" is not what the check printed. Run again, the backlog script lists six pairs that share a file. The two left out, 17 with 25 and 17 with 53, share `CLAUDE.md` and are marked free, and 17 does wait on 53. The box is accepted as run; the sentence beside it is the false part. "Four pairs of moves clash on shared files, and no wait comes from a clash" holds.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

None of the three hits a fix made since round 3.

## The set

104 statements: (a) 32, (b) 32, (c) 40. Each source was reread in this round.

### (a) Changed since round 3, and every copy (32)

| # | statement | source reread | verdict |
|---|---|---|---|
| 1 | findings.md: five of 54 fail, four only until the checksum is rewritten | `test-lnk_config.R` run on a copy both ways: 5 of 54 with the checksum stale, 1 of 54 with it rewritten | held (the other five test files not re-run) |
| 2 | findings.md: 337,747 bytes, 2,251 lines, 118 sections of 292,122 bytes, 68 paragraphs and 8 list items | recounted | held |
| 3 | findings.md: two passages of batch 72 found short again after a rewording | rounds 1 to 3 | held |
| 4 | the gate's summary, rounds 1, 2 and 3 | the three rounds' findings | held |
| 5 | the batch now sends the plan to #697's own list | batch 72 | held |
| 6 | what else moves the km, rounds 2 and 3 | the two rounds' findings | held |
| 7 | the batch keeps the instruction alone | batch 72, point (1) | held |
| 8 | head of move 54, "If we do it" | #695, #689 | held |
| 9 | head of move 54: about 338 KB, most of it history, most releases add more | the count; 35 of the last 45 steps between release tags grew the part above the marker | held |
| 10 | task_plan.md: 118 sections, each checked before it goes | the count; #695 | held |
| 11 | ranked top three, with reasons | batch 25's four builds; the knowledge repository's open retune; #418 | held |
| 12 | one issue records its failure again: #487, on three dates | #487's body; the other open issues' bodies searched | held as "records" (finding 1 is the draft's stronger wording) |
| 13 | by the recurrence rule it goes above all three | the sweep's own rule | held |
| 14 | next step a plan from a stalling run; the builds are where one can be caught | #487's reading of 2026-11-18; the tracks line | held |
| 15 | no token moves; both tuned files stay as they are | #697's edit; the fill and the token test not re-run | held on round 3's run |
| 16 | of six test files one fails: one test, and four until the checksum | as 1 | held, same limit as 1 |
| 17 | the vignette's check fails; cached data and figure rebuilt | the `tuned-load` chunk; `data-raw/readme_figure.R` reads the cached file | held |
| 18 | the evidence merged; the batch cites that commit | the commit d32fe530, 2026-12-28 | held |
| 19 | link's test stops at 13.49 %; the batch puts it beside the question | `research/habitat_scoring.md`, step 5; the gate | held |
| 20 | so does the published evidence against 15 % | the gate, which now points to #697's list | held, by that pointer |
| 21 | 68 paragraphs and 8 list items, some steps still open | recounted | held |
| 22 | the `**Verified:**` block's clause on five tests | as 1 | held |
| 23 | `## Order` row 74: most moves add to it | round 3's count of eight ticked moves that did not | held |
| 24 | batch 74, point (2) | recounted | held |
| 25 | `backlog_edits.py` holds the same text | run on origin's file, with the two numbers put in: byte for byte planning/backlog.md | held |
| 26-27 | #712 carries batch 72; #713 carries 73 and 74, "Why here" included | every line of each section found in the live body | held |
| 28-29 | the heads of #712 and #713 | equal to findings.md, line for line | held |
| 30-31 | #502 and #537 carry batches 25 and 34 | every line found in the live body | held |
| 32 | no sentence still states an old version | searched for the six old wordings: only the reviews and past archives hold them | held |

### (b) The two drafts (32)

| # | statement | source reread | verdict |
|---|---|---|---|
| 33 | PR body: every issue open at the freeze is placed, so the next move can be started | the frozen set; the next free move is #712 | held (#705 as the pass's own) |
| 34 | #697, #695, #689 in no move; move 17 at a value about to be decided | origin's file | held |
| 35-37 | move 53, the owner decides, move 17 waits on it | the rows; batch 72 | held |
| 38 | move 54 | the row; batches 73 and 74 | held |
| 39 | batches 25 and 34 corrected; the old flow table renamed aside and kept | #687; batch 25 | held for the host that holds that load whole, which is the table the owner's decision is about |
| 40 | closes no issue but its own | the diff; #705 | held |
| 41 | #707 and #711 filed after the freeze | their times against 18:25Z | held |
| 42 | #487 happened again on three dates since it was filed | #487; `data-raw/logs/snap_tie_478/` | false (finding 1) |
| 43 | it stays on the speed track; its next step | the tracks line; #487 | held |
| 44 | Closes #705; Bump: none | `planning/` alone changes, and it is left out of the build | held |
| 45 | every one of the 23 is placed | each number found in the file | held (#705 as the pass's own) |
| 46 | every open move ticks on a copy | five moves ticked on five copies | held |
| 47 | four pairs share files, none a wait | the backlog script's lanes | false (finding 3) |
| 48 | the four bodies match the file | as 26 to 31 | held |
| 49 | the scan reads clean | the two drafts and the added lines searched here | held |
| 50 | no code changes; the package's tests not run | the diff | held (the one script is a planning file) |
| 51 | README: every issue in a move, a batch, a single or a track | planning/backlog.md:358 | false (finding 2) |
| 52 | two moves, three batches, closes nothing | the diff | held, bar #705 itself |
| 53-55 | moves 53 and 54, and move 17's wait | the rows | held |
| 56 | what was corrected, and why | the diff; #687; #332, #694, #700 | held |
| 57 | parked at 0.122.0, built at 0.126.0 | `DESCRIPTION`; the merge | held |
| 58 | #702 merged, and what the draft said of it taken out | its merge time; no mention left in planning/backlog.md | held |
| 59 | #707 and #711 wait for the next pass | the `**Verified:**` block | held |
| 60 | twelve defects in three rounds, eight in batch 72 | rounds of 4, 2 and 6 findings; 4, 2 and 2 in batch 72 | held |
| 61 | four in text an earlier round had rewritten | both of round 2's; two of round 3's | held |
| 62 | most were a limit dropped or a cause added | the twelve findings: at least seven | held |
| 63 | the third round checked every sentence the pass wrote | round 3's 263, and the four places it reread after | held |
| 64 | two passages were cut | findings.md; the diff | held |

### (c) Batch 72, whole (40)

| # | statement | source reread | verdict |
|---|---|---|---|
| 65 | carried by move 53, #712 | the row; #712 | held |
| 66 | Touches covers what the prose edits | the prose; the old value searched for across the repository | held |
| 67 | 0.1049 to 0.15, exactly; the others stay | #697 | held |
| 68 | five bundles read `default`'s file | the `extends:` lines and each `files:` | held |
| 69 | `default_tuned` and three more keep 0.1049, by the fill | both tuned files; #697 | held |
| 70 | `config_hash` moves for all nine | the bundles; `default`'s checksum entry | held by reading |
| 71 | no output token moves | #697 changes a rearing cell only | held on round 3's test |
| 72 | the test's table of departures gains one | the one test left failing | held |
| 73 | three rearing cells in a check of their own; no spawning row | the register on main: three bull trout rows, all rearing | held |
| 74 | the vignette stops once the cell differs | the `tuned-load` chunk | held |
| 75 | its check, sentence, km and the figure change | vignettes/pars-habitat-connectivity.Rmd; `data-raw/readme_figure.R` | held |
| 76 | PARS measured on one segmentation, the two scripts after | `data-raw/wsg_vignette_data.R` stops unless the segments match | held |
| 77 | (1) reads wet; #687 reloads before a new build | `default_tuned`'s config; #687's first box | held |
| 78 | its thresholds do not move; the cache is from 0.105.0 | `builds` in `pars_tuned.rds` | held |
| 79-80 | settle first; if built, the reload comes first | #687; batch 25 | held |
| 81 | the share is read from two builds at one commit | an instruction; no cause left in it | held |
| 82-83 | (2) `tuned_schemas`; left alone, the old km again | the script | held while those schemas exist, as rounds 1 and 2 found |
| 84-85 | (3) four other files rewritten; commit two | three other `saveRDS()` calls and `pars.gpkg`; six files in the directory | held |
| 86 | README.md's row and PARS km | README.md:40 and 54 to 59 | held |
| 87 | RUNBOOK.md's comparison in PARS | the `mad` against `cw` passage | held |
| 88 | the question | #697 | held |
| 89 | the evidence reads both ways; the list goes to the owner as it stands | #697's five bullets | held |
| 90 | about 13.5 % and not beyond, 8 against 25, both species together | step 5's table; #697 | held |
| 91 | not settled for bull trout alone past 10.5 % | #697 | held |
| 92 | yes, no, or wait for seven more sources | the knowledge repository's issue on them, open, seven listed | held |
| 93-95 | what a yes, a no and a wait do | the file's rules on waits and ticks | held |
| 96 | another value goes into the register first | #697 | held |
| 97 | cited at the merge commit, not the branch commit | #697's links; d32fe530 | held |
| 98 | 13 words under, 2,987 of 3,000; the basis goes in the other file | the research check, run again; `research/habitat_baselines.md` | held |
| 99 | a before-and-after build, as batch 43's | batch 43 | held |
| 100 | move 17 waits on this move | its row | held |
| 101 | published maps keep the old value until an export | the export's rules | held |
| 102 | closes when | #697 | held |
| 103 | members | #697, open | held |
| 104 | `## Order` row 72 | batch 72; its gate | held |

## Does the mechanism reach a place the set leaves out?

One: the archive's README will carry the review's count, which this round moves. "The first three review rounds" stays true as worded.

Private text: the two drafts and the lines added since round 3 were searched for home-directory paths, addresses, machine names, connection details and credentials. None found.
