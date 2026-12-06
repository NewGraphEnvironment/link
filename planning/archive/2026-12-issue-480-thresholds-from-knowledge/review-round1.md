# Code review, round 1 (link#480, code half)

Reviewed: `diff_code` (R/, tests/, data-raw/*.R, data-raw/*.sh, data-raw/logs/**/*.R|*.sql) at
`79a17c8b` against `b424bbdf`, with full files read from the review worktree.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: read 10 headings, did not read 126: "`on.exit()` at a script's top level
  never fires"; "`download.file(quiet = TRUE)` never tells you the HTTP status — read it from
  `curl`"; "A URL handed to a reader goes through R's 60 s connection timeout"; "A `data-raw/`
  script must load the source tree, not the installed package"; "Postgres row order is never
  fixed unless the query fixes it, ..."; "`$` on a list partial-matches, ..."; "`expect_gt()` and
  friends take no `info` argument"; "Tests that silently do not run"; "`identical()` on two reader
  results tests the reader, not the file"; "Read-back shape must match write-back shape".
- `code-check-shell.md`: read 2 headings, did not read 75: "Quoting"; "Paths".
- `code-check-spatial.md`: read 3 headings, did not read 98: "A relation between FWA watershed
  codes is not a place"; "FWA `upstream_route_measure` misses the next segment's start";
  "`summarise()` on a grouped `sf` returns an `sf`, ...".
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped).

Index, diff and changed files read from file.

## What the `cut` and `acc` tokens cover, against what a group's barrier rows depend on

`data-raw/barriers_seed.R` takes "the two bundles resolve to one `cut` and one `acc` token" as
standing for "their persisted `barriers` and `barrier_overrides` rows are the same". Specs from
`R/lnk_vocabulary.R` (`.lnk_vocabulary_spec_cut()`, `.lnk_vocabulary_spec_acc()`); row builders
from `R/lnk_barriers_unify.R`, `R/lnk_pipeline_prepare.R` (dams, overrides), `R/lnk_access.R`
(the walk reads `barriers_anthropogenic_unified`, `_pscis_`, `_dams_` over persisted rows).

| Input to persisted barrier / override rows | Covered by |
|---|---|
| break sources and order (subsurface-flow rows exist only when `subsurfaceflow` is a source) | cut |
| gradient classes (gradient rows) | cut |
| whether the definite-barrier, control and habitat-classification files are declared | cut |
| record rule (which records cut / lift: pooling, species groups, regions, date rule) | cut (digest) and acc |
| modelled species, `access_gradient_max` (`blocks_species`), observation lift parameters, extra lift rules | acc |
| presence table and presence groups (which groups model, so which group holds a gradient position) | acc |
| `observation_upstream`, `observation_record_date` | acc |
| barrier rules whose outcome is not `barrier` | acc (none exist: every row today is `barrier`) |
| **barrier rules with outcome `barrier`** (`parameters_barrier_rules.csv`, every row): which PSCIS / modelled / CABD crossings become `barriers` rows | **neither** (`.lnk_vocabulary_spec_acc()` drops them explicitly) |
| **field assessment rows** (`overrides/crossing_assessments_link.csv`, the `field_assessment` rule source) | **neither** |
| **`pipeline: cabd_additions_barriers`** (the US placeholder dams become barrier rows) and the run's `dams` argument | **neither** |
| **crossing and dam correction files** (modelled crossing fixes, PSCIS status overrides, PSCIS xref, CABD exclusions / blue-line xref / passability updates) | **neither** |
| **rows** of user-definite barriers, the control table (prunes lifts) and the habitat classification (habitat lifts) | **neither** (only the files' presence is in cut) |
| **observation exclusions** (`observation_exclusions*.csv`) and **link's own records** (`observations_link.csv`): which records lift | **neither** |
| data vintage: FWA, bcfishobs observations, PSCIS, modelled crossings, CABD, fresh's falls list | neither (by the vocabulary's design; `lnk_downstream_load()` reports input identities, see finding 3) |
| code: link and fresh versions (gradient detection, unify SQL, lift SQL) | neither (a code change that moves rows needs a hand-made token) |

For the pairs the move ran (`default` into `default_tuned` and `default_mad`) every uncovered
bundle input is inherited unchanged: `default_tuned` overrides only its thresholds, method table,
dimensions, rules and discharge keys, `default_mad` only its method table and discharge keys. So
the seeded rows were right this time; the guard did not establish it (finding 1).

