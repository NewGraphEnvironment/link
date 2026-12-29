# Task: Add the Elk River to the habitat review groups, so westslope cutthroat's tuned rule can be seen beside default (#700)

The review set and its tiles cover MORR, BULK, PINE and SETN, and link models westslope cutthroat (WCT) in none of them. An area alone would not show the comparison: `default_tuned` keeps `default`'s WCT rearing values, so both sides of the map would draw one rule. The issue asks for the Elk River group, ELKR, as the fifth review group, with knowledge's tuned WCT rearing rule (discharge at least 0.03 m³/s, gradient at most 25 %, no upper flow limit; status underpowered) as the tuned side.

## Decided at the gate

No plan gate in this pane: parked for the coordinator's plan gate. The owner's decisions of 2026-12-28 are in the issue: the map shows each tuned rule beside `default`; the WCT rule is drawn with its status beside it; drawing it does not adopt it; species with no tuned rule stay out. These are mechanisms, decided while planning on 2026-12-28, with the evidence in `findings.md`.

- **A bundle of its own carries the rule: `default_tuned_review`** (`extends: default_tuned_parent`, schema `fresh_default_tuned_review`). It differs from `default_tuned_parent` in two cells of the habitat thresholds, WCT `rear_gradient_max` 0.0849 to 0.25 and `rear_mad_max` 40 to 9999 (open). `default_tuned`, `default_tuned_parent` and `default_tuned_xing` do not change, their config hashes included. WCT's `rear_mad_min` is 0.03 already.
- **It is the review set's tuned side,** in place of `default_tuned_parent`, and is added to the habitat export as a third config. The export's `default` and `default_tuned_parent` entries do not change.
- **All five groups are built under it in one run.** The grading script takes one run of exactly the review groups. The four groups must come out equal to their published `default_tuned_parent` builds, which shows the bundle moves nothing but WCT.
- **Only the last step of the chain is repeated for the four groups.** Thresholds are read at classify, so the review build reads the same full network, minimal network and parent table as `default_tuned_parent`. For ELKR those three are built new.
- **`default_tuned` is built for 15 groups:** ELKR, the 11 groups its walk reads (BULL, CANO, CLRH, COLR, KHOR, KOTL, KOTR, LARL, REVL, SMAR, UARL) and the 3 those read (DUNC, KETL, SLOC). Seven of them are held already, but from before the config changed in #690, and the barrier seed refuses rows built under another config hash.
- **ELKR is also built under `default_tuned_parent`,** as the control: against it the review build may differ in WCT rearing and what follows from it, nothing else. It is not exported.
- **Same inputs as the published `default`,** or the two sides could be cut differently and the set refused. No primitive is reloaded, and the discharge table stays its 2026-10-24 load, which the grades also need.
- **The knowledge repository's grading code changes first, in its own pull request.** Today it refuses a key that is neither fitted nor `default`, and its check against the published grades fails on a group where a graded species reaches nothing, as grayling in ELKR.
- **If the open decision is answered (b), revise this plan before Phase 1:** the bundle gains a third cell, and the four groups no longer equal their published builds, which is the main control in Phases 2, 3 and 5.
- **Publishing is covered by the issue** (its steps 2 to 4), into the same private addresses.

Every R command runs with `R_LIBS` naming a library that holds link's pinned fresh (0.62.0). Its path stays out of committed files and logs.

## Open decisions

1. **Should the review map also draw bull trout spawning's tuned slope limit, while this build is being made?** You decided the map is for seeing each tuned rule beside `default`. For bull trout spawning it does not yet: the tuned rule goes up to a 25 % slope, and the map stops at 5.49 % on both sides, because you kept that limit on 2026-12-04 until the rule is refitted.
   - (a) Recommended: leave it as it is. The map keeps saying in words that only part of the rule is drawn. The four groups already on the map do not change, as the issue asks, and the slope can be added once the rule is refitted.
   - (b) draw it now, for review only. Many more steep streams show as bull trout spawning on the tuned side, in all five groups, so the four already on the map change too, which the issue asks not to do. It is still not the whole tuned rule: that sizes streams by width and the map by flow. The map files are private and replaced by each build, so it can be undone by building, grading and publishing again, a few hours. `default_tuned` does not change.
   If not answered: it stays as it is, as (a).

