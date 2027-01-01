# Code review, round 3 (link#717, branch diff)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under "Mechanisms", table rows and evidence blocks skipped; and "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". 22 other headings not read in full (index line only).
- `code-check-r.md`, 13 headings: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take no `info` argument", "A database driver's value is not a base R type — and it fails twice", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires". 129 not read.
- `code-check-shell.md`: none of its 79 headings read in full. The diff changes no shell script.
- `code-check-spatial.md`, 4 headings: "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place", "A name is not a key: `GNIS_NAME` matches features all over BC". 99 not read.
- index, diff and changed files read from file, with limits: of the index, the Python part's rules were read in the full text instead, and the longest index lines were cut at 210 characters. The changed files were read at every hunk, and beyond the hunks only where a claim needed it. The resume block in `planning/active/progress.md` was skimmed. The unchanged parts of the long test and research files were not read.

## Findings

- **[severity: fragile]** tests/testthat/test-thresholds_knowledge_fill.R:253-254 — The new comment gives the reason a blank maximum must refuse: "Blank is no limit but no range either: the filled minimum would stand beside no maximum, and fresh's BETWEEN would pass nothing." That is not what fresh does. `.frs_build_ranges()` turns a blank `*_mad_max` beside a filled minimum into `Inf`, at the pinned v0.62.0 and in the installed 0.68.0. Reading `default`'s table with WCT's `rear_mad_max` blank gives the range 0.03 to Inf, `.frs_sql_num()` writes `'Infinity'::double precision`, and Postgres passes 50 m³/s through it. link's own dictionary says the same (`dictionary_parameters_habitat_thresholds.csv`, `rear_mad_max`, default `Inf`), and so does the script's refusal message, "already open", which the next assertions match. So a blank maximum is an open limit, not an empty one. The refusal works and the assertions are right, but the stated reason is false, and it would lead someone to treat a blank cell as "no habitat". Fix: say that a blank reads as open in fresh, and that the script refuses it so that an open limit is always written as 9999.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** inst/extdata/configs/default/README.md:34 and inst/extdata/configs/default/config.yaml:251 — Both lines, extended by this diff, say what `default`'s thresholds file is: "fresh's copy, plus" a list of changed cells. The list leaves out chinook's near-river pair (`rear_river_measure` model, 3 m³/s, 15 m, 1,000 m; #364). fresh's copy does not hold it: at v0.33.0, the version named in `derived_from`, the file has no such columns, and at v0.62.0 they are there and blank for chinook. The bundle README's "Documented departures from bcfishpass" (lines 5 to 17) does not name the pair either. The new section 8 of `research/default_vs_bcfishpass.md` does name it as a differing cell, so the branch now holds two lists that disagree. The pair is also one of the few listed cells that acts in `default` itself, by width. The gap is older than this branch, and it is the same kind as round 2's finding. A cell-by-cell comparison of the two bundles' files gives 23 differing cells, and this pair's four are the only ones the README and the manifest do not account for. Fix: add the pair, with #364, to both lines and to the README's departures.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** research/habitat_discharge.md:21 — "WCT's row equalled the CO row, cap included, until #717" is not true of the file before #717 either. The minima (0.164 and 0.03) and the rearing cap (40) were equal, but the spawning cap was not: 59.15 m³/s for cutthroat, open (9999) for coho, in `default` then and now and in `bcfishpass`. The sentence was loose before this branch ("equals the CO row, cap included"). The edit re-dated it without checking it, and this branch's other changed passages state cutthroat's 59.15 as the one finite spawning maximum, so the files now contradict each other. Fix: "WCT's minima equal CO's, and its rearing cap did until #717".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The mechanism, and every place it reaches

All seven findings of the three rounds come from one habit: a sentence is written or re-dated from another sentence (the write-up's summary, an old log row, a neighbouring list, an earlier version of the same line) and checked for agreement with that sentence, not with the thing it describes. A qualifier is lost ("unregulated", "with a flow of their own"), or a list is extended by one item without recomputing the list. The remedy is to recompute each list from the files and read each qualifier at its source.

The set below is every passage of prose the diff wrote or changed outside `planning/`, and the copies elsewhere of the facts it changed.

| place | checked against | verdict |
|---|---|---|
| `NEWS.md`, both bullets | thresholds files, `config_*.csv`, `above_limit.csv` (896.2 + 144.5 km), write-up, contract diffs | holds |
| `RUNBOOK.md` §6b and §7 | fill script, bundle files | holds |
| `cutthroat_limit_717/README.md` | the two csv files, the log, round 2's reading of the run logs | holds |
| `above_limit.R`, `config_check.R` headers | the code | holds |
| `thresholds_knowledge_fill.R` comments | the code, four base values | holds |
| `default/README.md`, departures bullet on cutthroat | write-up, thresholds, method table | holds |
| `default/README.md` thresholds row; `default/config.yaml` source | 23 differing cells, fresh's file at two tags | finding 2 |
| `default_mad/README.md`, `config.yaml` | every finite maximum in `default`'s file | holds |
| `default_tuned/README.md`, `config.yaml` | cell-by-cell difference from `default` | holds |
| `default_tuned_review/README.md`, `config.yaml` | cell-by-cell difference: one cell, 0.0849 to 0.25 | holds |
| `review_segment_v1.yaml`, `review_tiles_v1.yaml` | write-up's Elk River and bull trout tables | holds |
| `research/README.md` index row | the file it describes | holds |
| `default_vs_bcfishpass.md` section 8 | 23 differing cells, each traced to the file named for it | holds, complete |
| `habitat_baselines.md`, what the records say | write-up and its two logs: 9 of 28, 5 of 21, 4 of 7, 20 fish on the 9 counted catches, 71 = 62 + 9 by group, 693 regulated | holds |
| `habitat_baselines.md`, what it moves | `above_limit.csv` summed by river; the evidence of #690 and #700 | holds; "leaves out" describes the build held, as round 2 noted |
| `habitat_discharge.md`, cutthroat's row and caps | thresholds files | finding 3; the caps sentence holds |
| `habitat_discharge_models.md`, `habitat_validation.md` maxima | every finite maximum in three bundles | holds |
| `habitat_thresholds.md`, `minimal_network.md` | fill script; #700's evidence | holds |
| test comments, four files | fresh's code, bundle files | finding 1; the rest hold |
| descriptions of `default_extrabreaks` and `default_rearbreaks` ("thresholds have moved since") | their files | still true |
| `default_minimal_mad`, `default_parent`, `default_xing`, `default_tuned_parent`, `default_tuned_xing` READMEs and manifests | search for limits and maxima | name no value that moved |
| result tables built before the change (`habitat_thresholds.md`, `habitat_discharge_models.md`, `minimal_network.md`) | their species rows | hold no cutthroat row built at the old limit without saying so |
| vignette and its data script | the bull trout cells they compare | not affected |

## Checked, with nothing found

- The changed test files, with `test-dictionaries.R` and `test-lnk_rules_build.R`, run on a scratch copy of the branch head: 456, 222, 147, 118, 536 and 365 passed, none failed, one skipped in `test-lnk_review_build.R`.
- `config_check.R`, run on the same copy, reproduces `config_after.csv` byte for byte. The checksums of the three thresholds files match their manifests.
- The write-up cited is on the knowledge repository's default branch, public, and identical to the copy given.
- `above_limit.R` was read, not run again; rounds 1 and 2 cover its output.
- Private text in the added lines, searched for home and scratch paths, network and email addresses, host labels, tunnels, ports, credentials and private repository names: none added beyond a host label already in a research header line this diff edits (`research/habitat_baselines.md:3`).
