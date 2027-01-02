# Study-area run (tunnel-free, dispatcher plus cloud hosts and workers)

**Verified:** 2026-12-02 (consolidated; text that states current behaviour read against `data-raw/study_area_run.sh` and its helpers; run numbers keep their run's date) · **Issues:** link#175, link#246, link#259, link#274, link#361, link#369, link#371, link#372, link#374, link#376, link#441, link#454, link#531, link#546 · **Produced by:** `data-raw/study_area_run.sh`; logs `data-raw/logs/provincial_246/`, `data-raw/logs/provincial_361/`, `data-raw/logs/packing_259/`, `data-raw/logs/minimal_run_441/`, `data-raw/logs/default_run_454/`, `data-raw/logs/pretest_372/`, `data-raw/logs/partial_readers_274/`, `data-raw/logs/recompute_early_374/`, `data-raw/logs/study_area_531/`, `data-raw/logs/study_area_run/<TS>_*`.

How a provincial or study-area model run is driven today. Mechanics (what each script reads, what each gate refuses) are in `RUNBOOK.md` §8d; this file holds what is known from the runs. The 5-host dispatch it replaced is the historical [`provincial_run_runbook.md`](provincial_run_runbook.md). Scope and funders: [`study_area_scope_and_funders.md`](study_area_scope_and_funders.md); host buckets and components (generated): [`study_areas.md`](study_areas.md).

## One command

```bash
bash data-raw/study_area_run.sh --config=<bundle> --schema=<persist schema> \
  [--workers=<ssh target>,...] --cy-workspaces=job1,job2 \
  --focal=<dispatcher csv> [--focal=<worker csv> ...] --focal=<cloud host 1 csv> --focal=<cloud host 2 csv>
```

The driver needs bash 5.1 or later (it waits on legs with `wait -n -p`), an explicit `--config=` and, for any bundle but `bcfishpass`, an explicit `--schema=`. The number of `--focal=` lists is one dispatcher, then each worker in `--workers` order, then each cloud host in `--cy-workspaces` order; the largest goes first. `--preflight-only` runs the gates and exits with no spend. Launch a long run detached (`nohup … & disown`): one started inside a tool-managed background process was killed at 33 minutes. Leave the repository alone while it runs: an edit mid-run stamps part of it `link_dirty`. A `git worktree` on the run's own pushed branch, launched from there, keeps other work out of its way; a detached commit is refused when the run has remote hosts.

## What a run does

1. **Gates before spend.** The pre-run gate's record (`pretest_check.R`), then `preflight_local()`: local fwapg up, `fresh.streams_vw_bcfp` present, the dispatcher's persist schema complete, branch pushed and tree clean, primitive vintage within `--vintage-max-days` (default 7), and each cloud credential forced through a real API call. After prep, `preflight_hosts()` checks cross-host version parity and the cloud hosts' vintage; a failure exits 1 and the EXIT trap burns the hosts. `--preflight-note="why"` downgrades only vintage and parity; there is no global bypass.
2. **Buckets.** Each `--focal=` list becomes a bucket: with `--buckets-exact` exactly as given (an overlap between hosts is fatal), otherwise its drainage closure ordered downstream-first, both filtered to the groups the config's species presence leaves modelable (`study_area_wsgs.R`). Closure mode also adds one level of the line rule (below).
3. **Spin and prep** the cloud hosts (`cypher_prep.sh`, from `CYPHER_PREP_BRANCH`; the branch must be pushed); workers are prepped by `worker_prep.sh` from a clone the driver owns, never burned.
4. **Model** each host's bucket downstream-first with `wsg_run_one.R` (`lnk_pipeline_run(mapping_code = TRUE)`), one group at a time, soft-failing per group: a failed group is a gap the report names, never a reason to abort a host before consolidate. A group cancelled at the statement bound is built once more first, straight away (`wsg_run_bucket.sh`, #745). A group that fails keeps an open `log` row by design.
5. **Account, consolidate, release** each remote host as its own leg ends, while the others keep modelling: completeness is read from the host's database, never its log text; a host that may hold unconsolidated work is kept (listed in `<TS>_kept_hosts.tsv`, the run exits non-zero), never burned. The persist schema is backed up once before any leg writes.
6. **Recompute** every run group on the dispatcher with `wsg_recompute_one.R` (`lnk_access(merge = TRUE)` and `lnk_mapping_code`), each as soon as it and every group whose barrier rows its walk reads have landed (`--recompute-at-end` keeps the old order). Width `--recompute-jobs` (default 4, at most 16).
7. **Coverage, compare, report.** Coverage reads which groups hold rows from a build this run finished; the recompute and compare run over those and the rest are named with a non-zero exit. `--recompute-only --run-uid=<uid>` finishes a run once its missing groups are re-modelled under that uid. Every phase's start and end per host goes to `<TS>_phases.tsv`, and the summary prints the critical path.

Each remote status is read from what the remote shell prints, not ssh's exit status, which Tailscale SSH to a Mac returns as 0 whatever ran. A statement past `--statement-timeout` (default 30 minutes) is cancelled server-side through `PGOPTIONS` on both legs, and its group built once more; the report names the group and both tries, and the statement too when the group is still missing; the longest finished group of the 2026-10-23 run took 16.3 minutes (SETN), KTSU's 65.4-minute stall aside. `--stall-sample-after` starts recording what a long statement waits on.

## The recompute is the correctness guarantee

A group's access, and so its mapping code's barrier token, depends on barriers downstream of it, possibly in another group (`RUNBOOK.md` §5). A host holds only its own bucket's barriers while it models, so its access is computed against an incomplete set. Downstream-first bucketing reduces the divergence but cannot remove it: FINA read 75.5 % and PARA 68.6 % per host on 2026-05-25 and 99 % or more after re-modelling on the consolidated barriers. So the method is distribute, consolidate, recompute, compare, and bucketing is a speed knob, not a correctness one; the split test (below) confirmed it.

- **The recompute is cheap only because two things hold:** the group's segments are scoped as a real indexed, analyzed table (a view made the planner drive from the 800,000-row barriers and cost about 1,000 times more), and the persist `streams` and `barriers` carry ltree indexes.
- **What a recompute reads is the line rule, not the outlet closure.** A watershed group is not one drainage, and gradient barriers are found along the whole of every line a group touches (persisted under each until #479, since under one holder per position), so the closure misses readers in 150 of 241 groups. The rule (`recompute_deps.R`): every group touching a line whose code is an ancestor of, or equal to, one of the group's, leaving FWA's `999…` codes out; median 9 readers per group, complete by construction (a recompute of TOOD over only those digests identical to one over every group). Recomputing early ends the recompute 36.7 minutes sooner at `-j8` (2026-10-23 replay).
- **The recompute refuses a group when a line-rule group holds no barrier rows in the schema, so the driver asks that of the whole run before spend** (#527, #531: 14 of 17 recomputes on an exact list failed after the spend, each reading 5 to 25 groups outside it). Applied transitively the rule reaches 192 to 196 of 241 groups from FINA, from PARS + BULK and from #527's groups, since a group touching a main stem also holds the heads of other drainages; every grayling-only and rainbow-trout-only group under `default` reads 192 or more, most coastal groups none (`data-raw/logs/study_area_531/closure_line_rule.csv`). Closure mode therefore models one level of the rule and recomputes the added groups under a narrow check, recording an override where one refuses only on groups outside the run: NECL's closure adds BELA and passes with no written reason (#546, `data-raw/logs/closure_line_546/`).
- **A partial run also settles the groups outside it that read it** (the line rule asked the other way): a six-group North Thompson run has 65 readers (every Fraser group reads LFRA), the 34-group field scope 78, DUNC alone 1. A reader is recomputed only when its last build matches what the recompute would run now (config hash, fresh, fwapg checkout, a resolvable sha with nothing changed on the recompute's path, a downstream check that would pass); the rest are named in `<TS>_outside_readers.tsv`. Evidence: `data-raw/logs/partial_readers_274/`.
- **Cost at provincial scale.** The database saturates past about four recompute jobs, and full width is still best (per-run minutes: the table and subsections below).

## Facts from running it that still hold

- **Species-filter the bucket and soft-fail per group:** a species-less group (LEUT) once aborted a host before consolidate and the trap burned its unconsolidated data (2026-05-25).
- **A wipe is not required for a rebuild:** `lnk_persist_write` replaces per group.
- **Wide persist tables carry one column per species;** consolidate copies shared columns by name and `lnk_persist_init()` adds a missing species' columns.
- **A fresh cloud host reports ready before it accepts the `cypher` user** (about 227 s), so prep waits `--prep-ssh-wait`.
- **Verify a run against the database, never the exit code.** Filter `log` on `date_end`; `study_area_verify.sql` (with `-v run_uid=` and `-v expected_n=`) and `study_area_verify_negative.sh` are the checkers.
- **Cloud hosts cost about $0.25 an hour each** (2026-08-31, `s-8vcpu-32gb-amd`; not re-checked). Do not leave them up for hours (one incident left three up about 10).
- **Hosts are not interchangeable** (2026-08-31: 2.23 times apart per segment, [`run_record_2026_08_31_cypher_pilots.md`](run_record_2026_08_31_cypher_pilots.md)); the learned speeds below replaced that.
- **A network path can change mid-run.** The dispatcher reached the worker through a Tailscale relay mid-copy on 2026-11-02 (`via DERP`) and directly before and after: probe `tailscale ping <worker>` just before launch.
- **Another session's load on the database stalls single groups**, so a run, and the pre-run gate whose bound is a time, wants a quiet database.

## The pre-run gate

`data-raw/pretest_run.sh` models the groups at the extreme of each input the code changed since the last run drives, and `study_area_run.sh` refuses a run no passing record clears (mechanics: `RUNBOOK.md` §8d, "The pre-run gate"). What is known from building it:

- The near-river walk's cost input is the longest connector run (fresh's `conn_max`): QUES is first of 246 groups (63.3 km), TAKL second (32.3).
- No input picks KTSU (119th of 143 or lower everywhere); OKAN is first on dams.
- Another session's load kills small groups at a 3 times bound: TAKL and SAJR were killed at 9.5 and 5 minutes beside six workers and took 2.4 and 0.9 alone.

Evidence: `data-raw/logs/pretest_372/`.

## How hosts are packed

`study_area_buckets.R` predicts each host's leg as the sum of its groups' weights over its speed. Scored out of sample, fitted on the 2026-10-17 run and tested on 2026-10-23's actual buckets (`data-raw/logs/packing_259/fit.md`), with KTSU's stall and OKAN left out:

| weight | speed | largest error in a leg's share of the mean leg | predicted makespan (measured 260) |
|---|---|---|---|
| FWA segments × 10-17 rate | equal | 28.9 points | 273 |
| 10-17 measured minutes | equal | 3.6 points | 219 |
| 10-17 minutes, normalized by the measuring host | equal | 3.4 points | 228 |
| 10-17 minutes | fitted on 10-17 legs (cloud 1.04 of dispatcher) | 6.0 points | 214 |

- **Measured minutes are the weight.** Every leg ran 11 to 17 % over the estimate, which is drift, not host speed: the same groups took 13 to 16 % longer on 10-23 than on 10-17. The calibrator divides each correction by the run's pooled one.
- **Equal speeds were the right first default.** A host packed on minutes it measured itself predicts its own leg whatever its speed, so only groups that move host carry evidence of speed, and 10 of 239 moved between the two runs. The learned state started equal. **Equal packing was right** in the 34-group run too: the cloud hosts ran at or above the dispatcher's rate.
- **Normalizing minutes by the measuring host** moves nothing near speed 1 and keeps a slow worker from handing its slowness on.
- **Hosts against wall clock.** Modelling on 2026-10-17 was 873 host-minutes (longest group SETN 16.5), but a host takes whole components under the closure rule and the Fraser component alone is 205 minutes, so closure packing cannot finish before about 205 minutes however many hosts there are. A component can be split across hosts (below), so `--atom=group` packs single groups; on 2026-10-23's minutes the two atoms tie at four hosts (270 minutes each) and group atoms pay from five (216 against 231, `data-raw/logs/provincial_361/buckets_group{4,5}.md`). A fifth host can be a persistent worker (`RUNBOOK.md` §8d); a split run needs `--buckets-exact`.
- **The speed state is learned from each run's legs.** `study_area_buckets.R` reads `data-raw/logs/host_speeds.tsv` (behind `--host-speeds`, ahead of equal); `host_speeds_calibrate.R` turns the run's `--plan-out` and `phases.tsv` into one damped, clamped update with an append-only history. A run is calibrated only if it packs on `--minutes-schema` with `--host-names` and keeps `--plan-out`. Mechanics: `RUNBOOK.md` §8d, "Learned host speeds".
- **Owed:** #326 cut persisted segments 2.1 to 2.7-fold; neither the 2026-11-02 nor the 2026-11-03 run re-fitted them; the next provincial run does (`fit.R`).

## Provincial runs

| date | run_uid | config, schema | hosts | critical path | verdict | evidence prefix |
|---|---|---|---|---|---|---|
| 2026-10-17 | `20261017_004619-3f4c713b` | `default`, `fresh_default` | dispatcher, three cloud | 8 h 48 min (including a pause of about 30 min to recover work) | both verifiers pass at 241 | `data-raw/logs/provincial_246/` |
| 2026-10-23 | `20261023_074321-24d85e8c` | `default`, `fresh_default` | dispatcher, three cloud | 12 h 21 min (4 h 10 min one stalled group) | both verifiers pass at 241 | `data-raw/logs/provincial_361/` |
| 2026-11-02 | `20261102_203300-60ab009d` | `default_minimal`, `fresh_default_minimal` | dispatcher, worker, three cloud | 228.2 min | verifiers, audit (2,191 of 2,191 pairs) pass | `data-raw/logs/minimal_run_441/` |
| 2026-11-03 | `20261103_163715-269b585a` | `default`, `fresh_default` | dispatcher, worker, three cloud | 237.2 min | `check.sh` passes in full | `data-raw/logs/default_run_454/` |

### The province-wide `default` run (2026-11-03)

241 groups at link 0.78.2 on fresh 0.52.0, tokens `cut-full-top acc-v5 grad-seg q-fwapg`, packed by group on the 0.68.0 history's minutes at the learned speeds, `--buckets-exact`, early recompute at `-j8`, each cloud host burned as its leg ended.

- Legs: worker 109.8 min, dispatcher 121.9, cloud 159.2, 175.5 and 178.6, against a plan of about 198 each; the legs ran at 0.55 (worker) to 0.90 of their projections and the damped update moved the speeds to 1.310, 1.181 and 0.910 (worker, dispatcher, cloud). QUES took 27.0 min on a cloud host, under the 30-minute bound.
- Consolidate: worker 42.9 min, cloud hosts 11.7 to 14.0. Recompute 156.2 min summed, 39.7 min after the last leg. `fresh_default` 19 GB, 5.55 M segments (the 0.68.0 build 11.39 M).
- The parent table `streams_parent` joins this schema's segments to `fresh_default_minimal`'s (built at 0.78.1 in the same database); their `link_sha`s differ only by `DESCRIPTION`'s version, so the guard, which looks for a modelling-path change and not for equal commits, passes the pair.

### The province-wide `default_minimal` run (2026-11-02)

241 groups at link 0.78.1 on fresh 0.52.0, tokens `cut-min acc-v5 grad-seg q-fwapg`, packed by group at equal speeds on the `default` history's minutes; the gate's record (11 picks, borrowed history) cleared it.

- Legs: worker 87.4 min, dispatcher 103.3, cloud 159.8, 168.1 and 183.0; at equal speeds the cloud hosts set the end, and the first calibrator update moved the speeds to 1.18, 1.11 and 0.95.
- Consolidate: worker 47.6 min (the dispatcher reached it through a relay mid-copy), cloud hosts about 13. Recompute 126.8 min summed, 29.4 min after the last leg. `fresh_default_minimal` 19 GB, 4.99 M segments.

### The province-wide `default` run (2026-10-23)

241 groups at link 0.68.0 on fresh 0.42.0 with `--refresh-primitives`; the 2026-10-17 build was kept as the control. Cloud legs 247, 260 and 257 min against about 218 planned; consolidate 42 min; recompute 110 min at `-j8` (839 min summed; LFRA 22.8, SETN 16.5).

- **One statement ran over four hours and does not reproduce.** OKAN sat in fresh 0.42.0's near-river walk from 09:19 UTC until cancelled at 13:30 under a 30-minute role timeout, and KTSU took 65.4 min where it takes 1.3; re-run on the run's own working tables the same walk takes 59 s and 3 s with the same plan. Both ran in the first 5.5 hours after the primitives reload while another session read the control schema. No cause is identified. OKAN was re-modelled under the run_uid (7.6 min) and `--recompute-only --wsgs=OKAN` finished the run (no group drains through OKAN); `study_area_verify.sql` notes an open `log` row a later finished row supersedes and raises only on one nothing supersedes.
- **The split test.** The Peace's 26 groups modelled on two "hosts" in the worst order, consolidated and recomputed: 387 of 442 per-group per-table digests identical to the run's own build; the other 55 are cross-host arithmetic (at most 3.7e-9 m; the reference was built on amd64, the split on arm64) or the test's 26-group scope. The same groups rebuilt on one host digest identical in every model-time table, so "identical across hosts" holds after rounding, not byte for byte (`data-raw/logs/provincial_361/split_verdict.md`).

### The province-wide `default` run (2026-10-17)

241 groups at link `ee21eb13` into `fresh_default`: recompute 154 min at `-j4` (median 2.0 min per group, 597 summed), `fresh_default` 31 GB, 11.39 M segments. The run carries three link SHAs (`ee21eb13`; two groups failed on bugs fixed in `a17e9177` and were re-run under the same run_uid; UPET again at `eb93f343` after its RB mapping codes read empty). A `bcfishpass` build of the closure of ADMS, BULK, BABL and ELKR scored 48 of 50 at the same code (BULK SK parked); the current parity result is in [`bcfishpass_parity.md`](bcfishpass_parity.md).

Four later `default` builds of all 241 groups ran on a schedule on cloud hosts (2026-11-14, 2026-12-09, 2026-12-25 and 2026-12-30, link 0.82.0 to 0.127.0) and are known here only by their published records: their recompute minutes are in [`recompute_cost.md`](recompute_cost.md), "What the province costs".

Once a newer run lands, an older run's subsection keeps only what its table row and evidence prefix do not hold.

## Moved topics

| old heading | now |
|---|---|
| Post-consolidate recompute — the correctness guarantee | "The recompute is the correctness guarantee" |
| Pre-flight gates, Flags added, Operational facts worth knowing before a run | "What a run does", "Facts from running it that still hold"; flags in the driver's header |
| Gotchas that cost real time, Cypher operational gotchas, Operational facts from the first real multi-host run | "Facts from running it that still hold" |
| The pre-run gate (#372, 2026-10-28) | "The pre-run gate" |
| How hosts are packed (#259, 2026-10-28) | "How hosts are packed" |
| Hosts against wall clock; Equal packing was right (bullets) | "How hosts are packed" |
