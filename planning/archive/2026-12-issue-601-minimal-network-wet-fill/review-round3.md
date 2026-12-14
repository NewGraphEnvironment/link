# Code-check round 3, #601 (branch diff c53bfc39...ef3f960d)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables skipped); 25 other headings not read.
- code-check-r.md: read "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "Tests that silently do not run", "A `data-raw/` script must load the source tree, not the installed package"; 133 not read.
- code-check-shell.md: read "A `local` statement cannot read a variable it is assigning in the same statement", "A failed `cd` lets every later command run in the directory you were already in"; 75 not read.
- code-check-spatial.md: none read (nothing spatial in the diff); 101 not read.

index, diff and changed files read from file.

## The mechanism behind rounds 1 and 2

Both earlier findings were a **compression of a measurement set written from expectation
rather than from the artifact**: a committed number (`km_change.csv`) with no producer,
and a summary ("moves as on the full network") that dropped the members and conditions
that did not fit (CO rearing, SK). Code-check.md names it in "A guard's scope, escape
hatches, and remedies" ("Compression runs both ways": a sentence that gains a quantifier
or drops the condition that made it true) and "One fact derived twice".

Where it reaches in this diff, each checked against the artifacts:

| Claim | Where | Verdict |
|---|---|---|
| segments identical, 36,371 / 41,977, same `id_segment` | data README, NEWS, CLAUDE.md, research | holds (`segments.csv`) |
| accessible km identical for every species | same | holds (`km.csv`, all 13 species-group pairs) |
| 440 of 26,099 and 490 of 31,095 lines with no flow; `q-wet-fill` / `q-fwapg`; `cut-min-2 acc-v10 grad-seg` | NEWS, data README | holds (`log.csv`) |
| fill values 4 (0.25 km) + 6 (0.34 km) = 10 segments, 0.6 km, all `fill_upstream`; fwapg values none of BULK's 1,118 (436.2 km) | CLAUDE.md, data README, research | holds (`tiers.csv`) |
| filled segments hold the same habitat in both arms | data README | holds (`filled_km.csv`) |
| BT, RB, CM, PK, ST within 0.5 pp of #389 | NEWS, CLAUDE.md, data README, research | holds unrounded too (largest ST BULK rearing 0.483 pp); CO spawning is also within (0.27 pp), so naming CO rearing alone as "by more" is accurate |
| CO rearing and SK differ more; SK rearing −8.9 % against −25.5 % | same | holds |
| KO does not move | data README | holds |
| `km_change.csv` reproduces from `measure.R` step 6 | — | byte-identical when re-run from the two CSVs |
| "first shipped bundle three deep" | NEWS, CLAUDE.md, RUNBOOK, bundle README | holds (every other `extends:` is `default` or `~`) |
| a `default_minimal` child setting only the two keys would fill nothing, yet log and export `q-wet-fill` | RUNBOOK, CLAUDE.md, NEWS, research, bundle README | holds: `.lnk_discharge_fill_applied()` needs `.lnk_discharge_read()`; `default`'s rules read no discharge and its table is all `cw` (the test's `m_fill` arm over every presence group); the flow spec reads only the two keys |
| provenance entry points `lnk_config_verify()` at the bundle's own copy | RUNBOOK | holds (`.lnk_provenance_path()` falls back to `cfg$dir` for an entry with no `.dir`; test asserts it) |
| method table a byte copy of `default_mad`'s | everywhere | holds (sha256 equal) |
| the comparison with #389 is like for like except CH and GR | data README ("CH and GR are not compared as like for like") and, by omission, the other three | does not hold: finding 1 |

Tests: `test-lnk_config.R` and `test-lnk_vocabulary.R` run with `NOT_CRAN=true` against
the branch: the new block runs all 20 assertions, none skipped; `skip_if_not_installed("fresh")`
cannot skip under `load_all()`, which refuses without fresh. `wsgs` cannot be empty without
`expect_setequal()` on the 246-group method table failing first. The vocabulary block pins
both bundles' four tokens.

Bundle enumerations: every test and driver that walks bundles lists the directory
(`list.dirs`, `.lnk_config_schemas()`), so the new bundle is covered. The hard-coded lists
(`regen_provenance.R`, `build_rules.R`, `sync_bcfishpass_csvs.R`'s `BUNDLES`, the
`test-lnk_discharge.R` knob tests) name bundles that hold their own rules or bcfishpass
copies, or are pre-existing examples; none needs the new bundle. No `file:line` reference
points into `R/lnk_discharge.R`, so the roxygen line added there shifts nothing cited.

## Findings

- **[severity: fragile]** data-raw/logs/minimal_wet_598/README.md:24 (also NEWS.md:38, CLAUDE.md:23, research/minimal_network.md:726) — The comparison with #389 is framed as differing by the network only, with CH and GR set aside "as not like for like: #583 moved their values after #389's builds". That implies BT, RB, CM, PK, ST, CO and SK are like for like, and they are not: #389's builds (`data-raw/logs/default_mad_389/README.md`, link `f17f3ec0`, 2026-12-04/05) predate #553 (KO modelled again, so KO's access changes now cut the minimal network in BULK and PARS; #389's `km.csv` holds no KO row at all), the `acc-v9` → `acc-v10` presence change, and fresh 0.58.0 → 0.60.1 (#584). The plan's own Phase 1 step required these numbers to be quoted "labelled as across those changes"; the label was dropped in the compression, which is the same mechanism as rounds 1 and 2. The numbers are right; what is unsupported is the attribution of the agreement (and of CO rearing's and SK's disagreement, e.g. SK rearing −8.9 % against −25.5 %) to the network alone. Say that #389's builds also predate #553's kokanee return and fresh 0.60.1, beside the #583 caveat, wherever the 0.5 pp sentence is published.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
