# Code-check round 1: branch 601-backlog-move-37-a-minimal-network-bundle (c53bfc39...HEAD)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by heading. Read: "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree, not the installed package"; "Tests that silently do not run"; "A `skip_if_not()` skips only its own `test_that()` block"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared" (7 read; the rest, roughly 180 headings, not read: none names a tool or shape this diff uses).
- code-check-shell.md: by heading, from the index lines only for the shapes run.sh uses (`cd ... || exit 1` in a subshell, `rc=$?` after a subshell, `$(...) || n=NA`, psql `-Atc`); none of their failure shapes is present, so no section read in full (all ~110 headings not read).
- code-check-spatial.md: no heading names a tool or shape this diff uses; none read.
- code-check.md: the prose of every H3 under `## Mechanisms` read (table rows skipped), through "A guard's scope, escape hatches, and remedies"; no other heading read.

Index, diff and changed files read from file.

What was checked against the evidence: every percentage in km_change.csv recomputed from minimal_wet_598/km.csv and default_mad_389/km.csv (all agree to the printed rounding; BT, RB, CM, PK and ST differ from #389 by at most 0.483 pp, ST rearing); segment counts, log coverage (440/26,099, 490/31,095), tiers (4 and 6 filled segments, 0.25 and 0.34 km; BULK 1,118 segments, 436.23 km with no fwapg value), filled_km equality across arms, KO unchanged, wet load and commit in log.csv and wet_load.csv. Bundle checks run with load_all (no database): the method table's sha256 equals default_mad's and the provenance checksum; `lnk_config_verify()` reports no drift; tokens resolve `cut-min-2 acc-v10 grad-seg q-wet-fill` and `default_minimal` `... q-fwapg`; the test's `files` and `pipeline` comparisons hold; `.lnk_config_files()` rel names are unique over the three-deep chain; only READMEs and a roxygen comment change outside the new bundle, and neither is hashed, so no other `config_hash` moves. The four build logs hold no host address or home path.

## Findings

- **[severity: fragile]** data-raw/logs/minimal_wet_598/km_change.csv (and README.md:3, :17; research/minimal_network.md:3) — `km_change.csv` is not written by any committed script: `measure.R` writes segments, log, wet_load, tiers, km and filled_km, and nothing in `run.sh` or `measure.R` names `km_change`. The README's header says the directory is "Produced by: `run.sh`, `measure.R`", and the research file's header repeats that, so the one file every "within 0.5 percentage points of #389's change" claim (README, NEWS, research, CLAUDE.md) rests on has no producer a reader can re-run. Its values are right (recomputed above), so this is provenance, not a wrong number: add the computation to `measure.R` (it reads `km.csv` and `data-raw/logs/default_mad_389/km.csv`) or name its producer in the README's table.
  - **Rule:** none

- **[severity: fragile]** NEWS.md:7, CLAUDE.md (Status 2026-12-14, third "Facts" bullet), research/minimal_network.md:695 — the published wording overstates what km_change.csv shows. NEWS and CLAUDE.md say habitat "moves as `default_mad` moved `default` on the full network", qualified only by the five species within 0.5 pp; neither mentions that SK rearing moves −8.9 % against −25.5 %, SK spawning −25.7 % against −29.4 %, and CO rearing −21.0 % against −24.1 % (CO and SK are salmon the plan treated as comparable, unlike CH and GR), which the README states. The research line says "CO and SK by more", but CO spawning differs by 0.27 pp (−30.0 % against −29.7 %), inside the 0.5 pp band; it is CO rearing that differs by more, as the README says.
  - **Rule:** none