## Phase 1: The review bundle, and what the set says

Changed by the review: the lists a new bundle must be added to, and what the map says of slope and flow for westslope cutthroat.

- [ ] Tests first. `test-lnk_config.R`: `default_tuned_review` is `default_tuned_parent` but for its schema and the two WCT cells, every other file, rule and pipeline key equal; the other tuned bundles' thresholds and config hashes do not move; add it to the lists that name every bundle. `test-lnk_vocabulary.R`: it resolves to `default_tuned_parent`'s four tokens, so no vocabulary row, and it joins the list of bundles allowed `grad-parent-2` (near line 381). `test-lnk_gradient_parent.R`: its full schema is `fresh_default_tuned` and its minimal config `default_minimal_mad`
- [ ] `data-raw/thresholds_knowledge_fill.R`: an option naming an underpowered key to fill (`WCT_rear`), used for this bundle alone. It fills the key's published cells and opens its discharge maximum, with the reason. It refuses a name that is not an underpowered key in the table. Without the option the script writes `default_tuned`'s file byte for byte as now. Tests in `test-thresholds_knowledge_fill.R`
- [ ] `inst/extdata/configs/default_tuned_review/`: `config.yaml` (description: for the review map only, does not adopt the rule), the thresholds file, checksums by hand, `README.md`. Rules are inherited; do not run `data-raw/build_rules.R`
- [ ] `lnk_review_build()` and `data-raw/habitat_review_publish.R` read `default_tuned_review` by default; their docs
- [ ] `review_segment_v1.yaml` and `review_tiles_v1.yaml`: five groups; lines with no segment 1,276 of 78,273 km (measured, `findings.md`; measure again in the proof). Limits a map shows: WCT rearing is drawn from a rule that rests on six watershed groups, too few to trust, so it has no grade, and little of it is drawn at slopes above 20 %, which link treats as a barrier to them (828 km of ELKR at 20 to 25 % is blocked and 11 open, so the key table's "published" is of the rule's limits, not of what they reach); WCT spawning on the tuned side stops at 59 m³/s, a limit of `default`'s read by flow, so the largest 11 km of the Elk River differs for that reason and not from tuning; no Arctic grayling is drawn in the Elk River group, since the model reads every stream there as above a natural barrier to them. The large-river limit names WCT too: 85 km of the Elk River is above 40 m³/s and is now open to it. `test-lnk_review_tiles.R` counts four limits in two places and pins the third's words
- [ ] The large-river limit: read whether the knowledge repository's count of catches on large rivers has merged. If so, say what it found in place of "have not been studied there yet"; if not, leave it and list it as owed
- [ ] `data-raw/logs/elk_review_700/`: `run.sh`, `proof.R`, `publish.sh`, `check_export.R`, adapted from `rearing_limits_690/` and `tuned_parent_540/`. The `zz540` and `zz690` schemas those read are gone
- [ ] Tests file by file in parallel, lintr on the changed files, then `/code-check branch`, before any build: every build and receipt records the commit it was made from

## Phase 2: Build

Changed by the review: a precondition on the minimal schema, what the copy step copies, and a gain check that can fail.