## Findings

- **[severity: fragile]** `data-raw/barriers_seed.R:84-96` (and the header claim at lines 11-13)
  — The only check that the two bundles' barrier rows agree is the `cut` / `acc` token pair, and
  per the table above neither token covers the barrier rule set (every row of
  `parameters_barrier_rules.csv` has outcome `barrier`, which the acc spec drops on purpose: "a
  `barrier` row moves barrier-below marks and per-crossing totals, never access"), field
  assessment rows, `pipeline: cabd_additions_barriers`, the crossing/dam correction files, the
  rows of the definite / control / habitat-classification files, the observation exclusions and
  link's own records. Any of these differing between `--from` and `--to` bundles passes the guard
  and seeds the target with the source bundle's anthropogenic barrier rows and lifts; the target's
  walk then reads them for `has_barriers_anthropogenic_dnstr`, `_pscis_`, `dam_dnstr_ind` and the
  DAM / ASSESSED / MODELLED mapping-code tokens (and, through lifts, access). The same holds on
  the source side: the check of each source build (lines 104-124) compares tokens and
  `config_name`, never `config_hash`, so a build made before a config change that moved no token
  (link#552/#557 changed `default`'s crossing rule source with "No output token moves"; link#572
  added a fish record that moves `config_hash` only) is accepted as current. The build driver
  already has the stronger check: `bundle_cfg()` in `data-raw/habitat_variants_build.R` refuses a
  bundle whose loaded override files differ from the base's (thresholds and method aside); the
  seed script needs the same comparison of `lnk_load_overrides(cfg_from)` against
  `lnk_load_overrides(cfg_to)` (plus `cabd_additions_barriers`), and the source builds'
  `config_hash` against `cfg_from`'s.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** `data-raw/barriers_seed.R:127-139` — The export is skipped whenever an
  existing `<root>/manifest.json` lists `group_parts` for every `--groups` member under the
  config name `from$config`. Nothing checks that those parts came from `from$schema` (the
  manifest's `configs[].schema_persist`) or from the builds the guard just validated (the
  manifest's `runs[].run_id` against the source log's newest finished row, which the query at
  line 106 does not even select). The guard reads `<from$schema>.log`; the rows loaded come from
  the manifest. A root reused after the source groups are re-modelled (the header says the root is
  "written once, reused"), or a root holding an export of another schema under the same config
  name (`default` from `fresh_default` against `--from=default:zz480_default`), loads the older
  build's barrier rows into the target with every check passing, and
  `<to$schema>.log_downstream_load` then records the stale run ids as if chosen.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/barriers_seed.R:147-148` — `ff <- f[keep, , drop = FALSE]`
  drops every custom attribute (`[.data.frame` keeps only names, row.names and class), and the
  script restores `manifest` and `built` but not `inputs`. `lnk_downstream_load()` passes
  `attr(files, "inputs")` (now NULL) to `.lnk_downstream_inputs_compare()`, which then reports
  every seeded group as "not compared ... no input record in the manifest" instead of comparing
  CABD / PSCIS content md5 and the observation / crossing version ids with this database's. That
  report is the only check on data vintage between the source build and the target run (the
  tokens carry none), and it now always reads as missing provenance, with a wrong reason. Copy
  `inputs` too (`attributes(f)[c("manifest", "built", "inputs")]`).
  - **Rule:** none (the attribute behaviour is described inside code-check-r.md "`identical()` on
    two reader results tests the reader, not the file", but this is not a comparison)

## Considered, not findings

- `barriers_seed.R:102` registers `on.exit(DBI::dbDisconnect(conn))` at script top level, which
  never fires (code-check-r.md "`on.exit()` at a script's top level never fires"); the process
  exit closes the connection and no temp object is left, so nothing is lost.
- `.lnk_discharge_coverage()` binds parameters inside `CREATE TEMP TABLE ... AS`; the committed
  `data-raw/logs/default_mad_389/control_coverage.csv` shows real counts, so it works.
- `.lnk_discharge_join()`'s temp table is restricted to the FWA lines of `aoi`; the committed
  before/after comparison (0 of 32,472 rows differ on BULK) covers the equivalence.
- Bundle variants in `habitat_variants_score.R` label base-only / variant-only segments
  `cw_only` / `mad_only` and attach a model reading, though `default_tuned` also differs from the
  base in gradient maxima and near-river pairs; that is an interpretation question for the prose
  half, not a code failure.

index, diff and changed files read from file
