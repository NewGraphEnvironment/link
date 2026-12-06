# Code-check round 4 (#566): the merge of origin/main (eaf677bd)

## Checklist read

- index: in full (1116 lines).
- code-check.md: the `## Mechanisms` H3 headings read by index; none of their shapes (guards, fixtures, generators) applies to a merge of prose files. Full text not read beyond headings.
- code-check-shell.md, code-check-r.md, code-check-spatial.md: headings read by index only; the diff holds no shell, R or spatial code (prose in CLAUDE.md, RUNBOOK.md and a log README), so no full section applies.
- code-check-python.md: headings read by index; no Python in the diff.

## Method

- Merge base of eaf677bd's parents: `9950ec6e`. For CLAUDE.md and RUNBOOK.md, re-ran the three-way merge with `git merge-file -p ours base theirs` (ours = eaf677bd^1, theirs = eaf677bd^2 = origin/main `3a0eadca`) and compared with the committed merge.
- RUNBOOK.md: the committed file is byte-identical to the clean three-way merge (no conflict), so main's §8d pin paragraph (fresh v0.58.0) and this branch's §6d bullet "A trial of a few groups goes to a prefix of its own (#566)" are both whole. The bullet sits under `## 6d. Publishing habitat: export, catalog, load` (line 1821 at eaf677bd), so the CLAUDE.md block's "RUNBOOK §6d" pointer holds.
- CLAUDE.md: one conflict hunk, ours = the 2026-12-04 block (11 lines), theirs = main's "2026-12-03, later" block (11 lines). Rebuilding the file as ours-side then theirs-side, everything else from the merge-file output, differs from the committed file by one inserted blank line between the two blocks, and nothing else. So no line of either side was lost or duplicated; main's two "Superseded 2026-12-03 (#564)" edits further down auto-merged and are present. No conflict markers anywhere in the tree at eaf677bd.
- Claims after main: main changed `DESCRIPTION`, `R/lnk_aggregate.R`, `R/lnk_preflight_fresh.R`, the aggregate test, `NEWS.md`, `CITATION.cff`, `planning/backlog.md`, CLAUDE.md, RUNBOOK §8d and its own logs; nothing under the export, tiles or publish code or §6d. The evidence README's environment line (link `9950ec6e`, 0.103.0, fresh 0.57.1) describes the build as run and stays true as history; the CLAUDE.md block's "No code changed" refers to this branch; the RUNBOOK bullet names no fresh version or link version. Nothing main brought makes a claim in this branch's text untrue.

## Clean

No issues found.

index, diff and changed files read from file
