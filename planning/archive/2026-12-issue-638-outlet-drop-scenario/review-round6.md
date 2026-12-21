# Code check, round 6: the merge of origin/main (f8383f27) into the branch (18ac1518)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped; of the
  stand-alone rules, "Documentation Staleness". The other stand-alone headings, and the
  Security and Spreadsheets sections, were not read (no shape in this diff).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading names a tool,
  shape or pattern this diff uses (a hand-resolved conflict in two Markdown files), so none
  read.

## What was checked

- **Nothing lost or duplicated.** `git diff f8383f27 HEAD -- NEWS.md CLAUDE.md` adds only the
  PR's development section and its 2026-12-19 status block; `git diff 55dd7a17 HEAD` adds only
  main's 0.113.0 and 0.112.4 sections, its 2026-12-20 block and its other edits to CLAUDE.md
  (the superseded BABL bullet, the convention syncs below the marker). Each block's text is
  byte for byte its side's. NEWS.md holds 184 `# link` headings, 182 on the branch's parent
  plus main's two.
- **NEWS structure.** `# link (development version)` stays first, its bullets, a blank line,
  then `# link 0.113.0`, `# link 0.112.4`, `# link 0.112.3`. A release writing the next
  version (0.114.0 at the branch's minor bump) over the development heading leaves a valid
  order.
- **CLAUDE.md order and spacing.** 2026-12-20 above 2026-12-19, one blank line between every
  block, none left over from the conflict markers.
- **Cross-claims after the merge.** main's block says link pins fresh v0.61.3: true at HEAD
  (DESCRIPTION's floor and `Remotes:`). The PR's block and NEWS bullets name no fresh version
  and no release version; its BULK and MORR measurements ran at fresh 0.60.1, and 0.61.3
  changes only the lake-adjacent spawning step's plan with identical habitat (and MORR models
  no kokanee), so its "nothing but the marks and that token moves" still holds. Both blocks
  owe the pre-run gate before the next provincial run, consistently. No file the PR adds
  names 0.113.0 or 0.112.4 as its own release.
- **Auto-merged files** ("A fix lands in one of two callers that share a harness", a merge
  from the other side): main's added lines carry no reference to the tiles v1 contract, the
  barrier-rule sources or the mapping-code persist the branch changed outside committed logs.
  `data-raw/pretest_inputs.csv` holds both sides' rows (main's `lake_vertices`, the branch's
  `tiles_habitat_v1`/`v2` rows). `inst/extdata/configs/README.md` holds main's
  `dictionary_parameters_fresh` line references and the branch's `status_correction` text;
  none of main's references point at a file the branch changed.

## Clean

No issues found.

index, diff and changed files read from file
