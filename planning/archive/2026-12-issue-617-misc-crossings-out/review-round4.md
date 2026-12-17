# Code check, round 4: branch `617-backlog-move-40-the-misc-crossings-in-th` against `51c8cac4`

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3s under `## Mechanisms` (table rows skipped; the middle of "A guard's scope, escape hatches, and remedies" and the end of "Serialization loses meaning silently" not reached), plus "Do not edit files a long test run is reading", "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present". The other headings not read beyond the index.
- `code-check-r.md`: the opening (up to 1,800 characters each) of six headings: "A `data-raw/` script must load the source tree, not the installed package"; "`identical()` on two reader results tests the reader, not the file"; "`on.exit()` at a script's top level never fires"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires". The other headings (about 130) not read beyond the index.
- `code-check-shell.md`: the opening of "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". The others (about 76) not read beyond the index.
- `code-check-spatial.md`: none read beyond the index (about 100 headings); the commits reviewed hardest change no spatial code.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** CLAUDE.md:27: "The row reads `none` here because no run read the file; a file a run did read keeps its inputs" is false, and it is round 3's own fix. Every run read the file: `NEWS.md:6` in this branch says "loaded by every run", and the evidence README says "every run loaded it". Up to link 0.108.1 a run also used it: the load appended the group's misc rows to `<schema>.crossings` (`.lnk_pipeline_load_crossings()` before `4feb480a`; `NEWS.md`, 0.108.2), and from 0.32.0 the crossings step then dropped and rebuilt that table. So the rule as written gives the wrong answer for its own example: a run did read this file, so it would "keep its inputs" (`crossings`), where the row is `none`. What makes `none` right is that the rows reached no output over the range a gate compares. The session that next deletes a bundle file is told not to re-derive this. Suggested: "The row reads `none` here because the file's rows reached no output; a file whose rows did reach one keeps its inputs."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and holding

- **The other two round 3 fixes.** Ids 34 and 35 are beaver dams, and modelled crossings 12600461 and 20000182 lie on the same streams within 1 m of them (read-only query). Both are `NONE` in the `default` and `bcfishpass` fixes with a note saying they were moved, and `.lnk_crossings_union()` drops a `NONE` crossing. `misc_reach.R`'s header names `51c8cac4`, a main commit that holds the file.
- **The dictionary commit.** `R/lnk_presence.R` reads `group_code` at line 161 and `species_code` at line 162; no other tracked dictionary names a line in that file. `test-dictionaries.R` passes on a copy of the head (464 expectations, the README render among them), and on `51c8cac4` fails the two expectations `progress.md` reports.
- **The status block at CLAUDE.md:77.** "`user_crossings_misc` reached no table" holds read as it stands, of the load after move 39. It would not hold of the load before it.
- `test-lnk_config.R` and `test-lnk_csv_sync.R` pass on a copy of the head. `compare.R` rerun there leaves the committed CSVs unchanged.
- No address, home path or ssh target in the added lines.

Not re-run: `side.R`, `misc_reach.R`, `test-pretest.R`, `test-lnk_pipeline_load.R`. `progress.md`'s full-suite totals were not checked.
