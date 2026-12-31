# Task: Say what fish records show for westslope cutthroat and bull trout on the review map's large rivers, and decide cutthroat's 40 m³/s (#717)

The review map's words on large rivers end "Westslope cutthroat on the Elk River was not checked." and say nothing of bull trout. The knowledge repository has since read the records for both (`research/large_rivers.md` there, merged 2026-12-30). `rear_mad_max` for WCT is 40 m³/s in `default` and `default_tuned` and open in `default_tuned_review`; the records contradict it on the Elk River and hardly test it elsewhere.

## Decided at the gate

1. **Westslope cutthroat's 40 m³/s rearing limit is opened in the tuned builds and in `default` as well: option (c)** (the owner, on the issue, 2026-12-31). The two comparison builds that run `default` on flow (`default_mad`, `default_minimal_mad`) take it too. Nothing `default` draws changes, since it sizes by width; every build made from `default` counts as out of date and is owed again. It waited for #712, merged as 0.128.0 before this resume. It can be undone by putting the number back.

Mechanism, decided in the plan (2026-12-30):

- **The issue's sentences are used as written.** They are true of the write-up's tables. The contract's comment (`review_segment_v1.yaml`) carries them in its own form, ASCII and wrapped, and keeps that the limit is open in the set's tuned side since #700.
- **Both contracts stay at version 1.** Words change, no column, file, order or CRS does; #690 and #700 changed the same list at version 1.
- **No model build, and nothing is published here.** The tiles are made from the published review set, which does not change, so the map takes the new words from a rebuild of the tiles alone (owed below). The issue says the map shows it at the next tiles.
- **The limit's reach is measured by a committed script**, read-only, since the write-ups give the Elk's km and not the province's. It took under a minute as tried. (Review: it must count what `default_tuned` does not draw, not all accessible line; about half of that is lake and reservoir line the tuned builds already draw.)
- **No status section goes into `CLAUDE.md`**: #713 is cutting that file to its working rules. The record is `NEWS.md`, `research/habitat_thresholds.md` and this archive.
- **#712 is in flight and touches files this may touch** (`tests/testthat/test-lnk_config.R`, `research/habitat_thresholds.md`, `RUNBOOK.md`, `NEWS.md`; under (b) and (c) also the table of cells `default_tuned` changes, and under (c) `default`'s thresholds, manifest and README). Whichever merges second merges `origin/main` first and runs the tests again.

## Phase 1: What the map says

- [x] `inst/extdata/review_tiles_v1.yaml`, fourth limit: replace "Westslope cutthroat on the Elk River was not checked." with the issue's two sentences, word for word
- [x] `inst/extdata/review_segment_v1.yaml`, the large-river comment: replace "was not part of that count" with the same finding
- [x] `tests/testthat/test-lnk_review_tiles.R`: hold the fourth limit in `keys.json` to both sentences whole (`fixed = TRUE`) and to no "not checked"; seen failing before the edit. (Review: a loose pattern would pass on other words)
- [x] A test that reads the segment contract's lines, joins the wrapped comment and finds the cutthroat and the bull trout finding in it, since parsing drops comments and nothing else holds it (`test-lnk_review_build.R`)
- [x] No other tracked file outside `planning/`, `data-raw/logs/` and `CLAUDE.md`'s history still says cutthroat was not checked (search, with a term that does match as the control)

## Phase 2: Cutthroat's 40 m³/s, opened in `default` and `default_tuned` (decision 1, option c)

- [x] Record every bundle's `config_hash` before the first edit (`config_before.csv`), with #712 merged in, so it is `origin/main`'s at 0.128.0
- [x] `data-raw/logs/cutthroat_limit_717/`: `above_limit.R` (read-only), `above_limit.csv`, `README.md`. As expected: 896.2 km not drawn over the 14 groups, 74.3 of it on the Elk; at most 144.5 in SHUL and USHU
- [x] WCT's cell opened in `default`'s own file, not in `open_cells`; the fill script leaves a maximum the base has open when `--underpowered` names its key, and still refuses a blank one, each with a test
- [x] The script run for both tuned files: one cell of `default_tuned` moves, `default_tuned_review`'s file is unchanged
- [x] Manifests: `default` and `default_tuned` (source or description, checksum), `default_tuned_review` (one cell differs), `default_mad` (description)
- [x] Tests: the review bundle's one cell, the maxima by bundle (13 bundles), the opened cells; spawning's 59.15 stays pinned
- [x] READMEs of `default`, `default_mad`, `default_tuned`, `default_tuned_review`; `RUNBOOK.md` §6b and §7
- [x] Research: `habitat_baselines.md` (the decision and its evidence), `habitat_thresholds.md`, `habitat_discharge.md`, `habitat_discharge_models.md`, `habitat_validation.md`, `minimal_network.md`, the index; each under the word limit
- [x] `config_hash` moves for the ten named bundles and no other; no token moves (`config_after.csv`)
- [x] The fill script reproduces both committed tuned files (the test ran, not skipped)

## Phase 3: Release text

- [x] `NEWS.md`: one bullet for the limit and one for the words, under the development heading, no version changed; `Bump: minor` in the pull request body
- [x] The issue's body ticked, with the decision under `## Decisions`

## Owed at the end (reported, done after merge)

- [ ] Rebuild the review map's tiles from the published review set and publish them, from a clean checkout of the merged commit, so the map shows the new words; then read `keys.json` back. The tiles' `recipe_id` changes, since the contract is in their recipe; the set's does not until it is next built
- [ ] Tell the map's own repository that the fourth limit's text changed
- [ ] Run the tuned builds again before anything starts from them, and every `default`-family group at the next provincial run (this merges before move 17's pre-run gate, or those builds are owed again). `barriers_seed.R` and the crossing layer refuse a build whose `config_hash` is not its bundle's, which is every group in `fresh_default_tuned` now. The published `default_tuned_parent` keeps the old limit until it is exported again

## Validation

- [x] Tests pass (118 files; `test-study_area_legs.R`'s timing bound failed once under load and passes alone)
- [x] `/code-check branch`: five rounds, ended by enumeration (`review-verdict.md`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The words: the test on `keys.json`, and the two contract files read side by side against the write-up's Elk and bull trout tables.
- The limit: `config_hash` of every bundle against the list recorded before the first edit and the one its option names; under (a), where both files stay as they are, the three searches for the reason; the fill script run on the committed inputs reproduces both tuned files byte for byte.
- The test files that touch these paths (`test-lnk_review_tiles.R`, `test-lnk_review_build.R`, `test-lnk_config.R`, `test-thresholds_knowledge_fill.R`, `test-dictionaries.R`) run side by side during the work; the whole suite runs once before the pull request, its files several at a time.
