# Progress — Backlog move 12: Thresholds from knowledge's published table, MAD everywhere, and the PARS vignette (#480)

## Session 2026-12-03

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `480-backlog-move-12-thresholds-from-knowledg` off origin/main
- Scaffolded PWF baseline from issue #480 with the drafted phases
- Next: parked 2026-12-03; paste the block under ### Resume into a fresh session

### Resume

```
Continue link#480 from its parked PWF baseline. Repo ~/Projects/repo/link, branch `480-backlog-move-12-thresholds-from-knowledg`,
parked 2026-12-04 by `/planning-init link#480 park review`, branched from origin/main at 3a0eadc.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/link && git fetch -q origin
git worktree list | grep -F '[480-backlog-move-12-thresholds-from-knowledg]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../link-480 480-backlog-move-12-thresholds-from-knowledg and cd there
git checkout 480-backlog-move-12-thresholds-from-knowledg   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- planning/active/task_plan.md planning/active/findings.md planning/active/progress.md data-raw/thresholds_knowledge_fill.R   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- tests/testthat/test-thresholds_knowledge_fill.R inst/extdata/configs/default/parameters_habitat_thresholds.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/default_tuned/parameters_habitat_method.csv inst/extdata/configs/default_tuned/config.yaml   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/default_tuned/README.md inst/extdata/configs/default_tuned/dimensions.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/default_tuned/rules.yaml inst/extdata/configs/default/dimensions.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/default/rules.yaml inst/extdata/configs/dictionary_dimensions.csv R/lnk_rules_build.R   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- R/lnk_habitat_validate.R R/lnk_discharge.R R/lnk_pipeline_run.R R/lnk_scenario_export.R data-raw/build_rules.R   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/dictionary_readme_build.R data-raw/habitat_variants_build.R data-raw/habitat_variants_score.R   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/habitat_score/README.md data-raw/habitat_score/variants.csv data-raw/habitat_score/variants_300.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/habitat_score/variants_302.csv data-raw/habitat_score/variants_305.csv data-raw/habitat_score/variants_327.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/habitat_score/variants_331.csv data-raw/habitat_score/variants_331_model.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/habitat_score/variants_364.csv data-raw/habitat_score/wsg_roles.csv data-raw/habitat_score/wsg_roles_300.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/habitat_score/wsg_roles_302.csv data-raw/habitat_score/wsg_roles_327.csv data-raw/habitat_score/wsg_roles_331.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/habitat_score/wsg_roles_364.csv data-raw/habitat_validate.R data-raw/habitat_validate_inputs.R   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- tests/testthat/test-lnk_config.R tests/testthat/test-lnk_discharge.R research/habitat_thresholds.md research/README.md   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- NEWS.md tests/testthat/test-lnk_preflight_discharge.R tests/testthat/test-lnk_log.R R/lnk_log.R R/lnk_persist_init.R   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- R/lnk_preflight_discharge.R inst/extdata/configs/default/parameters_habitat_method.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/default/overrides/wsg_species_presence.csv inst/extdata/configs/default_mad/config.yaml   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/default_mad/parameters_habitat_method.csv inst/extdata/configs/default_mad/README.md   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/extdata/configs/README.md R/lnk_wsg_resolve.R R/lnk_vocabulary.R inst/extdata/vocabulary.csv   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- data-raw/study_area_wsgs.R data-raw/study_area_run.sh data-raw/logs/default_mad_389/README.md   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- research/habitat_discharge_models.md RUNBOOK.md data-raw/wsg_vignette_data.R data-raw/habitat_diff_segments.R   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- vignettes/pars-habitat-connectivity.Rmd inst/vignette-data/pars.gpkg inst/vignette-data/pars_parity.rds   # plan files that moved on main since the park
git diff --name-only 3a0eadca17586b8fdd91234af25215c15aa32f27 origin/main -- inst/vignette-data/pars_accessible.rds data-raw/readme_figure.R README.md man/figures/readme-pars.png   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/link/issues/480 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2026-12-04 or later (UTC) holds my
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

## Session 2026-12-04 (resumed on m4, worktree link-480)

- Owner's plan-gate answers recorded (`4e3684bd`); all ten decisions settled, no open decisions.
- Phase 1: `data-raw/thresholds_knowledge_fill.R` + tests; `default_tuned` on mad everywhere with its own
  method table, dimensions (CH `rear_near_river` both) and rules (`7729ed77`); harness bundle variant
  (`7ddccb74`, README follow-up); absences read from knowledge at v0.7.0 (`6018bc4a`); takeover issue
  drafted in findings. Filed knowledge#348 (retune on wet) and knowledge#349 (tune on full network).
- Phase 2 code: flow coverage counter, log columns, preflight `aoi=`, `default_mad` (`bc43522f`).
  BULK coverage: fwapg 26,099 of 26,099 lines without flow; wet 440 of 26,099. A single-statement version
  ran 13 min (lateral fill planned per row); materialising the valued lines first takes under 1 s.
