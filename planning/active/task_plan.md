# Task: Backlog move 29: Kokanee back in `default`, and eleven salmon and steelhead presence cells (#553)

**If we do it:** `default` models kokanee again, on a presence column sourced from its records, and the presence review's last 138 rows are decided. **If we never do:** kokanee stays paused in `default`, with no access, habitat or mapping code anywhere.

Two batches, one PR, one new `acc` row: batch 38 (#516, kokanee back in `default`) and batch 49 (#590, eleven salmon and steelhead presence cells from the literature). Every move this one waited on (12, 23, 26, 27, 28, 31 to 35) is done (`planning/backlog.md`, 2026-12-11).

## Decided at the gate

Explored and drafted on 2026-12-11 in a session the coordinator dispatched; no plan gate in this pane, so every owner fork is under `## Open decisions` below. A Plan review ran before the baseline (`review-plan.md`); what it changed is folded in here and in the phases. Mechanism decided here (promoted class), one line of why each:

- **Knowledge's rule is applied by a committed script, never by hand,** in link's own measure columns (`n_lake_records`, `n_known_sockeye_lake`, `n_above_barrier`, `n_ko_no_lake`, `n_counting`; `R/lnk_presence_measures.R:439-446`). Whether link adopts it is open decision 1.
- **The rule's counts are already measured, so the gate decides the final list.** The review reproduced knowledge's 126 present / 11 undecided / 0 from `presence_check_501/measures.csv` (md5 `234bf7d8…`, taken at 0.89.0 `4a3df5ed` and unchanged to v0.95.1), and the same 126 / 11 and the same 11 groups from `presence_check_542/measures.csv` (2026-12-04, after link's own observations): since then only one WCT row of `observations_link.csv` changed, and the measures read no lifts (`R/lnk_presence_measures.R:24`). The Phase 2 re-run confirms against the database as it stands (`bcfishobs`, and `fresh_default.barriers`, which the measures read, `R/lnk_presence_measures.R:285`) and refreshes the tracker stories.
- **The script checks the input by md5, not a version label,** and stops on a miss.
- **A yes to question 1b (sockeye records above a barrier) does not land in this PR.** It needs pooling scoped by position, a cut-token move and edits to `R/lnk_observation_records.R`, `R/lnk_presence_measures.R` and `dictionary_species_pooling.csv`; #553 says such a piece is filed as its own issue naming move 29. This PR is `KO` records only either way; a yes files that issue.
- **Only the `acc` token moves.** The cut spec (`R/lnk_vocabulary.R:213-233`) reads the record rule's digest, which sets every presence column true and never reads `cfg$species` (`R/lnk_observation_records.R:267-277`); the acc spec reads `cfg$species` and the presence table (`R/lnk_vocabulary.R:310`). New row `acc-v10` (`introduced` `next`); `acc-v9` `retired` `next`. `default`, `default_tuned`, `default_minimal`, `default_parent`, `default_mad` move to it; `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` do not; `grad` and `flow` do not.
- **Each changed cell is an overlay row** (`overrides/wsg_species_presence_overlay.csv`), never an edit to bcfishpass's copy; each decided tracker row's story opens with its reason, as #501 did.
- **The three test-value KO rows with records** (KOTL, NATR, PARS) stay `t`; their overlay reason is rewritten from "link models kokanee" (#106) to the record rule. `RUNBOOK.md:2011`, which quotes PARS's reason as an example, is updated with it.
- **`config.yaml` checksums are rewritten by hand under `provenance:`** (`species_modelled.csv`, `overrides/wsg_species_presence_overlay.csv`: checksum and `synced`); `regen_provenance.R` rebuilds and re-dates `rules.yaml` and moves `bcfishpass`, as #572 and #583 found.
- **Kokanee's story goes in a new `research/kokanee_presence.md`**, with a one-paragraph outcome in `research/species_presence.md`'s "The decisions in force": that file has about 180 prose words of headroom under the research check's 3,000 (2,820, tables excluded), not enough for the rule, its counts and the eleven groups.
- **Proof builds are two-state** (`origin/main` against this branch): this move changes no record rule and the cut spec does not move, so a third "paused" state would isolate only KO's own observation tops in new groups. Scratch schemas are dropped as soon as `compare.R` has written its CSVs: m4's disk had 16 GB free on 2026-12-11.
- **R runs from `R_LIBS=~/Projects/repo/.rlib-584-v0601`** (fresh 0.60.1 alone), as move 34 did: m4's shared library holds fresh 0.57.1, below DESCRIPTION's 0.60.1 floor, so `load_all()` refuses. Installing into the shared library changes the machine for every session on m4, so it is not done here; if that scratch library is gone, the build stops and asks.
- **The database connection is hard-coded** to the local docker fwapg in `data-raw/wsg_species_presence_check.R:87` and `data-raw/wsg_run_one.R:74`, so m4's `~/.Renviron` `PG*` does not reach it.
- **The tracker is seeded once, in Phase 2, before any decision** (`--seed-tracker`): the merge refreshes only pending rows (`R/lnk_presence_check.R:442-446`), so it is never seeded again while a row this move has written a story for is pending.
- **The eleven literature cells are read with the Zotero skills** (`/lit-search`, `/zotero-api`), not the zotero MCP; looking for McPhail (2007) in the library and the knowledge repository's stores is mechanism, getting it if neither holds it is open decision 6.

## Open decisions

1. **Adopt knowledge's kokanee rule for the 137 pending `absent_recorded` rows** (#516's question 3). Recommended: yes. Present where a counting `KO` record is in a lake not on DFO's known sockeye lake list, or above a barrier blocking O. nerka with a lake above it: 126 present, 11 undecided, 0 not supported (measured twice, above). It takes no record count, since no source supports one. The alternatives #516 named: a lake record or two sites (132 present, 5 undecided); a record above a barrier with a lake above (91 present).
2. **Sockeye records above a barrier (question 1b).** Recommended: no. Yes adds ADMS and DRIR (128 present), but is a new pooling mechanism scoped by position, moves the cut token, and cannot test those records for a lake above; a yes is filed as its own issue (above), and this PR stays `KO` only.
3. **Introduced kokanee (question 4).** Recommended: count them. Release records are already out of the counting rule, the measures cannot tell a native from an introduced population (the one stand-in, a historical zone, comes from the same database as the records), and an established introduced population (Williston's Columbia-origin kokanee) is where kokanee live now. The alternative, only records on a stream with a historical zone of kokanee, gives 54 present and 83 undecided.
4. **The 11 groups the rule leaves undecided:** ADMS, KISP, MORR, SUST, UTRE (every lake record in a known sockeye lake anadromous fish reach); DRIR, LHAF, LPCE, MCGR, STUR, TABR (no record in a lake or above a barrier). Recommended: keep all absent, each story saying why (in a sockeye lake a juvenile kokanee cannot be told from a juvenile sockeye; kokanee are lake fish, and stream records alone are not a population). Asked again only if the Phase 2 re-run moves this list.
5. **CARP** (`present_unsupported`, a 2026 test value, no kokanee record in the group). Recommended: remove (its overlay row goes), as the Upper Dean test cells were removed on 2026-11-01.
6. **McPhail (2007) for batch 49.** Recommended: if neither the Zotero library nor the knowledge repository's stores holds it, do not wait for it: settle the eleven cells from what is held (McPhail and Carveth 1993's *Field Key*, the generalized range layer, any source the search finds), each call provisional and naming its sources, and leave McPhail (2007) owed.
7. **The rule for the eleven batch 49 calls.** Recommended: accept this rule at the gate, so the build applies it and asks only where a source contradicts it: a cell is present only where a source names a native population there, or the records show spawning or a population (several years at several sites); a stray or an introduction stays absent. The calls themselves (OKAN ST, SIML ST, ATLL CH, KUSR CH, TESR CM, TUTR ST, BEAV CM, LIAR CM, LMUS CM, ULRD CH, ULRD CM) are reported in the PR with their sources. The alternative: the build reads the sources and puts all eleven calls to the owner in one question before writing.

## Phase 1: The host can run this

- [ ] Read the owner's answers in #553's body (`### Answered at the plan gate`), record them under "Decided at the gate", and move them out of `## Open decisions`. If the body has no such section, stop: the gate was not held
- [ ] `R_LIBS=~/Projects/repo/.rlib-584-v0601 Rscript -e 'pkgload::load_all()'` succeeds; if the library is gone, stop and ask (install fresh 0.60.1 into the shared library, or another host)
- [ ] Database gate: `docker ps` shows `fresh-db` healthy (both fwapg containers read "unhealthy" on 2026-12-11), `psql -h localhost -p 5432 -U postgres -d fwapg -c 'select 1'` answers within 20 s, and `df -h ~` shows at least 10 GB free; on any failure, stop and ask (repair the database, free space, or move to m1). Checked again before each build in Phase 6

## Phase 2: Batch 38, kokanee's records re-measured and the tracker seeded

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 553 553-backlog-move-29-kokanee-back-in-default --batch 38` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [ ] `data-raw/wsg_species_presence_check.R --seed-tracker --out=data-raw/logs/presence_check_516 --evidence=data-raw/logs/presence_check_402/evidence`; record in its README the newest `fresh_default.log` run (the barriers the measures read) and the bcfishobs load, and any new rows the seed added (default issue `#402`)
- [ ] `data-raw/logs/presence_check_516/kokanee_rule.R` (no database): check `presence_check_501/measures.csv`'s md5, reproduce knowledge's table (126 / 11 / 0 and its variant rows) and stop on any miss; apply the rule to the new `measures.csv`; write `kokanee_calls.csv` (group, call, the columns it read, the earlier call) and list every group whose call moved
- [ ] If the undecided list moved from decision 4's eleven, put the new list to the owner before Phase 3
- [ ] Province-wide scale, from the presence table and records alone (as #501's README did): the groups where KO's 0.15 access gradient now cuts alone (no CH, CM, CO, PK, SK or GR after the presence groups expand), and the groups where KO's record tops newly cut

## Phase 3: Batch 38, kokanee's cells and its return

- [ ] Overlay rows `ko,t` for every group decided present, each reason naming the rule, the measure that met it and the knowledge review; CARP per decision 5; KOTL, NATR, PARS reasons rewritten
- [ ] Decide the 138 KO tracker rows in `wsg_species_presence_review.csv` (`add` / `keep` / `remove`, reviewer, date, story opening with the reason); no seed after this
- [ ] `species_modelled.csv`: KO `t` (row `KO,t,,,#516`, as RB's)
- [ ] Confirm `lnk_wsg_resolve()`'s run list under `default` stays 241 (the review found the five groups outside it hold no KO record)
- [ ] Tests: `test-lnk_config.R:714-734` ("default and default_tuned pause KO" becomes "pause nothing"; "print shows paused species" on a local paused bundle); `test-lnk_pipeline_species.R:121-133` (KO now in KOTL; the pause shown on a local paused bundle); `test-lnk_vocabulary.R:546-552` (pause KO by hand, `cfg$species <- setdiff(cfg$species, "KO")`, since `species_paused` is now empty)
- [ ] The paused-species example in `R/lnk_pipeline_species.R:58`, then `devtools::document()` (`man/lnk_pipeline_species.Rd`)

## Phase 4: Batch 49, eleven presence cells from the literature

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 553 553-backlog-move-29-kokanee-back-in-default --batch 49`; on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [ ] Look for McPhail (2007) in Zotero and the knowledge repository's stores; act on decision 6
- [ ] Read the sources for each cell: native, stray or introduced, and whether the records show a population; quotes with page numbers into `data-raw/logs/presence_literature_590/` (a README and one table of calls, each with its source)
- [ ] Apply decision 7: write the calls under its rule (ask only where a source contradicts it), or put all eleven to the owner in one question if decision 7 chose that
- [ ] Each tracker story names its source and call; a changed cell is an overlay row with its reason

## Phase 5: Token, provenance, docs

- [ ] `inst/extdata/vocabulary.csv`: `acc-v10` (`introduced` `next`), its definition naming KO modelled, the kokanee rule and any batch 49 cell that changed; `acc-v9` `retired` `next`. Commit it before any Phase 6 ship build (the resolver refuses a spec with no token)
- [ ] `lnk_vocabulary_resolve()` on `default`, `default_tuned`, `default_minimal`, `default_parent`, `default_mad` (all `acc-v10`; `cut`, `grad`, `flow` unchanged: `cut-full-top-5`, minimal `cut-min-2`) and on `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` (unchanged)
- [ ] Token pins: `test-lnk_vocabulary.R:270,274`, `test-lnk_log.R:745`, and any other `acc-v9` a grep finds in tests; `inst/extdata/configs/default_mad/README.md:23` and `research/habitat_thresholds.md:11`, which state `acc-v9` in the present tense
- [ ] `config.yaml` checksums by hand under `provenance:`; `config_hash` moves for the `default` family
- [ ] `data-raw/wsg_species_presence_check.R --out=data-raw/logs/presence_check_516/after` (no seed) on the decided tables
- [ ] `RUNBOOK.md` §7 ("Pausing a species": `default` pauses nothing since this release; the record rule's KO line; line 2011's example); `research/kokanee_presence.md` (new); `research/species_presence.md` (lines 3, 7, 50, 117, 119 and "The decisions in force"); `research/README.md` index row; soul's research check passes on both files
- [ ] `CLAUDE.md` status block; `NEWS.md`: a `# link (development version)` heading above `# link 0.108.0` and the bullet under it (no version change; PR body `Bump: minor`)

## Phase 6: Proof builds

- [ ] Phase 1's database gate again; pick small groups: KOTL (KO already present: the unpause alone), one group newly present on a lake record above a barrier, one group where KO's 0.15 gradient cuts alone (from Phase 2's scale list), and one batch 49 group if a cell changed
- [ ] Build each under `default` from a `git worktree` of `origin/main` into `zz553_main` and from this branch (with `acc-v10` committed) into `zz553_ship`, one at a time, `LNK_GUARD_DOWNSTREAM=warn`, the same `R_LIBS`
- [ ] `data-raw/logs/kokanee_return_516/compare.R`: segments (expected to move where KO's gradient or tops cut), KO accessible km (code 2), KO spawning and rearing km, KO lifts, and every other column on segments identical in both states (expected: nothing but KO, and a changed cell's species); README with the numbers, the stamp and the tokens
- [ ] Drop `zz553_main`, `zz553_ship` and their `working_*` schemas once `compare.R` has written its CSVs

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changed), whose re-model moves every `default`-family group to `acc-v10`: `default_minimal` before `default_parent` (`lnk_gradient_parent` refuses a minimal build at another `acc`), then `streams_parent` rebuilt
- [ ] Tell the knowledge repository its kokanee rule is in `default` (drafted in the PR body, on the owner's word)
- [ ] McPhail (2007), if decision 6 left it owed
- [ ] The question 1b issue, filed if decision 2 is yes
- [ ] Drop the proof worktrees on m4 after the merge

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
