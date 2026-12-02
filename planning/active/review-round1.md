## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` that the file carries (table rows skipped); no headings under "Rules that stand alone" apply to a planning-file diff.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (the diff is Markdown planning text only); none read in full.

What was checked, all read-only:

- `backlog_moves.sh list`, `next` (`/planning-init #551`), `lanes` (only the named new pairs 17–30 and 27–30 besides existing ones; no UNKNOWN, no REFUSE) and `unplaced` against the 52 open issues on GitHub: prints only #564 (left for the next pass by design) and #561.
- Issue and PR states: #335 closed 2026-12-01 by PR #559 (merged, tagged v0.101.0); PR #562 open; #554, #555, #557 open with the titles the file and umbrellas give; #565 (label `umbrella`) and #566 (labels `track:publish`, `track:wedzin-webmap`) match the file's tracks line and Moves row; `track:publish` open members (#332, #480, #490, #540, #548, #566) and `track:wedzin-webmap` open members (#480, #490, #548, #566) all match the tracks line.
- Numbers: `research_check.sh` gives 3,146 and 3,004 words on `main` (f0b02ad7, link 0.101.1) and 3,241 on move 27's branch, as stated. `.lnk_barrier_rule_sources` holds two sources; `R/lnk_vocabulary.R` drops `outcome == "barrier"` rows. Every batch 40 Touches path exists except the one named as new.
- Table shapes: Moves rows 7 cells, Order rows match their header; batch sections 39 and 40 follow the existing form.
- Umbrella bodies #565, #552, #502 against the file: consistent. #551: see the finding.
- Private text: no host, port, address, tunnel or private repository link added; the only private-sounding strings are label names and pre-existing tracks-line text.

## Findings

- **[severity: bug]** planning/backlog.md:642 — Batch 36's section (move 27) still says "Moves 12, 17, 28 and 29 wait on it", but this pass made move 30 wait on 27 (Moves row `| - [ ] 30 | #565 | ... | C | 27 |`), and the pass edited #551's body to "Moves 12, 17, 28, 29 and 30 wait on this move". The file and its umbrella now disagree, and the file's own statement of move 27's dependents omits move 30, the move that must not run beside move 27's build (#554's "never beside move 27's build"). task_plan.md's step 7 planned the #551 dependents edit as "Prose only" but the matching prose in the backlog file was not updated.
  - **Rule:** none

index, diff and changed files read from file
