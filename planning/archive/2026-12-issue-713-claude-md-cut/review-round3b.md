## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (`|` rows skipped), and in full "Documentation Staleness". The other 24 H3 not read beyond the index.
- `code-check-r.md`, in full less the evidence blocks: "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree", "Two repos pinning the same remote at different tags is an unsolvable install", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "Regenerated binaries churn git even when nothing changed", "A `data-raw/` script must load the source tree, not the installed package", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other" (9; 133 not read).
- `code-check-shell.md`, in full less the evidence blocks: "Paths", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Over Tailscale SSH to a Mac, `ssh` exits 0 whatever the remote command returned", "`grep -c` prints the count AND exits 1 when it is zero", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE", "A failed `cd` lets every later command run in the directory you were already in", "An amd64-only image needs `--platform`, and it works on your machine because it is cached" (7; 72 not read).
- `code-check-spatial.md`, in full less the evidence blocks: "tippecanoe stamps its command line into the file and tiles past an input it cannot open", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place" (5; 98 not read).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** RUNBOOK.md:1941 (B65) — "Both files are made in R's temporary folder first, about 7 GB for a province config on version 1: point `TMPDIR` at a disk with more than that." The 7 GB is the feature file alone. `data-raw/logs/tiles_335/README.md` gives 6.6 GB for the GeoJSONSeq and 1,460 MB for the PMTiles, and its verdict says "7 GB of scratch disk for the GeoJSONSeq". `lnk_tiles_build()` keeps both in one `tempfile()` folder until it returns (`R/lnk_tiles_build.R:494-518`), so the pair needs about 8.1 GB, and a disk with 7.5 GB free, which the sentence accepts, fills during the build. tippecanoe also writes its own working files to `/tmp` unless given `-t` (its manual, "Temporary storage"), and `.lnk_tippecanoe_args()` gives none, so `TMPDIR` does not move those. Smallest correct wording: "Both files are made in R's temporary folder first, about 8 GB together for a province config on version 1 (6.6 and 1.5): point `TMPDIR` at a disk with more than that. tippecanoe's own working files go to `/tmp` whatever `TMPDIR` says."
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** RUNBOOK.md:2246 and research/species_presence.md:101 (B69, B172) — "58 % of RB records sit in water steelhead can reach (no natural barrier below; …)". The parenthesis, added on this branch, defines the 58 % wrongly. The measurement counts a record as reachable when no natural barrier that blocks steelhead **and is not lifted for them** lies below (`data-raw/logs/rb_st_497/README.md`, "Method"; `data-raw/rb_st_records_check.R:92-129`). In `records.csv.gz`, 5,514 of the 69,911 reachable records (2,048 falls, 3,466 gradient) do have a steelhead-blocking natural barrier below, one that is lifted. Taken as written the share would be 54 %, not 58 %, and barriers that block only other species would count as well. Smallest correct wording, in both files: "(no unlifted natural barrier to steelhead below; dams, and whether steelhead live there, are not counted)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** research/species_presence.md:86 (B171) — "1995 … was the most common among the cells reviewed in November 2026, most often on islands and in the Stikine". The first half holds (34 of the 327 absent-but-recorded cells, 24 of the 168 salmon and steelhead ones; `data-raw/logs/presence_check_402/disagreements.csv`, `year_newest`). The place does not. Over all 327 the 1995 cells are Fraser 7, Stikine 6, Taku 6, Unuk 4, and 5 on islands (Outer North Coast Islands 3, Haida Gwaii 1, West Vancouver Island 1). Over the 168 they are Stikine 6, Taku 6, Unuk 4, islands 4. As a share of a region's cells the Taku (6 of 10) and the Unuk (4 of 5) lead, and the Stikine (6 of 24) does not. A reader checking which cells may rest on one crew would skip the two regions where it is most likely. The old `CLAUDE.md` said "especially"; "most often" is new. Smallest correct wording: "… in November 2026 (34 of 327), and most of the reviewed cells in the Taku and the Unuk, so many sites can be one crew's work."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/study_area_run.md:15 (B173) — "A `git worktree` at the run's commit, launched from there, keeps other work out of its way." Followed literally (`git worktree add --detach <path> <sha>`), the driver refuses a run with any remote host: `LINK_BRANCH` is `git branch --show-current` (`data-raw/study_area_run.sh:571`), empty on a detached HEAD, and line 576 exits with "the branch name holds a character the remote command strings cannot carry", which does not name the cause. Past that, the pre-flight wants a branch with an upstream at HEAD (lines 1140-1167). It refuses before spend, so nothing is lost but time; a dispatcher-only run is unaffected. Smallest correct wording: "A `git worktree` on the run's own pushed branch (not a detached commit, which a run with remote hosts refuses), launched from there, keeps other work out of its way."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/observation_breaks.md:210 (B146) — The line stands under `## Owed`, and the branch marked #398 "done by #470" there while leaving #400, #402 and #403 with no mark, so those three now read as the ones still owed. All three are closed (`gh issue view`; #403 on 2026-10-30, #402 on 2026-11-24). #400's rule is described as shipped in `NEWS.md:505` and `RUNBOOK.md` §7, "The record rule"; #402's check is `R/lnk_presence_check.R`; and line 121 of this same file, also written on this branch, says "Since #403 `lnk_rollup_wsg()` splits accessible km by it". Smallest correct wording: mark each done, "#400 (what counts as known; done by #470) … #402 (presence checked against the records; done) … #403 (the rollup; done, above)", or take the line out of `## Owed`.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

