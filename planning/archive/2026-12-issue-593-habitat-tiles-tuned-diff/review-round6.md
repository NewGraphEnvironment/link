# Code-check round 6 (#593, closing enumeration over 806077f4...HEAD, HEAD 4a93d537)

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables skipped), with "One fact derived twice", "A guard's scope, escape hatches, and remedies" (the compression paragraph) and "The probe is broken before the world is" (before attributing a difference) applied; 23 other headings not read.
- code-check-r.md: read "`paste()` with a zero-length argument returns length ONE, not zero" and "`on.exit()` at a script's top level never fires" (the BUILD line and check.R); about 134 headings not read.
- code-check-shell.md: no heading read (no shell code changed); all not read.
- code-check-spatial.md: no heading read (no spatial code changed in this round's fixes); all not read.

What I ran (read only): queries on `zz593_default.log`, `log_recompute`, `zz593_default_tuned.log`, `log_recompute`, both schemas' `log_parameters_habitat_thresholds` and `streams` (an `EXCEPT` both ways over group, blue_line_key, both measures, stream_order, edge_type: 0 and 0; 42,531 + 28,868), and every other schema's `log` for builds overlapping 2026-12-07 01:30–02:10 UTC; the driver logs beside the build worktree (run_default2, remodel_*, recompute_default, run_tuned, seed, seed2, preflight_tuned, preflight_tuned2, publish.sh); the build worktree's `20261207_002646_stall_{LSKE,KLUM,KISP}.tsv`; the export root's `manifest.json` (publish_allowed, tiles, tiles_diff); the first 8 bytes and md5 of the local change tiles file; `R/lnk_stall.R` (what `n_active` counts), `R/lnk_tiles_diff.R` (refusal causes), `inst/extdata/tiles_habitat_diff_v1.yaml`, `tiles_habitat_v1.yaml`, `data-raw/barriers_seed.R`, `data-raw/habitat_publish.R` BUILD stamp (run in a scratch R session with 0, 1 and 3 change tiles entries), RUNBOOK §6d "Change tiles"; `git show a3e0b879` of `default_tuned`'s config and method table.

## Findings

Mechanism, as in round 5: an account of the runs written by hand into prose, checked against nothing. Four rows remain where the prose says more than its source; none is a number retyped wrong.

- **[severity: fragile]** data-raw/logs/tiles_tuned_593/README.md:57-59, CLAUDE.md:31, planning/active/findings.md:64-66, planning/active/task_plan.md:51-52 — "KISP, KLUM and LSKE hit the 30 min statement bound ... while another session's build loaded the database" holds for LSKE and KLUM, not for KISP's stall as a whole. The other session's build is `zz584_bcfp_before` (BABL 00:30:11–01:43:23, ELKR 01:43:28–01:47:48 UTC); no other schema's `log` holds a build between 01:47:48 and 02:10. LSKE's statement ran 00:35:06–~01:05 and KLUM's 01:07:40–~01:37, inside BABL's build, and their stall samples read `n_active` 2. KISP's statement began 01:40:12, so it began under that load, but all 20 of its samples (01:50:45–02:09:43) read `n_active` 1, which `R/lnk_stall.R:60-62` counts as the active backends other than the sampler: KISP was the only active session for at least the last 20 min of its 30. So "#487's stall shape" (begun while another session read the database) holds for all three; "while another session's build loaded the database" and CLAUDE.md's contrast "took 4.8 to 7.2 min alone" imply the load lasted through the stall, which KISP's samples contradict. Suggested wording: "each began while another session's build loaded the database (KISP's ended 8 min into its statement, and KISP ran 20 more minutes alone)".
  - **Rule:** code-check.md "The probe is broken before the world is" (Before attributing a difference)

- **[severity: fragile]** CLAUDE.md:27 — "Two configs sharing `cut` and `acc` tokens cut a group into the same segments **only when** built at one commit from the same inputs for the same groups" states a necessary condition; the evidence (one pair of builds at `a3e0b879`) shows it sufficient for that pair, and RUNBOOK §6d states it as sufficient ("Two builds pass when they share the `cut` and `acc` tokens and were made at one commit ..."). task_plan.md:13 even records the same 71,399 segments from builds at 0.105.0, so builds at two commits may well cut the same segments; nothing measured says they cannot. A quantifier added in compression. Write "when", as RUNBOOK does.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (Compression runs both ways)

- **[severity: fragile]** planning/active/findings.md:88-89 — "`barriers_seed.R` refuses to seed a group the run models" overstates the code. `data-raw/barriers_seed.R:83-86` refuses only a group named in both `--groups` and `--targets`; the first seed, `--targets=BULK,MORR`, loaded KISP, KLUM and LSKE (seed.log: "BULK: loaded KISP, KLUM, LKEL, LSKE, MSKE, USKE, ZYMO"), three groups the run then modelled. The refusal reaches a modelled group only when `--targets` names it, which is the point the section is making; say that.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/tiles_tuned_593/README.md:3-4 — "**Produced by:** `habitat_publish.R` BUILD and PUBLISH, `check.R`" names no producer for `readback.txt`, and neither script writes it. Its md5s and version ids agree with the export root's manifest, and its first-7-bytes line agrees with the local file ("PMTiles", a 127-byte v3 header matching "bytes 0-126"), but the presigned 206 / unsigned 403 and the 600 s URL lifetime are a hand record of commands committed nowhere. Name it in the header as a hand record of the read-back (or commit the commands beside it).
  - **Rule:** none

Code (4a93d537, data-raw/habitat_publish.R:491-498, BUILD stamp): correct. With no `tiles_diff` it prints "built 16 parts, 2 tiles, and 94 provenance/bundle files in 3 mins; all verify"; with 1 and 3 entries it adds "1 change tiles, " / "3 change tiles, ". `v$manifest` is read with `simplifyVector = FALSE`, so `length()` counts entries, not data-frame columns, and `cat()` takes the `if` branch's `""`. Not pinned by a test (the PUBLISH lines are, test-lnk_publish.R:559-587); a log line, so not a finding.

Local paths and user names: none in data-raw/logs/tiles_tuned_593/ (the only `~/` is duckdb's own advice text "create ~/.duckdb"; `<root>` and `<tmp>` redacted in build.log and publish.log), none in the CLAUDE.md block or the planning lines this round added. The run ids' host label is accepted.

## Enumeration

Sources: CK = check.txt, KM = change_km.csv, RUNS = report/runs.csv, PARTS = report/parts.csv, BL = build.log, PL = publish.log, RB = readback.txt, MAN = export root's manifest.json, DB = the scratch schemas, DL = driver logs beside the build worktree, ST = stall files in the build worktree.

### data-raw/logs/tiles_tuned_593/README.md

| line | claim | source | verdict |
|---|---|---|---|
| 1 | title: default vs default_tuned, BULK and MORR, #593 | task_plan | ok |
| 3 | Verified 2026-12-14 | RB header, PL timestamps | ok |
| 3-4 | Produced by habitat_publish.R BUILD/PUBLISH, check.R | BL, PL, check.R header; readback.txt has no producer | unsupported (finding 4) |
| 6 | owner asked 2026-12-06 | task_plan:3 | ok |
| 7-9 | gate chose default_tuned, a rebuild of default at one commit, a third PMTiles with its own contract | task_plan:19-22 | ok |
| 13 | trial prefix `s3://fresh-bc/habitat-trial/fwa/v1`, private, presigned | PL line 1, RB | ok |
| 14 | beside the root's parquet parts and manifest.json | MAN parts | ok |
| 18 | key `tiles/v1/config=default.pmtiles`, layer habitat | MAN tiles, tiles_habitat_v1.yaml | ok |
| 18 | default rebuilt at 0.107.1 | DB log link_version | ok |
| 18 | replaces #566's 0.78.2 tiles | tiles_trial_566/README.md:6 (0.78.2 build) | ok |
| 19 | default_tuned: knowledge's thresholds, every group on mad, wet's discharge, mains filled | default_tuned config.yaml at a3e0b879 (246 mad), RUNS (wet, fill TRUE, mad) | ok |
| 20 | key `tiles/diff/v1/default_tuned~default.pmtiles`, layer habitat_change | MAN tiles_diff, diff yaml | ok |
| 20 | +1 / -1 / 0 per species, n_gained, n_lost count cells, segment columns as habitat | diff yaml header and segment_cols vs tiles_habitat_v1.yaml | ok |
| 22-23 | contracts tiles_habitat_v1.yaml, tiles_habitat_diff_v1.yaml | inst/extdata | ok |
| 23-25 | every segment a feature, unchanged with zeros; filter n_gained + n_lost > 0 | diff yaml; CK (71399 features) | ok |
| 25-26 | access not in it; shared acc token; refuses if access differs | diff yaml same_cols; R/lnk_tiles_diff.R refusals; DB token_acc | ok |
| 28-30 | GR spawn 0.0249 / 3 / 0.2, rear 0.0549 / 1.5 / 0.021 in default_tuned's log | DB log_parameters_habitat_thresholds | ok |
| 30 | same values as default at 0.107.1 | DB zz593_default thresholds | ok |
| 30-31 | neither group models grayling; no GR column in any file | CK species lists, PARTS | ok |
| 37 | 71,399 = 42,531 + 28,868 | DB streams, PARTS (CM rows 42,531) | ok |
| 37 | none differing in line, measures, order, edge type | DB EXCEPT both ways: 0, 0 | ok |
| 38 | 13,715 changed | CK, BL | ok |
| 39 | 20.5 / 20.5 / 19.1 MB | CK bytes (20,541,869; 20,533,803; 19,103,333), BL | ok |
| 40 | BUILD 3.0 min, change tiles 0.5 min | BL (real 3m1.2s; "in 0.5 min") | ok |
| 41 | 0 cells differ each config, 0 in change layer | CK | ok |
| 42 | PUBLISH 0.4 min | PL last line | ok |
| 43 | md5 equal for all three | RB, MAN | ok |
| 45 | figures from change_km.csv by group | KM rows sum to CK totals | ok |
| 46 | rearing down for the six species that rear; CM, PK none | CK (CM, PK rearing 0) | ok |
| 46-47 | BT −2,537, ST −1,954, CH −1,180, CO −947, RB −115, SK −35 | CK km_to − km_from: −2537.330, −1954.491, −1180.303, −946.777, −114.876, −35.459 | ok |
| 47-48 | spawning down CH, CO, PK, RB, SK, ST; up BT +183, CM +157 | CK: +183.365, +156.770, others negative | ok |
| 48-49 | model moves with thresholds (mad over wet for every group) | RUNS (cw/fwapg vs mad/wet) | ok |
| 53 | both builds from a3e0b879 (0.107.1), on main | DB link_sha; git (ancestor of origin/main, DESCRIPTION 0.107.1) | ok |
| 53 | fresh 0.58.0 | DB fresh_version 0.58.0, sha 6b13be42 | ok |
| 53 | "clean detached worktree" | default stamped dirty by logs: accepted, said at 65-68 | ok |
| 56 | default run 20261207_002646-6bd601b4 into zz593_default | DB log run_uid | ok |
| 56-57 | closure BULK, MORR, KISP, KLUM, LSKE plus 8 line-rule groups | DL run_default2.log:33-34 | ok |
| 57-58 | KISP, KLUM, LSKE hit the 30 min bound in fresh's near-river walk | DL run_default2.log:152-161; ST | ok |
| 58-59 | while another session's build loaded the database | other schemas' log; ST n_active | wrong for KISP (finding 1) |
| 59 | #487's stall shape | ST (no waits, begun under load) | ok |
| 59-60 | re-modelled under the run, 90 min bound | DL remodel_*.log line 1; DB run_uid | ok |
| 60 | KISP 5.5, KLUM 4.8, LSKE 7.2 min | DL "done in" lines | ok |
| 60 | recomputed over all 13 groups | DL recompute_default.log:35; DB log_recompute (13 rows at 03:24–03:26) | ok |
| 61 | default_tuned run 20261207_033150-174f65e1 into zz593_default_tuned | DB | ok |
| 61-62 | 8 line-rule groups seeded from zz593_default | DL seed2.log "seeded 8 of 8"; task_plan seed command | ok |
| 62-63 | same cut-full-top-5 acc-v9 tokens | DL seed2.log line 1; DB tokens | ok |
| 63 | five closure groups modelled, 43 min | DB (5 rows); DL run_tuned.log critical path 43.5 (03:31:50–04:15:18 = 43.47) | ok |
| 65-67 | default reads link_dirty because run logs were in the worktree root | DB link_dirty; findings; publish_allowed reason | ok |
| 66-67 | lnk_stamp() counts anything but data-raw/logs | R/lnk_stamp.R:479 | ok |
| 67 | code a3e0b879 unchanged | DB link_sha | ok |
| 67-68 | PUBLISH refused it; published past with LNK_PUBLISH_ALLOW, recorded as publish_allowed | PL ("past 4 refusal(s)"), MAN publish_allowed | ok |
| 72 | build.log command, report path | BL first and last lines (options not echoed; consistent with outputs) | ok |
| 73 | report/*.csv are the driver's report | habitat_publish.R --report | ok |
| 74-76 | check.R reads each file at z14 with GDAL PMTiles, against schemas, change layer against computed change | check.R header and code | ok |
| 77 | publish.log command | publish.sh beside the build worktree | ok |
| 78-79 | readback.txt contents: md5s, version ids, presigned 206, unsigned 403 | RB; MAN; no producer | ok as a first-hand record (see finding 4) |
| 83 | owed: tell the webmap the three keys and layers | task_plan / CLAUDE.md | ok |
| 84-85 | owed: drop schemas, worktrees, scratch roots | present on disk | ok |
| 86-87 | delete all object versions; no noncurrent-expiry rule | CLAUDE.md #566 status | ok |

### data-raw/logs/tiles_tuned_593/readback.txt

| line | claim | source | verdict |
|---|---|---|---|
| 1 | read back 2026-12-14 UTC | PL (02:27 UTC 12-14) | ok |
| 2 | manifest downloaded; each file downloaded and hashed | MAN | ok (hand record) |
| 3 | range read bytes 0-126; presigned URL 600 s; same URL unsigned | PMTiles v3 header is 127 bytes; no committed command | unsupported, consistent (finding 4) |
| 6 | default key, md5 6d1d440b…, version j3A3C0lR… | MAN tiles[0] | ok |
| 7 | default_tuned key, md5 8e6b0b6c…, version Cc91r3NR… | MAN tiles[1] | ok |
| 8 | change key, md5 bdb94f82…, version 1q7mmrAV… | MAN tiles_diff[0]; local file md5 | ok |
| 6-8 | presigned 206, unsigned 403 | no committed command | unsupported, consistent (finding 4) |
| 10 | first 7 bytes "PMTiles" | local file magic `504d54696c6573` | ok |
| 11-12 | publish_allowed.reason paraphrase | MAN publish_allowed.reason | ok |
| 12-13 | four refusals: default BULK and MORR runs and two recomputes, each link_dirty | MAN publish_allowed.refusals; PL "past 4 refusal(s)" | ok |

### CLAUDE.md, status block 2026-12-14 (lines 20-31)

| line | claim | source | verdict |
|---|---|---|---|
| 20 | heading: change tiles; BULK, MORR under default and default_tuned at the trial prefix | MAN, PL | ok |
| 22 | lnk_tiles_diff_build(from, to) writes tiles/diff/v1/<to>~<from>.pmtiles, layer habitat_change | R/lnk_tiles_diff.R, diff yaml | ok |
| 22 | +1/-1/0, n_gained, n_lost; every segment a feature | diff yaml | ok |
| 22 | contract fingerprint pinned, refusal causes included | R/lnk_tiles_diff.R:192-195; tests | ok |
| 22 | manifest lists entries under tiles_diff[] | MAN | ok |
| 22 | BUILD --tiles-diff=<to>~<from>; PUBLISH puts, versions, reads back | habitat_publish.R:338-339, 404, 470-482; PL | ok |
| 22 | refuses: one config only, segment columns differ, one-sided species, access absent on both or differing | .lnk_tiles_diff_refusals; absent SQL (both sides NULL) | ok |
| 22 | RUNBOOK §6d "Change tiles: one config against another" | RUNBOOK.md:1833 | ok |
| 22 | published on the owner's word (plan gate 2026-12-06) | task_plan gate; PL run by the owner | ok |
| 22 | default rebuilt at 0.107.1 replacing #566's tiles; 71,399 segments, 13,715 changed; 0 differences | DB, CK | ok |
| 24 | owed items | as README 83-87 | ok |
| 27 | "only when" built at one commit from same inputs for same groups | one pair; RUNBOOK says "when" | unsupported (finding 2) |
| 27 | BULK 42,531, MORR 28,868, none differing in line, measures, order, edge type | DB | ok |
| 28 | BT −2,537, ST −1,954, CH −1,180, CO −947 net rearing | CK | ok |
| 28 | spawning down CH, CO, PK, RB, SK, ST; up BT +183, CM +157 | CK | ok |
| 28 | model moves with thresholds; neither group models grayling | RUNS; CK | ok |
| 29 | closure run models the whole closure; seed targets are closure groups; with focal only, line-rule groups still added | DL run_tuned.log:33, preflight_tuned.log:39-43 (4 added), preflight_tuned2.log:39 (none) | ok |
| 30 | a log in the worktree root stamps every row link_dirty; PUBLISH refuses | DB (17 + 23 rows dirty); MAN refusals | ok |
| 31 | KISP, KLUM, LSKE hit the 30 min bound while another session's build loaded the database | other schemas' log; ST n_active | wrong for KISP (finding 1) |
| 31 | took 4.8 to 7.2 min alone | DL remodel_*.log; no other build after 01:47:48 | ok (but the contrast it draws is finding 1) |
| 31 | #487's stall shape | ST | ok |

### planning/active/findings.md (lines 62-90, added in the round)

| line | claim | source | verdict |
|---|---|---|---|
| 64 | run 20261207_002646-6bd601b4, link 0.107.1 a3e0b879 | DB | ok |
| 64-65 | KISP, KLUM, LSKE hit the 30 min bound in `CREATE TEMP TABLE pg_temp.frs_near_river_walk` | DL run_default2.log:156-161 | ok |
| 66 | while another session's build loaded the same database | other schemas' log; ST | wrong for KISP (finding 1) |
| 66-67 | stall samples at `20261207_002646_stall_{KISP,KLUM,LSKE}.tsv` in the build worktree | ST (present, 20 rows each) | ok |
| 68 | the other ten groups finished | DB (10 rows with date_end in the first pass) | ok |
| 68-69 | recovery: re-model under the run_uid, then --recompute-only over 13 | DB, DL | ok |
| 74 | 17 log rows, 13 groups, four timed-out or stopped; 23 log_recompute rows; all dirty | DB (3 open timeouts + LSKE of run 20261207_001159) | ok |
| 75-76 | only untracked files outside data-raw/logs were the driver logs | publish_allowed.reason (records `git status`); not re-derivable now | ok (first-hand record) |
| 77 | lnk_stamp() counts any path but data-raw/logs; moved out before default_tuned | R/lnk_stamp.R:479; DB tuned rows clean | ok |
| 78 | KISP 5.5, KLUM 4.8, LSKE 7.2 min, nothing else loading the database | DL "done in"; no other build 03:02–03:20 | ok |
| 79 | recompute over all 13; five line-rule groups unchecked | DL recompute_default.log:50 (LNAR, MSKE, NASR, UNAR, USKE) | ok |
| 80-81 | PUBLISH needs LNK_PUBLISH_ALLOW; decided | PL, MAN | ok |
| 85-87 | closure mode models LSKE, KLUM, KISP, BULK, MORR; --wsgs is for --recompute-only | DL run_tuned.log:33 | ok |
| 87 | seed with --targets=BULK,MORR loaded only BULK's dependencies | DL seed.log:891 | ok |
| 87-88 | preflight added LNAR, NASR, UNAR (read by KISP) and WORC (read by LSKE) | DL preflight_tuned.log:40-43 | ok |
| 88-89 | barriers_seed.R refuses to seed a group the run models | barriers_seed.R:83-86; seed.log:891 | wrong as stated (finding 3) |
| 89-90 | seeding the 8 with --targets=closure left "no groups added" | DL seed2.log:252, preflight_tuned2.log:39 | ok |

### planning/active/progress.md (lines added in the round)

| line | claim | source | verdict |
|---|---|---|---|
| 64 | 01:06 UTC LSKE TIMEOUT at the 30 min bound in frs_near_river_walk | ST (LSKE statement from 00:35:06); DB KLUM start 01:05:12 | ok |
| 64-65 | beside #584's BABL build loading the database; run went on to KLUM | zz584_bcfp_before.log BABL 00:30–01:43; ST n_active 2 | ok |
| 65-66 | owed: re-model LSKE, then --recompute-only | done (DB) | ok |
| 68 | Phase 3, 2026-12-07 to 2026-12-14 | DB, PL dates | ok |
| 69 | default recovered (re-models, recompute over 13) | DB | ok |
| 70 | default_tuned seeded and built (43 min); segments identical | DL, DB | ok |
| 70 | BUILD 3.0 min; read back 0 differences | BL, CK | ok |
| 71-72 | owner ran PUBLISH with the override; read back from the bucket | PL, RB | ok |
| 72-73 | PUBLISH's summary lines name change tiles, pinned, fail on old driver | test-lnk_publish.R:559-587; commit 90317f88 | ok |
| 74 | commits c1012216, 5d676f91, 70f3674b, 27783a08, 141db713, 90317f88 | git (each an ancestor of HEAD, subjects match) | ok |

### planning/active/task_plan.md (lines added in the round)

| line | claim | source | verdict |
|---|---|---|---|
| 49 | study_area_run.sh --focal=BULK,MORR --config=default --schema=zz593_default | DL run_default2.log decisions | ok |
| 50 | closure mode, --pretest-note, scratch fresh 0.58.0; run 20261207_002646-6bd601b4 | DL, DB | ok |
| 50-51 | 13 groups (5 closure + 8 line-rule) | DL run_default2.log:33-34 | ok |
| 51-52 | KISP, KLUM, LSKE hit the 30 min bound beside another session's load | other schemas' log; ST | wrong for KISP (finding 1) |
| 52 | re-modelled at 90 min, KISP 5.5, KLUM 4.8, LSKE 7.2 | DL | ok |
| 52-53 | --recompute-only over 13 | DL, DB | ok |
| 53-54 | rows stamped dirty by run logs; PUBLISH takes LNK_PUBLISH_ALLOW | DB, PL | ok |
| 55-57 | barriers_seed.R command: --groups=LKEL,LNAR,MSKE,NASR,UNAR,USKE,WORC,ZYMO --targets=closure | DL seed2.log (8 of 8); DB tuned log shows only the 5 closure groups modelled | ok |
| 58-59 | default_tuned run: "no groups added"; 20261207_033150-174f65e1; 5 groups; 43 min; clean | DL run_tuned.log:41, 93; DB | ok |
| 60 | same link sha a3e0b879 and tokens cut-full-top-5 acc-v9 in both | DB | ok |
| 60-61 | BULK 42,531, MORR 28,868 each, none differing | DB | ok |
| 62-63 | default_tuned clean, default dirty by logs only; GR values identical | DB | ok |
| 92-95 | seeded root from the trial prefix; BUILD from a clean worktree at 70f3674b, 3.0 min, all verify (141db713) | CK (link 70f3674b dirty FALSE), BL, git | ok |
| 96-98 | both configs 71,399, 0 cells differ; change layer equals computed change; 13,715; change_km.csv by species, stage, group | CK, KM | ok |
| 99-101 | PUBLISH by the owner past the refusal; md5s equal, presigned 206, unsigned 403 (90317f88) | PL, RB, git | ok |
| 101 | PUBLISH's summary lines now name the change tiles | habitat_publish.R td_clause; tests | ok |
| 102-103 | evidence README with keys, layers, grayling values; GR not modelled, no GR column | README, CK | ok |

### Copies elsewhere

| where | claim | verdict |
|---|---|---|
| RUNBOOK.md:1833-1860 | change tiles mechanics, refusals, manifest tiles_diff, PUBLISH handling | ok (matches code; states the one-commit condition as sufficient) |
| task_plan.md:13 (pre-existing) | 71,399 at 0.105.0 | not in this round; cited against finding 2 |
| data-raw/habitat_publish.R:491-498 | BUILD line names change tiles | ok (0, 1 and 3 entries checked) |

index, diff and changed files read from file