- [ ] Before anything: the live export's `default` is still run `20261225_090537-5117538f`, and this database's observations, modelled crossings, dams and PSCIS loads are the versions it names. **If `default` has been exported again from other inputs, stop:** the two sides would no longer be cut alike; report it. Also: the discharge table's comment still says built 2026-10-24; `fresh_default_tuned.streams_parent` still holds the four groups, and `fresh_default_minimal_mad` still holds the four groups' builds: the newest run of each group in both schemas is the one the table names (true on 2026-12-28). The `review` step refuses without them. **Do not drop `fresh_default_minimal_mad`, `fresh_default_tuned` or `fresh_default_tuned_parent` before this issue is done;** the first is on #690's list of what may be dropped. Also: at least 100 GB free; no other session building any of these groups
- [ ] If the input check refuses on age alone, or because a source has a newer version, run with `--preflight-note` naming this comparison, never a reload
- [ ] `run.sh`, from a clean detached worktree at the Phase 1 commit, detached from the session, one step at a time, each launched with a written `--pretest-note` (not a provincial run):
  - `init`: the four schemas, `fresh_default_tuned_review` new
  - `tuned`: `default_tuned`, closure of ELKR and the 11 groups it reads; the driver adds DUNC, KETL and SLOC (about 75 min)
  - `cuts`: ELKR's segments and access in `fresh_default_tuned` against the published `default` parts, by stream and measures. It stops here on a difference, before the other builds
  - `minimal`: `default_minimal_mad`, ELKR, exact list, with the written reason for its downstream check (about 8 min)
  - `parents`: `streams_parent` for ELKR, then `--verify`. The four groups' rows must be untouched
  - `seed`: `barriers_seed.R` loads ELKR's 11 groups from `fresh_default_tuned` into `fresh_default_tuned_parent` and `fresh_default_tuned_review`. The 27 groups the other four read are copied from `fresh_default_tuned_parent` into `fresh_default_tuned_review`: `barriers`, `barrier_overrides` and their `log_downstream_load` rows (without which a later load refuses them), compared both ways. LBTN and LPCE have no overrides, so expect 25 groups there; `barrier_override_evidence` holds none of the 27 and is not copied. They are the rows the published builds were made on
  - `parent`: `default_tuned_parent`, ELKR, exact list (about 8 min)
  - `review`: `default_tuned_review`, the five, exact list, `--keep-working` (about 48 min)
  - `keep`: the five working `streams` tables to `zz700_kept`, which alone hold the discharge used
  - `verify`: `study_area_verify.sql` for each run with `-v schema=`, `-v run_uid=` and `-v expected_n=` (15, 1, 1, 5), and no downstream check overridden in `parent` or `review`
- [ ] `proof.R`, in about a minute, by stream and measures, never by a segment or run id. It stops on:
  - the four groups: any difference in `streams`, `streams_access`, any habitat flag, mapping code, barrier or override between `fresh_default_tuned_review` and `fresh_default_tuned_parent`
  - ELKR, the same comparison: anything but WCT rearing and WCT's mapping code differing, or WCT rearing lost
  - ELKR, a gained segment that does not itself pass the tuned limits (the parent's gradient, the kept discharge) or fall under the lake rule; and, where the old limits passed it too, one that no chain of touching rearing segments (within 1 m) joins to a newly admitted segment. Do not reuse #690's check, a cluster within 10 km: in ELKR every segment that fails the rule lies within 6 km of one it admits, so that check cannot fail
  - ELKR, `default_tuned_parent` against `default_tuned`: #540's checks (segments and access equal, each gradient the parent's, each habitat difference explained)
- [ ] It writes km per species and group, and for WCT in ELKR: km drawn by `default`, by `default_tuned_parent` and by the tuned rule, and the added km by slope and by river size
- [ ] Show the proof can fail: a WCT gain moved to a segment that fails the tuned rule, a bull trout flag flipped in ELKR, and one flag flipped in PINE each fail their own check

## Phase 3: Export

- [ ] `publish.sh seed build check`: copy the live export, export the five groups of `default_tuned_review` into it, then: its parts equal the database both ways; its rows for the four groups equal the live `default_tuned_parent` parts but for the config's name; the entries of `default` and `default_tuned_parent` are the live ones, `version_id` aside
- [ ] `publish.sh publish`, refused if the live manifest moved since the copy, then `readback`. If the harness refuses the upload, report it, hand over the one command and stop there. Do not go round it

## Phase 4: Grade it, in the knowledge repository

On a branch there with its own pull request; the merge stays with the owner. Changed by the review: which checkout.

- [ ] Work in the checkout that made the last set, the one whose `data/publish/review_grade/manifest.json` names run `20261228_165453-72817119`: git ignores the curves, the published grade tables and the last set, and a new worktree has none. If it is gone, restore the curves and tables as 0326's header says (`PULL=TRUE scripts/0336-archive.R`, then with `GRADES=TRUE`) and download the last set from the bucket before anything is published over it

- [ ] Tests first, then the key table (`R/review_grade.R`): an underpowered key may draw its published rule or `default`, and reads `published` or `default`; anything else is still refused. WCT rearing then reads underpowered, published, grades withheld. WCT spawning reads as `default`
- [ ] Tests first, then `STAGE=published` in `data-raw/review_grade_check.R`: a key and group with no accessible stretch in both the new set and the published one passes and is logged as such; accessible in one and not in the other still fails. Move the decision into `R/` so it can be tested
- [ ] `scripts/0326-review-grade.R`: the defaults for config, schema and groups, and its header; `scripts/README.md`
- [ ] `/code-check` and commit before the run: each recorded pass names the code it was made with. Copy `data/publish/` aside first, since a run empties it
- [ ] `STAGE=known` with no `SCHEMA` set, then 0326 with `LINK_REPO` naming a checkout that holds the build's commit, then `STAGE=published` and `STAGE=export` (after Phase 3's upload). The new schema holds one run, so no views are needed; if a group had to be modelled again, make them as `rearing_limits_690/grade_views.sql` does
- [ ] Against the last set: all 902,391 rows of the four groups the same; ELKR adds rows for bull trout rearing and spawning, grayling rearing (all `not_accessible`) and WCT rearing (all `withheld`); the other twelve keys' words the same but for groups, config and run, WCT rearing's aside
- [ ] `PUBLISH=TRUE`, then `STAGE=readback`. `research/review_grades.md` and the logs in the pull request

