# Code review, round 4 (link#717, branch diff)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under "Mechanisms", table rows skipped and the longest lines cut at 900 characters; and "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". 22 other headings not read in full (index line only).
- `code-check-r.md`, 6 headings, evidence blocks skipped and long sections cut at 3,500 characters: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks". 136 not read.
- `code-check-shell.md`: none of its 79 headings read in full. The diff changes no shell script.
- `code-check-spatial.md`, 2 headings: "A name is not a key: `GNIS_NAME` matches features all over BC", "FWA main flow is not edge type 1000 alone". 101 not read.
- index, diff and changed files read from file, with limits: of the index, the Python part and the first part of the R section were read, and the rest was reached by heading only. The changed files were read at every hunk, and beyond the hunks where a claim needed it. The resume block in `planning/active/progress.md` and the three earlier review files were read in the diff, not re-verified.

## Findings

- **[severity: fragile]** research/habitat_baselines.md:51, and the same claim in NEWS.md:3, inst/extdata/configs/default/README.md:18, inst/extdata/configs/default/config.yaml:251, inst/extdata/configs/default_tuned/README.md:31 and research/default_vs_bcfishpass.md:69 — Each states as a fact that no fish record set cutthroat's 40 m³/s. The write-up this branch cites does not say so. Under "Where the limits come from" it says that the value has no row in its evidence table, that link took it from bcfishpass's example parameter file, and that "we do not know what it rests on there". Its statement that none of the limits came from its own fish records is about the first three species, chinook, coho and steelhead. So the origin is unknown, not known to be free of fish records. The sentence was carried over from #690's three limits to a fourth species, which is the mechanism of the earlier rounds. It matters because it is given as the ground for the change, in the release note and in a manifest's provenance. It is not shown to be false, and it is the ground named in the options the owner chose from, so the decision is not in question, only the wording. Fix: say what is known, for example "no source is known for that limit" or "it came with bcfishpass's example parameter file, and what it rests on is not known". The issue's body uses the same words. One of the six places, section 8 of research/default_vs_bcfishpass.md, was written in round 2's fix; the other five sentences are the branch's own, not an earlier round's.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The earlier fixes, each against what it describes

| fix | checked against | verdict |
|---|---|---|
| `habitat_baselines.md`, "unregulated" and the Elk's caveat | the write-up's definition of unregulated and its Limits section | holds |
| `habitat_baselines.md`, 693 regulated visits | the write-up's Limits section | holds |
| `habitat_baselines.md`, "What it moves" | `above_limit.csv` summed by river, the script's own statement of what it counts, #690's evidence | holds; "leaves out" describes the build held, as rounds 2 and 3 noted |
| `cutthroat_limit_717/README.md`, build and flow lines | the script and its log; the build date itself was not queried again | consistent |
| `default_vs_bcfishpass.md` section 8 | a cell-by-cell comparison: 23 differing cells, all accounted for with section 7 | holds, but for the finding |
| fill script and test comments on a blank maximum | fresh 0.68.0 reads it as 0.03 to Inf; the script refuses it | holds |
| `default/README.md` and `config.yaml`, chinook's near-river pair | thresholds file (model, 3 m³/s, 15 m, 1,000 m), `rules.yaml`, `habitat_rearing_rules.md` | holds |
| `habitat_discharge.md`, "WCT's minima equal CO's, as its rearing cap did until #717" | thresholds files: 0.164 and 0.03 in both, caps 40 and 40 before | holds |

One slip that is punctuation only, so not a finding: in `inst/extdata/configs/default/README.md:35` the comma between "(link#697)" and "WCT's rearing MAD maximum" is missing, and two items of the list run together.

## Checked, with nothing else found

- `config_check.R`, run on the branch head with its output in a scratch folder, reproduces the committed `config_after.csv` byte for byte, so round 3's manifest edit is in it. Ten bundles' `config_hash` move against `config_before.csv` and three do not.
- The fill script, run with its output in a scratch folder, reproduces `default_tuned`'s and `default_tuned_review`'s files byte for byte, and reports cutthroat's maximum "already open". The three thresholds checksums match their manifests.
- Every finite flow maximum in the `default`, `default_tuned` and `bcfishpass` files, against the READMEs, manifests, `RUNBOOK.md` and research files that name them: they agree.
- Both contracts' sentences, against the write-up's Elk River and bull trout tables: they agree.
- `NEWS.md` names five configs that size by flow and can draw more. `default_tuned_review` sizes by flow too and is rightly absent, since its limit was open already.
- The rest of the repository outside `planning/`, `data-raw/logs/` and `CLAUDE.md`, searched for the old limit, "not checked", "two cells", lists of maxima and the review bundle's name: no stale statement found.
- The changed tests were read, not run. `above_limit.R` was read, not run.
- Private text in the added lines, searched for home and scratch paths, network and email addresses, host labels and credentials: none added beyond a host label already in a research header line this diff edits (`research/habitat_baselines.md:3`).
