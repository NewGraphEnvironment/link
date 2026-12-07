# Code-check round 3 (#584)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14), table rows skipped; no
  standalone rule applied beyond those.
- `code-check-r.md`, by heading (6 read): "`$` on a list partial-matches…", "A `function(...)`
  mock hides arguments the real callee no longer accepts", "R's `yaml` returns a mixed int/float
  sequence as a list…", "Inserting a helper between a roxygen block and its function rebinds
  `@export`", "Tests that silently do not run", "`paste()` with a zero-length argument…". The
  rest not read (no tool or shape in this diff).
- `code-check-shell.md`, `code-check-spatial.md`: no heading read in full; the diff's shell
  (`build.sh`, `run_serial.sh`, `run_streams.sh`) was checked against the index lines for
  `wait`, `local`, `pipefail`/`grep -q`, `exit` in loops and `&` lists, none of which applies.

index, diff and changed files read from file

## Mechanism

The code is clean: `.lnk_range_pred()` is text-identical to fresh v0.60.1's `.frs_range_pred()`;
every `lnk_habitat_gate()` caller goes through `.lnk_habitat_gate_overlay()`; `frs_habitat_connect()`
reads `known_upstream = NULL` as all trigger species and `character(0)` as none, exactly as the
config check returns them; the `cluster_rearing` refusal reads `parameters_fresh` with fresh's own
`isTRUE` test; the dictionary `file:line` refs and the three remaining internals' formals hold at
every fresh tag v0.55.1 to v0.60.1; fresh's near-river key is distinct per pair across species. What
remains is the mechanism behind rounds 1 and 2: a sentence is written from the run's narrative, from
what a driver printed or what a plan said would run, rather than from the artifact it names. So a
claim's precision is the printed summary's (a floored minute count), its producer is a glob or a
script header that looks as if it covers it, and its cause is the one seen in a neighbouring build.
Every numeric claim in NEWS, the CLAUDE.md status block, RUNBOOK and both research files was checked
against the CSVs and `.txt` files (all km, segment counts, table-group counts, BABL sockeye
categories, MORR steelhead totals, the derived km tables re-derived row by row from the per-build
CSVs); the three below are what that mechanism still left.

## Findings

- **[severity: fragile]** `CLAUDE.md` 2026-12-07 block, "Two `default` builds at once … ran in 4 to 5 min each one at a time", and `data-raw/logs/known_habitat_573/README.md` "The stall" ("Run one at a time, each took 4 to 5 min") — the figure is `build.sh`'s `$(( (now - t0) / 60 ))`, which floors. `wsg_run_one.R`'s own lines in `run_serial.log` give BABL 5.8, 5.9, 5.8, 5.7 min (and 6.9 for `default_before` in `stream_babl.log`), MORR 4.7 to 5.0. The same CLAUDE.md block, two bullets later, says BABL takes "5 to 7 under `default`", so the block contradicts itself. Read the "done in" lines: one at a time, MORR about 5 min, BABL about 6.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `data-raw/logs/known_habitat_573/README.md` "The stall", "MORR's `default_before` build had taken 255 min the same way" — no committed file shows that build in the near-river walk: the stall snapshot (`stall_near_river_20261207.txt`) and the `[wsg_stall]` samples (`glog_*_default_branch.log`) are both `default_branch` builds, and the sampler's lines for `default_before` went to `build.sh`'s uncommitted `mktemp` log. Nor did "two `default` builds at once" hold for all of it: `stream_babl.log` has BABL's `default_before` ending at 05:24 and `bcfp_keysabsent` (a `bcfishpass` build, which walks no near-river pair) running 05:24 to 06:35 beside MORR's 05:17 to 09:32 build. Either commit that build's samples or say only that it took 255 min with BABL's builds running beside it.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `data-raw/logs/known_habitat_573/README.md` Files ("`measure.R` (`km_*`, …)") and the Results bullets citing `km_bcfp_before_vs_after.csv` and `km_default_arms.csv`; `run_streams.sh` header ("every build of link#584 after the bcfishpass before-build") — `measure.R` writes only `km_<label>.csv` (`wsg, species, accessible_km, spawning_km, rearing_km, label`); the two derived tables carry `d_*` / `*_before` / `*_branch` columns and no `label`, and no committed script writes them. Their values do reproduce from the committed per-build CSVs (checked every row), so no number is wrong; the producer is missing. Likewise the `bcfp_trigger_contain` build into `zz584_bcfp_arm` (`build_bcfp_arm.log`) and its two `cmp_*trigger_contain*` compares ran outside both `run_streams.sh` and `run_serial.sh`, so the header's "every build" is false and no file records the command. Commit the few lines that join the per-build CSVs, and name the hand-run `bcfp_arm` build and compare commands in the README.
  - **Rule:** none