- Running: variants build `default` vs `default_tuned` (bundle variant) from a frozen worktree
  `../link-480-run` at `7ddccb74`, prefix `score480_`, out `data-raw/logs/default_tuned_480/` there, log
  `../link-480-run/build_480b.log` (relaunched detached with nohup at 10:39 local; the first attempt, `build_480.log`, was stopped after 6 base groups). Base: 22 closure + 14 line-rule groups.
- Next, in order: when the build ends, check out the branch head in `link-480-run` and run
  `habitat_variants_score.R --base=default --variants=data-raw/habitat_score/variants_480.csv
  --roles=data-raw/habitat_score/wsg_roles_480.csv --prefix=score480_ --out=data-raw/logs/default_tuned_480`;
  copy `data-raw/logs/default_tuned_480/` into this worktree; PARS and BULK km per species against default
  (the one-group check) and the use-rate rows into `research/habitat_thresholds.md`; then retire the ladders,
  rewrite the research file, NEWS; then Phase 2's host readiness and three five-group builds (decision 10 a),
  then Phase 3.

## Session 2026-12-04 (later; taken over on m4 by a second session)

- Owner answered batch 18's line-rule question (decision 11, `bd64ac3f`): seed from `default`.
- Ladders retired locally (`f17f3ec0`): both harness scripts refuse a ladder row and take their four paths
  explicitly; held from push until the score runs from the pushed branch head.

### Run decisions, batch 18, build 1 of 3 (stated before launch, 2026-12-04 11:50 MST)

- config `default`, schema `zz480_default` (created first; scratch, never a gate ancestor)
- focal PARS, ELKR, LNIC, BULK, MORR; closure 19 groups (LARL, LFRA, LPCE, LSKE, HARR, KLUM, KOTL, UPCE, BULL,
  FRCN, KISP, PCEA, BULK, ELKR, PARA, THOM, LNIC, MORR, PARS) plus the 50 the line rule adds (BBAR … ZYMO,
  `<TS>_line_added.tsv`), all on the dispatcher (m4), no cyphers or workers
- species from config × presence; `--refresh-primitives` no (oldest primitive 2.8 d); recompute early, `-j4`
- pre-run gate overridden: `--pretest-note` naming a five-group proof in scratch schemas
- code: frozen worktree `../link-480-p2` at `f17f3ec0`, `R_LIBS=~/Projects/repo/.rlib-564-v0580` (fresh 0.58.0),
  `FRESH_GIT_SHA=6b13be42` (v0.58.0) and `FRESH_GIT_DIRTY=FALSE`, since the scratch library has no `RemoteSha`
- runs beside the variants build (one modelling job each on one database), so its minutes are not a host-speed
  calibration
- builds 2 and 3 (`default_tuned` into `zz480_default_tuned`, `default_mad` into `fresh_default_mad`) follow, each
  with the 50 line-rule groups' barrier rows loaded from this build (decision 11), so each models only the 19

### Phase 1 and 3 landed (2026-12-04 evening, MST)

- Variants build done (395.9 min beside the `default` five-group build); `default_mad` added as a second bundle
  variant (`3eda2d94`) to part the switch to `mad` from the filled rows; three-variant score copied to
  `data-raw/logs/default_tuned_480/` with `km_pars_bulk.csv` and `trace_pars.csv` (`00a4a3e1`).
