# Review round 2: backlog sweep 2027-01-02 (#746)

Read at ab6cfeda (`origin/main` b9bcb58b as this checkout last fetched it), 2027-01-02, by reading alone. No database query and no model run. `review-round1.md` was opened after the finding below was in hand.

## Checklist read

- code-check-python.md: in full
- code-check.md: the prose of all 14 H3s under "Mechanisms", without the table rows and the evidence blocks; "Documentation Staleness". The other 24 of 39 headings not read past the index
- code-check-spatial.md: the opening of "A relation between FWA watershed codes is not a place" and of "FWA `upstream_route_measure` misses the next segment's start" (for batch 82's rule on one line and between lines). The other 101 of 103 not read past the index
- code-check-r.md: the opening of "Two repos pinning the same remote at different tags is an unsolvable install" (for the pin). The other 144 of 145 not read past the index
- code-check-shell.md: none of its 81 headings read past the index; the diff adds no shell script

index, diff and changed files read from file: the diff whole; of the index, the first part from file and the rest from the copy in the project instructions; the changed files through the diff and the checkout, and `planning/backlog.md` at the added lines and where a search led, not whole

## Sentences changed after round 1

| sentence | source | verdict |
|---|---|---|
| batch 81, #741: most rows name lines that no longer hold what they cite, in fresh and in `R/lnk_barrier_overrides.R` | each cited line of `R/frs_habitat.R`, `R/frs_habitat_classify.R` and `R/frs_habitat_predicates.R` printed at v0.68.1 and v0.69.0; lines 140 to 156 of link's file | held. The references to `R/lnk_barriers_unify.R`, `R/lnk_pipeline_prepare.R` and `R/lnk_pipeline_connect.R` still stand |
| batch 81 (2): `grad-parent-2`'s successor on a spec that names the new cut token | `.lnk_vocabulary_spec_grad()`, `.lnk_gradient_parent_cut()`, `.lnk_vocabulary_match()` | held |
| batch 83 Touches: gained `research/minimal_network.md` | its line 119 | held, and the line is still short: finding 1 |
| batch 83 (3) heading: of the minimal network, only its `log` rows travel | `.lnk_streams_parent_builds()`, `_state()`, `_judge()`, `_apply()` | held |
| Verified, on #744 and #743 | the live bodies | held: both say it now. What they said before was not read |
| task_plan.md: most rows; five clashes | the rows above; the Touches lines of moves 15, 17, 25, 57 and 58 crossed by script | held. The script also prints `CLAUDE.md` between moves 17 and 25, which was there before |
| #744 and #743, the edited boxes and the Order section | batches 81 and 83 | held, no contradiction |

## The builder's instructions

| batch | checked against | verdict |
|---|---|---|
| 81 (1), (3), (4), (5) | move 17's plan on its branch; fresh's releases, #439 and #440; #744; fresh's `back.tsv` at v0.69.0, whose groups are exactly the 19 | held |
| 81 (2) | the live rows of `vocabulary.csv`; `RUNBOOK.md` "Code changes can need a token too"; `data-raw/barriers_seed.R` 142 to 168 | held |
| 81, the pin itself | fresh v0.69.0 asks for the same gq release as link, so the two pins install together | held |
| 82 (1) to (6) | `.lnk_pipeline_prep_minimal()`, its tests, `.frs_barriers_reduce()` at v0.69.0, `pretest_inputs.csv`, `RUNBOOK.md` §8d | held. What the v0.69.0 reduction keeps passes the rule as written, on one line and between lines |
| 83 (3) to (7) | `R/lnk_gradient_parent.R`, `study_area_run.sh` (the reload gate and `compare_inputs()`), `.lnk_inputs_agree()`, `wsg_run_one.R`, `streams_parent.R`, `pretest.R`, `RUNBOOK.md` §8d | held |

## Files that name a retired token, the pin, or "one machine only"

- Tokens and pin, in more than one wording: batch 81's Touches line covers every file that has to change. `data-raw/streams_parent.R` and `tests/testthat/test-streams_parent_build.R` name a token and take any numbered successor.
- "One machine only": `RUNBOOK.md`, `inst/extdata/configs/default_parent/README.md` and `research/minimal_network.md` are on batch 83's line. Two more files say it and are not: finding 1.

## Live bodies

#747 and #748 hold every line of their batch sections, compared by script. #740, #741, #743, #744 and #749 agree with the file and with each other. The Moves rows, the Order rows and the singles #203 and #745 agree with the sections.

## Private text

Searched `planning/active/` for home paths, network addresses and machine names, and read the diff's added lines: nothing found.

## Findings

- **[severity: fragile]** planning/backlog.md, batch 83, the **Touches** line (and #748, generated from it), a line round 1 already changed once: two files that state the rule this batch ends are missing, and editing them has an effect the batch does not mention. `inst/extdata/configs/default_parent/config.yaml` lines 12 and 13 and `inst/extdata/configs/default_tuned_parent/config.yaml` lines 15 and 16 both say that a build "runs only where both schemas and the table exist (the dispatcher)". A session working from the line corrects `RUNBOOK.md`, the one README and the research file, and leaves both bundles saying that cloud machines cannot run them.
  If it does correct them, `.lnk_config_hash()` (`R/lnk_log.R` 52 and 78 to 91) hashes each `config.yaml` whole, along the `extends` chain, description included. So the `config_hash` of `default_parent`, `default_tuned_parent` and `default_tuned_review` moves with no output changed. Move 17's stored province-wide `default_parent` build then no longer matches its bundle: `data-raw/recompute_readers.R` line 114 reports `config_differs` for its groups, and `data-raw/barriers_seed.R` line 162 refuses them as a source. The file also maps to `any` in `data-raw/pretest_inputs.csv` line 123.
  Batch 83 should name both files and say which way it goes: correct the sentence and accept the new hash, stated in (7) for `NEWS.md`, or leave the two descriptions on purpose and say why. An earlier batch of this file already warns of the same effect for `default_tuned`'s `config.yaml` (line 1612). Round 1's finding 2 counted only two other places that state the rule, which is why the line is still short.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "Written data outlives the fix"
