# /code-check round 2, #589 backlog sweep (branch 589-backlog-sweep-2026-12-06, HEAD b9fdccee)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, `|` rows skipped). Of the standalone rules, "Documentation Staleness" by index line only; none of the others apply to a planning-text diff. The Security and Spreadsheets/PDFs sections unread (no code, credentials or spreadsheets in the diff).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (Markdown planning text and GitHub issue bodies), so every heading unread.

## Round 1's fixes, re-checked

1. **The kokanee rule's count.** `inst/extdata/configs/default/wsg_species_presence_review.csv` at HEAD: 138 KO rows, all `pending`, 137 `absent_recorded` and 1 `present_unsupported` (CARP, story "Marked present with no record of KO in the group"). The knowledge repository's `research/kokanee_sockeye.md` (read from its default branch) says "Of the 137 watershed groups whose kokanee records link's presence review left pending at v0.95.1, this rule marks 126 present and leaves 11 undecided", and computes it "over the groups whose `KO` row is `absent_recorded` in `measures.csv`" at v0.95.1, so the 137 is the `absent_recorded` set. `configs/dictionary_wsg_species_presence_review.csv` defines `absent_recorded` as a cell not marked present with at least as many counting records as the rule asks, so "groups with kokanee records not marked present" is true, and "marked present with no counting record" is true of CARP (the rule asks for one). Every copy is fixed: `planning/backlog.md:727-731`, `planning/active/findings.md` (lines 16 and the edit-7 block), `task_plan.md` (move 29 bullet and #553's gate-line draft), and #553's live body (gate line). #516's body agrees (138 rows, CARP a `present_unsupported` test value). No copy of "126 of the 137 groups the review left pending" remains.
2. **`default_mad/README.md`.** Its line 14 says `default` converts its MAD minima from its width minima, "GR spawning 4 m to 0.20 m³/s", and that CH carries bcfishpass's. Under #583's answer 2 (keep 0.2) and #588's 0.5 floor, both become stale rather than false; `planning/backlog.md`'s batch 43 now says so, and #583's body and comment make no "false" claim about it.
3. **#590.** Named in `progress.md` as filed after the frozen set and left for the next sweep; not placed in `planning/backlog.md`. As agreed.

## Other checks

- `backlog_moves.sh list`, `lanes` and `next` parse the file cleanly; `next` prints `/planning-init #583`; `lanes` prints only the CLASH pairs the report names (33/34, 33/29, plus the pre-existing 34/29 and 35/29).
- `findings.md`'s edit list matches `planning/backlog.md`'s `### 43.` section and #516 paragraph byte for byte (bar the trailing blank line).
- No private host, path, client or private repository is named in the changed lines or the two edited issue bodies.

## Clean

No issues found.

index, diff and changed files read from file
