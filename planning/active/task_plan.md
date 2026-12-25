# Task: Draw knowledge's tuned thresholds on the parent gradient for a few target groups, for its review map (#540)

- `default_tuned` takes its thresholds from `knowledge/thresholds/v1` (#480, landed).
- `default_parent` (#463, 0.81.0) reads each full segment's slope from its minimal parent, the way knowledge tuned. It was proved on BULK, SETN, MORK and COTR, and its province-wide build is #490.
- No bundle draws the tuned thresholds on the parent gradient, and the parent-gradient guard refuses every group today: the persisted builds are at `acc-v5` while the bundles have moved on (#490, "Before this build").

## What exploration found

- **A new child bundle needs no new vocabulary token.** `extends: default_tuned` with parents from
  `default_minimal_mad` resolves to `cut-full-top-5 acc-v11 grad-parent-2 q-wet-fill`, all live (probed).
- **The parents must come from `default_minimal_mad`, not `default_minimal`.** The guard requires both
  networks to share the flow token, and `default_tuned` reads wet's filled discharge.
- **The parent table cannot be built for any group today.** `data-raw/streams_parent.R:88` accepts only
  `cut-min`, retired for `cut-min-2` at 0.93.0.
- **`data-raw/barriers_seed.R` would refuse the new bundle,** because its `gradient` key differs. Barrier
  rows never read segment gradient, so that key can be exempt.
- **Size:** the full network needs 49 groups (the four, 7 downstream, 38 the line rule adds). They took
  190 min at the last provincial run; the four alone took 25.
- **Two primitives are stale here** (fish observations, modelled crossings), so a run is refused until the
  snapshot is reloaded. The installed fresh (0.61.2) is below link's 0.62.0 floor.
- **#462's "near-river distance costs nothing" does not carry over.** It was measured with chinook's pair on
  1050/1150 lines only. `default_tuned` applies near-river pairs to more lines and species, so it is measured again.

## Decided at the gate

The owner approved the plan on 2026-12-25, which takes the recommended option (a) of each.

1. **Bundle name and shape.**
   - (a) Recommended: a new bundle `default_tuned_parent`, schema `fresh_default_tuned_parent`. Existing bundles
     do not change.
   - (b) a gradient setting on `default_tuned` itself. It would lose the own-slope build the parent table is
     joined on, and `default_tuned_xing` would inherit the change.
2. **Where the export is published.**
   - (a) Recommended: the live `habitat/fwa/v1`, as the issue says, as a second config beside `default`. Private;
     `default`'s content does not change (its segment parts are uploaded again with the same bytes). The scheduled provincial publish copies the live root first, so it carries
     this config along. One cost: if the export's columns change later, that job stops until this config is
     exported again or removed.
   - (b) a trial prefix of its own. Nothing live is touched, but knowledge reads another address.
   - (c) build the export and do not publish.

Mechanism, decided here:

- The minimal network is built for the four groups only, not their downstream groups. Only its cuts and slopes are
  read, and neither depends on other groups. Its access codes would miss downstream barriers, so the reason is
  recorded in the run log. This narrows the issue's "their downstream groups" to the full network.
- Downstream barriers for the new schema are seeded from the `default_tuned` build, not modelled again.
- The runs use a written `--pretest-note` in place of the pre-run gate: they are not provincial, and a failed group
  costs only itself.

## Phase 1: Bundle and guards

- [x] `inst/extdata/configs/default_tuned_parent/` (`config.yaml`, `README.md`): `extends: default_tuned`; `gradient:
      source: parent`, `minimal_config: default_minimal_mad`, `schema_full: fresh_default_tuned`
- [x] `data-raw/streams_parent.R`: accept `cut-min` and its numbered successors, and require one `token_cut` per schema
- [x] `data-raw/barriers_seed.R`: exempt the `gradient` pipeline key, with the reason
- [x] Tests: the bundle is `default_tuned` but for its gradient and schema; its four tokens; `cut-min-2` pairs join and
      mixed cut tokens refuse (shown failing first); the "only `default_parent`" tests in `test-lnk_vocabulary.R` and
      `test-lnk_gradient_parent.R` name both bundles; bundle lists in `test-lnk_config.R`
- [x] RUNBOOK §6b, §7 and §8c. No version change; the PR says `Bump: minor`
- [x] `/code-check branch`, then commit; from here `R/`, `inst/` and `DESCRIPTION` are frozen until the publish, because
      a change there voids the proof

## Phase 2: Host ready

- [x] fresh v0.62.0 installed from its tag into a scratch library for this move; the shared library is not changed
- [x] Primitives reloaded (`snapshot_bcfp.sh --with-bcfp-views --force`), after checking no other session is reading
      the database. This replaces the local observation, crossing and dam tables
- [x] The reload's row in `data-raw/logs/bcfp_baselines.csv` landed and is committed, then a detached build worktree at
      that commit: every run, seed, export and publish goes from it, so docs can go on in the branch checkout
- [x] The three new persist schemas created; `--preflight-only` passes for each run it can judge

## Phase 3: Builds, one at a time

`study_area_run.sh` on the dispatcher only, `--recompute-jobs=8`, the default 30 min statement bound. Two builds at once
share working schemas and have stalled before, so they are not run in parallel.

- [ ] `default_minimal_mad` into `fresh_default_minimal_mad`: the four, `--buckets-exact --keep-working`, with
      `LNK_GUARD_DOWNSTREAM_NOTE` set on this command only. First, because it is short and shows a bad setup early
- [ ] Its four working `streams` tables (they hold `mad_m3s`) copied to a scratch schema before the next run overwrites them
- [ ] `default_tuned` into `fresh_default_tuned`: closure of the four, 49 groups
- [ ] `streams_parent_build.R --schema=fresh_default_tuned --schema-minimal=fresh_default_minimal_mad
      --wsgs=BULK,MORR,PINE,SETN --out=<new dir>`, then the same with `--verify` and another `--out`
- [ ] `barriers_seed.R` from `default_tuned` into `fresh_default_tuned_parent`: the 27 groups the four read
- [ ] `default_tuned_parent` into `fresh_default_tuned_parent`: the four, `--buckets-exact`

## Phase 4: Proof

In `data-raw/logs/tuned_parent_540/`, adapted from `data-raw/logs/grad_parent_463/proof.R`.

- [ ] `study_area_verify.sql` passes for each run (4, 49 and 4 groups), and the parent run's downstream checks read `pass`,
      not `override`
- [ ] Against `fresh_default_tuned`: same segments, same access, every gradient the parent's, and every habitat
      difference on a changed-gradient segment or in a cluster holding one
- [ ] km by species and group, tuned on own slope against parent slope
- [ ] Every species the bundle models is compared, KO and RB included
- [ ] The near-river cost for all four pairs, walked on the kept minimal streams: km that would change if each pair read
      the parent's distance. Reported, not fixed

## Phase 5: Export and publish

- [ ] Root seeded from the live bucket; `habitat_publish.R --configs=default_tuned_parent:fresh_default_tuned_parent
      --wsgs=BULK,MORR,PINE,SETN`
- [ ] Local check: the parts load back equal to the database, and `default`'s entries equal the live manifest's
- [ ] The live manifest read again just before publishing; if a scheduled run replaced it, reseed and rebuild
- [ ] Publish per decision 2, then read back and compare md5s

## Phase 6: Record

- [ ] The driver's logs copied from the build worktree to the branch
- [ ] Evidence README, `research/minimal_network.md`, `NEWS.md`, `CLAUDE.md` status
- [ ] `/code-check branch`, `/planning-archive`, `/gh-pr-push`

## Owed at the end (reported, done after merge)

- [ ] Tell the knowledge repository's regrade issue the config, schema, run id and published address
- [ ] Drop the build worktree, scratch library and export root, on the owner's word

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

- Tests split by file into independent sets run side by side, with the live-database files in one set so they do
  not collide; then `lintr` on changed files. No test is skipped to save time.
- Phase 4 proves the build and Phase 5 the published copy.
- Time: the builds are about 4 h of machine time at the last run's logged minutes, with the recompute, seed, reload
  and publish on top.
