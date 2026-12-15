## Checklist read

- code-check.md: `## Mechanisms` H3 heading list read (14); prose of "A guard's scope, escape hatches, and remedies" read (first four paragraphs); the other 13 Mechanisms H3s and the `## Rules that stand alone` H3s by heading only.
- code-check-r.md, code-check-shell.md, code-check-spatial.md, code-check-python.md: 0 headings read (no code changed in this round; the checks are claim and merge checks).
- planning/active/review-round5.md read in full (the enumeration this round re-checks).
- index, diff and changed files read from file.

## Method

No database, no test suite. `git show be2d73b3` (round 5 fixes); `git diff 49f183f2 7d8ebed3` and `git diff 7d8ebed3^1 7d8ebed3` on NEWS.md, CLAUDE.md, RUNBOOK.md; `git diff c53bfc39 7d8ebed3^1` (what the branch itself changed in CLAUDE.md and NEWS.md); `git diff 7d8ebed3^1 7d8ebed3 --stat` and the R diffs of v0.110.0; R/lnk_pipeline_classify.R:135-162; R/lnk_log.R `.lnk_config_hash()`; the evidence CSVs.

## Checks

| # | What | Verdict | Evidence |
|---|---|---|---|
| 1 | Fix 1: CLAUDE.md third fact now "In BULK and PARS, on the minimal network …" | TRUE | km.csv / km_change.csv cover BULK and PARS only; the bullet now carries the scope the NEWS, README and research copies carry |
| 2 | Fix 2: bundle README and config.yaml "holds no stream habitat outside known-habitat ranges" | TRUE | R/lnk_pipeline_classify.R:151-162: `frs_habitat_overlay()` runs after classify when the bundle declares `user_habitat_classification` and `apply_habitat_overlay` is not FALSE (default family: both hold), matched by `habitat_range_mode`; outside a range nothing but the MAD tests sets stream flags. The sentence claims nothing inside a range, so `contain`'s straddling segments do not falsify it |
| 3 | Fix 2: evidence README "no unfilled `mad` build was made to show what they would hold without the fill" | TRUE | research/minimal_network.md:105 and run.sh build only the two arms; filled_km.csv shows the same km in both arms (the preceding clause) |
| 4 | Fix 2 introduced nothing new | TRUE | the config.yaml edit moves `default_minimal_mad`'s `config_hash` against the proof's build (config.yaml is hashed, R/lnk_log.R `.lnk_config_files()`), but no text claims the proof was built at HEAD's hash: the README names commit 1a8681f6; no test pins this bundle's hash (grep tests for `sha256:`) |
| 5 | Leftover copies of the cut inference | TRUE | measure.R:108-110 comment ("the fill reached classification where the mad arm holds habitat there") states only the log's fill and the mad arm's km, both shown; round 5 #53, accepted |
| 6 | NEWS.md merge: main's side | TRUE | `git diff 49f183f2 7d8ebed3 -- NEWS.md` adds only the branch's `# link (development version)` section; nothing of 0.110.0 or below removed |
| 7 | NEWS.md merge: branch's side | TRUE | `git diff 7d8ebed3^1 7d8ebed3 -- NEWS.md` adds only the 0.110.0 section; one development heading in the file; no conflict markers |
| 8 | CLAUDE.md merge: main's side | TRUE | `git diff 49f183f2 7d8ebed3 -- CLAUDE.md` adds only the branch's #601 block |
| 9 | CLAUDE.md merge: branch's side | TRUE | the branch changed only its #601 block against c53bfc39; the 16 lines the merge removed against the branch are main's newer convention text below the marker (identical to main's), and the #593 block and RUNBOOK note are added intact; both 2026-12-14 blocks present (lines 20, 31) |
| 10 | RUNBOOK.md merge | TRUE | the branch's RUNBOOK hunks against c53bfc39 equal the merged file's hunks against 49f183f2 line for line |
| 11 | Merge touched no file a round-5 claim rests on | TRUE | the merge changes no config bundle, vocabulary.csv, R/lnk_discharge.R, R/lnk_config*, R/lnk_vocabulary.R, R/lnk_pipeline_*, research/ or the two branch tests |
| 12 | v0.110.0 vs claims about the export (round 5 #12 "build, log and export wet unfilled"; #30 tiers joined "as the export joins") | TRUE | v0.110.0's R changes (lnk_scenario_export.R, lnk_publish.R, lnk_catalog.R, lnk_tiles_build.R, new lnk_tiles_diff.R) add `tiles_diff` to the manifest and contract checks only; nothing on discharge or the segment join |
| 13 | v0.110.0 adds a hand list of bundles that should name the new one | none found | grep of the merged RUNBOOK, habitat_publish.R, lnk_tiles_diff.R and the diff contract for bundle names, discharge, wet, fill: only an example `to = "default_tuned"`; pretest_inputs.csv maps bundles by `{config}` template |
| 14 | Round 5 #1 "first shipped bundle three deep" | TRUE | main added no bundle |
| 15 | Round 5 #7 "no other bundle's token or config_hash moves" | TRUE | merge changed no bundle file |
| 16 | Version strings in branch text | none | no `0.109`/`0.110`/`v0.1` in the branch's added lines against 49f183f2 |
| 17 | Round 5's other TRUE claims (#2-#6, #8-#11, #13-#14, #16-#43, #45-#53) | TRUE, unchanged | none rests on a file the merge or v0.110.0 changed (rows 11-13) |

## Clean
