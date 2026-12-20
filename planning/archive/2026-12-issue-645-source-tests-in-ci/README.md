## Outcome

Added a `source-tests` job to link's own `.github/workflows/R-CMD-check.yaml`, beside the shared `R-CMD-check` call. It runs `devtools::test()` from a full-history checkout (after `R CMD INSTALL --no-docs .`, with no `PG*` variable), prints every skip with its reason, and fails on a failed or errored test, on a skip whose reason is not on an allowlist, and when the vocabulary append-only test did not run. It is advisory, not a required check (owner, plan gate, decision 1 a). The first design named the bad skip reasons by regex; code-check round 2 found four real source-tree skip reasons it missed, so the guard was rebuilt as an allowlist of benign reasons (no database, CI-only, tippecanoe, fwapg, sibling `fresh`, locale), which fails toward red. `CLAUDE.md` (two stale sentences and a new Working Conventions subsection), `NEWS.md` and the `test-driver_config.R` header were brought in line. Learned: a wrong `R/` line number in a dictionary CSV also staled the rendered `configs/README.md`, whose test runs under `R CMD check`, so the first proof turned both jobs red; the second proof regenerated the README and failed `source-tests` alone.

## Measurement

- `source-tests`: 13.0, 14.3, 14.6 and 15.9 min over four green runs (the two proof runs 15.8 and 12.8); the shared check about 8 min. 1784 tests, 0 failed, 278 skipped: 258 no database, 7 `On CI`, 7 tippecanoe, 3 no local fwapg, 1 `LNK_FWAPG_CURRENT` unset, 1 no sibling `fresh` checkout, 1 locale. None is for a file this repository holds. Against `main`'s 618 skips under `R CMD check` (380 for a source file or the checkout), those 380 now run.
- Proof: wrong line number in `dictionary_presence_groups.csv` (and its rendered README) fails `source-tests` alone on `test-dictionaries.R:295`; shared job green; revert green.

## Evidence

Actions runs on the pull request for branch 645-backlog-move-46-tests-that-need-the-sour: 50583773810 (first), 50585060358, 50586350690 (red, both jobs), 50587799141 (red, `source-tests` only), 50588921808 (revert, green), 50589395367 (allowlist, green). Review rounds and verdict are in this directory.

## Owed

- Mark #635 done by hand once the PR has merged, if `/gh-pr-merge` has not closed it
- Tick move 46 in `planning/backlog.md` (`/gh-pr-merge` does this)

Closed by: the pull request for branch 645-backlog-move-46-tests-that-need-the-sour
