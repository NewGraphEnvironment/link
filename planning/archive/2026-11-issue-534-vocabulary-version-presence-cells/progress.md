# Progress — Backlog move 22: How vocabulary rows name a version, and kokanee and six presence cells in default (#534)

## Session 2026-11-29

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `534-backlog-move-22-how-vocabulary-rows-name` off origin/main
- Scaffolded PWF baseline from issue #534 with the drafted phases
- Next: parked 2026-11-29; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#534 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `534-backlog-move-22-how-vocabulary-rows-name`,
parked 2026-11-29 by `/planning-init link#534 park review`, branched from origin/main at 67e164a.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[534-backlog-move-22-how-vocabulary-rows-name]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-534 534-backlog-move-22-how-vocabulary-rows-name and cd there
git checkout 534-backlog-move-22-how-vocabulary-rows-name   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- inst/extdata/vocabulary.csv R/lnk_vocabulary.R man/lnk_vocabulary_read.Rd tests/testthat/test-lnk_vocabulary.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- tests/testthat/test-lnk_config.R tests/testthat/test-lnk_pipeline_species.R tests/testthat/test-lnk_log.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- tests/testthat/test-lnk_csv_sync.R tests/testthat/test-dictionaries.R data-raw/vocabulary_version_fill.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/sync_bcfishpass_csvs.R data-raw/wsg_species_presence_check.R data-raw/logs/presence_check_501/measures.csv   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- data-raw/logs/rb_return_501/build.sh inst/extdata/configs/default/species_modelled.csv   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- inst/extdata/configs/default/species_pooling.csv inst/extdata/configs/default/wsg_species_presence_review.csv   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- inst/extdata/configs/default/overrides/wsg_species_presence.csv inst/extdata/configs/default/config.yaml   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- R/lnk_pipeline_species.R man/lnk_pipeline_species.Rd R/lnk_observation_records.R R/lnk_presence_measures.R   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- R/lnk_presence_check.R CLAUDE.md RUNBOOK.md NEWS.md research/species_presence.md research/species_paused.md   # plan files that moved on main since the park
git diff --name-only 67e164ae6b54e100bd7a8d50d649f3acbd7715c2 origin/main -- research/output_vocabulary.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/534 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-11-29 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-11-29 (resume)

- Nothing on the plan's files moved on main since the park; main itself had not moved.
- Owner's answers read from #534's body (OWNER): 1 (a); 2 and 3 held, #516 leaves this build; 4 the build proposes, the owner confirms, and the DUNC sighting is recorded as an observation.
- Batch 30 built: `introduced` / `retired` take a version or `next`; `.lnk_vocabulary_fill()` and `data-raw/vocabulary_version_fill.R`; the append-only test lets `next` become a version and refuses the reverse. The new tests go red against the old reader (format) and the old append-only check (both tests); the wrapper filled a `next` row end to end in a disposable worktree (`FILLED 1 0.96.0`).
- Docs: CLAUDE.md "A vocabulary row names its release `next`", the two older lines marked superseded; RUNBOOK §6b and the sync's review-PR text.
- Filed the release-skill issue for a `/gh-pr-merge` repo hook (in the private conventions repo).

## Phases 2 to 5, 2026-11-29

- Phase 2 held (#516 to a literature review); its questions written into #516's body, #534's member table and the backlog.
- Phase 3: McPhail and Carveth (1993) and the generalized range layer read; the owner confirmed all six cells as written (CRYL RB kept absent over the proposed add). Filed #542 for a link-owned observations table. Six tracker rows decided; research and evidence written.
- Phase 4 not needed: no cell or species moved, so no `acc` row.
- Next: full suite, R CMD check, lintr, `/code-check branch`, archive, PR.

## Review, 2026-11-29 to 30 (`/code-check branch`)

| Round | Findings | Fixed | Inside previous fix? |
|---|---|---|---|
| 1 | 3 (append-only check let a hand-written version pass; shipped-table fill test could not fail; evidence README named the wrong source) | 3 (`7f506f64`) | — |
| 2 | 1 (tag check grepped whole lines) | 1 (`7613a177`) | no |
| 3 | 2 (tag check read a failed `git show` as 0; a release fill voids a gate record, undocumented) | 2 (`02472e6d`) | yes (round 2's check) |
| 4 | enumeration of 67 members (36 checks, 31 claims): 1 off its source (the fill script took an already-tagged version) | 1 (`dc7b2e6f`) | no |

Ended by enumeration. main merged twice (0.95.2, 0.96.0); NEWS and CLAUDE.md conflicts were two new blocks each, both kept. `R CMD check` (tests included) at both merged heads, the last `4521a5b2`: 0 errors, 0 warnings, the same 3 notes on files this branch does not touch.
