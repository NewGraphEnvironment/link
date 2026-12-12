# Findings — Backlog move 36: Two data-raw scripts made safe to re-run (#600)

## Issue context

**If we do it:** two `data-raw/` scripts can be re-run safely: the variants builder's worker pool starts on a port nothing else holds, and the width-to-MAD script cannot overwrite #307's committed evidence. **If we never do:** about one variants start in a thousand stalls four minutes and fails where another program listens on a port the pool picks, and a re-run of the width-to-MAD script without `--out` silently rewrites a committed evidence directory.

Backlog move 36 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 36.

### Batch 47: The variants pool on a free port

**Why here:** one line in the variants builder, using the helper PUBLISH's pool already uses (`.lnk_free_port()`, `R/lnk_publish.R`).
**Touches:** `data-raw/habitat_variants_build.R`
**Decided at the gate:** nothing to decide. The script loads link with `load_all()`, so the helper is in reach, and it is outside the pre-run gate's paths, so the change voids no gate record.

| issue | title |
|---|---|
| #591 | habitat_variants_build.R --jobs: start the cluster on a port nothing else holds |

### Batch 48: `--out` required in the width-to-MAD script

**Why here:** one argument check, reviewed with batch 47 as one small `data-raw/` change.
**Touches:** `data-raw/query_width_mad_equivalent.R`
**Decided at the gate:** the issue's option 1 (refuse to run without `--out`), unless the plan finds a reason for option 2. The script is outside the pre-run gate's paths.

| issue | title |
|---|---|
| #596 | query_width_mad_equivalent.R: --out defaults to #307's committed evidence directory |

## Member bodies (neither had a comment on 2026-12-11)

### #591

parallel picks a pool's master port at random between 11000 and 11999 (`parallel:::initDefaultClusterOptions`) and does not check it. Move 35 (#585) found this behind #575: one publish's pool came up on a port a loopback-only listener held and stalled 240 s before `Cluster setup failed`, and a second pool that picked a held port failed at once. `data-raw/habitat_variants_build.R`'s `start_cluster()` calls `parallel::makeCluster(n, outfile = "")` the same way. The change: pass `port = .lnk_free_port()`.

### #596

`data-raw/query_width_mad_equivalent.R` defaults `--out` to `data-raw/logs/habitat_thresholds_307/`, the committed record of #307. Its header (since #583) says to pass `--out=` and that GR spawning at 3 m would be converted on a re-run, but nothing enforces it. Options: 1. `--out` required (recommended; the same shape as the drivers' explicit `--config`, #475). 2. Refuse when `--out` names a directory holding the script's output files, as `streams_parent_build.R` does (#444).

## Exploration (2026-12-11, `origin/main` 7887c429)

- `data-raw/habitat_variants_build.R:1108-1130` is `start_cluster()`; line 1110 is the only cluster start in the script, and the only one in a top-level `data-raw/*.R`. (`data-raw/logs/lift_rules_520/count.R` has another; it is a committed evidence script, left alone.)
- `.lnk_free_port()` is at `R/lnk_publish.R:196`, with its tests and the loopback-listener helper in `tests/testthat/test-lnk_publish.R` (about lines 175-255). `.lnk_publish_run()` already passes it to `makePSOCKcluster()`; `makeCluster(...)` hands `port` through to the same function.
- `start_cluster()` runs `clusterExport()` from the global environment and has each worker `load_all()` and connect, so a live check needs a database that answers.
- Other tests that read the builder: `test-lnk_wsg_downstream_check.R` (about line 699, the `run_base` body), `test-lnk_presence.R` (parses it), `test-driver_config.R` (runs it with no arguments).
- `data-raw/query_width_mad_equivalent.R:64` holds the default, line 69 creates the directory, and lines 149-186 write `width_mad_equivalent.csv`, `width_mad_conversion.csv` and `stamp.txt`. The header's usage line is `[--out=data-raw/logs/habitat_thresholds_307]`. No other file runs the script.
- Neither script is in `PRETEST_LINK_PATHS` (`data-raw/pretest.R:109`).

## Phase 1: the live run against a held port (2026-12-11, m4, R 4.5.2)

The local fwapg did not answer the probe (`psql` connect timed out at 10 s), so the plan's no-database path was taken: **the branch's `start_cluster()` itself was not run.**

A `python3` listener on `127.0.0.1` alone held port 59468, set as parallel's default port with `setup_timeout = 10`.

