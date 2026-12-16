# Findings — Backlog move 38: `default`'s known-habitat range rule (#608)

## Issue context

**If we do it:** `default` credits all of a known spawning reach that lies on its streams, by the rule the owner picks, before the provincial runs, which wait on it through move 40 (#617, #612's pass). **If we never do:** about 1 % of BABL's listed sockeye spawning stays uncredited under `default`, and other groups' known reaches likely lose a similar edge sliver.

This is move 38 of `planning/backlog.md` (#606's pass). Run `/planning-init <this issue>`: its batch is the scope, one phase, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 38, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 51: `default`'s known-habitat range rule

**Why here:** #603 (`default` matches a segment to a known spawning range by exact containment, which credits 96.64 of BABL's
97.76 km of listed sockeye spawning; `contain_round` credits 97.73 and `overlap` 97.76, measured in
`data-raw/logs/known_habitat_573/`). Move 34 left `default` at `contain` at its plan gate, and the issue carries
the measured arms. The change sets `pipeline: habitat_range_mode` in `default`'s `config.yaml` (its `provenance:`
block checksums data files only, so no checksum moves) and its README's list of departures from bcfishpass;
`config_hash` moves for the `default` family, and no output token moves. Five tests use `default` as the bundle
with no key (`test-lnk_config.R`'s two, and one each in the gate, classify and connect tests), so they take
another bundle with no key for that case and pin `default` to the chosen rule. Done when: those tests pass, every
`default`-family bundle loads, and the chosen rule's credited km are recorded in the new log directory. Gate: which rule; whether the two standalone `default_*` copies
follow it (neither has a vocabulary row, so neither builds); whether MORR's and BULK's known reaches are measured
first. fresh's open move on the overlay (its indicator matching) could change which rows the rule decides, so the
build measures on the pin in force and says so. It waits on moves 29 and 37, which edit `default`'s
`config.yaml`, `test-lnk_config.R` and `RUNBOOK.md`, and lands before move 17's provincial runs, which wait on it
through move 40 (owner, #612, 2026-12-13).

**Touches:** `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default_extrabreaks/config.yaml`, `inst/extdata/configs/default_rearbreaks/config.yaml`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_habitat_gate.R`, `tests/testthat/test-lnk_pipeline_classify.R`, `tests/testthat/test-lnk_pipeline_connect.R`, `RUNBOOK.md`, a new `data-raw/logs/known_habitat_603/`

**To decide at the gate:** which rule `default` takes (`contain`, `contain_round` or `overlap`); whether `default_extrabreaks` and `default_rearbreaks` follow it; whether MORR's and BULK's known reaches are measured before the choice.

| issue | title |
|---|---|
| #603 | default's known-habitat range rule: keep exact containment or move to contain_round or overlap |


## Member #603

**If we do it:** `default` credits all of a known spawning reach that sits on its streams, not only the segments wholly inside the reach. **If we never do:** about 1 % of BABL's listed sockeye spawning stays uncredited under `default`, and other groups' known reaches likely lose a similar edge sliver.

Since #584 (fresh v0.60.1), `pipeline: habitat_range_mode` can be `contain` (the default when absent, and what `default` uses), `contain_round` or `overlap`. The `bcfishpass` bundle sets `contain_round`; `default` was left unchanged at the plan gate. Measured on BABL sockeye under `default` (`data-raw/logs/known_habitat_573/`), as km of listed spawning credited, of 97.76 km on BABL's segments:

| rule | credited km |
|---|---|
| `contain` (now) | 96.64 |
| `contain_round` | 97.73 |
| `overlap` | 97.76 |

A further 2.7 km of the reach lies in BABR.

The spawning trigger (`known_spawning_connect`) changes nothing under `default`, because the overlay already writes known spawning before connect.

**To decide:**
- which rule `default` takes;
- whether `default_extrabreaks` and `default_rearbreaks` follow it;
- whether to measure a second group first (MORR's and BULK's known reaches) before choosing.

The change moves `config_hash` for the `default` family; no output token moves.

## BABL kokanee step: unfiled issue draft (2026-12-16)

Drafted for the owner; filed only on their word.

### BABL under `default` takes about two hours: the kokanee connected-waterbody spawning step

**If we fix it:** BABL (and any group with a large kokanee lake) models under `default` within the provincial runs' 30 min statement bound. **If we don't:** move 17's provincial run fails BABL at that bound, and every group whose kokanee step is as slow fails with it.

Measured on m4, 2026-12-16 (link#608, `data-raw/logs/known_habitat_603/`), link `98975d2b` (0.111.0) and `c468d152`, fresh v0.60.1, the local fwapg:

- BABL under `default` took 123.9 and 121.8 min (two builds, main and the branch, the `log` minutes in `stamps.csv`; MORR 4.7 and 4.6). link#584's BABL builds under `default` took 5.7 to 6.9 min, at 0.107.1, before kokanee returned to `default` (link#553).
- Under the 30 min statement bound (`PGOPTIONS='-c statement_timeout=30min'`, as `study_area_run.sh` sets), the first attempt was cancelled in `INSERT INTO pg_temp.frs_qual_spawn_ko (id_segment) WITH rearing_segs AS (...)`: fresh's `.frs_connected_waterbody()` (v0.60.1 `R/frs_habitat.R`), the `spawn_upstream` CTE testing each KO spawning segment against every KO rearing segment with `fwa_upstream()`. The stall samples kept, its last 10 min, show it the only active session in the fwapg database (`run_1.log`).
- Not measured: the step's own time, how many KO spawning and rearing segments BABL carries against SK's (SK runs the same step and BABL finished in minutes before kokanee), and which other KO groups are slow (link#553 noted KOTL at about 25 min against 5).

**To decide:** where the fix lives (the statement's shape in fresh, or what link hands it for KO), and whether to time the step across the 129 KO groups before move 17.
