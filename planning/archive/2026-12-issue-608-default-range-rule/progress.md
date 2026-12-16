# Progress — Backlog move 38: `default`'s known-habitat range rule (#608)

## Session 2026-12-15

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `608-backlog-move-38-default-s-known-habitat` off origin/main
- Scaffolded PWF baseline from issue #608 with the drafted phases
- Next: parked 2026-12-15; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#608 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `608-backlog-move-38-default-s-known-habitat`,
parked 2026-12-15 by `/planning-init link#608 park review`, branched from origin/main at 98975d2.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[608-backlog-move-38-default-s-known-habitat]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-608 608-backlog-move-38-default-s-known-habitat and cd there
git checkout 608-backlog-move-38-default-s-known-habitat   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- DESCRIPTION inst/extdata/configs/default/config.yaml inst/extdata/configs/default/README.md   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- inst/extdata/configs/default_extrabreaks/config.yaml inst/extdata/configs/default_rearbreaks/config.yaml   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- inst/extdata/configs/default_tuned/config.yaml inst/extdata/configs/default_parent/config.yaml   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- inst/extdata/configs/default_minimal/config.yaml inst/extdata/configs/default_mad/config.yaml   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- inst/extdata/configs/default_minimal_mad/config.yaml inst/extdata/configs/bcfishpass/config.yaml   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- inst/extdata/vocabulary.csv R/lnk_config.R R/lnk_vocabulary.R R/lnk_habitat_gate.R R/lnk_pipeline_classify.R   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- R/lnk_pipeline_connect.R R/lnk_log.R tests/testthat/test-lnk_config.R tests/testthat/test-lnk_habitat_gate.R   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- tests/testthat/test-lnk_pipeline_classify.R tests/testthat/test-lnk_pipeline_connect.R tests/testthat/test-lnk_log.R   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- RUNBOOK.md NEWS.md CLAUDE.md data-raw/wsg_run_one.R data-raw/logs/known_habitat_573/README.md   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- data-raw/logs/known_habitat_573/km_default_arms.csv data-raw/logs/known_habitat_573/babl_sk_default_before.csv   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- data-raw/logs/known_habitat_573/babl_sk_default_contain_round_BABL.csv   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- data-raw/logs/known_habitat_573/babl_sk_default_overlap_BABL.csv data-raw/logs/known_habitat_573/schema_groups.csv   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- data-raw/logs/known_habitat_573/seed.R data-raw/logs/known_habitat_573/build.sh data-raw/logs/known_habitat_573/measure.R   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- data-raw/logs/known_habitat_573/compare.R data-raw/logs/known_habitat_573/bundles/default_contain_round/config.yaml   # plan files that moved on main since the park
git diff --name-only 98975d2b31297b035fc79ce5bb1bba00e3e91371 origin/main -- data-raw/logs/known_habitat_573/bundles/default_overlap/config.yaml data-raw/logs/known_habitat_603/   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/608 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-15 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-15 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #608 outside a code span (add it with
gh pr edit if not), wait for the PR's checks in one foreground Bash call with a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-12-16
- Owner's gate answers read from #608's body: 1 (a) `contain_round`, 2 (a), 3 (a); members check FREE #603
- Config, README, tests (mutation-checked: removing the key fails 8 assertions), RUNBOOK: `c468d152`
- BABL and MORR built at main and the branch into `zz608_main` / `zz608_branch`; BABL at main timed out at the 30 min bound in fresh's KO connected-waterbody step, re-run under 180 min (124 and 122 min); only spawning (and the mapping codes that follow it) moves, equal to #584's arm: `30da8714`
- Full suite 0 failed, 8,164 passed; lint unchanged against main; pkgdown clean
- Next: /code-check branch, archive, PR; an issue draft for BABL's KO step in findings.md
