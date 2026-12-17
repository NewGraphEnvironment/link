# Task: Backlog move 40: The misc crossings in the union, or out of the bundles (#617)

**If we do it:** the misc crossings in `overrides/user_crossings_misc.csv` either reach the model as crossings or barriers, or leave the bundles, so no bundle declares a file that changes nothing. **If we never do:** four bundles declare it and four more inherit it, every run loads it, and its rows reach no output while they read to a user as part of the model.

One batch (54), one member (#611), one pull request.

## Open decisions

1. Should the 42 misc crossings (31 culverts, 10 natural obstructions, 1 weir, in 14 watershed groups) reach the model?
   - a. (recommended) Yes: they enter as a fourth crossing source, as bcfishpass has them. About 259 km of stream above the culverts that today reads no human-made barrier below would read one. No stretch is blocked to fish by them; they cut the stream where they sit, so a habitat value can move on the two pieces of a split segment.
   - b. No: the file leaves the four bundles that declare it, and link stays short of crossings bcfishpass counts (14 of them in the Upper Skeena group, which holds 129 crossings in link today).
2. If 1a: what are the ten natural obstructions (7 beaver dams, 2 log jams, 1 sediment plug) in `default` and the bundles that extend it? The `bcfishpass` bundle counts them as bcfishpass does either way.
   - a. (recommended) Crossings that cut the stream but are not human-made barriers, by a row in `default`'s barrier rules. Nothing above them reads a human-made barrier because of them. The stored tables then show only the cut: crossings themselves are not kept after a run, so what is there is read from the file.
   - b. Human-made barriers, as bcfishpass counts them: about 283 km more reads a human-made barrier below, and 18 km that reads a dam next below would read a crossing instead.
   - c. Natural barriers that block fish. Up to 678 km of bull trout, 431 km of sockeye and 307 km of chinook access would close above them (kokanee and rainbow trout not measured), though sockeye are recorded above some of them (14 km reads as recorded upstream). This needs its own plan and a new access token.
3. If 1a: does `default` count the Burrell Creek weir (Kettle group) as a human-made barrier? Its note says it collapsed in fall 2025 and its passability was to be verified in summer 2026; the file still says `POTENTIAL`.
   - a. (recommended) Yes, while the file says `POTENTIAL`, as every unassessed culvert is counted and as bcfishpass does. About 327 km above it changes from reading a dam next below (Grand Coulee) to reading a crossing, and changes back by itself if a later sync says `PASSABLE`.
   - b. No: `default` counts only the culverts until the weir is verified, and the 327 km keeps reading the dam.
4. If 1a: which ids do the misc crossings take? The id is stored in the `barriers` table and exported. bcfishpass adds 1,200,000,000 to the file's id, and link already numbers its five placeholder dams outside BC 1,200,000,001 to 1,200,000,005, so misc ids 3 to 5 would collide.
   - a. (recommended) The misc crossings take a range of their own, the file's id plus 1,300,000,000. No stored id changes; comparing with bcfishpass maps one offset onto the other.
   - b. They take bcfishpass's ids, and the five placeholder dams are renumbered, which changes five stored ids and the check that looks them up.

## Decided at the gate

No gate was held in this pane; these are mechanisms the plan decides (2026-12-16), each changeable at the plan gate:

- **The phases below are written for answers 1a, 2a, 3a and 4a.** "If the owner answers otherwise", after the phases, says what changes.
- **The source is named `USER_CROSSINGS_MISC`,** bcfishpass's name (19 characters; `barriers.barrier_source` holds 20).
- **A row belongs to the group of the segment it sits on, as bcfishpass reads it, not to its CSV group.** Two rows differ: id 45 is filed under USKE and sits in MSKE, id 52 the reverse. So the load stages every row, not the rows filed under the AOI.
- **Each row is placed once:** the segment holding its measure (half open), the highest start where two overlap, its point by `.lnk_sql_locate()`. All 42 rows place on exactly one segment today, all on main stems (`blue_line_key = watershed_key`). A row filed under the AOI that no segment holds is named in a warning.
- **`crossings` gains `crossing_subtype_code`** (bcfishpass's column name), the row's subtype for a misc crossing and NULL for the other sources, so a barrier rule can read it. `crossing_feature_type` stays `DAM` or NULL.
- **The file is checked where a bad row stops early.** The weekly sync merges byte drift within seconds, and its pull requests start no workflow, so a test cannot guard it. `.lnk_barrier_rules()` therefore calls the reader first (before its built-in-rule return), as it does for our field assessments: the access spec reads the rules, so the sync's trial load fails on a bad row and the drift is `review`, labelled and not merged; a run refuses before its log row opens. The reader also refuses a subtype outside a known list, so a new one cannot be left out of `default`'s rule (`CULVERT;WEIR`) silently. It raises no warning, which the trial counts as a failed load.
- **No position dedup is added.** bcfishpass drops a modelled crossing at the exact position of an earlier row; the two modelled crossings at misc positions (12600461, 20000182) are already fixed out (`NONE`) in both bundles. The proof counts any pair that shares a position.
- **The cut spec gains `crossing_inputs=user_crossings_misc`,** only where `crossings` is in the break order and the bundle declares the file. `default` family's `cut-full-top-5` and `bcfishpass`'s `cut-full-ssf-all-4` retire for `cut-full-top-6` and `cut-full-ssf-all-5`; `cut-min-2` cuts at no crossing and stays, as does `grad-parent-2`. No `acc` token moves: no rule can block a species. New and retired rows name `next`; the pull request states `Bump: minor`.
- **`default_extrabreaks` and `default_rearbreaks` are left as they are.** They hold an older 26-row copy, declare no barrier rules and have no vocabulary row, so no run can build them.
- **`bcfishpass` needs no new rule:** its one rule covers every source (`*`).

## Phase 1: Stage the misc rows and give the union a fourth source

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" origin 617 617-backlog-move-40-the-misc-crossings-in-th --batch 54` (T from `soul_published_tree`). On a non-zero exit or any line but `FREE`, build nothing: write the line under `## Open decisions` and stop
- [ ] Read the owner's answers to the open decisions (the issue body's last `### Answered at the plan gate`), record them here, and take the matching path
- [ ] Tests first: the reader refuses a missing column, a duplicate or non-integer id and an unknown `barrier_status`; the stage writes every row whatever its CSV group; the union has a `USER_CROSSINGS_MISC` branch only when the staged table exists; on a live scratch schema a row filed under one group and sitting in another lands in the segment's group, one at an overlap lands once, and the id is offset by 1,300,000,000
- [ ] New `R/lnk_crossings_misc.R`: `.lnk_crossings_misc(loaded)` (checks, known subtypes, typed rows, NULL when undeclared), called by `.lnk_barrier_rules()`, and `.lnk_crossings_misc_stage(conn, schema, loaded)`, called by `lnk_pipeline_load()`
- [ ] `test-lnk_csv_sync.R`: `.lnk_sync_trial()` on a copy with a bad status, a duplicate id and a new subtype gives an error each time, so the kind is `review`; the shipped copy gives none (review finding 1)
- [ ] `R/lnk_crossings_union.R`: the misc branch and `crossing_subtype_code` on every branch; roxygen there, in `lnk_pipeline_crossings()` and in `lnk_pipeline_load()`; `devtools::document()`
- [ ] `test-lnk_pipeline_load.R`'s "writes no crossings table" test gains a full misc row in its stub and expects the new staged table, and still no `crossings`

## Phase 2: The barrier sets, rules and vocabulary read the source

- [ ] `.lnk_crossing_sources` and its message, `barriers_anthropogenic_unified` in `lnk_barriers_views()`, `lnk_barriers_unify()`'s roxygen and the source list `test-lnk_barriers_views.R` pins; `field_assessment` stays scoped to PSCIS and modelled crossings
- [ ] `default/parameters_barrier_rules.csv`: rule `misc_status`, two rows ANDed (`barrier_status` in `BARRIER;POTENTIAL`; `crossing_subtype_code` in `CULVERT;WEIR`), scoped to `USER_CROSSINGS_MISC`, `source` `link#611`; its checksum in `default/config.yaml` by hand (not `regen_provenance.R`)
- [ ] `dictionary_parameters_barrier_rules.csv` (`applies_to`), then `data-raw/dictionary_readme_build.R` for `configs/README.md`
- [ ] `.lnk_vocabulary_spec_cut()` and `vocabulary.csv` (two rows added, two retired, all `next`); `test-lnk_vocabulary.R` and `test-lnk_log.R` expect the new tokens, `default_minimal`'s unchanged, and a config with the file dropped refused
- [ ] `inst/extdata/configs/default_mad/README.md` names the new cut token
- [ ] `data-raw/pretest_inputs.csv`: the misc file maps to `crossings` with the other corrections, a row for `R/lnk_crossings_misc.R`; `test-pretest.R` follows
- [ ] A live test of `misc_status`: a culvert and a weir selected, a beaver dam not, a `PASSABLE` culvert not
- [ ] Mutation check: drop the source from the view, from the rule and from the spec, one at a time, and see a test fail each time

## Phase 3: Prove it on the groups that hold the rows

- [ ] `data-raw/logs/crossings_misc_611/`: build main and this branch from clean worktrees into scratch schemas on a local fwapg, one group at a time (two builds of one group share `working_<wsg>`), from the scripts in `data-raw/logs/known_habitat_603/`. Those drop the working schema, which the checks below read, so build with `LNK_KEEP_WORKING=1`, copy `crossings` and `barriers_anthropogenic` into the arm's schema, then drop it
- [ ] Groups. `default`: USKE, SPAT (after USKE: it holds stream above misc crossing 24, the one pair that spans groups), MSKE, UTRE, QUES, KETL. `bcfishpass`: USKE, MSKE, UTRE, QUES, LTRE. Seed each schema with the barrier rows its walks read from a persisted build of the same bundle, named with its version. A 180 min statement bound where kokanee is modelled (QUES), 30 elsewhere; check free disk first
- [ ] Every misc row of those groups is in `crossings` once, in the segment's group, at its status: 14 in USKE and 8 in MSKE, as the reference has; the pairs sharing a position are counted
- [ ] What moved, by measure overlap (base: `data-raw/logs/observation_breaks_396/pre_post_diff.R`; `compare.R` and `moved.R` join on the start and cannot compare the upper half of a cut segment):
  - new cuts only at misc positions, and new `barriers` rows only for misc crossings the bundle counts
  - `has_barriers_anthropogenic_dnstr`, `dam_dnstr_ind`, `remediated_dnstr_ind` and mapping codes change only upstream of one. Where the next barrier below was a dam, its token goes (KETL)
  - `access_<sp>` changes only on the piece starting at a misc cut, and only from 2 to 1 or from open to blocked within about 1 m of a barrier (the code depends on where a segment starts), each listed; any other change is a defect
  - habitat km per species, with each move at a split segment or its cluster
  - in `default`, above UTRE's three beaver dams only the cuts
- [ ] Parity for `bcfishpass`: the misc rows equal `fresh.crossings_vw_bcfp`'s (ids mapped, status, stream, measure within 1 m). Mapping codes against the local reference (its version recorded) pass when no stretch above a misc crossing that agreed before now differs, and each one still differing there has a named cause
- [ ] `lnk_aggregate()` on QUES: misc crossing 4 gets its own row, and the total to the next barrier upstream of the modelled crossing just below it falls by crossing 4's total (two modelled crossings sit between 4 and misc crossing 3 on that stream, so 3's total does not)
- [ ] List every group with stream above a counted misc crossing (the rows' groups and SPAT) in the pull request, for a partial re-model
- [ ] README with the numbers, stamps and commands

## Phase 4: Documents

- [ ] `RUNBOOK.md` §2a (the fourth source, its ids, the natural obstructions' rule; the line on the `1200000000` offset), the sources table and §7's rule row
- [ ] `research/bcfp_table_map.md` (the misc row and link's crossings build), `research/barrier_rules.md` (what is a human-made barrier in `default`), `research/output_vocabulary.md` (the tokens in force)
- [ ] `data-raw/crossings_parity.R` maps the misc offset and says so
- [ ] `NEWS.md`; `CLAUDE.md` status block, and its two lines saying the misc crossings reach nothing
- [ ] Full test suite, lint against main, `R CMD check`, `/code-check`

## If the owner answers otherwise

- **1b:** Phases 1 to 3 are replaced by one: take `user_crossings_misc` out of the four bundles' `files:` and `provenance:`, delete the four copies, its rows in `NOTICE.md`, the gate's map and its tests, and `test-lnk_csv_sync.R`'s list; check `.lnk_crossings_union()` output and the tokens do not move; Phase 4 says the file is left out and why.
- **2b:** `misc_status` is the status row alone, and the subtype column is dropped; UTRE's rows move in `default` too. With 3b as well, the subtype row stays and leaves out `WEIR`.
- **2c:** this pull request builds 2a, and the natural-barrier treatment is filed as its own issue naming move 40, left out of `planning/backlog.md`.
- **3b:** the rule's subtype list is `CULVERT`, and KETL shows only the cut in `default`.
- **4b:** the misc rows use 1,200,000,000, `.lnk_dams_usa_sql()` and the downstream guard move to a new range, and KETL, LARL and SKGT join the proof for the changed dam ids.

## Owed at the end (reported, done after merge)

- [ ] The merging session fills `next` at the release (`data-raw/vocabulary_version_fill.R`)
- [ ] The pre-run gate before the next provincial run (`R/` and `inst/extdata/` change), whose re-model moves every full-network group to the new cut tokens
- [ ] Drop the scratch schemas and worktrees of Phase 3, on the owner's word

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the two arms of Phase 3 differ only where a misc crossing was added, shown per table and per piece of stream; the reference holds the same misc crossings; each guard is seen to fail with its change undone.
