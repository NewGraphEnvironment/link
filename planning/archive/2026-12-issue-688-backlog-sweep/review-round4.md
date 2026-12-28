## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms (table rows skipped), "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present"; 23 other headings not read.
- `code-check-shell.md`: "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list grows between pages", and two on `s3cmd` and `aws s3` output; 71 other headings not read.
- `code-check-r.md`: "A database driver's value is not a base R type — and it fails twice" (first part), "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", and five more that a keyword search returned and this diff does not use; 132 other headings not read.
- `code-check-spatial.md`: three headings a keyword search returned, none of them about anything this diff uses; 100 other headings not read.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** `planning/backlog.md:866-867` (source `planning/active/backlog_edits.py:36-37`; the same text is in #502's body), inside an earlier fix (passage 3) — the bucket no longer holds "the load the December builds read" for the Fraser. For that drainage its earlier versions are another build.
  - Listed live: 41 of the 43 monthly parts still have the version that was live in the 2026-10-24 build. The two Fraser parts (`part-100`, both sources) do not. Their oldest version is dated 2026-11-14.
  - wet replaced those two parts on 2026-11-14 (wet#163's archive README: "drainage 100's monthly parts for both sources"), so the versions they replaced expired in mid-December.
  - The two builds differ there. The same README records routed flow remade to place the Nechako Reservoir, and the default source moved on 59,206 segments, almost all in LEUT, LNRS, UEUT and UNRS.
  - Round 1's "the 2026-11 rebuild was byte-identical" is about a later rerun (2026-11-27, wet#208), not this build. Round 3 left the two parts as not checked.
  - Why it matters: a session that finds no side table takes the pick from the bucket and labels it the 2026-10-24 load. In the Fraser it then counts against a flow no December build read. The only exact copy known is a database that still holds that load.
  - Fix: say that the bucket's versions stand in for that load everywhere but the Fraser (`part-100`), where they are the 2026-11-14 build. So a database that still holds the 2026-10-24 load is copied before anything is dropped. Correct `findings.md:28` with it, then rewrite #502's section from the file.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `planning/backlog.md:882-884` (source `backlog_edits.py:51-54`; #502's body; #687's body, "mixes two changes: count both together"; `findings.md:57`; `task_plan.md:30`; `review-plan.md` item 6) — old against new mixes three changes, not two.
  - Between the 2026-10-24 load and the 2026-12-27 build lie the Nechako routed rebuild (2026-11-14), the blended water balance (live 2026-12-15) and the flow at the segment (2026-12-27).
  - Why it matters: the count is to name what it mixes "and said so". As written, the reservoir groups' change would be reported as the water balance's.
  - Fix: name the three in every copy.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** `planning/backlog.md:883` (source `backlog_edits.py:53`; #502's body) — the count is defined as the segments that cross one of the bundle's discharge **floors**, but these bundles also have ceilings, and a flow that falls below a ceiling gains habitat.
  - `default`'s `parameters_habitat_thresholds.csv` sets `rear_mad_max` at 100 (CH), 40 (CO), 60 (ST) and 40 (WCT) m³/s, and WCT `spawn_mad_max` at 59.15. `default_tuned`'s table has the same values. Every group in the five wet bundles is on `mad`, so the ceilings act. #690 measures them leaving out river main stems.
  - Measured on the published parts, the build live on 2026-11-28 against the live one, annual pick, before any gradient, access or fill test: 130 segments cross 40 m³/s, 150 cross 60 and 70 cross 100. At 40 every one falls below the ceiling. For scale, 1,859 cross the 0.46 floor.
  - The near-river pairs are a second gap. A river that crosses 1 or 3 m³/s moves the segments near it, whose own flow need not cross anything.
  - Why it matters: a count of floors alone reports habitat lost and leaves out the main-stem habitat gained, on the kind of line the new build changed. "The plan may choose better" does not say that anything is missing.
  - Fix: "crosses one of the bundle's discharge limits (floor, ceiling or near-river minimum)".
  - Not one of the passages earlier rounds changed.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `planning/backlog.md:868` (source `backlog_edits.py:38`; #502's body), inside an earlier fix (passage 3) — "With none of these left the count cannot be made" is still false.
  - wet's build tree is a fourth source. The checkout that ran wet's BUILD keeps it, untracked, under `data/publish/discharge/fwa/v1/`. The copy on this machine is the 2026-11-28 rerun. All 43 of its monthly parts have the md5 of the bucket's versions from before 2026-12-15, and they do not expire.
  - It has the same gap for the Fraser as the first finding.
  - wet#379's plan also set the build before the live one (2026-12-05) aside whole.
  - Why it matters: after mid-January a session is told to write in #687 that the count is impossible while the parts are on disk.
  - Fix: name wet's kept build tree, and say "none of these found" rather than "cannot be made".
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `planning/backlog.md:864-865` and `:861` (source `backlog_edits.py:31,34`; #502's body; `task_plan.md:48`; `findings.md:35`) — the hosts' state is asserted from one database. A third repository has already reloaded this table.
  - wet's own move did it on 2026-12-27. wet#379's archived plan ticks "The loaded Postgres table the network join reads is dropped and loaded again from the live build", and wet's tracked network-join report prints that table's comment with the 2026-12-27 build. It names no side table.
  - `findings.md:26-27` records a local database with the full table whose builds read the 2026-10-24 load. So by the two records the hosts now differ, and the old flow survives in fewer databases than the text implies.
  - Two things follow. A session looking for "the side table that session left" searches the two repositories named and not the one that did the reload. And while a dispatcher and a persistent worker hold different loads, a run does not go ahead without a warning: `worker_prep.sh` refuses it.
  - Why it matters: together with the first finding, the remaining old load is the one exact copy known, and the text presents the copy as one source among several.
  - Not read here: any database. This rests on the two repositories' records.
  - Fix: say that wet's own move reloaded one host on 2026-12-27 and names no copy, and that a host still on the old load is copied first, whatever else is done. In the sentence on warnings, say "hosts that hold the same old load".
  - **Rule:** code-check.md "The probe is broken before the world is"

Private text: searched the added lines for addresses, home paths, ssh targets, email-like strings and credentials, with a positive control; none found.

## Mechanism

The same as round 3's, one step on: **a source is named without checking that it is the thing it stands for.** The bucket's old versions stood for a build, floors stood for limits, one database stood for the hosts, and two named changes stood for all of them. The set below was built by position, so these came from reading every member, not from a search for absence words.

## The operator's walk

| case | what steps (1) to (4) do | verdict |
|---|---|---|
| Nobody reloaded, annual pick held | (1) old, (2) copy, (3) drop, (4) `; subset`, so the script, which loads once the table is gone | held; the count it then makes has findings 2 and 3 |
| Nobody reloaded, full load held | the same, with the full call in (4) | held |
| Reloaded, side table left | the pick from it, then the next host | held |
| Reloaded, no side table, another host still old | the pick from that host before its own reload | held, and by the records this is the state now |
| Reloaded everywhere, no copy, before mid-January | the pick from the bucket | **wrong for the Fraser** (finding 1) |
| Reloaded everywhere, no copy, after that | told the count cannot be made | **wrong** (finding 4) |
| Dispatcher | reloads first; the study-area run reads its load once and passes it to every host | held |
| Persistent worker on the same old load | runs with no warning | held |
| Persistent worker on another load than the dispatcher's | refused at prep; the refusal names the script, which the old table refuses too, but the batch says by hand | held; the "no warning" sentence does not cover it (finding 5) |
| Cloud host | loads at prep, exits on another build than the dispatcher's | held |

## The set

**Size: 94 members, each with a verdict.** A is 47: the added lines of `planning/backlog.md`, split by script at sentence ends and semicolons, and in the `**Verified:**` paragraph also at `·` and at each new claim, numbered in file order. B is 47: each copy elsewhere of a fact in A, taken by walking the files and bodies named in the task. "GitHub" means read live in this round. The changed copies in #502 were compared with the file by script and are equal, so each verdict in A holds for #502 too.

### A. The added sentences

| # | member | source opened | verdict |
|---|---|---|---|
| 1 | 21 open issues | the frozen set counted (21); GitHub's open list less #689, #690 and PR #691, all created later | held |
| 2 | #687 the one unplaced, no comments; the placed bodies read | GitHub: 0 comments | held; which bodies were read cannot be tested |
| 3 | the premise at d0045d3c, link 0.117.1 | `git log`, `DESCRIPTION` | held |
| 4 | five bundles read wet; the script exits where any load is present | all ten `config.yaml` files (three set `wet`, two extend `default_tuned`, no other sets it); `discharge_wet_load.R`, `lnk_preflight_discharge()`'s `ok` | held |
| 5 | wet's loader refuses a table without `area_source` | `wet_db_load()` at v0.4.7 and on main: columns compared before the delete | held |
| 6 | no host reloads it unasked; #687 open | the script, both prep scripts; GitHub | held |
| 7 | v0.4.7 reads the new manifest | v0.4.7's `wet_catalog()` run on it: 512 parts, 43 monthly | held |
| 8 | the search named | run again: the same subject, plus three wet issues and one in a fourth repository | held |
| 9 | the same reload open in two, the same table | fresh#420, knowledge#541; a third repository reads the published parts through a reader | held |
| 10 | the retune waits on the build, owed since #601, named by no issue here before | knowledge#348 and knowledge#491; #601's archive README; a search that covers comments finds only #502 | held |
| 11 | three outside waits still open | GitHub: crate#66, fwapg#36; the habitat layer #332 | held |
| 12 | fresh v0.67.0 latest, pin v0.62.0, no issue asks for more | GitHub's latest release; `DESCRIPTION`; every open body searched for later pins | held |
| 13 | every move in move 17's `waits on` ticked | parsed from the table: 21 of 21 | held |
| 14 | so it waits on the operator's word alone | the row's state | held |
| 15 | no open move claimed, no pull request open | origin's branches; GitHub: PR #691 was opened at 04:06 UTC on 2026-12-28, after the read | held at the read |
| 16 | #332 claimed, planned, not built | origin's branch: one commit, its planning baseline | held |
| 17 | two research files flagged | the research check run over `research/` | held |
| 18 | the pass's own issue, #688 | GitHub | held |
| 19 | no umbrella filed | GitHub's open list | held |
| 20 | move 17's row: 3 issues | batch 25's members; #389 closed | held |
| 21 | batch 25's `## Order` row: 3, and its decisions | the members and the prose | held |
| 22 | the Touches line | the two research files exist; the four "new" directories do not | held |
| 23 | the gate watches `R/lnk_discharge.R`; merged 2026-12-26, PR #685 | `data-raw/pretest_inputs.csv`, `pretest.R`; the move's row | held |
| 24 | the `default_mad` run reads wet, so the reload comes before its gate | `default_mad/config.yaml`; the gate models groups under the bundle | held |
| 25 | may be done alone; no warning on dispatcher and workers; cloud hosts stop at prep | `study_area_run.sh` (the gate prints the comment), `worker_prep.sh`, `cypher_prep.sh` | held where the hosts hold one load; see finding 5 |
| 26 | 20,497 segments, uploaded 2026-12-27 | wet's NEWS 0.16.0; the bucket's dates (08:22 to 08:23 UTC). wet's review adds that the value changed on 20,186 of them | held |
| 27 | the steps are in order | the walk above | held |
| 28 | the comment names the load | `COMMENT ON TABLE` in both versions of the loader | held |
| 29 | two others have the reload open, one may have done it | the two bodies; wet#379's archive | **incomplete**: a third did it (finding 5) |
| 30 | the three sources; 30 days; to about 2027-01-14 for the December builds' load | lifecycle rule on `discharge/` (30 days); 116 versions of 43 parts; wet#163's README | 30 days and the date held; **false for the Fraser** (finding 1) |
| 31 | with none of these the count cannot be made | wet's kept build tree, md5 against the versions' ETags | **false** (finding 4) |
| 32 | the pick's predicate, about 4.5 M rows; parts replaced in place | `.lnk_discharge_sources()`; 4,532,843 rows counted in both builds; `wet_catalog()`'s documentation | held |
| 33 | read the manifest, drop by hand; a failed load leaves no table | create and load are one transaction in both versions | held |
| 34 | the script alone does not reload | its `current` test, `--force`, `--expect-load` | held |
| 35 | load back what the host held | the walk | held |
| 36 | `; subset` marks a part; the script restores the annual pick | the comment's `sprintf()`; `months = 0, pick_only = TRUE` | held |
| 37 | otherwise every month and source; only the full call restores it | the loader's defaults; the live manifest has one scenario, `historical` | held |
| 38 | dispatcher first; a worker's prep only checks | `worker_prep.sh`: no load call in it | held |
| 39 | a cloud host loads at prep and stops on another build | `cypher_prep.sh`, the script's exit 1 | held |
| 40 | an export takes the flow from the table as it is now; `matches` reads false | `.lnk_export_discharge_stage()`, `.lnk_export_wet_load()` | held |
| 41 | the December builds read the 2026-10-24 load, before the blended balance | the live habitat manifest (`default_tuned_parent`); the other two not re-run, nothing contradicts; the bucket's 2026-12-15 dates | held |
| 42 | the count: floors, both changes | the bundles' thresholds; wet#163; the published parts | **false** twice (findings 2 and 3) |
| 43 | the plan may choose better | an allowance | held |
| 44 | the gate question; owed since #601; reads wet; the retune waits | #601's README, `default_minimal_mad/config.yaml`, knowledge#348 | held |
| 45 | if not, the plan files it | an instruction | held |
| 46 | #332 plans rows; any change voids a record; so it merges before the gate or after the runs | its plan on its branch, Phase 1; `PRETEST_RULES` and the record check | held |
| 47 | Members: #490, #510, #687 | the row, the Order row, #502's table | held |

### B. The copies elsewhere

| # | member | source opened | verdict |
|---|---|---|---|
| 48 | `backlog_edits.py`: its seven edits | run on a copy of origin's file: equal to the committed file, and a second run refuses with exit 1 | held as a copy; carries all five findings |
| 49 | `findings.md`, "The edits": seven edits, refuses its own output | the same run | held |
| 50 | checks: move 17 builds a wet bundle | as 24 | held |
| 51 | checks: which bundles | as 4 | held |
| 52 | checks: the script exits | as 4 | held |
| 53 | checks: the old table is refused | as 5 | held |
| 54 | checks: the pinned release reads the build | as 7 | held |
| 55 | checks: the script restores the pick; its message names the full call | the script | held |
| 56 | checks: a database holds the full table, 7,906,976 and 4,532,843 rows | not re-run; the second number equals the count in the published parts | nothing contradicts |
| 57 | checks: which load the December builds read | as 41 | held for one, nothing contradicts for two |
| 58 | checks: 30 days; 30 parts replaced on 2026-12-15, 13 on 2026-12-27 | the listing, counted | held; silent on the two replaced on 2026-11-14 (finding 1) |
| 59 | checks: blended balance live since 2026-12-15 | wet's NEWS; the bucket | held |
| 60 | checks: the `default_minimal_mad` run is owed | as 44; `CLAUDE.md` | held |
| 61 | checks: an export after the reload mixes loads | as 40 | held |
| 62 | checks: what each host does | as 38, 39 | held |
| 63 | checks: `pretest_inputs.csv` voids a record | as 46 | held |
| 64 | checks: #332 plans rows there | as 46 | held |
| 65 | checks: open work elsewhere | as 8, 9, 10 | held for open issues; the reload already done is not in it (finding 5) |
| 66 | `findings.md`, #687's first edit | #687 live | held, equal |
| 67 | `findings.md`, #687's second edit: "mixes two changes" | #687 live, equal; wet#163 | **false** (finding 2) |
| 68 | `findings.md`, #502's head | #502 live | held |
| 69 | `findings.md`, the #332 comment | GitHub, equal | held |
| 70 | `findings.md`, the two sibling comments | GitHub | held |
| 71 | `findings.md`, the research issue's text | #689 live, equal | held |
| 72 | `task_plan.md`: move 17 stays waiting; the gate question; #687 joins batch 25 | the row; as 44 | held |
| 73 | `task_plan.md`: the script restores the pick alone | as 36 | held |
| 74 | `task_plan.md`: `--force` stops on the old table | as 34 | held |
| 75 | `task_plan.md:28`: without the copy "or those" the count cannot be made | as 30, 31 | **false** (findings 1 and 4) |
| 76 | `task_plan.md`: an export after the reload | as 40 | held |
| 77 | `task_plan.md:30`: mixes two changes | as 42 | **false** (finding 2) |
| 78 | `task_plan.md`: the waits, the pin v0.62.0, no pull request open | as 11 to 15 | held |
| 79 | `task_plan.md`: #332's rows and the gate | as 46 | held |
| 80 | `task_plan.md`: research check, two files | as 17 | held |
| 81 | `task_plan.md:48`: two other repositories, one table per database, copy first | as 29 | the advice held; the state **incomplete** (finding 5) |
| 82 | `task_plan.md`: 21 frozen, 19 placed, #687 placed, #688 its own | counted | held |
| 83 | `progress.md`: 7 edits, 21/21, both #687 asks edited, #689 filed | the script run; GitHub | held |
| 84 | `review-plan.md` items 1, 2, 3, 4 | as 9, 32, 40, 38 | held |
| 85 | `review-plan.md` item 6: crosses a floor, both changes | as 42 | **false** as a method (findings 2 and 3) |
| 86 | `review-plan.md` items 8, 10, 11, 12 | as 23, 25, 33, 45 | held |
| 87 | #502's batch 25 section | compared with the file by script | equal; carries all five findings |
| 88 | #502's issue table and `Waits on` list | the row; 21 moves | held |
| 89 | #687's first box | as 66 | held |
| 90 | #687's second box | as 67; "most that cross a discharge floor go below it": 1,051 fall and 808 rise at 0.46 between the 2026-11-28 build and the live one | the direction held; "two changes" **false** (finding 2) |
| 91 | #689: 156.2, 126.8 and 839 min; 5.55 M against 11.39 M | `research/study_area_run.md` | held |
| 92 | #689: two later 241-group builds with no row; the observation walk; the row count since 0.93.0 | `CLAUDE.md`; the live habitat manifest (241 groups, run `20261225_090537-5117538f`); `R/lnk_pipeline_access.R`; `research/recompute_cost.md` | held |
| 93 | the comment on #332 | as 46 | held |
| 94 | the comments on fresh#420 and knowledge#541: copy first, one table per database, the old flow gone from that database after the drop | the loader; `.lnk_discharge_sources()` | held |
