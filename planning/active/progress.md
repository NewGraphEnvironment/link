# Progress — Backlog move 29: Kokanee back in `default`, and eleven salmon and steelhead presence cells (#553)

## Session 2026-12-11

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `553-backlog-move-29-kokanee-back-in-default` off origin/main
- Scaffolded PWF baseline from issue #553 with the drafted phases
- Next: parked 2026-12-11; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#553 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `553-backlog-move-29-kokanee-back-in-default`,
parked 2026-12-11 by `/planning-init link#553 park review`, branched from origin/main at 5a538df.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[553-backlog-move-29-kokanee-back-in-default]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-553 553-backlog-move-29-kokanee-back-in-default and cd there
git checkout 553-backlog-move-29-kokanee-back-in-default   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- inst/extdata/configs/default/species_modelled.csv inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv   # plan files that moved on main since the park
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- inst/extdata/configs/default/wsg_species_presence_review.csv inst/extdata/configs/default/config.yaml   # plan files that moved on main since the park
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- inst/extdata/configs/default_mad/README.md inst/extdata/vocabulary.csv R/lnk_pipeline_species.R R/lnk_presence_measures.R   # plan files that moved on main since the park
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- R/lnk_vocabulary.R R/lnk_observation_records.R man/lnk_pipeline_species.Rd data-raw/wsg_species_presence_check.R   # plan files that moved on main since the park
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- data-raw/logs/presence_check_501/measures.csv data-raw/logs/presence_check_542/measures.csv   # plan files that moved on main since the park
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- tests/testthat/test-lnk_config.R tests/testthat/test-lnk_pipeline_species.R tests/testthat/test-lnk_vocabulary.R   # plan files that moved on main since the park
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- tests/testthat/test-lnk_log.R RUNBOOK.md research/species_presence.md research/habitat_thresholds.md research/README.md   # plan files that moved on main since the park
git diff --name-only 5a538df259852e5bee1f24640b9cb02e97ff6a4a origin/main -- NEWS.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/553 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-11 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words and
my option. Record each under the decisions, move it out of "## Open decisions" (when the
last item moves out, delete the heading) and do not ask it. One whose words do not match
its numbered decision is not an answer: ask that one. No such subsection: nothing answered.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless and ends when a
turn ends: never end a turn to wait on a subagent, a background Bash or a Monitor. Spawn
each review (a Plan review, each /code-check round) with run_in_background: false, and go
on in the same turn once it returns. A headless run that must stop short (a fork it may
not decide) writes the fork under that heading, commits, and pushes the branch before it
ends: the coordinator reads origin, never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-12
- Resumed in worktree `link-553`; merged origin/main (v0.108.1; only `CLAUDE.md` and `NEWS.md` moved among the plan's files)
- Recorded the owner's seven gate answers (issue body, 2026-12-12); no open decisions remain
- `load_all()` from a scratch library (fresh 0.60.1); the local database stopped answering and was restarted on the owner's word

## Phases 2 and 3, 2026-12-12
- Both members FREE; the check re-run (`presence_check_516`) gives measures byte-identical to 2026-12-04's; the seed added nothing
- `kokanee_rule.R` reproduces every count knowledge published, then calls 126 present and the same 11 undecided; `decide.py` wrote 126 overlay rows, kept KOTL/NATR/PARS, removed CARP, decided all 138 KO tracker rows
- KO `t` in `species_modelled.csv`; run list stays 241; reach: KO's gradient alone in 21 groups, 660 lines gain a KO top
- Tests rewritten for no paused species; provenance and token failures wait for Phase 5

## Phase 4, 2026-12-13
- McPhail (2007) held nowhere: owed (decision 6). Read the *Field Key* (OCR'd), the generalized range layer (`ranges_eleven.R`), Roberge et al. 2002, Ford et al. 1995 and the records
- KUSR CH added (the *Field Key*: chinook spawn in Bennett Lake's tributaries); the other ten kept absent; the owner kept the three Liard chum cells absent
- `calls.csv` and `decide.py` wrote the eleven tracker rows and KUSR's overlay row

## Phases 5 and 6, 2026-12-13
- `acc-v10` (next) for the five `default`-family bundles, `acc-v9` retired (next); pins, `default_mad` README, `habitat_thresholds.md`; checksums by hand
- `after/`: KO 129 present, 11 kept, 0 unsupported; 95 flags, all `keep`; no pending row
- RUNBOOK §7, `research/kokanee_presence.md` (new), `species_presence.md`, research README
- Proof (BRID, KUSR, KOTL; main 5532336b vs ffc49ec4): only KO / CH move on identical segments, but KOTL BT (5.0 km) and WCT (1.4 km) rearing, each on or joining a line KO's cuts split; KOTL 24.6 vs 4.8 min, cause not measured. Scratch schemas and proof worktrees dropped

## Validation, 2026-12-13
- Full suite: one failure, the pinned digest of `default`'s loaded presence table; re-pinned after proving exactly 128 cells moved (126 KO added, CARP KO removed, KUSR CH added)
- `/code-check branch` round 1 (`review-round1.md`): absolute paths in two stamps, machine state in public text, one timing; all fixed (`43c2b9c0`); it also found the plan's decided bullets cut by an earlier edit of mine, restored
- Decision 8 (the Liard chum cells) written into #553's body
- Next: `R CMD check` result, `/code-check branch` rounds 2 and 3 (base `5532336b`), the verdict, `/planning-archive`, `/gh-pr-push` with `Bump: minor` and the knowledge note drafted in the body
