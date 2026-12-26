# Code-check round 3 (#540), at `5004c92a`

## Checklist read

- `code-check.md`: the 14 sections under "Mechanisms"; the other headings by index only, apart from "Documentation Staleness" and a few beside it.
- `code-check-shell.md`: the 21 sections that touch `run.sh` (quoting, heredocs, `wait`, `trap`, `local`, `cd`, apostrophes, `a && b || c`, `pgrep -f`, psql); the rest by index only.
- `code-check-r.md`: the sections on `load_all()` in `data-raw/`, `$` partial matching, driver values, `match()` and NA, `paste()` on zero length, `identical()` on readers, `tryCatch(warning)`, mixed YAML sequences and `on.exit()`; the rest by index only.
- `code-check-spatial.md`: the four FWA sections; the rest by index only.
- `code-check-python.md`: in full; nothing in the diff is Python.
- The changed scripts, bundle files and `proof.R` were read in full; the four long test files were read through their diff, and their non-database tests run (below).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** `data-raw/logs/tuned_parent_540/run.sh:37` — `drive()` starts the driver with a bare `bash`, so it runs under whichever bash is first on `PATH`, not the one running `run.sh`. In this agent shell that is `/bin/bash` 3.2, and the driver refuses anything below 5.1. Reproduced with a stub driver holding the real version guard: `bash run.sh minimal` and `/opt/homebrew/bin/bash run.sh minimal` both end `FATAL: bash 3.2.57 is too old`, exit 1; with bash 5 first on `PATH` it passes. So `init` succeeds, then `minimal`, `tuned` and `parent` each stop at once unless the caller fixes `PATH`. It is loud and writes nothing. Fix: `"$BASH" data-raw/study_area_run.sh …` and start `run.sh` with bash 5, or name the `PATH` in the usage line. (inside a previous fix: no)
  - **Rule:** code-check-shell.md "Diagnose env/PATH problems in the shell that actually runs, not the ambient one"
- **[severity: fragile]** `inst/extdata/configs/default_tuned_parent/README.md:10` — it tells the reader to get the tokens with `lnk_vocabulary_resolve("default_tuned_parent")`. The function takes a config object and stops on a name: `inherits(cfg, "lnk_config") is not TRUE`. Fix: `lnk_vocabulary_resolve(lnk_config("default_tuned_parent"))`, which returns `cut-full-top-5 acc-v11 grad-parent-2 q-wet-fill`. Worth doing before the freeze, because the file is under `inst/`. (inside a previous fix: no)
  - **Rule:** none

No defect found inside a previous round's fix.

## The mechanism, and everywhere it reaches

A statement or query restates what other code does, from part of it. Every restatement in the diff, against its source:

| Restatement | Source checked | Verdict |
|---|---|---|
| `run.sh` `SEED`, 27 groups | line rule run live for the four, less the four | equal: none missing, none extra; no dam or unheld group left out |
| `run.sh` `FOUR`, and "the groups one level names" | same query | holds |
| `run.sh` schema names | each bundle's `pipeline: schema` | equal |
| `run.sh` driver flags and label | `study_area_run.sh` argument parsing | all exist |
| `run.sh` driver's interpreter | the driver's bash guard | **finding 1** |
| `run.sh` "working tables alone hold mad_m3s" | persisted `streams` columns | holds |
| `run.sh` keep check (`id_segment`, line, start) | persist copies those columns unchanged | holds |
| `run.sh` "cuts and slopes depend on no other group" | prepare and break read no other group's persisted rows (round 1) | holds |
| `proof.R` tokens | resolved from the bundles at run time | not restated |
| `proof.R` species | `cfg$species` | not restated |
| `proof.R` habitat flags | persisted habitat columns | equal |
| `proof.R` 10 km reach | largest bridge and connected distance in the bundle, 10,000 m | equal |
| `proof.R` notes strings: `guard(override)`, the gradient note | `lnk_wsg_downstream_check.R`, `lnk_gradient_parent.R` | equal |
| `proof.R` near-river population | fresh's compiled predicate | next table |
| `proof.R` header, "an upper bound" | the MORR comparison below | holds |
| `barriers_seed.R` exempt keys, "no barrier row reads gradient" | the comparison list; round 1's trace | holds |
| `streams_parent.R` cut pattern, one cut token per schema | live rows of `vocabulary.csv` | holds |
| RUNBOOK token row and spec text | `vocabulary.csv` `grad-parent-2` | equal |
| RUNBOOK "every bundle but two" | bundles carrying `gradient:` | holds |
| RUNBOOK "a few groups" bullet | driver and gradient guard | holds |
| RUNBOOK and README "same as `default_tuned` but the gradient" | pipeline keys compared: `schema` and `gradient` only | holds |
| `config.yaml` guard, hash and notes statements | `lnk_gradient_parent.R`, config hash | hold |
| bundle README's token call | `lnk_vocabulary_resolve()` | **finding 2** |

Near-river population, term by term against the SQL fresh compiles:

| Term | fresh | `proof.R` | Verdict |
|---|---|---|---|
| edge types, `in_waterbody` | per rule | per rule | same for all four pairs |
| polygon rules | no gradient, size or pair term | left out; stops if one adds edge types | such lines show as already habitat; no effect on the bound |
| gradient maximum | `<=` | `<=` | same |
| gradient minimum | `>= 0` | not tested | no effect: 0 km of negative parent gradient in the four groups, on `fresh_default`'s parents |
| size minimum, no value | outside the range; a pair can admit it | counted as failing | same |
| size maximum | `<=` maximum | not tested | no effect: such a segment passes the minimum, so it is not in the population |
| whose `mad_m3s` | the segment's own | the kept minimal segment's | cannot differ: the join is per FWA line, and no parent of 198,607 segments lies on another line; 0 of 28,881 differ on MORR with wet's filled discharge |
| pair threshold and distance | bundle CSV | bundle CSV | same |
| access | open (1 or 2) | `>= 1` | same |
| side channels | those with no local code are in neither network | same | same |

MORR, km let in by the parent's distance (fresh's predicate, then `proof.R`'s population): BT 12.680 and 12.680; CH 29.278 and 29.437; CO 8.586 and 8.746; ST 40.071 and 40.550. Never below fresh's, at most 2 % above. This used `fresh_default`'s two networks, since the tuned ones are not built.

## Checks run

- `proof.R`, copied and pointed at the four existing `default_parent` builds: segments, gradient, access and habitat pass on COTR and MORK with nothing unexplained. On COTR, with BT and CH only, it runs to `verdict.csv`, and the build checks fail as they should on the wrong bundles.
- Not shown: the CO and ST walks through `proof.R` itself. The CO walk passed this review's own 60 s limit under load; `proof.R` sets none. All four walks completed on MORR in 18 to 32 s each in a separate script.
- Tests for config, gradient parent, vocabulary and parent build: 99 tests, 0 failed, 0 skipped. The dam test's match by CABD id holds against the live database.
- Private text in the added lines: searched for home paths, addresses, emails, credentials, host labels and private repository links. Found only the local database's default login, as other scripts here carry it, and a host label in the ledger's host column, as its earlier rows have.
- Nothing left behind: worktree removed, only temporary tables made, no schema created.
