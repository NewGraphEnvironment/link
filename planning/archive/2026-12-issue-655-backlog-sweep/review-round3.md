## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present"; 22 of 39 headings not read in full.
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "awk `==` compares version strings as numbers, so `1.1` matches `1.10`", "A list read page by page repeats an item when the list grows between pages"; 74 of 77 not read in full.
- code-check-r.md: none; the diff is prose and changes no R; 136 not read.
- code-check-spatial.md: none, for the same reason; 101 not read.
- Index: every heading read. The diff read in full. Changed files: the six planning files are new, so the diff holds them whole; in `planning/backlog.md`, the added lines, the whole Moves table, the Order rows 1 to 63 (64 in the diff), the tracks and knowledge paragraphs, the "How to use this file" text, batches 5, 16, 22, 23, 25, 31, 34, 37, 58, 59, 60 and 62, the Singles, the closed entries, and the earlier Verified paragraphs from 2026-11-09 to 2026-12-03 and from 2026-12-17 on; the other batch sections by search only.

index, diff and changed files read from file, to the extent the lines above state

## Clean

No issues found.

What was checked on 2026-12-22, against `origin/main` (c5acfc0f, still the tip) and the live issues:

- **Older sections against the new text.**
  - Batch 59 and its Order row still read as move 44's, ticked with that move's merge, with #631's old questions and a placeholder function name. Batch 63 says batch 59 was #631's first place and that move 44 merged without it, and PR #648's body says the same (owner, plan gate). The next move starts from #656 and batch 63, so the older record misleads no build. Earlier batches whose members left them (22, 37) carry the same kind of ticked line.
  - Move 44's row counts 2 issues, as filed. Batch 58's "No open move touches these files" is a record of its own pass.
  - Move 17's row, batch 25 and #502 agree with "waits on the operator's word alone": every move in its `waits on` is ticked. #502 orders #631 and #654 against its gate the way batches 63 and 64 do, and #510 says #654 moves the pin again.
  - #540's body says it waits only on the target groups being chosen with knowledge, which is what the tracks sentence now says. The 2026-12-01 Verified paragraph's line on #540 is dated and does not contradict it.
  - #487 and #577 are unchanged in the file and agree with their bodies.
  - The "How to use this file" text holds for both rows: 48 is the first move neither ticked nor waiting, 49's blocker is outside the file, and #631 went to a move other than the one it was split from.
- **Private text.** The list of the organisation's private repositories (76 names) was searched for as whole words in the added lines, in every commit's added lines and message, and in the three issue bodies and titles. The one hit is the private conventions repository in the generated Resume block of `planning/active/progress.md`, accepted by the review's conventions. Home paths, host names, addresses and session links: no hit, apart from the word "tailnet" in `planning/active/review-round2.md`, which names a kind of search and no host.
- **Each commit.** Five commits. The final diff hides one thing: the earlier wording of batch 64's sentence on fresh's next step, replaced in 0c127725. Otherwise later commits only ticked plan boxes and added text. No commit message carries a session link.
- **The sentence changed after round 1.** Batch 64 and #657 both match fresh issue 387: merged and released first, then the contract test goes and each internal is decided on its own.
- **The review files' own statements.** `review-plan.md`: fresh's open pull request has one hunk in `R/frs_habitat.R`, at line 1560 and nine lines for nine, below every line the parameters dictionary cites there; the gate's rules cover `data-raw/pretest*`. Rounds 1 and 2: their counts of headings read and not read add up to the 77, 136, 101 and 39 in the files.
- **State.** 27 issues are open, which is the 24 plus the three filed. fresh's latest release and link's pin are v0.61.3, and the exports are in an open pull request. The outside waits (crate issue 66, fwapg issue 36, fresh issue 322) are open. The trial's three schemas are in the local database. #658's three stale points hold: `research/access_columns.md` still lists `fresh_default` as not settled, points at a fresh issue closed 2026-12-03 as not planned, and gives a threshold of 5 where `default` holds 2 for grayling and kokanee.
- **Batch 64's reach.** The three calls are in the three files named, and no dictionary but the species-modelled one cites a line in a file the batch edits under `R/`.
- **Parsing.** The backlog parser's `next` gives #656, `lanes` prints one clash (48 and 49, `RUNBOOK.md`), and only #655 and #658 read as unplaced. `tick` was not run in this round.