Old, `start_cluster(2L)` evaluated from `origin/main` (7887c429)'s parsed script:

```
variants: starting 2 workers
starting worker pid=20404 on localhost:59468 at 10:17:52.867
starting worker pid=20403 on localhost:59468 at 10:17:52.867
Error in socketConnection(master, port = port, blocking = TRUE, open = "a+b",  :
  cannot open the connection
... (both workers; then `Execution halted`)
result after 20 s:
 Cluster setup failed. 2 of 2 workers failed to connect.
```

New, `parallel::makeCluster(2L, outfile = "", port = .lnk_free_port())`, same port still held:

```
starting worker pid=20758 on localhost:11768 at 10:18:12.924
starting worker pid=20759 on localhost:11768 at 10:18:12.924
started 2 workers in 0.1 s; port used <-localhost:11768
stopped
```

## Phase 2: what ran without the database (2026-12-11, m4)

- The refusal test is red on the old script (both refusal cases die at `load_all()` in the empty directory, "Could not find a root 'DESCRIPTION'"; `git status` on `data-raw/logs/habitat_thresholds_307` empty) and green on the new one (7 expectations).
- `Rscript data-raw/query_width_mad_equivalent.R --out=<scratch dir>` from the repo root passes the check, `load_all()` and the setup lines, creates the directory, and stops at the connection (`timeout expired` on localhost:5432). #307's directory is unchanged.
- **The real run against `fresh_default` has not run:** the local fwapg did not answer, and both containers report `unhealthy`.

## Phase 3: the four test files (2026-12-11, m4, source tree, `R_LIBS` to fresh 0.60.1, `NOT_CRAN=true`, `R_ENVIRON_USER=/dev/null`)

| file | tests | passed | failed | errors | skipped |
|---|---|---|---|---|---|
| test-driver_config.R | 14 | 81 | 0 | 0 | 1 |
| test-lnk_publish.R | 20 | 111 | 0 | 0 | 0 |
| test-lnk_presence.R | 14 | 146 | 0 | 0 | 0 |
| test-lnk_wsg_downstream_check.R | 45 | 72 | 0 | 0 | 17 |

Every skip is a database skip (`skip_if_no_db()`: the local fwapg did not answer, both containers `unhealthy`): the one in `test-driver_config.R` is "wsg_recompute_one.R writes the reason on its prefixed failure line", the 17 in the downstream check are its `(DB)` and dam-guard tests. The real run of `query_width_mad_equivalent.R` against `fresh_default` was probed again at 17:28 UTC and the database still did not answer: not run.

## The same shape elsewhere (not changed by this move)

Found by grepping top-level `data-raw/*.R` for `opt("out", ...)`; each default directory holds tracked files (`git ls-files`):

| script | default `--out` under `data-raw/logs/` | tracked files |
|---|---|---|
| `breaks_diff.R:39` | `segmentation_326` | 190 |
| `discharge_fill_count.R:54` | `discharge_fill_305` | 11 |
| `habitat_validate.R:89` | `habitat_validate_283` | 7 |
| `query_habitat_thresholds_fiss.R:44` | `habitat_thresholds_284` | 17 |
| `query_habitat_thresholds_mad.R:97` | `habitat_thresholds_302` | 13 |
| `query_habitat_thresholds_obs.R:45` | `habitat_thresholds_284` | 17 |
| `query_mad_width_equivalent.R:54` | `wetland_door_364` | 93 |

Not read: whether each one overwrites a tracked file's name when run with defaults. `CLAUDE.md` records that a one-off `habitat_validate.R` run did rewrite #283's record.

### Drafted follow-up issue (not filed)

> **data-raw: seven scripts default `--out` into a committed evidence directory**
>
> **If we do it:** a re-run with no `--out` cannot rewrite a committed record. **If we never do:** a one-off run silently changes the evidence an earlier issue rests on (it has happened once, with `habitat_validate.R`).
>
> The width-to-MAD script now refuses to run without `--out` (#596). These still default it to a committed directory under `data-raw/logs/`: `breaks_diff.R`, `discharge_fill_count.R`, `habitat_validate.R`, `query_habitat_thresholds_fiss.R`, `query_habitat_thresholds_mad.R`, `query_habitat_thresholds_obs.R`, `query_mad_width_equivalent.R`.
>
> Option: require `--out` in each, as #596 did. Before changing one, check what calls it with no `--out`.
