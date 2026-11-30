# Review round 5: the merge of origin/main (0.97.0) into #534 (31cf7a66)

## Checklist read

- code-check-r.md: read in full "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "A `data-raw/` script must load the source tree, not the installed package", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`identical()` on two reader results tests the reader, not the file", "`package_version()` errors on a pre-release version string" (7 read; 127 not read).
- code-check-shell.md: index lines for "awk `==` compares version strings as numbers, so `1.1` matches `1.10`" and "A failed `git fetch` leaves the comparison you make next reading stale refs" checked against the CLAUDE.md tag check (which uses `~ /next/`, not `==`); no full section read (75 not read).
- code-check-spatial.md: no heading applies to this diff (99 not read).
- code-check.md: the prose (table rows skipped) of every H3 under `## Mechanisms`, read through "Zero-length, empty, and unset are three different things"; the remaining Mechanisms H3s by index line only. No `## Rules that stand alone` section read in full.

## What was checked

1. **Resolution lost or duplicated nothing.** For CLAUDE.md, NEWS.md, planning/backlog.md and RUNBOOK.md (the four files both sides changed), the sorted `-U0` changed lines of `base..^1` equal those of `^2..merge`, and those of `base..^2` equal those of `^1..merge`: each side's changes are in the merge exactly once and nothing else moved. NEWS headings in order: `# link (development version)`, `# link 0.97.0`, `# link 0.96.0`, `# link 0.95.2`, one dev heading. CLAUDE.md holds the #534 status block above #533's, both whole. The backlog has move 21 done (main), move 22's branch row, batch 29's tick (main) and batches 30/31 (branch).
2. **No stale version for this PR's work.** The branch's added lines in NEWS.md, CLAUDE.md, RUNBOOK.md and tests name no release version for #523/#515; the only version literals are the test's temp-file fill targets (`0.96.0`, `1.2.3`, `9.9.9`) and historical statements in the archive. `inst/extdata/vocabulary.csv` is untouched by the branch; its highest version is 0.93.0.
3. **Tests and fill script against 0.97.0.** The ceiling test compares each x.y.z cell with `utils::packageVersion("link")` (0.97.0 at the merge); every cell is at or below it. The append-only test reads main's `vocabulary.csv`, which main did not change. The fill script refuses unless its argument equals DESCRIPTION's Version and NEWS's first heading and `v<version>` is untagged; at this PR's release /gh-pr-merge writes 0.98.0 into both and v0.98.0 does not exist, so it runs (FILLED 0: the branch adds no `next` row). Tags run to v0.97.0. Main's `test-yaml_locale.R` (no bare `read_yaml()` in `R/`) is unaffected: `R/lnk_vocabulary.R` reads no YAML.
4. **NEWS heading.** `# link (development version)` matches soul's `NEWS_DEV_RE` (`[(](development( version)?|dev|unreleased)[)]`), so `news_top_is_dev` reads the top section as development.
5. **Auto-merged files.** RUNBOOK: the branch's edits (§6b "Adding a token", the sync `review` row, the §8d gate paragraph) and main's (§7 discharge columns and reservoirs, §8d fresh pin) touch disjoint paragraphs and read coherently. Main's `data-raw/pretest_inputs.csv` rows do not touch the branch's files; `R/lnk_vocabulary.R` stays mapped `any` and `data-raw/vocabulary_version_fill.R` is outside `PRETEST_LINK_PATHS`. No `R/` file was changed by both sides.

## Clean
No issues found.

index, diff and changed files read from file