- Research rewrite and sibling files (`00a4a3e1`); ladders retired (`f17f3ec0`); NEWS (`8b78dd0e`).
- Phase 3 (`3567eba4`): split streams layers, `pars_overlap.rds`, `pars_tuned.gpkg` / `.rds` (Table River),
  vignette section, README figure. Context layers came through the tunnel (PG_*_SHARE set in R's environment).
- `default` five-group build: BONP (a line-rule group) timed out at 30 min in fresh's near-river walk at 20:36 UTC
  while the variants build loaded the database (`[wsg_stall] BONP` lines in the local leg log); re-model it under
  the run uid once the run ends, then `--recompute-only`.

### Where it stands (2026-12-04 18:20 MST, before a compact)

- Full test suite passes (0 failures) at `73e436dc`.
- Running: the `default` five-group build into `zz480_default` (detached, `../link-480-p2`, log
  `../link-480-p2/run_default.log`, last line `exit=<n>`; 43 of 69 groups closed at 17:55 MST; BONP failed
  on the statement bound).
- Next, in order:
  1. When it ends: re-model BONP under the run's uid `20261204_184619-1b9957c7` (the summary prints the command); then `--recompute-only`.
  2. Seed: `Rscript data-raw/barriers_seed.R --from=default:zz480_default --to=default_tuned:zz480_default_tuned
     --groups=<the 50 in 20261204_184619_line_added.tsv> --targets=<the 19 closure groups> --root=<scratch dir>`,
     then the same `--to=default_mad:fresh_default_mad` (same root); then the two builds one after another, from
     `../link-480-p2`, with the same env (`R_LIBS`, `FRESH_GIT_SHA=6b13be42…`, `FRESH_GIT_DIRTY=FALSE`),
     `--config=default_tuned --schema=zz480_default_tuned` and `--config=default_mad --schema=fresh_default_mad`;
     check each preflight says it adds no line-rule group.
  3. Log checks (config_name, discharge_source, discharge_fill, coverage counts per group), the fwapg control on a
     scratch copy of `default_mad` for BULK, km per species for the five groups → `data-raw/logs/default_mad_389/`
     + README, a section in `research/habitat_discharge_models.md`; RUNBOOK §8c paragraph for `barriers_seed.R`
     (owner asked that the mechanism be findable) and §7 line for the coverage columns; NEWS bullet for batch 18.
  4. Phase 3's last box: install the branch to a scratch library and `pkgdown::build_article()`.
  5. `/code-check branch`, `/planning-archive`, `/gh-pr-push`.

- 19:46 MST: the `default` build ended `exit=1` with only BONP missing; BONP re-modelled under the run uid in 3.1 min
  on a quiet database (`../link-480-p2/bonp_remodel.log`); the whole-run `--recompute-only` is running
  (`../link-480-p2/recompute_default.log`, last line `exit=<n>`). Step 2 (seed, then the two builds) follows it.

### Batch 18 builds 2 and 3 (2026-12-04 night to 2026-12-05, MST)

- `default` build recomputed clean (`../link-480-p2/recompute_default.log`).
- Seeding: `barriers_seed.R` loaded the 50 line-rule groups into `zz480_default_tuned` (7 min with the export) and
  `fresh_default_mad` (4 min), 2,079,471 barrier rows each, the source's count; fixed on its first real run
  (tokens read by name; local fwapg, since `~/.Renviron` points PG* at another host) (`d086384c`). Build 2's
  decisions block read "line rule: no groups added".
- Build 2 (`default_tuned`, run uid `20261205_031541-40457cd1`): 9 of 19 groups passed the 30 min statement bound
  in the discharge fill's UPDATE (alone, CPU-bound: a per-row lateral plan), so the other 10 failed their
  recompute post-condition. Fixed in `.lnk_discharge_join()` (`0c539e27`): same values on BULK, LNIC 6.4 s.
  `../link-480-p2` moved to `0c539e27`; the nine re-modelling under the run uid, then `--recompute-only`
  (`~/Projects/repo/link-480-recover_tuned.sh`, logs `../link-480-recompute_tuned.log`).
- Next: build 3 (`default_mad` into `fresh_default_mad`, same flags), then `data-raw/logs/default_mad_389/km.R`,
  the log checks, README, research section.

### Phase 2 done; /code-check branch under way (2026-12-05, MST)

- Build 2 recovered (nine groups re-modelled at `0c539e27`, recompute clean); build 3 (`default_mad`, run uid
  `20261205_105224-7f6943fc`) clean in 95 min, no line-rule group added. km and write-up committed
  (`74dff9b8`; `data-raw/logs/default_mad_389/`, research/habitat_discharge_models.md last section).
- Full suite at `0e89815a`: 7,867 expectations, 0 failures, 10 skips. Lint: the branch's new lints fixed bar
  49 indentation lints in SQL strings (main carries 385) and 2 false object_usage on a new internal.
- Article built with pkgdown against the branch installed in a scratch library; render diff checked.
- `/code-check branch`: base `origin/main` at `b424bbdf`; review worktree
  `/private/tmp/claude-501/s/631579208508/scratchpad/review480`, inputs in `.../ck480/`.
  Round 1 (code `review-round1.md`, prose `review-round1b.md`): 3 + 8 findings, all fixed in `71887be0`
  (seed script checks every input to its rows and the root's run ids; prose and sources). Round 2 running
  into `review-round2.md` (spawned 13:13 UTC). Then round 3 at least; then 4b's verdict, `/planning-archive`,
  `/gh-pr-push`. PR body: no vocabulary row, so no `Bump:` line is required by tokens; NEWS carries the release.

### /code-check branch done (2026-12-05 06:00 MST)

| Round | Findings | Fixed | Accepted | Inside previous fix? |
|---|---|---|---|---|
| 1 (code + prose, 2 reviewers) | 11 | 11 | 0 | — |
| 2 | 4 | 4 | 0 | yes |
| 3 (mechanism) | 11 | 10 | 1 (default_tuned/config.yaml comment: moves config_hash) | yes |
| 4 | 6 | 5 | 1 (same config.yaml line) | yes |

Five reviewer agents. Ended on an enumeration (`review-enumeration.md`, two passes); verdict at `cd4023ce`
(`review-verdict.md`). Code fixes: barriers_seed.R checks every input to the barrier rows, the source builds'
config_hash and the root's run ids before any load; `.lnk_discharge_join()` cleanup through `.lnk_db_execute()`.
Full suite 7,867 / 0 failed at `0e89815a` (later changes: comments and data-raw only, driver tests re-run).
Next: `/planning-archive`, then `/gh-pr-push` (the merge is the owner's). Owed items for the PR body: the
pre-run gate before the next provincial run; the province-wide `default_mad` run (#389); file the knowledge
issue drafted in findings.md and the seed issue (both on the owner's word); drop zz480_*, score480_*,
working_score480_*, fresh_default_mad, worktrees link-480-run and link-480-p2 after the merge.
