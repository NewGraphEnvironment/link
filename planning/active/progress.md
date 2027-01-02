# Progress — Backlog move 17: Province-wide builds at the new tokens (#502)

## Session 2026-12-30

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `502-backlog-move-17-province-wide-builds-at` off origin/main
- Scaffolded PWF baseline from issue #502 with the drafted phases
- Next: parked 2026-12-30; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#502 from its parked PWF baseline. In your checkout of link (its origin names link), branch `502-backlog-move-17-province-wide-builds-at`,
parked 2026-12-31 by `/planning-init link#502 park review`, branched from origin/main at 3cff0d0.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[502-backlog-move-17-province-wide-builds-at]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-502 502-backlog-move-17-province-wide-builds-at and cd there
git checkout 502-backlog-move-17-province-wide-builds-at   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/study_area_run.sh data-raw/study_area_buckets.R data-raw/study_area_wsgs.R data-raw/study_area_verify.sql   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/pretest_run.sh data-raw/pretest_pick.R data-raw/pretest.R data-raw/pretest_check.R data-raw/pretest_verdict.R   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/pretest_inputs.csv data-raw/streams_parent_build.R data-raw/streams_parent.R data-raw/snapshot_bcfp.sh   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/cypher_prep.sh data-raw/discharge_wet_load.R data-raw/wsg_run_one.R data-raw/recompute_audit.R   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/recompute_readers.R data-raw/recompute_readers_check.R data-raw/host_speeds_calibrate.R   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/build_minutes_append.R data-raw/query_habitat_thresholds_mad.R data-raw/wsg_vignette_data.R   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/habitat_publish.R data-raw/logs/rehearsal_418/check.sh data-raw/logs/provincial_246/verify_extra.sql   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/logs/default_run_454/launch.sh data-raw/logs/tuned_parent_540/proof.R data-raw/logs/host_speeds.tsv   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- data-raw/logs/build_minutes.csv R/lnk_gradient_parent.R R/lnk_streams_parent.R R/lnk_discharge.R R/lnk_persist_init.R   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- R/lnk_log.R R/lnk_stamp.R inst/extdata/vocabulary.csv inst/extdata/configs/default/config.yaml   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- inst/extdata/configs/default/parameters_habitat_thresholds.csv inst/extdata/configs/default_minimal/config.yaml   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- inst/extdata/configs/default_parent/config.yaml inst/extdata/configs/default_mad/config.yaml   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- inst/extdata/configs/default_minimal_mad/config.yaml vignettes/pars-habitat-connectivity.Rmd research/study_area_run.md   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- research/minimal_network.md research/habitat_discharge.md research/barrier_rules.md research/habitat_baselines.md README.md   # plan files that moved on main since the park
git diff --name-only 3cff0d013a4b0028193b76f30698048f520adb13 origin/main -- RUNBOOK.md CLAUDE.md   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-502.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/502 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-31 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2026-12-31 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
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
hand. After /gh-pr-push, check the PR body says Closes #502 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:502-backlog-move-17-province-wide-builds-at&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:502-backlog-move-17-province-wide-builds-at&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/link/pulls/$(gh api 'repos/NewGraphEnvironment/link/pulls?head=NewGraphEnvironment:502-backlog-move-17-province-wide-builds-at&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/link/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/link/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2027-01-01 (resumed, 01:54 UTC)

- Main merged at `e5df5d25` (link 0.129.3). Of the plan's files that moved, none changes a step: the flow manifest's address in `R/lnk_log.R`, a comment in `cypher_prep.sh`, cutthroat's open flow limit in `default`, and prose. The fresh pin is corrected to v0.68.1. Nothing is re-planned.
- The five answers are recorded, (a) to each. The three members are free.
- Library: fresh v0.68.1 (`958b6f93`) and crate v0.29.0 (`55d411a9`), installed from their tags so each records its commit.
- The November builds are renamed in one transaction and the new logs seeded, 241 groups each at one commit. Leftover `working_*` views of 53 groups read the renamed schemas: dropping those schemas later needs them dropped first.
- `fresh.streams_near_river` has `linear_feature_id` now (it held no rows).
- Packed on the four hosts: `default_minimal` 72, 56, 56 and 57 groups, longest about 177 dispatcher-equivalent minutes; `default` 71, 56, 57 and 57, about 191; the parent build alone about 630.

