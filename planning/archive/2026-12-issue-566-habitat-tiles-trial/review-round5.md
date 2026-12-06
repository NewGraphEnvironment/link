# Code-check round 5 (#566): the merge of origin/main (a669437c)

## Checklist read

- index: in full (1116 lines).
- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); of the rest, headings by index only (none applies to a prose merge). The rule that applies is "A fix lands in one of two callers that share a harness" (its merge paragraph: grep main's added lines for what the branch's claims rest on).
- code-check-shell.md: read in full "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "A failed `git fetch` leaves the comparison you make next reading stale refs"; the other headings by index only (not read: all but those two).
- code-check-r.md, code-check-spatial.md: headings by index only; the diff holds no R or spatial code, so no section applies (none read in full).

## Method

- Parents: a669437c^1 = `6cc5c214` (branch), a669437c^2 = `1bc027a3` (origin/main; `git ls-remote origin refs/heads/main` returns the same sha, so the comparison is not against a stale ref). Merge base `3a0eadca`.
- Whole tree: `git merge-tree --write-tree a669437c^1 a669437c^2` differs from a669437c's tree in CLAUDE.md only, so every auto-merged file is exactly git's clean merge.
- RUNBOOK.md: `git merge-file -p ours base theirs` merges clean (rc 0) and is byte-identical to the committed file.
- CLAUDE.md: `git merge-file` gives one conflict hunk (ours = the #566 block, theirs = main's #480 and #572 blocks). Rebuilding the file as theirs-side then ours-side, everything else from the merge-file output, differs from the committed file only by one blank line (theirs' side ends in a blank line, so the reconstruction carries two between the #572 and #566 blocks; the commit keeps one). No line of either side is lost, duplicated or reordered. Line counts agree: base 5,462, branch +12, main +31, merge 5,505.
- No conflict markers: `git grep -n '^<<<<<<<\|^>>>>>>>\|^=======$' a669437c` returns nothing. The one duplicated `##` heading in CLAUDE.md ("Errors Encountered", inside the synced conventions) is present twice at the merge base and on main too, so it is not the merge's.
- DESCRIPTION and NEWS.md at a669437c equal origin/main's (`git diff --quiet a669437c origin/main -- DESCRIPTION NEWS.md`), so the branch keeps 0.106.0.
- Claims after main: main changed `R/lnk_discharge.R`, `R/lnk_log.R`, `R/lnk_preflight_discharge.R`, data-raw scoring and seed scripts, the `default*` bundles, the vignette data, research files, tests, CLAUDE.md and RUNBOOK.md. It touched none of `R/lnk_tiles_build.R`, `R/lnk_scenario_export.R`, `R/lnk_downstream.R` or `data-raw/habitat_publish.R`. Main's RUNBOOK hunks start at line 1901, in §7 and later; §6d (lines 1459 to 1839) is unchanged, keeps its number, and still holds the bullet "A trial of a few groups goes to a prefix of its own (#566)" (line 1821), which the CLAUDE.md block cites. Every symbol the branch's text names exists at a669437c: `lnk_tiles_build()`, `.lnk_manifest_tiles_set()`, `.lnk_manifest_tiles_stale()` (R/lnk_tiles_build.R), `.lnk_export_streams_digest()` (R/lnk_scenario_export.R), `lnk_downstream_load()` (R/lnk_downstream.R), and the driver's `--tiles` and `--target` arguments. Every file `data-raw/logs/tiles_trial_566/README.md` lists is in the tree. Main's #572 moved `config_hash` for the `default` family, which leaves true the block's fact that a build whose `config_hash` has moved ships no `config/` files; the trial's numbers are a record of a run at `9950ec6e` and no change on main reaches them.

## Clean

No issues found.

index, diff and changed files read from file
