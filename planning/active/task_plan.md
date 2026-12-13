# Task: Backlog move 29: Kokanee back in `default`, and eleven salmon and steelhead presence cells (#553)

**If we do it:** `default` models kokanee again, on a presence column sourced from its records, and the presence review's last 138 rows are decided. **If we never do:** kokanee stays paused in `default`, with no access, habitat or mapping code anywhere.

Two batches, one PR, one new `acc` row: batch 38 (#516, kokanee back in `default`) and batch 49 (#590, eleven salmon and steelhead presence cells from the literature). Every move this one waited on (12, 23, 26, 27, 28, 31 to 35) is done (`planning/backlog.md`, 2026-12-11).

## Decided at the gate

Explored and drafted on 2026-12-11 in a session the coordinator dispatched; no plan gate in this pane, so every owner fork was put to the owner at the plan gate. A Plan review ran before the baseline (`review-plan.md`); what it changed is folded in here and in the phases. Mechanism decided here (promoted class), one line of why each:

- **Knowledge's rule is applied by a committed script, never by hand,** in link's own measure columns (`n_lake_records`, `n_known_sockeye_lake`, `n_above_barrier`, `n_ko_no_lake`, `n_counting`; `R/lnk_presence_measures.R:439-446`). Whether link adopts it is open decision 1.
- **The rule's counts are already measured, so the gate decides the final list.** The review reproduced knowledge's 126 present / 11 undecided / 0 from `presence_check_501/measures.csv` (md5 `234bf7d8…`, taken at 0.89.0 `4a3df5ed` and unchanged to v0.95.1), and the same 126 / 11 and the same 11 groups from `presence_check_542/measures.csv` (2026-12-04, after link's own observations): since then only one WCT row of `observations_link.csv` changed, and the measures read no lifts (`R/lnk_presence_measures.R:24`). The Phase 2 re-run confirms against the database as it stands (`bcfishobs`, and `fresh_default.barriers`, which the measures read, `R/lnk_presence_measures.R:285`) and refreshes the tracker stories.
- **The script checks the input by md5, not a version label,** and stops on a miss.
- **A yes to question 1b (sockeye records above a barrier) does not land in this PR.** It needs pooling scoped by position, a cut-token move and edits to `R/lnk_observation_records.R`, `R/lnk_presence_measures.R` and `dictionary_species_pooling.csv`; #553 says such a piece is filed as its own issue naming move 29. This PR is `KO` records only either way; a yes files that issue.
- **Only the `acc` token moves.** The cut spec (`R/lnk_vocabulary.R:213-233`) reads the record rule's digest, which sets every presence column true and never reads `cfg$species` (`R/lnk_observation_records.R:267-277`); the acc spec reads `cfg$species` and the presence table (`R/lnk_vocabulary.R:310`). New row `acc-v10` (`introduced` `next`); `acc-v9` `retired` `next`. `default`, `default_tuned`, `default_minimal`, `default_parent`, `default_mad` move to it; `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` do not; `grad` and `flow` do not.
- **Each changed cell is an overlay row** (`overrides/wsg_species_presence_overlay.csv`), never an edit to bcfishpass's copy; each decided tracker row's story opens with its reason, as #501 did.
- **The three test-value KO rows with records** (KOTL, NATR, PARS) stay `t`; their overlay reason is rewritten from "link models kokanee" (#106) to the record rule. `RUNBOOK.md:2011`, which quotes PARS's reason as an example, is updated with it.
- **`config.yaml` checksums are rewritten by hand under `provenance:`** (`species_modelled.csv`, `overrides/wsg_species_presence_overlay.csv`: checksum and `synced`); `regen_provenance.R` rebuilds and re-dates `rules.yaml` and moves `bcfishpass`, as #572 and #583 found.
- **Kokanee's story goes in a new `research/kokanee_presence.md`**, with a one-paragraph outcome in `research/species_presence.md`'s "The decisions in force": that file has about 180 prose words of headroom under the research check's 3,000 (2,820, tables excluded), not enough for the rule, its counts and the eleven groups.
- **Proof builds are two-state** (`origin/main` against this branch): this move changes no record rule and the cut spec does not move, so a third "paused" state would isolate only KO's own observation tops in new groups. Scratch schemas are dropped as soon as `compare.R` has written its CSVs, to spare the host's disk.
- **R runs from a scratch library holding fresh 0.60.1 alone**, as move 34 did: the host's shared library holds a fresh below DESCRIPTION's 0.60.1 floor, so `load_all()` refuses, and installing into the shared library changes the machine for every session, so it is not done here; if the scratch library is gone, the build stops and asks.
- **The database connection is hard-coded** to the local docker fwapg in `data-raw/wsg_species_presence_check.R:87` and `data-raw/wsg_run_one.R:74`, so the host's own connection settings do not reach it.
- **The tracker is seeded once, in Phase 2, before any decision** (`--seed-tracker`): the merge refreshes only pending rows (`R/lnk_presence_check.R:442-446`), so it is never seeded again while a row this move has written a story for is pending.
- **The eleven literature cells are read with the Zotero skills** (`/lit-search`, `/zotero-api`), not the zotero MCP; looking for McPhail (2007) in the library and the knowledge repository's stores is mechanism, getting it if neither holds it is open decision 6.

### The owner's answers at the plan gate (issue body, "Answered at the plan gate, 2026-12-12")

1. **Knowledge's kokanee rule is adopted** for the 137 pending `absent_recorded` rows: present where a counting `KO` record is in a lake not on DFO's known sockeye lake list, or above a barrier blocking O. nerka with a lake above it (126 present, 11 undecided, 0 not supported, as measured), no record count.
2. **Sockeye records above a barrier: no.** This PR counts `KO` records only; no issue is filed for question 1b.
3. **Introduced kokanee are counted.**
4. **The 11 undecided groups stay absent** (ADMS, KISP, MORR, SUST, UTRE; DRIR, LHAF, LPCE, MCGR, STUR, TABR), each story saying why (in a known sockeye lake a juvenile kokanee cannot be told from a juvenile sockeye; stream records alone are not a population). Asked again only if the Phase 2 re-run moves this list.
5. **CARP is removed:** its overlay row goes.
6. **McPhail (2007) is not waited for:** if neither the Zotero library nor the knowledge repository's stores holds it, the eleven cells are settled from what is held, each call provisional and naming its sources, and McPhail (2007) is owed.
7. **The rule for the eleven batch 49 calls is accepted now:** a cell is present only where a source names a native population there, or the records show spawning or a population (several years at several sites); a stray or an introduction stays absent. The build asks only where a source contradicts it, and reports each call with its sources in the PR.

8. **The Liard chum cells (BEAV, LIAR, LMUS) stay absent** (owner, 2026-12-13, asked under decision 7 because the *Field Key* names "a sporadic run of chum salmon … in the lower Liard"): a sporadic run is not a population a group can be marked for, and each group holds one record.

**Moved on main since the park (2026-12-11 resume):** only `CLAUDE.md` and `NEWS.md` (move 36, v0.108.1); the development heading goes above `# link 0.108.1`.

## Phase 1: The host can run this

- [x] Read the owner's answers in #553's body (`### Answered at the plan gate`), record them under "Decided at the gate", and move them out of `## Open decisions`. If the body has no such section, stop: the gate was not held
- [x] `pkgload::load_all()` succeeds from a scratch library holding fresh 0.60.1; if the library is gone, stop and ask (install fresh 0.60.1 into the shared library, or another host)
- [x] Database gate: `docker ps` shows the local fwapg container healthy (both fwapg containers read "unhealthy" on 2026-12-11), `psql -h localhost -p 5432 -U postgres -d fwapg -c 'select 1'` answers within 20 s, and the disk has room; on any failure, stop and ask (repair the database, free space, or move to m1). Checked again before each build in Phase 6

## Phase 2: Batch 38, kokanee's records re-measured and the tracker seeded

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 553 553-backlog-move-29-kokanee-back-in-default --batch 38` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [x] `data-raw/wsg_species_presence_check.R --seed-tracker --out=data-raw/logs/presence_check_516 --evidence=data-raw/logs/presence_check_402/evidence`; record in its README the newest `fresh_default.log` run (the barriers the measures read) and the bcfishobs load, and any new rows the seed added (default issue `#402`)
- [x] `data-raw/logs/presence_check_516/kokanee_rule.R` (no database): check `presence_check_501/measures.csv`'s md5, reproduce knowledge's table (126 / 11 / 0 and its variant rows) and stop on any miss; apply the rule to the new `measures.csv`; write `kokanee_calls.csv` (group, call, the columns it read, the earlier call) and list every group whose call moved
- [x] If the undecided list moved from decision 4's eleven, put the new list to the owner before Phase 3 (it did not: the same eleven)
- [x] Province-wide scale, from the presence table and records alone (as #501's README did): the groups where KO's 0.15 access gradient now cuts alone (no CH, CM, CO, PK, SK or GR after the presence groups expand), and the groups where KO's record tops newly cut

## Phase 3: Batch 38, kokanee's cells and its return

- [x] Overlay rows `ko,t` for every group decided present, each reason naming the rule, the measure that met it and the knowledge review; CARP per decision 5; KOTL, NATR, PARS reasons rewritten
- [x] Decide the 138 KO tracker rows in `wsg_species_presence_review.csv` (`add` / `keep` / `remove`, reviewer, date, story opening with the reason); no seed after this
- [x] `species_modelled.csv`: KO `t` (row `KO,t,,,#516`, as RB's)
- [x] Confirm `lnk_wsg_resolve()`'s run list under `default` stays 241 (the review found the five groups outside it hold no KO record)
- [x] Tests: `test-lnk_config.R:714-734` ("default and default_tuned pause KO" becomes "pause nothing"; "print shows paused species" on a local paused bundle); `test-lnk_pipeline_species.R:121-133` (KO now in KOTL; the pause shown on a local paused bundle); `test-lnk_vocabulary.R:546-552` (pause KO by hand, `cfg$species <- setdiff(cfg$species, "KO")`, since `species_paused` is now empty)
- [x] The paused-species example in `R/lnk_pipeline_species.R:58`, then `devtools::document()` (`man/lnk_pipeline_species.Rd`)

## Phase 4: Batch 49, eleven presence cells from the literature

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 553 553-backlog-move-29-kokanee-back-in-default --batch 49`; on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [x] Look for McPhail (2007) in Zotero and the knowledge repository's stores; act on decision 6
- [x] Read the sources for each cell: native, stray or introduced, and whether the records show a population; quotes with page numbers into `data-raw/logs/presence_literature_590/` (a README and one table of calls, each with its source)
- [x] Apply decision 7: write the calls under its rule (ask only where a source contradicts it), or put all eleven to the owner in one question if decision 7 chose that
- [x] Each tracker story names its source and call; a changed cell is an overlay row with its reason

## Phase 5: Token, provenance, docs

- [x] `inst/extdata/vocabulary.csv`: `acc-v10` (`introduced` `next`), its definition naming KO modelled, the kokanee rule and any batch 49 cell that changed; `acc-v9` `retired` `next`. Commit it before any Phase 6 ship build (the resolver refuses a spec with no token)
- [x] `lnk_vocabulary_resolve()` on `default`, `default_tuned`, `default_minimal`, `default_parent`, `default_mad` (all `acc-v10`; `cut`, `grad`, `flow` unchanged: `cut-full-top-5`, minimal `cut-min-2`) and on `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` (unchanged)
- [x] Token pins: `test-lnk_vocabulary.R:270,274`, `test-lnk_log.R:745`, and any other `acc-v9` a grep finds in tests; `inst/extdata/configs/default_mad/README.md:23` and `research/habitat_thresholds.md:11`, which state `acc-v9` in the present tense
- [x] `config.yaml` checksums by hand under `provenance:`; `config_hash` moves for the `default` family
- [x] `data-raw/wsg_species_presence_check.R --out=data-raw/logs/presence_check_516/after` (no seed) on the decided tables
- [x] `RUNBOOK.md` §7 ("Pausing a species": `default` pauses nothing since this release; the record rule's KO line; line 2011's example); `research/kokanee_presence.md` (new); `research/species_presence.md` (lines 3, 7, 50, 117, 119 and "The decisions in force"); `research/README.md` index row; soul's research check passes on both files
- [x] `CLAUDE.md` status block; `NEWS.md`: a `# link (development version)` heading above `# link 0.108.1` and the bullet under it (no version change; PR body `Bump: minor`)

## Phase 6: Proof builds

- [x] Phase 1's database gate again; pick small groups: KOTL (KO already present: the unpause alone), one group newly present on a lake record above a barrier, one group where KO's 0.15 gradient cuts alone (from Phase 2's scale list), and one batch 49 group if a cell changed
- [x] Build each under `default` from a `git worktree` of `origin/main` into `zz553_main` and from this branch (with `acc-v10` committed) into `zz553_ship`, one at a time, `LNK_GUARD_DOWNSTREAM=warn`, the same `R_LIBS`
- [x] `data-raw/logs/kokanee_return_516/compare.R`: segments (expected to move where KO's gradient or tops cut), KO accessible km (code 2), KO spawning and rearing km, KO lifts, and every other column on segments identical in both states (expected: nothing but KO, and a changed cell's species); README with the numbers, the stamp and the tokens
- [x] Drop `zz553_main`, `zz553_ship` and their `working_*` schemas once `compare.R` has written its CSVs

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changed), whose re-model moves every `default`-family group to `acc-v10`: `default_minimal` before `default_parent` (`lnk_gradient_parent` refuses a minimal build at another `acc`), then `streams_parent` rebuilt
- [ ] Tell the knowledge repository its kokanee rule is in `default` (drafted in the PR body, on the owner's word)
- [ ] McPhail (2007), if decision 6 left it owed

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:
- The rule: `kokanee_rule.R` stops unless the md5-checked 0.89.0 measures reproduce knowledge's published table, before it applies the rule to the new measures.
- The cells: `after/summary.csv` gives KO `cells_present` = 3 + the adds (CARP per decision 5), KO `absent_recorded` = exactly the groups kept absent, KO `present_unsupported` 0 if CARP is removed; batch 49's added cells leave `after/disagreements.csv` and its kept cells stay; the tracker CSV holds no pending row.
- The token: the resolver gives `acc-v10` for the five `default`-family bundles with `cut`, `grad`, `flow` unchanged, and leaves the other three bundles unchanged; `test-lnk_vocabulary.R` pins it.
- The return: on segments identical in both proof states nothing but KO (and a changed cell's species) moves; `devtools::test()`, `devtools::check()`, `lintr::lint_package()` before the PR.
