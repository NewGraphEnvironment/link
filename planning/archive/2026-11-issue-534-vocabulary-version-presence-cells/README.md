# Backlog move 22 (#534): vocabulary rows name their release `next`; six presence cells

## Outcome

Move 22 landed two of its three members. **#523 (option a):** a row of `inst/extdata/vocabulary.csv` added or retired on a branch carries `next` in `introduced` or `retired`; the reader refuses anything else there but `x.y.z`; `.lnk_vocabulary_fill()` and `data-raw/vocabulary_version_fill.R <version>` write the cut version at the release (refusing a version that differs from `DESCRIPTION` or NEWS's first heading, or is already tagged); the vocabulary test refuses a version above the package's own and lets `next` become a version but not the reverse. The release skill has no repo hook yet, so the merging session runs the fill by hand (`CLAUDE.md`, "A vocabulary row names its release `next`"; an issue asks the release skill for one). **#515:** the owner confirmed all six native-range cells as written (RB in CRYL, UFRT, TUTR and ST in TURN absent; CT in CLRH and DUNC present), so no overlay row and no output token moved; CRYL was kept absent where McPhail and Carveth (1993) call the upper Liard native and the generalized Provincial Fish Ranges layer reads exotic. **#516 (kokanee)** was held at the plan gate for a sockeye and kokanee literature review: its body carries the review's questions with this plan's measured forks, and it is placed in no move. The owner's Duncan cutthroat sighting led to #542, a link-owned table of fish observations (our surveys, colleagues' data, literature records). Write-up: `research/species_presence.md`, "The six cells left to the literature".

The review took four rounds and ended on an enumeration of 67 checks and claims. The mechanism it named: each check read the set its author had in mind rather than the set its claim is about (main's rows for the branch's, the shipped table for one holding `next`, whole lines for the two version fields, a failed read for an empty one). Round 3's finding sat inside round 2's fix.

## Measurement

- The generalized range layer (`WHSE_FISH.FISS_FISH_RANGES_SP`) reads rainbow trout exotic over all 35 BC Liard groups (core at most 1 %), while bcfishpass's copy marks RB present in 15 of them; westslope cutthroat are core over 99.8 % of CLRH and 99.9 % of DUNC; steelhead touch 0.1 % of TURN; no rainbow polygon in TUTR.
- Tests: full suite at `efebeed2` 1,614 tests, 0 failures; `R CMD check` (tests included) at both merged heads, 0 errors, 0 warnings, 3 notes on files this branch does not touch; no lint added against `origin/main`. The new guards each go red with their defect restored (old reader, old append-only check, a hand-written version above the package's, a tagged version in the fill).

## Evidence

`data-raw/logs/presence_range_515/` (its README).

## Owed

- At this release, run `Rscript data-raw/vocabulary_version_fill.R <version>` in the release tree after step 7 (it prints `FILLED 0`: this move mints no row) and stage `inst/extdata/vocabulary.csv` if it changed; until the release skill runs it itself.
- Run the pre-run gate again before the next provincial run (`R/` changed).
- The Duncan sighting's date and place, for #542's first row (the owner).

Closed by: the pull request for branch 534-backlog-move-22-how-vocabulary-rows-name
