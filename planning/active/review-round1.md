# /code-check round 1, #589 backlog sweep (branch 589-backlog-sweep-2026-12-06, HEAD 59ec0153)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, `|` rows skipped). Of the standalone rules: "Documentation Staleness" by index line only; none of the others apply to a planning-text diff. Unread: the Security and Spreadsheets/PDFs sections (no code, credentials or spreadsheets in the diff).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (the diff is Markdown planning text and GitHub issue bodies), so none read in full; every heading unread.

## What was checked against HEAD and GitHub

- `default`'s CH `rear_mad_min` 0.28, `default_tuned`'s 0.75, `bcfishpass`'s 0.28; GR `rear_gradient_max` 0.0349 / 0.0549, GR spawning width 4 in both, GR `spawn_mad_min` 0.2: all as the text says.
- `default`'s method table: 188 rows, all `cw`; `default_mad`'s and `default_tuned`'s: 246, all `mad`; `default_mad`, `default_minimal`, `default_parent` carry no thresholds file of their own.
- `tests/testthat/test-lnk_config.R:464` (`CH,rear_mad_min,0.28,0.75`) and `:471` (the GR row); `research/habitat_thresholds.md:21`, `:28`, `:72` (367 / 0 / 48); `research/habitat_discharge.md:21`; `inst/extdata/configs/default_mad/README.md:14`. All as cited. `git grep` finds no other print of CH's 0.28 outside logs, archives and the thresholds CSVs.
- Research check (soul's `research_check.sh`): `research/habitat_thresholds.md` words=2977; two files flagged, the two the text names.
- Every Touches path exists; both `a new data-raw/logs/...` directories do not yet exist, under an existing `data-raw/logs/`.
- Moves rows 33 and 29: seven cells each; batches cells open `43:` and `38:`; Order row 43: seven cells; `### 43.` opens with its carry line. `backlog_moves.sh list`, `lanes` and `next` parse cleanly (`next` prints `/planning-init #583`; lanes `CLASH 33 29` over `config.yaml` and `test-lnk_config.R`).
- #588 is placed once (batch 43); the placed-count arithmetic (12 + 7 + 17 + 9 + 1 = 46) holds.
- The three knowledge commits are two-parent merges at the dates given (cd0208c4 2026-12-06 05:19Z, d0dd22a0 2026-12-04, 16d874fb 2026-12-06 05:35Z).
- #583 and #553 bodies and titles match `task_plan.md`'s drafts; the #583 comment names the fold and the answer-3 wording mismatch (known; not re-flagged).
- Public text: no host, private path, client or private repository is named in the diff or the two edited issue bodies (line 155 of `planning/backlog.md`, an unchanged line, says only "a private repository").

## Findings

- **[severity: bug]** planning/backlog.md:727 (and the same count in #553's body, gate line, and `task_plan.md`'s move 29 bullet) — "126 of the 137 groups the review left pending" is false against the repo: `inst/extdata/configs/default/wsg_species_presence_review.csv` holds **138** pending KO rows, at HEAD and at v0.95.1 alike. 137 is the `absent_recorded` subset the knowledge rule was run over; the 138th is CARP (`present_unsupported`, which #516's body calls a test value). The text then hands the owner "those [two choices] and the 11 undecided groups", so CARP's pending row is covered by neither the rule's 126 nor the 11, and move 29's gate as written can leave it undecided while #516's body asks for all 138. Say "126 of the 137 `absent_recorded` groups", and name CARP's row as the owner's too.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md:840 — "`default_mad`'s `README.md` says CH carries bcfishpass's floor and GR spawning is converted from 4 m, both false after this batch." The second half contradicts #583's own `## Decisions` (answer 2: keep GR `spawn_mad_min` at 0.2), under which 0.20 m³/s stays the 4 m conversion after the batch; what goes stale is the README's framing that `default` converts from its *current* width minimum. A move 33 session reading this line as written could rewrite the README to a 3 m conversion the owner declined. Reword to what actually goes stale (GR's width minimum is no longer the 4 m the 0.20 was converted from).
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md:82 ("against 46 open issues") — #590 (presence cells for salmon and steelhead from the literature) was filed at 10:38:06 UTC, after step 5's re-list and 76 s before the build commit (10:39:22 UTC), and `backlog_moves.sh unplaced` on today's 47 open issues names it. A frozen-set sweep rightly leaves it to the next pass, but nothing in the branch says so, and it edits the same files as batch 38 (`overrides/wsg_species_presence_overlay.csv`, `wsg_species_presence_review.csv`, `research/species_presence.md`, an `acc` row), the move this pass opens, and batch 46. Name #590 in the PR body as filed after the frozen set, for the next sweep, so move 29's plan does not start without knowing a sibling touches its files.
  - **Rule:** code-check.md "The probe is broken before the world is"

index, diff and changed files read from file