## Phase 5: The review set and its tiles

- [ ] Merge main in, commit, tree clean. Download the published `segments.parquet` first, since publishing replaces it
- [ ] Build the set into a directory outside the checkout; prove it with a copy of `rearing_limits_690/review_set_proof.R`. ELKR has 38,402 segments in the live `default` export, so expect 1,941,640 rows (six keys there) and 1,055,999 with a grade row (four). That proof fixes 12 keys in four places, six species, four groups and both totals (one again in the GDAL check), and compares the whole set with the last: all move, and the last comparison is held to the four groups. The four groups' rows equal the last set's in every column; WCT rearing's two flags give the km of Phase 2
- [ ] Publish it; read back by sha256, and refused unsigned
- [ ] Build, prove and publish the tiles with #694's command and a copy of its proof. `keys.json` names five groups, gives `WCT_rear_v1` and `WCT_spawn_v1` a column prefix, and says underpowered and withheld for WCT rearing. The receipt names this set
- [ ] Look at it: the check page (`data-raw/logs/review_tiles_694/page.html`) opened on the Elk for WCT rearing and spawning, bull trout rearing and grayling rearing. Both sides of WCT rearing must be told apart, and the Elk River's largest stretch looked at for WCT spawning

## Phase 6: Docs

- [ ] `data-raw/logs/elk_review_700/README.md`: the question, the answer with km, the runs, the limits
- [ ] RUNBOOK §6b (the token table's "every bundle but two"; the review bundle: what it changes, what it shares, how to rebuild it), §6d (the review set's config and groups, WCT, the order after a new build), §7's thresholds row
- [ ] `research/minimal_network.md` or `research/habitat_thresholds.md`: what the tuned WCT rule draws in the Elk against `default`. The second is at the research check's length limit, so take out as much as goes in
- [ ] `inst/extdata/configs/default_tuned/README.md`: point to the review bundle where it says WCT keeps `default`'s values
- [ ] CLAUDE.md status block; PR body `Bump: minor`

## Owed at the end (reported, done after merge)

- [ ] Tell the knowledge repository's review-map umbrella the new config, run, groups and WCT's row, and that steps 1 to 4 are done
- [ ] Tell the review map's own repository: `keys.json` names another tuned config, WCT has columns now, and two limits are new
- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changed)
- [ ] Drop `zz700_kept`, the build worktree and the export copy, on the owner's word

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

- The bundle moves WCT rearing and nothing else: `proof.R`, with the four published groups as the control and three altered copies it fails on.
- Both sides are cut alike: the `cuts` step, and `lnk_review_build()`, which refuses otherwise.
- The published configs did not change: `check_export.R`.
- The set and tiles come from this build: their receipts name its run, and each file reads back as sent and is refused unsigned.
