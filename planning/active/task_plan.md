# Task: Say what fish records show for westslope cutthroat and bull trout on the review map's large rivers, and decide cutthroat's 40 m³/s (#717)

The review map's words on large rivers end "Westslope cutthroat on the Elk River was not checked." and say nothing of bull trout. The knowledge repository has since read the records for both (`research/large_rivers.md` there, merged 2026-12-30). `rear_mad_max` for WCT is 40 m³/s in `default` and `default_tuned` and open in `default_tuned_review`; the records contradict it on the Elk River and hardly test it elsewhere.

## Open decisions

1. **Should the tuned habitat go on leaving westslope cutthroat rearing out of rivers that carry more than 40 m³/s?** The review map does not change either way: it already draws those rivers. The `default` maps do not change either: `default` sizes streams by width, never reads the limit and already draws them. Only the builds that size streams by flow (`default_tuned`, and `default_tuned_parent` and `default_tuned_xing` made from it) leave them out: about 1,000 km in 16 watershed groups, about half of it on the Kootenay and Columbia, 74 km of it the Elk. Above the limit young cutthroat were caught on 9 of 28 visits to the Elk and on none of 71 visits to other undammed rivers, most of them in groups that could hardly have shown it. On dammed rivers that size, 693 visits caught none.
   - (a) Recommended: keep the limit in both, and write down why: the records show young cutthroat on one large river and hardly test the rest. The tuned builds stay as they are and go on leaving out the Elk, where the records say young cutthroat are. This treats cutthroat differently from steelhead, whose limit you opened with no catch above it because no fish record had set it. Cutthroat's can be opened at any later time.
   - (b) open it in the tuned builds only, on the same ground as steelhead: no fish record set it. The next tuned builds draw cutthroat rearing on up to about 1,000 km more of large river. Nothing already built or published changes until they are run and published, but the tuned builds we hold count as out of date, so a build that starts from one has to wait for it to be run again. It can be undone by putting the number back.
   - (c) open it in the tuned builds and in `default` as well. Beyond (b), nothing `default` draws changes. The two comparison builds that run `default` on flow would draw those rivers too, and every build made from `default` counts as out of date and is owed again. It waits for the bull trout rearing gradient move (#712), which is changing the same file. It can be undone by putting the number back.
   If not answered: the limit is kept in both and the reason written down, as (a).

## Decided at the gate

No plan gate ran in this pane: parked for the coordinator's plan gate. Mechanism, decided in the plan (2026-12-30):

- **The issue's sentences are used as written.** They are true of the write-up's tables. The contract's comment (`review_segment_v1.yaml`) carries them in its own form, ASCII and wrapped, and keeps that the limit is open in the set's tuned side since #700.
- **Both contracts stay at version 1.** Words change, no column, file, order or CRS does; #690 and #700 changed the same list at version 1.
- **No model build, and nothing is published here.** The tiles are made from the published review set, which does not change, so the map takes the new words from a rebuild of the tiles alone (owed below). The issue says the map shows it at the next tiles.
- **The limit's reach is measured by a committed script**, read-only, since the write-ups give the Elk's km and not the province's. It took under a minute as tried. (Review: it must count what `default_tuned` does not draw, not all accessible line; about half of that is lake and reservoir line the tuned builds already draw.)
- **No status section goes into `CLAUDE.md`**: #713 is cutting that file to its working rules. The record is `NEWS.md`, `research/habitat_thresholds.md` and this archive.
- **#712 is in flight and touches files this may touch** (`tests/testthat/test-lnk_config.R`, `research/habitat_thresholds.md`, `RUNBOOK.md`, `NEWS.md`; under (b) and (c) also the table of cells `default_tuned` changes, and under (c) `default`'s thresholds, manifest and README). Whichever merges second merges `origin/main` first and runs the tests again.

## Phase 1: What the map says

- [ ] `inst/extdata/review_tiles_v1.yaml`, fourth limit: replace "Westslope cutthroat on the Elk River was not checked." with the issue's two sentences, word for word
- [ ] `inst/extdata/review_segment_v1.yaml`, the large-river comment: replace "was not part of that count" with the same finding
- [ ] `tests/testthat/test-lnk_review_tiles.R`: hold the fourth limit in `keys.json` to both sentences whole (`fixed = TRUE`) and to no "not checked"; seen failing before the edit. (Review: a loose pattern would pass on other words)
- [ ] A test that reads the segment contract's lines, joins the wrapped comment and finds the cutthroat and the bull trout finding in it, since parsing drops comments and nothing else holds it (`test-lnk_review_build.R`)
- [ ] No other tracked file outside `planning/`, `data-raw/logs/` and `CLAUDE.md`'s history still says cutthroat was not checked (search, with a term that does match as the control)

## Phase 2: Cutthroat's 40 m³/s, as decision 1 is answered

- [ ] Record every bundle's `config_hash` before the first edit, at this branch's merge base: #712 moves ten of them when it merges, so `origin/main` is no reference
- [ ] `data-raw/logs/cutthroat_limit_717/`: `above_limit.R` (read-only), `above_limit.csv` (by group and river, above 40 m³/s: accessible km, km `default_tuned` rears, km it does not) and a short `README.md` naming the builds and the flow load. It reads `fresh_default_tuned` for the 14 groups it holds, and `fresh_default`'s line outside lakes and reservoirs for SHUL and USHU, as an upper bound. Expected: 896.2 km not drawn over the 14, 74.3 of it on the Elk; about 145 at most in the other two
- [ ] `research/habitat_discharge_models.md`, the fill's list of finite maxima in `default_tuned` ("CH 100, CO 40, ST 60, WCT 40"): the first three were opened by #690. Correct it under any option, WCT's too under (b) or (c)
- [ ] Under (a), the reason in three places, each found by a search afterwards: `inst/extdata/configs/default_tuned/README.md` (where it says WCT keeps `default`'s maxima; the reason is for rearing's 40, not spawning's 59.15), `research/habitat_thresholds.md` (the open maxima paragraph), and a comment at `open_cells` in `data-raw/thresholds_knowledge_fill.R`. The comment says what would reopen it, and agrees with the last paragraph of `default_tuned_review/README.md`. No bundle's `config_hash` moves
- [ ] Under (b), in place of the line above:
  - `WCT:rear_mad_max` in `open_cells` with its reason; run the script for both bundles (tried 2026-12-30: one cell of `default_tuned` moves, `default_tuned_review`'s file is unchanged byte for byte)
  - `default_tuned/config.yaml`: description, `source`, `synced` and checksum; `default_tuned_review/config.yaml`: its "Two cells differ" text and `source`
  - `test-lnk_config.R`: the review bundle's difference from its parent (one cell now, titles included), a row in the table of cells `default_tuned` changes, the maxima by bundle. `test-thresholds_knowledge_fill.R`: the opened cells and the changed-cell list; the spawning 59.15 stays pinned
  - both bundles' READMEs, `research/habitat_thresholds.md`, `RUNBOOK.md` §7
  - `config_hash` moves for `default_tuned`, `default_tuned_parent`, `default_tuned_xing` and `default_tuned_review`, and no other
- [ ] Under (c), (b) with these differences, started only after #712 has merged:
  - WCT's cell is opened in `default`'s own file and is not in `open_cells`. The script then stops for `--underpowered=WCT_rear`, which always adds that cell (reproduced 2026-12-30): it must skip a cell already open in the base, with a test
  - `default/config.yaml` (`source`, `synced`, checksum), the READMEs of `default` and `default_mad`; `default_tuned`'s file and checksum change too, and WCT is then no difference between the two
  - the tests that expect 40 for WCT on `default`'s base; `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` keep it
  - `config_hash` moves for ten bundles: `default`, `default_xing`, `default_mad`, `default_parent`, `default_minimal`, `default_minimal_mad` and the four of (b)
- [ ] The fill script reproduces both committed tuned files, and the test of that is reported as run, since it skips without a network
- [ ] The research word-limit check passes on both research files; `research/habitat_thresholds.md` sits 13 words under its limit, so cut as many words as go in

## Phase 3: Release text

- [ ] `NEWS.md`: one bullet for the words and one for the limit's decision, under the development heading, no version changed; `Bump: patch` in the pull request body under (a), `Bump: minor` under (b) or (c)
- [ ] The issue's body ticked, with the decision under `## Decisions`

## Owed at the end (reported, done after merge)

- [ ] Rebuild the review map's tiles from the published review set and publish them, from a clean checkout of the merged commit, so the map shows the new words; then read `keys.json` back. The tiles' `recipe_id` changes, since the contract is in their recipe; the set's does not until it is next built
- [ ] Tell the map's own repository that the fourth limit's text changed
- [ ] Under (b) or (c) only: run the tuned builds again before anything starts from them. `barriers_seed.R` and the crossing layer refuse a build whose `config_hash` is not its bundle's, which is every group in `fresh_default_tuned` now. The published `default_tuned_parent` keeps the old limit until it is exported again

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- The words: the test on `keys.json`, and the two contract files read side by side against the write-up's Elk and bull trout tables.
- The limit: `config_hash` of every bundle against the list recorded before the first edit and the one its option names; under (a), where both files stay as they are, the three searches for the reason; the fill script run on the committed inputs reproduces both tuned files byte for byte.
- The test files that touch these paths (`test-lnk_review_tiles.R`, `test-lnk_review_build.R`, `test-lnk_config.R`, `test-thresholds_knowledge_fill.R`, `test-dictionaries.R`) run side by side during the work; the whole suite runs once before the pull request, its files several at a time.