None of the five falls in the places rounds 1 and 2 already changed; B146 is in the same file as the cutthroat paragraph, not in it.

Also checked: below the conventions marker `CLAUDE.md` equals `origin/main`'s byte for byte (md5 of both tails). The added lines were searched for addresses, home paths, keys and passwords; nothing to report.

## Verdicts

Paths are in the worktree unless said. "db" is a SELECT on the local database.

- B1 ok NEWS.md holds releases, CLAUDE.md the working rules (its "Where a release's record goes" table)
- B2 ok the first start step; no fact beyond the wait
- B3 ok container name in fresh `docker/docker-compose.yml:57` (`fresh-db`)
- B4-B6 ok service `db`, same file line 55; the image comes from `FRESH_DB_IMAGE` and a newer default, so `up` can recreate
- B7-B9 ok `data-raw/snapshot_bcfp.sh:10-13,280-404,424`; 1.6 GB and the WARNING at RUNBOOK §6, `snapshot_bcfp_lib.sh:243`
- B10-B11 ok instruction; the port matches the psql line under it
- B12 ok `R/lnk_barriers_unify.R:202`
- B13 ok same line; 1,053 and 1,051 in `planning/archive/2026-12-issue-638-outlet-drop-scenario/findings.md:24`
- B14 ok `R/lnk_pipeline_access.R` walk_result and array_tables; roles as documented in its header
- B15 ok `R/lnk_pipeline_access.R:335` ("distinct"); `R/lnk_access.R:202,215` pass `observations = NULL`
- B16-B20 ok `R/lnk_pipeline_mapping_code.R`, has_data = not NA; token1 not gated, token2 gated on accessible
- B21-B24 ok `inst/extdata/configs/default/parameters_mapping_code_rules.csv`; aliases in `R/lnk_mapping_code_rules.R:159-162`
- B25-B27 ok bcfishpass `model/01_access/sql/model_access_bt.sql` (local clone): GRADIENT_25/30, obs_upstr, habitat, user_definite union
- B28-B29 ok `R/lnk_barriers_views.R:191-226`; NEWS.md:1367 (#200)
- B30 ok the view's own `abs(...) < 1` join; 1,681 of 44,069 in `planning/archive/2026-11-issue-465-downstream-barriers-export/README.md:10`, dated by its commit of 2026-11-12
- B31 ok "usually"; three cases, B32
- B32 ok archives of #319 (estimated 1 row), #328 (full-key join stalled) and #364 (gate count)
- B33 ok one count, 10+ min against 0.2 s (#364 progress.md:35, old CLAUDE.md:1072); the plural overstates by number, not in effect
- B34-B35 ok db pg_indexes on `fresh_default.barriers`; `R/lnk_persist_init.R:612-623`
- B36 ok old CLAUDE.md:431 (BULK, 16 min on one statement); CREATE TABLE AS carries no index
- B37 ok id_segment is per group and per build; overlap of about 1 mm as RUNBOOK §5 and the spatial checklist's FWA rule have it
- B38 ok db `provenance.source_artifact` key (host, table_name, url); `R/lnk_log.R:967` joins on the same
- B39 ok db: 246 rows and 246 urls for `fwa_stream_networks_sp`, 1 for each other table
- B40-B41 ok `lnk_vocabulary_resolve()` on `default` and `bcfishpass`; live rows of `inst/extdata/vocabulary.csv`
- B42-B43 ok same, on `default_minimal` and `default_minimal_mad`
- B44 ok for other access rules; a change to the gradient classes themselves also moves the cut spec, as the axis table above it says
- B45 ok `tests/testthat/test-lnk_vocabulary.R:263`; `data-raw/source_tests_run.R` stops unless that test ran; `.github/workflows/R-CMD-check.yaml:32`
- B46-B47 ok `inst/extdata/configs/default_parent/config.yaml` keys, as the text under the block says
- B48 ok `R/lnk_log.R:728` signature
- B49 ok `data-raw/study_area_verify_negative.sh` exists and takes the uid
- B50 ok RUNBOOK §6d "Who can read them"; the evidence README says the same
- B51-B52 ok `R/lnk_scenario_export.R:620-634`
- B53 ok `R/lnk_scenario_export.R:644-685`
- B54 ok `R/lnk_scenario_export.R:607`
- B55-B57 ok `R/lnk_scenario_export.R:892-894`, `R/lnk_export_groups.R:255`
- B58 ok `R/lnk_tiles_build.R:50,394`
- B59 ok `data-raw/habitat_publish.R:27`
- B60 ok `data-raw/habitat_publish.R:380`: `m$parts` whole, only group parts, tiles and roll-up are filtered on md5
- B61 ok `.lnk_manifest_previous()` in `R/lnk_scenario_export.R` rebuilds each part without `version_id`; md5 kept
- B62 ok `R/lnk_db_load.R:222-245` (fallback, then md5)
- B63 ok `data-raw/logs/tiles_335/stats_province.txt` z12 957, z14 60 of 5,457,601; the refusals are in the builder; no read back in it
- B64 ok instruction that follows from B63
- B65 MISLEADING 7 GB is the feature file alone; the two are about 8.1 GB, and tippecanoe's own files ignore TMPDIR (finding 1)
- B66 ok `lnk_tiles_build(conn, catalog, config, root, …)`; `.lnk_manifest_tiles_set()` `R/lnk_tiles_build.R:650`, used at `data-raw/habitat_publish.R:644`
- B67 opinion follows from B68
- B68 ok run: under `LC_CTYPE=C`, `yaml::as.yaml()` gave `caf<U+00E9>`; no check in `R/lnk_rules_build.R`
- B69 MISLEADING reachable means no unlifted steelhead barrier below, not no natural barrier: 5,514 of 69,911 have one, lifted (finding 2); 58 % and 348 themselves ok
- B70 ok `R/lnk_presence_measures.R:67-73`
- B71 ok same: no `new_watershed_code`, `waterbody_type` or `waterbody_identifier` on a link record
- B72 ok `inst/extdata/configs/default/overrides/` holds the copy and its overlay
- B73 ok `R/lnk_pipeline_prepare.R:1112` left-joins the updates onto dams; no message on an unmatched row
- B74 ok db: 2 of the 14 ids in `cabd.dams`; loaded_at 2026-12-29
- B75 ok the Keogh row's id is not among them
- B76 ok db: Keogh Dam under another id, a BARRIER row at its point in `fresh_default.barriers`, NIMP
- B77 opinion
- B78 ok residence is read from the bundle now (`.lnk_species_residence()`), leaving two
- B79 ok method tables: cw = 188 rows in the four bundles named
- B80 ok mad = 246 rows in the three named
- B81 ok as the old text; `data-raw/logs/params_method_286/` exists
- B82 ok db: 246 rows, 0 with either code
- B83 ok the table and its codes exist
- B84 ok `R/lnk_wsg_downstream_check.R:598` returns before the override at 620; line printed by `data-raw/wsg_run_one.R`
- B85 opinion the comparison is over what each library holds
- B86 ok `R/lnk_stamp.R:375-427` (env tier, dirty falls to NA without `FRESH_GIT_DIRTY`); PUBLISH refuses unknown
- B87 ok DESCRIPTION `fresh (>= 0.62.0)`; checklist rule on `load_all()`
- B88 opinion follows from B89
- B89 ok `R/lnk_stamp.R:479` excludes `data-raw/logs` only; `data-raw/habitat_publish.R` refuses a dirty build
- B90 opinion
- B91 ok old CLAUDE.md:1071
- B92 ok `data-raw/logs/fresh_pin_507/README.md` ("Not yet run to completion"), `fresh_pin_511/README.md` (only `lake_rearing` moves)
- B93 ok `data-raw/pretest.R:109-118`
- B94 ok same: `git diff --name-only` with rename detection names the new path
- B95 ok B96
- B96 ok `data-raw/study_area_run.sh:1379-1391` and RUNBOOK's ETag rule above it
- B97 ok same lines: the note turns the refusal into a WARN
- B98 ok workers: vintage takes the note (1728), and `compare_inputs` needs only the dispatcher's own load
- B99 ok `data-raw/study_area_run.sh:1400-1409`, no note branch; `cypher_prep.sh` snapshots
- B100 ok no fact
- B101 ok `data-raw/wsg_run_one.R` usage
- B102 ok `R/lnk_log.R` leaves a failed row open; nothing in the recompute-only path closes it
- B103 ok `data-raw/study_area_verify.sql:512-536`
- B104 opinion follows from B105
- B105 ok `data-raw/wsg_run_one.R:239`, `R/lnk_pipeline_run.R:155,235` (overwrite); a caller that passes its own `schema`, as the variants harness does, is apart
- B106 ok `R/lnk_pipeline_run.R:236-240` writes the comment
- B107-B108 ok `R/lnk_access.R:134,180-185`; the schema is the barriers table's, the persist one in a recompute
- B109 ok `redact_log_addresses()` globs `${TS}_*` in `data-raw/study_area_run.sh:772-790`
- B110 ok
- B111 ok `LNK_LOAD=loadall` in `data-raw/wsg_run_one.R`; the recipe above sets `fresh_default`
- B112-B114 ok every variable is read by `data-raw/wsg_run_one.R` or `run_label_check.R`; the label takes `A-Z a-z 0-9 . _ -` only, said under the block
- B115 ok the guard's default is `error`; §8c has that passage
- B116 ok `data-raw/snapshot_bcfp.sh:41,113`
- B117 ok `data-raw/regen_provenance.R` rebuilds three; the two `*breaks` bundles hold a frozen rules.yaml no script rebuilds; the stored value is the digest with a `sha256:` prefix
- B118-B119 ok shell semantics without pipefail
- B120-B121 ok "slow part" is the script's own reason; the row-order pick was fixed in link 0.68.0 (NEWS, #277)
- B122 ok
- B123-B124 ok `data-raw/habitat_variants_build.R:205-217` and the bundle loaded by name or path
- B125 ok `research/study_area_run.md:107`: KTSU 1.3, OKAN 7.6
- B126 ok `research/recompute_cost.md` table has eight rows
- B127 ok bcfishpass@620dbe4 `load_crossings.sql:400-434` reads `cabd.dams`; `load_dams.sql:97-101` applies the updates
- B128 ok db: the two matches carry the file's code today; the date is the old text's
- B129 ok same crossings phase for every bundle; provincial `default` runs since; no comparison found in `data-raw/logs/snap_tie_478`
- B130 ok `default` method table all cw
- B131 ok `default_tuned` thresholds: BT rear 0.35, spawn 0.041; `default` spawn 0.041; mad in 246 groups
- B132 ok fresh NEWS 0.57.0; `data-raw/logs/fresh_pin_511/README.md`
- B133 ok `R/lnk_rules_build.R:525-533`
- B134-B135 ok issue 316, closed 2026-11-23; rear rules admit 1000, 1100, 1050, 1150 in wetlands
- B136 ok issue 316's decision paragraph, same four numbers
- B137 ok old CLAUDE.md:1429-1431
- B138 ok `R/lnk_habitat_validate.R:1254-1264`
- B139 ok `research/study_area_run.md:107`
- B140 ok past tense, as measured then
- B141 ok `R/lnk_rollup_wsg.R:63-70`
- B142 ok `species_pooling.csv` CT rows, province scope; RUNBOOK §7
- B143 ok `inst/extdata/configs/default/species_modelled.csv` has no CT
- B144 ok history, from the old text
- B145 ok RUNBOOK §7: a bundle with no pooling file counts each species' own code
- B146 MISLEADING #400, #402 and #403 are closed and shipped but stand unmarked under "Owed" (finding 5)
- B147 ok ran `lnk_vocabulary_resolve()` on all 13 bundles: 11 resolve, the two `*breaks` refuse; none has `grad-fwa`
- B148 opinion
- B149-B163 ok same run, every cell; grad and flow of the two `*breaks` bundles read from their configs, since the call refuses at the cut
- B164 ok heading at CLAUDE.md:56
- B165-B169 ok placeholders in a section the file marks as retired and manual
- B170 ok same; the script is not in this repository, as the comment says
- B171 FALSE as to place: Fraser 7, Stikine 6, Taku 6, islands 5, Unuk 4 of 34; the most common year does hold (finding 3)
- B172 MISLEADING as B69 (finding 2)
- B173 MISLEADING a detached worktree is refused with remote hosts (finding 4)
- B174 ok `data-raw/streams_parent_build.R` judges reach and changed paths; `test-streams_parent_build.R` holds that the provincial pair passes
- B175 ok `data-raw/logs/recompute_cost_689/minutes_summary.csv`: 241 groups each, 0.82.0 to 0.127.0; the hosts are as findings.md and review-round1.md record them, not re-read from the bucket
- B176-B177 ok R evaluates `list()`'s arguments before `do.call()` runs; the code under it installs the mocks first
