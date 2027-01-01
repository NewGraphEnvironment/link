## Checklist read

- code-check-python.md: in full (11 headings).
- code-check.md: the prose of all 14 H3s under "## Mechanisms", table rows and evidence blocks skipped, and "Documentation Staleness" in full; the other 24 headings not.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: index lines only (142, 79 and 103 headings not read in full). The resolution changes four Markdown files and no code, so no heading's tool or pattern is used in it.

index, diff and changed files read from file

Read at `cc776ac3`. Against git's own merge of the two parents, the commit differs in four files only: `NEWS.md`, `research/habitat_validation.md`, the ledger and `findings.md`.

## Verdicts

1. **NEWS.md: holds.** The branch's three bullets are under "# link (development version)", above 0.129.0. The 0.129.0 section equals `main`'s byte for byte, and everything from 0.128.0 down equals the branch's. Against `main` the only differences are the development section and the 0.90.0 paragraph. A blank line stands on each side of both seams. 207 version headings, none twice.
2. **"Size model per group": holds.** Word by word, the merged bullet is `main`'s plus exactly the branch's additions: the two sentences on a `cw` predicate and on the floor, and the "also" that follows them. The branch had not changed the maxima list, so taking `main`'s loses nothing of the branch's. Nothing is doubled or contradicted.
   - Against the threshold files: WCT spawning 59.15 in all; CH, CO and ST rearing 100, 40 and 60 in `default`, 9999 in `default_tuned`; WCT rearing 9999 in both. The BT, GR, KO and RB ranges are blank in `bcfishpass` and filled in the other two.
   - Against the code: `.lnk_habitat_miss_reason()` gives `width_null` and `fails_gradient_and_width` before or beside `no_mad_threshold`, as the sentence says, and the label needs a missing range.
   - The "27 of ADMS's" count is in `data-raw/logs/habitat_validate_299/README.md`, line 38 (BT rearing, 27 `post_predicate`).
3. **CLAUDE.md: holds.** `main` did not change the file since the merge base. HEAD's equals the branch's; from the marker down it equals `main`'s. No dated Status heading is above the marker.
4. **What git merged by itself: holds.** Every line the branch adds against `main` in `RUNBOOK.md`, `research/`, `data-raw/` and `NEWS.md` was listed and read, and those naming a bundle, threshold, `config_hash` or flow limit were checked. None becomes false with 0.129.0.
   - `RUNBOOK.md`'s table of thresholds files: each of the 13 bundles was resolved with `lnk_config()` and reads the file the table names. "Written again after an edit there" was done: `default_tuned`'s copy has WCT open, and the checksums of the three changed or dependent copies match their `config.yaml`.
   - The paragraph below the table carries `main`'s two lines on WCT's limit and agrees with it.
   - `mad` in all 246 groups for `default_mad`, `default_minimal_mad` and `default_tuned`; `bcfishpass` has none: right.
   - `research/output_vocabulary.md`'s tokens: 0.129.0 moves none.
   - `research/habitat_discharge.md`, edited on both sides: BT rearing 0.35 and spawning 0.041 in `default_tuned` are right, and `main`'s sentence on the caps does not touch them.
   - `RUNBOOK.md` "built since #690 opened the tuned bundles' upper flow limits for chinook, coho and steelhead" and ledger rows L48 and L59 stay true.
   - The archive folder: no sentence outside the new paragraph states cutthroat's limit.
5. **The ledger: holds.** 1,732 rows, 1,103 facts; 874 kept-at, 307 owed, 229 story, 114 log, 108 stale, 62 here, 38 moved-to: the header's counts. 1,387 quotations, none missing. Control: the ledger from before the merge, run against this tree, misses exactly one, L48.1, so that row was the only one needing a change.
6. **The findings.md paragraph: true.** #728 merged at 04:49 UTC on 2026-12-31; two files conflicted; `main` added nothing to `CLAUDE.md`; one quoted `RUNBOOK.md` sentence changed (the control in 5).
7. **Markers and private text: holds.** No conflict marker in a tracked file. The lines the merge added were searched for home and scratch paths, network addresses, ports, machine names, connection settings, private repository names and session links: none.

Note, not a finding: the archive README says the merge of move 53 was reviewed in "`review-round7.md` on". Once this file is added as round 9, that phrase would take in a review of #717's merge, which the README does not mention. Its line and the pull request body's matching one are best worded for both merges when the suite's counts are updated.

## Not in the resolution

- `research/habitat_validation.md`:22, `main`'s list of maxima names only what binds in `default`'s and `default_tuned`'s files. `bcfishpass`, `default_extrabreaks` and `default_rearbreaks` still hold WCT rearing at 40 m³/s. All three size every group by width, so it binds in no shipped build; the list is short of a case, not false.
- Issue #502's body and `planning/backlog.md`:907 still speak of #717 as an open question. It closed on 2026-12-31 with the limit opened, before that move's gate, as they ask.

## Clean

No issues found.
