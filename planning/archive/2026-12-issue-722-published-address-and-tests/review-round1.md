## Checklist read
- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3 under `## Mechanisms`, plus "Documentation Staleness"; 24 other headings not read.
- code-check-r.md: "Under `R CMD check`, tests run from a temp dir…", "testthat counts an uncaught error…", "A `function(...)` mock hides arguments…", "Two repos pinning the same remote…", "A `pkg::` call in a test…"; 137 headings not read.
- code-check-shell.md: "A `pgrep -f` waiter…", "`timeout` is GNU coreutils…", "`pipefail` fails…", "A second `trap … EXIT`…", "Put cleanup on the EXIT trap…", "A sed/awk range…"; 73 headings not read.
- code-check-spatial.md: none read (no spatial code changed); 103 headings not read.
- index, diff and changed files read from file (the code and test hunks from the diff, and the legs test in full from the checkout; large unchanged parts of the other changed files were read only around their hunks).

## Findings

- **[severity: fragile]** RUNBOOK.md:1367-1370: the added sentence says "A later copy of that proof reads the two addresses of the published files as one", as a fact about something that exists. No such copy is in the tree: no `proof*.R` or script under `data-raw/` names the new address, and both proof scripts that compare `artifact_url` (`data-raw/logs/rearing_limits_690/proof.R`, `data-raw/logs/elk_review_700/proof.R`) still compare it byte for byte. The plan's intent is an instruction to whoever copies the proof next. As written, a reader goes looking for the copy, or trusts that a copy already handles the two addresses, and then gets a FAIL on "every input is the one the old build read" for builds from either side of the change. Saying it as a requirement fixes it, for example "A later copy of that proof has to read the two addresses … as one". The rest of the sentence holds: the proof's `ident` list includes `artifact_url`, and the wet table's row takes it from `.lnk_discharge_wet_manifest()`.
  - **Rule:** none

## Checked, not a finding
- `test-study_area_legs.R`, run from a copy in the scratch folder: 15 tests, 0 failed, 0 errors, 0 skipped. Each of six broken copies of `study_area_legs.sh` was caught:

  | broken copy | caught by |
  |---|---|
  | consolidates only after every leg | 8 failed and 2 errored expectations, the "ends early" test among them |
  | a returned pid kept pending | the "during another host's copy" test, run alone |
  | no deferral, message still printed | the "deferred behind the dispatcher" test only |
  | `ended` dropped from `burn_cyphers` | "burn mid-run" and "deferred behind the dispatcher" |
  | leg marked done when it ends | "deferred behind the dispatcher" |
  | no `CONSOLIDATING` mark | "driver killed during one host's copy" |

- One narrowing to know about: the "overlapping bucket" test (test-study_area_legs.R:227-242) now passes on a library that prints the deferral message and consolidates at once, because the dispatcher leg ends on seeing the message. The "deferred behind the dispatcher" test catches that copy, so the file as a whole still does. A copy with both message and deferral removed is what that first test is for.
- The new address answers Python's default `urllib` agent with 200 for `log.json` and one CSV. Three reads in a row each of `log.json`, one CSV and the flow manifest were all cache misses.
- CLAUDE.md's `gq` subsection agrees with fresh's `link-tests.yaml` on `origin/main` of the local checkout: it checks out link's default branch, and its comment states the one-reference-per-package limit.
- A search of the added lines in the full diff, planning files included, for home paths, machine names, tunnel host names and private repository references found nothing.
