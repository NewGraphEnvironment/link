# Progress — Backlog move 23: Which crossing and lift rules default adopts (#535)

## Session 2026-11-30

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `535-backlog-move-23-which-crossing-and-lift` off origin/main
- Scaffolded PWF baseline from issue #535 with the drafted phases
- Next: parked 2026-11-30; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#535 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `535-backlog-move-23-which-crossing-and-lift`,
parked 2026-11-30 by `/planning-init link#535 park review`, branched from origin/main at ddcbd59.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[535-backlog-move-23-which-crossing-and-lift]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-535 535-backlog-move-23-which-crossing-and-lift and cd there
git checkout 535-backlog-move-23-which-crossing-and-lift   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- R/lnk_pipeline_prepare.R R/lnk_barrier_overrides.R R/lnk_barriers_unify.R R/lnk_persist_write.R R/lnk_lift_rules.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- R/lnk_barrier_rules.R R/lnk_vocabulary.R R/lnk_rollup_wsg.R R/lnk_wsg_resolve.R R/lnk_log.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- data-raw/logs/lift_rules_236/measure.R data-raw/logs/lift_rules_236/prove.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- data-raw/logs/lift_rules_236/candidate_default.csv data-raw/logs/barrier_rules_341/compare.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- data-raw/logs/barrier_copies_386/build.R data-raw/logs/barrier_copies_386/diff.R data-raw/regen_provenance.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- data-raw/vocabulary_version_fill.R data-raw/logs/lift_rules_520/count.R data-raw/logs/lift_rules_520/README.md   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- data-raw/logs/lift_rules_520/proof/diff.R data-raw/logs/barrier_rules_535/province.sql   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- data-raw/logs/barrier_rules_535/README.md data-raw/logs/barrier_rules_535/compare.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- inst/extdata/configs/default/parameters_barrier_lifts.csv inst/extdata/configs/default/parameters_barrier_rules.csv   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- inst/extdata/configs/default/parameters_fresh.csv inst/extdata/configs/default/config.yaml inst/extdata/vocabulary.csv   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- tests/testthat/test-lnk_vocabulary.R tests/testthat/test-lnk_log.R tests/testthat/test-dictionaries.R   # plan files that moved on main since the park
git diff --name-only ddcbd5990357f839c283eb9dc8d9c10dfd841daf origin/main -- research/barrier_rules.md RUNBOOK.md NEWS.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/535 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-11-30 or later (UTC) holds my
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

## Session 2026-12-01 (resume, m4)

- Merged origin/main (0.99.0): only `R/lnk_log.R` (new recompute-failure helpers), `RUNBOOK.md` and `NEWS.md` moved among the plan's files; none changes a phase. The plan stands.
- Owner's gate answers (#535, 2026-12-01) recorded: 1 (a) with the salmon/steelhead, adult and steelhead-against-rainbow asks; 2 to 6 (a).
- Phase 1: `count.R` proved on ADMS (34 own, 2 added) and BULK (200, 0); threshold 99 adds 0 and threshold 1 adds 13 in ADMS. Province launched 14:59 UTC at `--jobs=4` from the frozen tree at `153f6154`. The km estimator validated on ADMS (1,225.52 against the build's 1,226.64 km, -0.09 %).
- Phase 2: bcfishpass's BT rule counts salmon and steelhead records (one, pooled with BT's own, any date, no control).
- Phase 3: `province.sql` reproduces the planning probe; the protocol (MoE 2011, Table 2, in Zotero) recomputes the stored scores on all but 2 of 11,963 complete assessments read as the province applies it (1,792 read by the text). Research file and #341 body written.
- Commits: 5bd0406c, 73235661, cf68bf99.

## Session 2026-12-01, later (m4)

- Phase 1 finished: 241 of 241 groups counted (14:59 to 16:27 UTC); the candidate adds 963 BT lifts, 334 at BT-blocking positions, 123 opening 1,626 km.
- Phase 2: records read; owner adopted the rule counting salmon only (102 lifts, 1,402 km); field-assessments issue filed as #557.
- Phase 4a: `default`'s `parameters_barrier_lifts.csv`, `acc-v9` (`next`), tests; proof on ADMS, JERV, LNIC, COWN, PARK, SQAM: 73 lifts, 1,073.10 km against the estimate's 1,073.19, every check of `proof/diff.R` passing.
- crate 0.23.0 installed (decision 6). Full suite at 7835e8fa: 0 failed, 7,178 passed, 4 skipped.
- `/code-check branch`: six rounds (four findings, six, four, five, one, clean); every finding a written claim computed over one population and written about another, plus count.R's dead on.exit and a records.R guard; rounds 2 to 5 each found one inside a previous fix; ended on round 5's enumeration of ~60 claims and round 6's check of the final cut. Verdict at bf3a566f.
- Commits: 55cf8ec4, 09a1367d, 84563f23, f2c2c06d, e34739c5, debb6924, 7835e8fa, 5f268b7a, cb72200f, 4e78e70e, bf3a566f.
