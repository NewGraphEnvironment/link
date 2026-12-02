# Study-area run (tunnel-free, dispatcher plus cloud hosts and workers)

**Verified:** 2026-11-30 (the runner, its flags and gates read against `data-raw/study_area_run.sh` and its helpers; every run's numbers keep the date of that run and were not re-measured) · **Issues:** link#175, link#246, link#259, link#274, link#361, link#369, link#371, link#372, link#374, link#376, link#441, link#454, link#531 · **Produced by:** `data-raw/study_area_run.sh`; logs `data-raw/logs/provincial_246/`, `data-raw/logs/provincial_361/`, `data-raw/logs/packing_259/`, `data-raw/logs/minimal_run_441/`, `data-raw/logs/default_run_454/`, `data-raw/logs/pretest_372/`, `data-raw/logs/partial_readers_274/`, `data-raw/logs/recompute_early_374/`, `data-raw/logs/study_area_531/`, `data-raw/logs/study_area_run/<TS>_*`. What was not re-run: any run, any timing, the cloud price.

How a provincial or study-area model run is driven today. Mechanics (what each script reads, what each gate refuses) are in `RUNBOOK.md` §8d; this file holds what is known from the runs. The 5-host dispatch it replaced is the historical [`provincial_run_runbook.md`](provincial_run_runbook.md). Scope and funders: [`study_area_scope_and_funders.md`](study_area_scope_and_funders.md); host buckets and components (generated): [`study_areas.md`](study_areas.md).

## One command

```bash
bash data-raw/study_area_run.sh --config=<bundle> --schema=<persist schema> \
  [--workers=<ssh target>,...] --cy-workspaces=job1,job2 \
  --focal=<dispatcher csv> [--focal=<worker csv> ...] --focal=<cloud host 1 csv> --focal=<cloud host 2 csv>
```

The driver needs bash 5.1 or later (it waits on legs with `wait -n -p`), an explicit `--config=` and, for any bundle but `bcfishpass`, an explicit `--schema=`. The number of `--focal=` lists is one dispatcher, then each worker in `--workers` order, then each cloud host in `--cy-workspaces` order; the largest goes first. `--preflight-only` runs the gates and exits with no spend. Launch a long run detached (`nohup … & disown`): one started inside a tool-managed background process was killed at 33 minutes. Leave the repository alone while it runs: the dispatcher runs by `pkgload::load_all()` and the recompute reads git state for the stamp, so an edit mid-run stamps part of a run `link_dirty`.

## What a run does

1. **Gates before spend.** The pre-run gate's record (`pretest_check.R`), then `preflight_local()`: local fwapg up, `fresh.streams_vw_bcfp` present, the dispatcher's persist schema complete, branch pushed and tree clean, primitive vintage within `--vintage-max-days` (default 7), and each cloud credential forced through a real API call. After prep, `preflight_hosts()` checks cross-host version parity and the cloud hosts' vintage; a failure exits 1 and the EXIT trap burns the hosts, bounding the loss at prep. `--preflight-note="why"` downgrades only vintage and parity, with a written reason; there is no global bypass.
2. **Buckets.** Each `--focal=` list becomes a bucket: with `--buckets-exact` exactly as given (an overlap between hosts is fatal), otherwise its drainage closure ordered downstream-first, both filtered to the groups the config's species presence leaves modelable (`study_area_wsgs.R`). Closure mode then adds the groups one level of the line rule names for the closure groups and the schema does not hold, each to one host, and recomputes them under a narrow check, which records an override where a group's check refuses only on groups outside the run (#546).
3. **Spin and prep** the cloud hosts (`cypher_prep.sh`, from `CYPHER_PREP_BRANCH`; the branch must be pushed); workers are prepped by `worker_prep.sh` from a clone the driver owns, never burned.
4. **Model** each host's bucket downstream-first with `wsg_run_one.R` (`lnk_pipeline_run(mapping_code = TRUE)`), one group at a time, soft-failing per group: a failed group is a gap the report names, never a reason to abort a host before consolidate. A group that fails keeps an open `log` row by design.
5. **Account, consolidate, release** each remote host as its own leg ends, while the others keep modelling: completeness is read from the host's database, never its log text; a host that may hold unconsolidated work is kept (listed in `<TS>_kept_hosts.tsv`, the run exits non-zero), never burned. The persist schema is backed up once before any leg writes.
6. **Recompute** every run group on the dispatcher with `wsg_recompute_one.R` (`lnk_access(merge = TRUE)` and `lnk_mapping_code`), each as soon as it and every group whose barrier rows its walk reads have landed (`--recompute-at-end` keeps the old order). Width `--recompute-jobs` (default 4, at most 16).
7. **Coverage, compare, report.** Coverage reads which groups hold rows from a build this run finished; the recompute and compare run over those and the rest are named with a non-zero exit. `--recompute-only --run-uid=<uid>` finishes a run once its missing groups are re-modelled under that uid. Every phase's start and end per host goes to `<TS>_phases.tsv`, and the summary prints the critical path.

Each remote status is read from what the remote shell prints, not ssh's exit status, which Tailscale SSH to a Mac returns as 0 whatever ran. A statement past `--statement-timeout` (default 30 minutes) is cancelled server-side through `PGOPTIONS` on both legs and named in the report; the longest finished group of the 2026-10-23 run took 16.3 minutes in total (SETN, KTSU's 65.4-minute stall aside), while one statement sat four hours on 2026-10-23. `--stall-sample-after` starts recording what a long statement waits on.

## The recompute is the correctness guarantee

A group's access, and so its mapping code's barrier token, depends on barriers downstream of it, possibly in another group (`RUNBOOK.md` §5). A host holds only its own bucket's barriers while it models, so its access is computed against an incomplete set. Drainage-closed, downstream-first bucketing reduces the divergence but cannot remove it: FINA read 75.5 % and PARA 68.6 % per host on 2026-05-25 and 99 % or more after re-modelling on the consolidated barriers. So the method is distribute, consolidate, recompute, compare, and bucketing is a speed knob, not a correctness one. The split test of 2026-10-23 confirmed it (below): a component split across hosts in the worst order digests identical, after rounding, to the one-host build in everything the order can reach.

- **The recompute is cheap only because two things hold:** the group's segments are scoped as a real indexed, analyzed table (a view made the planner drive from the 800,000-row barriers and cost about 1,000 times more), and the persist `streams` and `barriers` carry ltree indexes. `lnk_mapping_code` filters access by `watershed_group_code` when the table has it, because `id_segment` is per group (a bare `id_segment` join fans out).
- **What a recompute reads is the line rule, not the outlet closure.** A watershed group is not one drainage, and gradient barriers are persisted under every group touching a line, so the closure misses readers in 150 of 241 groups. The rule (`recompute_deps.R`): every group touching a line whose code is an ancestor of, or equal to, one of the group's, leaving FWA's `999…` codes out. It is complete by construction, median 9 readers per group; a recompute of TOOD over only those digests identical to one over every group, and over only its closure 2 segments differ. Replayed on 2026-10-23 without its stalls, recomputing early ends the recompute 36.7 minutes sooner at `-j8`. Since 0.93.0 the recompute's post-condition also refuses a group when a line-rule group holds no barrier rows in the schema, so a run listing only some groups into a schema that lacks the rest fails those recomputes after the spend (#527: 14 of 17 on an exact list, each reading 5 to 25 groups outside it). The driver now runs that check before spend (#531). Applied transitively the line rule reaches 192 to 196 of 241 groups from FINA, from PARS + BULK and from #527's groups, because a group touching a main stem also holds the heads of other drainages; every grayling-only and rainbow-trout-only group under `default` reads 192 or more, while most coastal groups read none (KITL and TSAY read only each other). So a closure that models every group its recompute reads is most of the province (`data-raw/logs/study_area_531/closure_line_rule.csv`, 2026-11-29). On a database holding every modelled group's FWA, one level is enough for the closure groups' own post-conditions, so closure mode models that level and recomputes the added groups under a narrow check, recording an override where one refuses only on groups outside the run: NECL's closure adds BELA, and the run passes with no written reason (#546, `data-raw/logs/closure_line_546/`, 2026-12-02).
- **A partial run also settles the groups outside it that read it** (the line rule asked the other way): a six-group North Thompson run has 65 readers (every Fraser group reads LFRA), the 34-group field scope 78, DUNC alone 1. A reader is recomputed only when its last build matches what the recompute would run now (config hash, fresh, fwapg checkout, a resolvable sha with nothing changed on the recompute's path, a downstream check that would pass); the rest are named in `<TS>_outside_readers.tsv`. Evidence: `data-raw/logs/partial_readers_274/`.
- **Cost at provincial scale.** The recompute ran median 2.0 minutes per group at 241 groups (597 minutes summed, 154 at `-j4`, 2026-10-17); the database saturates past about four jobs, and full width is still best.

## Facts from running it that still hold

- **Species-filter the bucket and soft-fail per group.** A species-less closure group (LEUT) once aborted a host before consolidate and the driver's trap burned the cloud hosts with their unconsolidated data (2026-05-25).
- **A wipe is not required for a rebuild.** `lnk_persist_write` replaces per group (`DELETE … WHERE watershed_group_code`, then INSERT), so re-running a group overwrites it.
- **Wide persist tables carry one column per species.** A host seeding from `parameters_fresh` (11 species) rather than `cfg$species` (8) broke the positional consolidate; consolidate now copies shared columns by name and `lnk_persist_init()` adds a missing species' columns.
- **A fresh cloud host reports ready before it accepts the `cypher` user** (about 227 s on a snapshot spin), so prep waits `--prep-ssh-wait`.
- **The run dirties its own repository** (logs under tracked `data-raw/logs/study_area_run/`), so the dirty check runs before spin only, and `link_dirty` excludes the run's own logs.
- **Verify a run against the database, never the exit code.** Filter `log` on `date_end`, not `date_start`; `study_area_verify.sql` (with `-v run_uid=` and `-v expected_n=`) and `study_area_verify_negative.sh` are the checkers, and `fresh_sha` is non-NULL on every host since v0.50.0 (earlier rows keep NULL).
- **Cloud hosts cost about $0.25 an hour each** (2026-08-31, `s-8vcpu-32gb-amd`; not re-checked). "Minimize idle" means do not leave them up for hours (one incident left three up about 10 hours), not shave minutes.
- **Hosts are not interchangeable.** On 2026-08-31 the dispatcher modelled 0.0391 minutes per 1,000 persisted segments and a cloud host 0.0872 (2.23 times; [`run_record_2026_08_31_cypher_pilots.md`](run_record_2026_08_31_cypher_pilots.md)); the learned speeds below replaced that.
- **A network path can change mid-run.** The dispatcher reached the worker through a Tailscale relay mid-copy on 2026-11-02 (`via DERP`) and directly before and after: probe `tailscale ping <worker>` just before launch.
- **Another session's load on the database stalls single groups**, so a run, and the pre-run gate whose bound is a time, wants a quiet database.

## The pre-run gate

`data-raw/pretest_run.sh` models the groups at the extreme of each input the code changed since the last run drives, and `study_area_run.sh` refuses a run no passing record clears (mechanics: `RUNBOOK.md` §8d, "The pre-run gate"). What is known from building it:

- The near-river walk's cost input is the longest connector run (fresh's `conn_max`): QUES is first of 246 groups (63.3 km), TAKL second (32.3).
- No input picks KTSU (119th of 143 or lower everywhere), the larger loss of 2026-10-23; OKAN is first on dams.
- Another session's load is enough to kill small groups at a 3 times bound: TAKL and SAJR were killed at 9.5 and 5 minutes beside six workers from another session and took 2.4 and 0.9 alone; all eight picks passed at 36 to 75 % of their 0.68.0 minutes.

Evidence: `data-raw/logs/pretest_372/`.

## How hosts are packed

`study_area_buckets.R` predicts each host's leg as the sum of its groups' weights over its speed. Scored out of sample, fitted on the 2026-10-17 run and tested on 2026-10-23's actual buckets (`data-raw/logs/packing_259/fit.md`), with KTSU's stall and OKAN left out:

| weight | speed | largest error in a leg's share of the mean leg | predicted makespan (measured 260) |
|---|---|---|---|
| FWA segments × 10-17 rate | equal | 28.9 points | 273 |
| 10-17 measured minutes | equal | 3.6 points | 219 |
| 10-17 minutes, normalized by the measuring host | equal | 3.4 points | 228 |
| 10-17 minutes | fitted on 10-17 legs (cloud 1.04 of dispatcher) | 6.0 points | 214 |

- **Measured minutes are the weight.** Segments put one leg 38 % short and another 5 % long; with minutes every leg is short by 11 to 17 %.
- **That shortfall is drift, not host speed.** The same groups on the same class took 13 to 16 % longer on 10-23 than on 10-17 (1.130 and 1.159 per class); packing depends on ratios, so a run-wide drift costs the estimate, not the packing. The calibrator divides each correction by the run's pooled one.
- **Equal speeds were the right first default.** A host packed on minutes it measured itself predicts its own leg whatever its speed, so only groups that move host carry evidence of speed, and 10 of 239 moved between the two runs. The learned state started equal. **Equal packing was right** in the 34-group run too: measured cloud hosts ran at or above the dispatcher's rate (against the 0.45 the generator assumed), and at equal speeds the slowest finished 52 minutes after it.
- **Normalizing measured minutes by the measuring host** moves nothing near speed 1 (3.4 against 3.6 points) and is kept so a slow worker does not hand its slowness to the next host that takes its groups.
- **Hosts against wall clock.** Modelling on 2026-10-17 was 873 host-minutes (longest group SETN 16.5), but a host takes whole components under the closure rule and the Fraser component alone is 205 minutes, so closure packing cannot finish before about 205 minutes however many hosts there are. A component can be split across hosts (below), so `--atom=group` packs single groups; on 2026-10-23's minutes the two atoms tie at four hosts (270 minutes each) and group atoms pay from five (216 against 231, `data-raw/logs/provincial_361/buckets_group{4,5}.md`). A fifth host need not be a cloud host: `--workers=` adds a persistent machine (`RUNBOOK.md` §8d, "Persistent workers"). A split run needs `study_area_run.sh --buckets-exact`.
- **The speed state is learned from each run's legs.** `study_area_buckets.R` reads `data-raw/logs/host_speeds.tsv` (behind `--host-speeds`, ahead of equal); `host_speeds_calibrate.R` turns the run's `--plan-out` and `phases.tsv` into one damped, clamped update with an append-only history. A run is calibrated only if it packs on `--minutes-schema` with `--host-names` and keeps `--plan-out`. At 0.3 damping only the 2 times upper clamp can bind. Mechanics: `RUNBOOK.md` §8d, "Learned host speeds".
- **Owed:** #326 cut persisted segments 2.1 to 2.7-fold, so both weights moved; the next provincial run re-fits them (`fit.R` on its rows). The 2026-11-02 and 2026-11-03 runs did not.

## Provincial runs

| date | run_uid | config, schema | hosts | critical path | verdict | evidence prefix |
|---|---|---|---|---|---|---|
| 2026-10-17 | `20261017_004619-3f4c713b` | `default`, `fresh_default` | dispatcher, three cloud | 8 h 48 min (including a pause of about 30 min to recover work) | both verifiers pass at 241 | `data-raw/logs/provincial_246/` |
| 2026-10-23 | `20261023_074321-24d85e8c` | `default`, `fresh_default` | dispatcher, three cloud | 12 h 21 min (4 h 10 min one stalled group) | both verifiers pass at 241 | `data-raw/logs/provincial_361/` |
| 2026-11-02 | `20261102_203300-60ab009d` | `default_minimal`, `fresh_default_minimal` | dispatcher, worker, three cloud | 228.2 min | verifiers, audit (2,191 of 2,191 pairs) pass | `data-raw/logs/minimal_run_441/` |
| 2026-11-03 | `20261103_163715-269b585a` | `default`, `fresh_default` | dispatcher, worker, three cloud | 237.2 min | `check.sh` passes in full | `data-raw/logs/default_run_454/` |

### The province-wide `default` run (2026-11-03)

241 groups at link 0.78.2 on fresh 0.52.0, tokens `cut-full-top acc-v5 grad-seg q-fwapg`, packed by group on the 0.68.0 history's minutes at the learned speeds, `--buckets-exact`, early recompute at `-j8`, each cloud host burned as its leg ended. It re-modelled every `default` group for each change since 0.68.0 at the code and primitives load `fresh_default_minimal` was built at, in the same database. The gate passed with no history flags, reading a `log` seeded from the history (`default` extends nothing, so it cannot borrow one).

- Legs: worker 109.8 min, dispatcher 121.9, cloud 159.2, 175.5 and 178.6, against a plan of about 198 each. Group minutes 734.0 summed, median 2.58; QUES 27.0 on a cloud host (9.3 in the 0.68.0 history), under the 30-minute bound.
- Consolidate: worker 42.9 min (barriers 8.9, streams 29.3), cloud hosts 11.7 to 14.0. The path went direct before and after; it was not probed mid-copy, so the run does not say whether the slow copy is the path.
- Recompute 156.2 min summed (median 0.57, SETN 5.5); 82 groups launched early; 39.7 min after the last leg, 15.6 after the last consolidate.
- Cloud hosts about 9.9 host-hours. `fresh_default` 19 GB, 5.55 M segments (the 0.68.0 build 11.39 M).
- The first run packed on learned speeds still finished on the cloud hosts: the legs ran at 0.55 (worker) to 0.90 of their projections; the damped update moved the speeds to 1.310, 1.181 and 0.910 (worker, dispatcher, cloud). The local hosts ended 57 and 69 min before the last cloud leg.
- The parent table `streams_parent` joins this schema's segments to the minimal build's; their `link_sha`s differ only by `DESCRIPTION`'s version, so the guard as worded refuses the pair.

### The province-wide `default_minimal` run (2026-11-02)

241 groups at link 0.78.1 on fresh 0.52.0, tokens `cut-min acc-v5 grad-seg q-fwapg`, packed by group at equal speeds on the `default` history's minutes. The gate's record at `24b2cbb3` (11 picks, borrowed history) cleared it.

- Legs: worker 87.4 min (49 groups), dispatcher 103.3 (48), cloud 159.8, 168.1 and 183.0, against a plan of about 202. Group minutes 690.2 summed (0.68 of the plan's), median 2.3; QUES 20.9, MORK 12.8, BULK 10.7.
- Consolidate: worker 47.6 min (the dispatcher reached it through a relay mid-copy: `barriers` at about 550 kB/s, `streams` at 870 kB/s), cloud hosts about 13. It did not reach the critical path because the worker finished first; where the worker's leg is last it would.
- Recompute 126.8 min summed (median 0.41, HOMA 5.0); 29.4 min after the last leg. `fresh_default_minimal` 19 GB, 4.99 M segments.
- At equal speeds the cloud hosts set the end (ratios 1.61, 1.36 and 0.82 for worker, dispatcher and cloud); the first calibrator update moved them to 1.18, 1.11 and 0.95.
- `verify_extra.sql`'s per-host FWA row counts differ (4,898,813 to 4,910,797) because they are `reltuples` estimates; whether hosts hold the same rows was not measured.

### The province-wide `default` run (2026-10-23)

241 groups at link 0.68.0 on fresh 0.42.0 with `--refresh-primitives`; the 2026-10-17 build was kept as the control. Modelling per cloud host 247, 260 and 257 min against about 218 planned (13 to 19 % over); the dispatcher 306 min, of which KTSU's 65.4 (1.3 on 2026-10-17) was a stall that does not reproduce. Consolidate 42 min for three hosts; recompute 110 min at `-j8` (median 2.7, 839 min summed; LFRA 22.8, FRCN 17.9, SETN 16.5). Launch to exit 12 h 21 min; cloud hosts about 17 host-hours idle after the legs finished (the motive for #369).

- **One statement ran over four hours and does not reproduce.** OKAN sat in fresh 0.42.0's near-river walk from 09:19 UTC until cancelled at 13:30 under a 30-minute role timeout; re-run on the run's own working tables the same walk takes 59 s (3 s on KTSU) with the same plan. Both ran in the first 5.5 hours after the primitives reload while another session read the control schema. No cause is identified. OKAN failed as a named group, was re-modelled under the run_uid (7.6 min), and `--recompute-only --wsgs=OKAN` finished the run (no group drains through OKAN).
- **The split test.** The Peace's 26 groups modelled on two "hosts" in the worst order, consolidated and recomputed: 387 of 442 per-group per-table digests identical to the run's own build; the other 55 are cross-host arithmetic (lengths, geometry and 62 barrier positions differ by at most 3.7e-9 m; the reference was built on an amd64 cloud host, the split on arm64) or the test's 26-group scope. The same groups rebuilt on one host digest identical in every model-time table, so "identical across hosts" holds after rounding, not byte for byte. Evidence: `data-raw/logs/provincial_361/split_verdict.md`.
- A failed attempt re-modelled under the same run_uid keeps its open `log` row; `study_area_verify.sql` notes one a later finished row supersedes and raises only on one nothing supersedes.

### The province-wide `default` run (2026-10-17)

241 groups at link `ee21eb13`, fresh `default` build into `fresh_default`: dispatcher about 225 min, cloud hosts 171, 207 and 277; consolidate 46 min; recompute 154 min at `-j4`; `fresh_default` 31 GB, 11.39 M segments. The completeness check read log text and missed 18 finished groups whose `done` marker an R warning pushed mid-line (#347), and would have burned their only copy; two groups failed on bugs fixed in `a17e9177`; one failed group would have skipped the recompute for all (#348). So the run carries more than one link SHA (239 groups `ee21eb13` and 2 `a17e9177` in `log`; all 241 `a17e9177` in `log_recompute`, UPET again at `eb93f343` after its RB mapping codes were found empty). A `bcfishpass` build of the closure of ADMS, BULK, BABL and ELKR scored 48 of 50 at the same code (BULK SK parked); the current parity result is in [`bcfishpass_parity.md`](bcfishpass_parity.md).

## Moved topics

| old heading | now |
|---|---|
| Post-consolidate recompute — the correctness guarantee | "The recompute is the correctness guarantee" |
| Pre-flight gates, Flags added, Operational facts worth knowing before a run | "What a run does", "Facts from running it that still hold"; flags in the driver's header |
| Gotchas that cost real time, Cypher operational gotchas, Operational facts from the first real multi-host run | "Facts from running it that still hold" |
| The pre-run gate (#372, 2026-10-28) | "The pre-run gate" |
| How hosts are packed (#259, 2026-10-28) | "How hosts are packed" |
| Hosts against wall clock; Equal packing was right (bullets) | "How hosts are packed" |
