## Checklist read

- code-check.md: 2 of 39 headings, "Written data outlives the fix" and "One fact derived twice" (prose in full, table rows by their opening words); 37 not.
- The other checklist files: index headings only.

index, diff and changed files read from file

Read at `7c53fa87`.

## Verdicts

1. **Ledger and README counts: hold.** Every table row parsed by script: 1,732 rows, 1,103 distinct fact ids; 874 kept-at, 307 owed, 229 story, 114 log, 108 stale, 62 here, 38 moved-to. Each equals the ledger's header, and the kinds sum to 1,732.
   - README: 982 facts in the 119 status sections at the base, 116 in the others, 5 in move 53's section, 1,103 in all: right. 38 moved-to rows, 29 of them into `RUNBOOK.md`: "mostly" is right.
   - "Every quotation found in its file by script": repeated at this commit, 1,387 quotations, none missing.
   - "339,830 bytes before, 26,139 after": right against `d77b2957`. Below the marker the bytes equal `origin/main`'s.
   - "The merge of move 53 ... was reviewed after that (`review-round7.md` on)": true.
   - Every other count of facts, rows or sections in the folder (review-round files left out):

     | place | says | verdict |
     |---|---|---|
     | `README.md`:6, 8, 17 | 119 sections; 1,103 facts, 38 rows; 982 + 116 + 5, 1,732 rows | consistent |
     | `README.md`:18 | 48 sections, 637 rows; 211 facts | earlier moment (357 + 280 rows; "then all 211") |
     | `claude_md_ledger.md` header | 1,103 and 1,732, by kind | consistent |
     | `findings.md`:40, 45 | 118 sections; 68 paragraphs and 8 items | earlier moment (a quoted issue body, "at 0.126.0") |
     | `findings.md`:99, 101 | 339,829 bytes, 119 sections, 77 "Owed" | earlier moment (the plan's reading of the base) |
     | `findings.md`:193-194 | 982 and 116; main has added no section | earlier moment (heading "first pass (Phase 3, 2026-12-30)") |
     | `findings.md`:196-211 | 357, 126, 280, 211 rows or facts | earlier moment (same section) |
     | `findings.md`:227 | 5 facts, 11 rows | consistent |
     | `progress.md`:106 | 30 facts moved; four steps in #725 | earlier moment (end of Phase 2; 36 facts in 38 rows now, and line 110 adds the fifth step) |
     | `task_plan.md`:5, 12, 90, 104 | 119 sections, 429 facts with a name or number, 77 "Owed" | earlier moment (the plan, at `d77b2957`) |
     | `review-plan.md`:11 | 20 of 119 sections | earlier moment (the plan's review) |

2. **Issue #502: both claims of the PARS item hold, and so do the last two items.**
   - The vignette's grayling data (`inst/vignette-data/pars.gpkg`, `pars_overlap.rds`, `gr_km` 4,441.86) was last written on 2026-12-04, before #583's thresholds landed (`0af63868e`, 2026-12-06). #712 rewrote only `pars_tuned.*`, which is bull trout.
   - #712 renewed the README's rollup, grayling's row too: accessible 4,441.86 to 4,608.68 km, spawning 983.83 to 1,095.23, rearing 1,398.15 to 1,694.73.
   - Move 53: #712 is closed, `DESCRIPTION` is 0.128.0, and `default`'s bull trout `rear_gradient_max` is 0.1349. The maps, the review set and the tiles at 10.49 % until the next export is what the section on `main` said. What is published was not opened.
   - `mad`: `research/habitat_baselines.md` line 45 says it is not measured.
3. **Draft pull request body: one statement is false at this commit (below); the rest holds.**
   - Summary: the sizes, the unchanged part below the marker, 1,103 facts, the four sums (they equal `minutes_summary.csv`), "not explained" and the 0.90.0 correction all hold. Against `origin/main` the branch changes nothing under `R/`, `inst/` or `DESCRIPTION`, nor any other path the pre-run gate reads (`PRETEST_LINK_PATHS`), so no gate record is voided.
   - Related issues: eight of the nine bodies name #695; #487's does not, but holds the step (its table has the BULK stall of 2026-10-28, 44.6 min). #725 holds five steps, the overlay one among them.
   - Test plan: the ledger, reader and round claims agree with the records. 147 relative links in `CLAUDE.md`, `RUNBOOK.md`, `NEWS.md`, `README.md` and `research/` were tried and none is dead. Not checked: the full suite's counts, and line 24's seven test files (the merge itself changed one test file, `test-lnk_config.R`).
   - Drafts and notes: the list matches `findings.md` and the ledger's `unfiled draft` rows. The dam corrections file has 14 rows. "2 match" is `RUNBOOK.md`'s dated count, not re-queried. knowledge's register does say 0.15, `proposed`.
   - Notes: #723 is open and about `research/observation_breaks.md`.
   - Private text: none. The one reference to a repository that is not public is the allowed one, line 15.
   - Not a finding: line 2 counts from the branch's base. `main` now holds 341,827 bytes and 120 dated sections above the marker, and line 41 says where the 120th came from.

## Findings

- **[severity: fragile]** the draft pull request body (`pr.md`), line 20 — "Only Markdown and one comment changed after it ran" is no longer true. The suite's result was recorded at `17b942b2`; the merge `d0822c3d` came after it and changed more than that: `DESCRIPTION`, three `config.yaml` files, `default`'s `parameters_habitat_thresholds.csv`, `pars_tuned.rds` and `pars_tuned.gpkg`, `data-raw/wsg_vignette_data.R`, the vignette, and `tests/testthat/test-lnk_config.R`, which gains one test. Line 24 mentions the merge and does not withdraw the sentence. So the 2,005 tests are of a tree without the merge.
  - Confirmed by `git diff --stat 83161a3a..HEAD`, and by counting `test_that(` calls: 1,985 before the merge, 1,986 after.
  - Fix: if the suite has been run again since the merge, give that run's counts and drop the sentence (the archive README's line 23 repeats 2,005). If not, write "before move 53 was merged in; until then only Markdown and one comment changed after it".
  - **Rule:** code-check.md "Written data outlives the fix"