### Run decisions

| | `default_minimal` | `default` |
|---|---|---|
| schema | `fresh_default_minimal` | `fresh_default` |
| groups | 241, exact lists (`focal_<config>.txt`) | the same 241 |
| hosts | the dispatcher, job1, job2, job3 | the same |
| source data | reloaded at launch | reloaded at launch |
| recompute, statement bound | 8 jobs, 30 min | the same |
| mapping codes, dams | on | on |

- The dispatcher's source data reloaded (02:20 UTC, bcfishpass build `v0.7.15-60-gff36d9f`; `hosts_ready_510/`).
- Gates, one after the other (02:20 to 04:58 UTC): `default_minimal` and `default` both pass, 13 of 13. QUES is the longest at 15.0 and 14.5 min. Most groups ran longer than in November (SETN 11.0 against 6.7 and 11.8 against 7.0 expected); every one is inside its bound.
- m4's database functions stay as they are until the last run's checks and follow-ups are done: the cloud machines hold the same old ones (answered to the session that owns that update, 2027-01-01).

### The two runs (05:00 to 20:19 UTC, both at `2ef9b9ec`)

| | `default_minimal` | `default` |
|---|---|---|
| run id | `20270101_050028-584503ba` | `20270101_121209-1e9c5324` |
| first pass | 6.4 h, 240 of 241 groups | 7.8 h, 241 of 241 |
| finish | LNTH alone in 4.4 min, then `--recompute-only` (`20270101_113238`), 14.4 min | none needed |
| checks (`default_run_502/checks/run_<config>/`) | pass, but for one audit line explained below | all pass |

- `default_minimal`: LNTH was cancelled at 30 min in the near-river walk (`stall_sample_487/lnth_20270101/`). Six groups upstream of it (MAHD, BRID, MURT, THOM, CLWR, UNTH) were refused a recompute while it held no rows. OWIK's recompute hit that step's own 10 min bound while a cloud machine's groups were being copied in; the second pass took it without trouble. Why it was slow is not known.
- `check.sh`'s audit line fails for `default_minimal` (19 of 2,191 pairs, all LNTH) because it reads the first pass's launch times, and `--recompute-only` writes none. `recompute_order.log`: all 241 last recomputes started after the last build ended.
- QUES passed the sampler's 10 min mark in the same walk and finished: the mark is normal for the largest groups (`stall_sample_487/ques_20270101/`, the same plan shape as LNTH's).
- Source data: the same versions and hashes in both runs, on every machine. The PSCIS assessments differ from those the gates read (same 19,905 rows, another hash); the other three do not.
- `default`'s last copy took 53.7 min against 16 to 17 for the other two: the dispatcher was short of memory and shared with other jobs.
- Host speeds and build minutes recorded from both runs; the dispatcher's leg of the minimal run is left out by the script (LNTH).
- Phases 3 to 5 and the publish are held on fresh#435 (`task_plan.md`, Phase 3).

