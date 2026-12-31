## Checklist read

- code-check-python.md: in full.
- code-check.md: 15 of 39 headings: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness" in full; 24 not.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: index headings only, no section read. The hand resolution is Markdown, and no heading there is about merges, moved prose or one fact in two places.

index, diff and changed files read from file

## Verdicts

1. **CLAUDE.md: holds.** Compared by bytes at `d0822c3d`: from the marker down equal to `3cff0d01`'s, above it equal to `83161a3a`'s (26,139 bytes); one marker in each. `git grep` finds no conflict marker in any tracked file.
2. **NEWS.md: holds.** Against `3cff0d01` the only differences are the development heading with this branch's three bullets, and the 0.90.0 paragraph. Against `83161a3a` the only addition is the 0.128.0 section. No version heading appears twice.
3. **Main's Status section: no fact lost, and no `M53.*` row is wrong.** All 11 rows' facts were read against their targets, and all 1,387 quotations in the ledger are found in their files at `d0822c3d`, so main's edits broke none of the older rows either.
   - Paragraph 1 (value, basis, the register's 0.15, the six bundles, the kilometres, 38 of 80 and of 37, 25 in UARL) is in `research/habitat_baselines.md`; which `config_hash` moves and that no token does is in `NEWS.md` 0.128.0.
   - Paragraph 2 is in #502 (gate, re-model, export, `mad`), the #712 archive README, and `findings.md` here for the knowledge note.
   - Bullet 1: what the comparison reads is in `data-raw/wsg_vignette_data.R`, the commit, fresh version, digest check and recipe in the log README. Three details are only in dated records the rows do not cite: the working schema's name and "no reload of wet's flow" (#712's `task_plan.md`, lines 31 to 33) and the 8 minutes (`pars_480/build_pars480.log`). Not counted as lost.
   - Bullet 2 is in `research/habitat_baselines.md` and the #712 archive README.
   - Beside the rows, one older line of #502 went false with this merge: finding 1.
4. **The part git merged by itself: holds.** No sentence this branch wrote or moved in `RUNBOOK.md`, `research/`, `CLAUDE.md` or `data-raw/` is made false by main's change. None states a bull trout gradient or speaks of #712, #697 or move 53 as open.
   - The table of 13 bundles in `RUNBOOK.md` §7 is right against each `config.yaml`'s `extends:` and own thresholds file: six read `default`'s (0.1349); `default_tuned`'s and `default_tuned_review`'s files, `bcfishpass` and the two `default_*breaks` hold 0.1049. "Edited in place" is what main did, "written again after an edit there" is what main did too (the fill gave the same bytes, by its log README), and the two older copies kept their thresholds.
   - "One group into a scratch schema" names no value, and main changed no script it uses.
   - The token table in `research/output_vocabulary.md` stands, since no token moved.
5. **`findings.md` paragraph: true** (5 facts, 11 rows, two steps added to #502, both files resolved as it says). **Archive README: true of the 119 sections at the base,** and its byte claims still hold; its ledger counts no longer match the file (finding 2), and its Owed line points to a list that lacks the new note (finding 3).
6. **Holds.** The diff's added and removed lines hold no home path, host name, address, port or tunnel. The one other repository of ours it names, knowledge, is public (`gh repo view`).

## Findings

- **[severity: fragile]** issue #502, "Also owed here", the item that starts "After PARS is re-modelled" (the body this merge edited; its source is `claude_md_ledger.md`:356, `L230.2`) — it says the README's PARS rollup and the PARS vignette's data "both print Arctic grayling's values from before #583" and that #712 "may carry this first". #712 has merged and carried the README half, so half of an open step is already done and the sentence is false for the README.
  - Confirmed: main's `README.md` diff changes the grayling row too (accessible 4,441.86 to 4,608.68 km, spawning 983.83 to 1,095.23, rearing 1,398.15 to 1,694.73), printed from a PARS build at link 0.127.0, after #583. The vignette half still stands: under `inst/vignette-data/` main changed only `pars_tuned.*`, which is bull trout.
  - Fix: narrow the item to the PARS vignette's grayling layer and say #712 renewed the README's rollup.
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: fragile]** planning/archive/2026-12-issue-713-claude-md-cut/claude_md_ledger.md, header ("1098 facts, 1721 rows: 870 kept-at, 302 owed, 228 story, 113 log, ..."), and README.md in the same folder ("each of the 1,098 facts"; "1,721 rows, every quotation found in its file by script") — the merge added 5 facts and 11 rows and left the counts. The file now holds 1,103 facts and 1,732 rows: 874 kept-at, 307 owed, 229 story, 114 log, 108 stale, 62 here, 38 moved-to. A reader who checks the header against the file finds it wrong.
  - Confirmed by parsing every table row at `d0822c3d`.
  - Fix: new counts, or "and 5 facts, 11 rows added at the end for move 53" beside the old ones. The pull request body repeats 1,098.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/archive/2026-12-issue-713-claude-md-cut/README.md, "Owed" ("each note to another repository the pull request lists") — the merge drafted one more note for the knowledge repository in `findings.md`, and the pull request (#727) does not list it: its list names "its rules now in `default`, the field-assessment table, `<schema>.pscis`". The owner is asked from that list, so the ask that ledger row `M53.2` routes there can be missed. The body's note that move 53 "will conflict here" is also past now.
  - Confirmed by reading #727's body; the merge was not pushed yet at the time, so the body may simply be due.
  - Fix: add the bull trout gradient to the list, and drop or reword the conflict note, when the merge is pushed.
  - **Rule:** code-check.md "Documentation Staleness"
