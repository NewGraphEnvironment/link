# Task: Backlog move 26: The vocabulary fill without the Imports floors (#550)

**If we do it:** the release step that fills `next` in `inst/extdata/vocabulary.csv` runs on any host that can run git and R, so move 23's release and every token release after it fill their rows with no dependency installed first. **If we never do:** on a release host with a dependency below DESCRIPTION's `Imports:` floors, the fill stops after the release has bumped DESCRIPTION and NEWS, and someone installs the dependency and re-runs it.

One batch, one member: batch 35, #545. The umbrella's other planning words are in the issue body; this plan carries them in full.

## Decided at the gate

No plan gate in this pane (parked for the coordinator's plan gate). Drafted by the session that read the code on 2026-12-01.

- **Mechanism: option 1 of #545, `source()` the one file, never `load_all()`.** The script reaches two internals, `.lnk_vocabulary_fill()` and `.lnk_vocabulary_read_path()`. Both, and `.lnk_vocabulary_version_ok()` beside them, use base R and `utils` only, and `R/lnk_vocabulary.R` holds nothing at top level that runs a call (functions and two character vectors; its one `digest::` call sits inside a function body, so `source()` never touches it). Option 2 (a Working Conventions line asking the release host to meet the floors) leaves the fragility in place and is not taken. A mechanism the plan decides, per the umbrella.
- **A Working Conventions sentence still lands**, saying what the release host needs now (git and R, nothing else), because the line it replaces told the merging session to run the script with no word about the environment.
- **Not in this plan:** `lnk_vocabulary_read()` and the resolver keep their package-level reads (they need the installed package); only the release script changes. Move 23's build is separate (#535's body carries the wait).

## Phase 1: Tests first (fail on main)

- [ ] In `tests/testthat/test-lnk_vocabulary.R`, a test that the script sources `R/lnk_vocabulary.R` and calls no `load_all`, `pkgload`, `library(link)` or `requireNamespace`: read the script text, drop comment lines, grep. Restore-the-bug proof: the same test fails against the current script.
- [ ] A test that runs the script end to end in a throwaway git repository (review: library paths cannot hide `.Library`, which holds pkgload, fresh and digest on this host, so the proof is what loaded, not what was visible): copy `DESCRIPTION`, `NEWS.md` and `R/lnk_vocabulary.R` into a temp directory with a `vocabulary.csv` holding one `next` row (reuse `vocab_write` / `vocab_header`), rewrite DESCRIPTION's `Version` and NEWS's first heading together to a fresh version, `git init` (no commit needed for the pass case), and run `Rscript` on the script by absolute path with `withr::local_dir()` set to the temp repo (`system2` has no cwd argument). Point `R_PROFILE_USER` at a throwaway profile that registers `reg.finalizer(globalenv(), function(e) writeLines(loadedNamespaces(), f), onexit = TRUE)`; expect `FILLED 1 <version>`, the cell filled, every other byte unchanged, and no namespace loaded outside base, utils, methods, stats, graphics, grDevices, datasets. Empty `R_LIBS*` is a bonus only. Skip when `Rscript`, `git`, the script or `R/lnk_vocabulary.R` is absent; the skip helper lives in the test file (`driver_path()` is in `test-driver_config.R`).
- [ ] Restore-the-bug proof: run the same test against `main`'s script (`git show origin/main:data-raw/vocabulary_version_fill.R`) and show it loads `pkgload`.
- [ ] The three refusals the script already makes (a version that is not DESCRIPTION's, a NEWS heading that does not match, an existing `v<version>` tag) each tested in the same throwaway repository (the tag case needs a commit first, with `-c user.name= -c user.email=` set), expecting a non-zero exit and the CSV byte-identical.

## Phase 2: The script

- [ ] In `data-raw/vocabulary_version_fill.R`, replace `pkgload::load_all(quiet = TRUE)` with `source(file.path("R", "lnk_vocabulary.R"), local = TRUE)` after the repository-root check, which already refuses a run from anywhere but link's root (`DESCRIPTION` names `link`).
- [ ] Rewrite the header comment: loaded by `source()` from `R/lnk_vocabulary.R`, no dependency installed, no `load_all()`; keep the usage and refusal text.
- [ ] Phase 1's tests pass; then run the script in a temp copy of the tree with a made-up newer version and a `next` row added, and compare its output file byte for byte with `.lnk_vocabulary_fill()` run on the same input through `link:::` or `devtools::load_all()` where this host's fresh allows it, else against the expected strings the existing fill tests hold.

## Phase 3: Words

- [ ] `CLAUDE.md`: Working Conventions, "A vocabulary row names its release `next`": say the fill needs git and R and no installed dependency (it sources one file), and drop nothing else. Add the status block for this move at the top (dated 2026-12-01; no token moves; owed: nothing beyond the merge; facts: the two internals' dependencies, the `source()` mechanism). Cite #545 and #550.
- [ ] `RUNBOOK.md` "Adding a token" (about line 1139): at most one clause, since the move order has a later move editing that file; the backlog's Touches for this batch omit RUNBOOK, so name the addition in the PR body.
- [ ] Re-read `CLAUDE.md` line 1876 and 1880 and the 2026-11-29 status block's "Owed: the fill at each release" and change only what stops being true.
- [ ] `NEWS.md` bullet under the development heading, no version change; the PR body states `Bump: patch`.

## Phase 4: Verify and ship

- [ ] `devtools::test()` over `test-lnk_vocabulary.R` (and the driver tests that read data-raw), `lintr::lint_package()` per-file diff against main for the files touched, `R CMD check` not needed (no `R/` or `man/` change).
- [ ] Confirm the gate does not watch the script: `data-raw/vocabulary_version_fill.R` is not in `PRETEST_LINK_PATHS` (`data-raw/pretest.R`), so no map row is needed; say so in the PR body.
- [ ] `/code-check branch`, fixes as follow-up commits.
- [ ] `/planning-archive`, then `/gh-pr-push`; the PR body carries `Closes #545` and `Closes #550`, outside any code span.

## Owed at the end (reported, done after merge)

- [ ] Tick move 26 in `planning/backlog.md` (`/gh-pr-merge` does it); unblocks moves 17, 23, 28 and 29 from this move's side.
- [ ] Move 23's release, if it fills a `next` row, runs after this merge (or on a host meeting every floor).

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the end-to-end test runs the script with no non-base namespace loaded and fills a row; the static test fails against `main`'s script; the filled bytes equal the `load_all()` path's.