- Stopped here (20:35 UTC): the owner decides what follows once fresh#435 is measured: whether both builds stand or are built again with a fix, then Phase 3 or a rebuild, and the publish of `default`. Before the next gate: merge `origin/main`.
- Resumed 2027-01-02, 02:43 UTC: the owner has lifted the hold (#502's body). The parent build starts from this commit's code, which is `default`'s (`2ef9b9ec`: only logs and plan files differ).
- `streams_parent` built on the new pair (241 groups, 4.2 min) and verified: none stale (`streams_parent_502/build/`, `verify/`). Members of batch 25 still free.
- `proof.R` tried on November's four parent groups (`streams_parent_502/proof_20261113/`): every segment matched, gradients are the parents', no access difference, no unexplained habitat difference on SETN, MORK, BULK and COTR. It fails them on one line only, the builds' tokens, which are November's (`acc-v5`, `grad-parent`): right, since it holds both sides to today's bundles.
- The parent gate passes, 13 of 13, held to `default`'s minutes, `--since=4dfbfa4980eb` (`default`'s November commit, which reaches further back than the four-group parent build's).

### The parent build (2027-01-02, 04:04 to 19:09 UTC, at `0d309884`)

- Run id `20270102_040424-549857f9`, 241 groups on the dispatcher alone. First pass 14.3 h: 240 groups built, STUL cancelled at 30 min in the near-river walk (`stall_sample_487/stul_20270102/`). Eight groups upstream of it (MIDR, LCHL, STUR, NATR, UTRE, LTRE, DRIR, TAKL) were refused a recompute.
- STUL alone under the same run id: 5.4 min, by the driver's printed command. Then `--recompute-only` (`20270102_183048`): 241 of 241 in 20.1 min, each started after the last build ended (`recompute_order.log`). Nothing was committed between the run and that recompute, so every row names one commit.
- Checks (`default_run_502/checks/run_default_parent/`): verify, verify_extra, tokens (`grad-parent-2` on all 241) and pscis (16,916 rows in 130 groups) pass. `check.sh` ends in FAIL on two lines, both for want of a second machine: its audit reads `<TS>_consolidate_state.tsv`, which a run on one machine never writes (the driver's own audit: 2,160 of 2,168 pairs, the other 8 waiting on STUL), and negative cases 6a and 6c need two machines to disagree. Both passed on `default`'s run.
- **Against `default` (`streams_parent_502/proof_20270102/`, four shares, 4.5 min): all 241 groups pass.** The same 5,645,608 segments, no access value differs. The slope differs on 890,256 segments (284,779 km). 110,796 habitat flags differ: 97,525 on a segment whose slope changed, 13,271 in a cluster holding one, none unexplained.
- Kilometres, `default` to `default_parent`, summed over the groups:

| | spawning | rearing |
|---|---|---|
| bull trout | 137,526 to 137,427 | 267,057 to 268,265 |
| chinook | 51,761 to 51,775 | 104,227 to 106,119 |
| coho | 58,053 to 58,136 | 91,583 to 92,126 |
| steelhead | 40,414 to 40,378 | 84,174 to 85,543 |
| sockeye | 8,966 to 8,887 | 17,427 to 17,410 |
| kokanee | 3,787 to 4,151 | 27,784 to 27,771 |

- Build minutes recorded. Host speeds are not: `host_speeds_calibrate.R` leaves out a leg with a failed group, and this run has one leg.
- Publish of `default`: the live export holds no tiles, change tiles or roll-up table, so BUILD takes no flag for them and nothing live is dropped. Worktree at v0.130.0, root copied down. BUILD waits for its turn on the database.

### `default` published (2027-01-02, 20:29 UTC)

- BUILD 8.8 min from a clean worktree at v0.130.0, PUBLISH 3.5 min (`data-raw/logs/default_publish_502/`). 187 parts, 241 groups, run `20270101_121209-1e9c5324`; the two review sets' parts carried forward unchanged; `barrier_override_evidence` added for all 241 groups. The previous manifest is version `_TwToPLXiJ7ghojPpde_kX_ctn4_WlMx`.
- **Against the export it replaced** (run `20261230_131328-1dc82bc1`, link 0.127.0; `compare_live.R`): 29,391,567 rows on both sides, every one matched, no access value differs. Bull trout rearing differs on 40,196 segments, 255,622 to 267,057 km, which is the slope limit's move to 13.49 %. No other species' spawning or rearing differs.
- Read back from the bucket: 11 files across the parts and the evidence match their md5s.
- The database went to #745's proof (19:31 to 20:14 UTC), then the export, then fresh#444. #745 is in PR #751.

- Main merged at `af49018f` (link 0.131.0): #745 is in, so a group cancelled at the bound is built once more in the same run, and the province-wide runs are no longer held. Members of batch 25 free. `wsg_run_one.R` and `study_area_run.sh` changed with it, so the gate runs again before the next run.
- Phase 4's scripts are written and not yet run (`data-raw/logs/wet_reload_687/`): `builds.sh`, `reload.R`, `count_province.R`, `count_groups.R`. They wait for the database (fresh#444 has it from 20:25 UTC, then fresh#436).
