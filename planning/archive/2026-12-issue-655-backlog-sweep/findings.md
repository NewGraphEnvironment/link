# Findings — Backlog sweep 2026-12-22 (#655)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Frozen set

#83
#201
#203
#224
#270
#332
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#537
#540
#577
#631
#654
#655

## The append, as drafted

Checked on a draft in the git dir with stand-in umbrella numbers (`#90048`, `#90049`); step 7 writes the real ones.

Before "How to use this file":

```markdown
**Verified:** 2026-12-22 against 24 open issues · **Produced by:** a read of the two open issues the file did
not place (#631, left open by move 44's merge as a pull request of its own, and #654) and their comments (none
carried any), and a re-read of the other open bodies; each premise against `origin/main` (c5acfc0f, link 0.114.1): no roll-up of the
published parts exists (`lnk_rollup_wsg()` and `lnk_compare_rollup()` compute one in a session), the parts carry
`mapping_code_barrier` since 0.114.0, and the three schemas and the root #630's trial was published from are
still on the host that built them, which #631's check against `lnk_rollup_wsg()` needs; link takes three fresh
functions with `getFromNamespace()` (`R/lnk_config.R`, `R/lnk_discharge.R`, `R/lnk_persist_write.R`), and fresh's
exported forms are in an open pull request, in no release (v0.61.3 is the latest, and link's pin); open work in
the other repositories on these subjects (`repo:NewGraphEnvironment/fresh is:open link`: that pull request, and
the retirement of the internals once link has moved; `repo:NewGraphEnvironment/knowledge is:open habitat km`:
nothing on a published roll-up); the outside waits re-read: crate's snapshot contract (move 15), fwapg's decision
on the default downstream walk (#366) and fresh's move giving `id_segment` its identity at assignment (#203), all
still open; every move in move 17's `waits on` is ticked, so it waits on the operator's word alone; the two issues
#540's body waits on (#480 and #531) are closed; the research check (2 files flagged: `access_columns.md` on age,
a research issue filed by this pass and left for the next to place, and the 2026-05-11 parity record on sections,
a historical file move 24 left as it is) · the pass's own issue, #655 · two umbrellas filed, for moves 48 and 49,
and one research issue

```

Moves table, after move 47's row:

```markdown
| - [ ] 48 | #90048 | 63: a roll-up table beside the tiles (1 issue) | open: start here | T | — | opus |
| - [ ] 49 | #90049 | 64: fresh's exports in place of the three internals (1 issue) | **waiting** on the first fresh release after v0.61.3 that exports the three functions | U | — | sonnet |
```

`## Order` table, after batch 62's row:

```markdown
| 63 | #90048 | a roll-up table beside the tiles: #631 | 1 | the publish to the trial prefix, on the owner's word | — | #638's plan gate made it a pull request of its own; the trial's schemas and root it is checked against are still there |
| 64 | #90049 | fresh's exports in place of the three internals: #654 | 1 | — | likely | one pin bump and three call sites; fresh keeps the internals until link has moved |
```

Before `## Singles`:

```markdown
### 63. A roll-up table beside the tiles

- [ ] Carried by move 48, #90048

**Touches:** a new `R/lnk_scenario_rollup.R`, a new `tests/testthat/test-lnk_scenario_rollup.R`, a new `man/lnk_scenario_rollup.Rd`, a new `inst/extdata/rollup_habitat_v1.yaml`, `NAMESPACE`, `R/lnk_scenario_export.R`, `R/lnk_publish.R`, `R/lnk_catalog.R`, `man/lnk_catalog.Rd`, `man/lnk_db_load.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`, `man/lnk_scenario_export.Rd`, `man/lnk_tiles_build.Rd`, `man/lnk_tiles_diff_build.Rd`, `tests/testthat/test-lnk_scenario_export.R`, `tests/testthat/test-lnk_publish.R`, `tests/testthat/test-lnk_catalog.R`, `tests/testthat/helper-export.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, a new `data-raw/logs/tiles_rollup_631/`

#631: an exported function that writes one CSV per published root, under `rollup/v1/`, from the root's parts: km
by group, config, barrier scenario, species, habitat (spawning or rearing), access, barrier token
(`mapping_code_barrier`) and waterbody, with lake connection lines in rows of their own. The owner's three answers
and the plan written at move 44's gate are in the issue's body; batch 59 was its first place, and move 44 merged
without it by the owner's decision there. It reads the parts and not the tiles, needs a database for the
Freshwater Atlas lake join, is rebuilt whole, and refuses a config whose barrier rules the root holds no copy of.
Done when: the file's sums equal `lnk_rollup_wsg()`'s unrounded `spawning_km`, `rearing_km` and
`rearing_lake_connection_km` on each of the trial's three configs, its precision stated; the manifest lists it with
its source parts' md5s, and `lnk_catalog()` lists it; an export of a config it covers drops it; PUBLISH refuses a
stale or dirty one; and it is read back from the trial prefix. The check needs the three schemas #630's trial was
built in and the root it was published from (`data-raw/logs/crossing_rule_630/README.md` names the schemas and the
published prefix, which holds the same files as that root), so none of them is dropped before this batch merges. Its
`data-raw/pretest_inputs.csv` rows void the pre-run gate's record, so it merges before move 17's gate or after its
runs; it is not a wait. Gate: the publish, on the owner's word.
Members: #631.

### 64. fresh's exports in place of the three internals

- [ ] Carried by move 49, #90049

**Touches:** `DESCRIPTION`, `R/lnk_config.R`, `R/lnk_discharge.R`, `R/lnk_persist_write.R`, `R/lnk_preflight_fresh.R`, `man/lnk_preflight_fresh.Rd`, `inst/extdata/configs/dictionary_species_modelled.csv`, `inst/extdata/configs/README.md`, `tests/testthat/test-lnk_preflight_fresh.R`, `tests/testthat/test-lnk_persist_write.R`, `tests/testthat/test-lnk_rules_build.R`, `tests/testthat/test-pretest.R`, `RUNBOOK.md`, `research/habitat_validation.md`

#654 (link takes `.frs_habitat_models()`, `.frs_near_river_specs()` and `.frs_sql_num()` from fresh with
`getFromNamespace()`; fresh is exporting each with the same arguments in the same order). The three call sites
move to the exports, the first two with their arguments named; `.lnk_fresh_required()` and
`.lnk_fresh_required_formals()` gain them; and the list of internals empties, which as written stops every run
(`names(list())` is `NULL`, and `stopifnot(is.character(required_internal))` refuses it), so the empty case
returns `character(0)` or the internals check goes. The `fresh (>=)` floor and the `Remotes:` tag move together to
the release that carries the exports. A line added or removed in `R/lnk_config.R` moves the ones
`dictionary_species_modelled.csv` cites and the bundles' `README.md` renders, which a test checks. No output moves from the exports: each returns the
internal's own value; the plan reads that release's other changes under fresh's `R/` before saying so of the pin.
The pin voids the pre-run gate's record, so this merges before move 17's gate or after its runs; it is not a wait. The three other internals the issue lists, off the run path, stay as they are. fresh retires its
internals and their contract test once this has merged. Done when: no `getFromNamespace()` call on fresh is left
in `R/`, the preflight passes with no internals listed and still fails on a fresh without the exports, and the
suite passes at the new pin.
Members: #654.

```

Tracks paragraph: `once move 12 lands,` after "#540, a few target groups drawn on the parent gradient" becomes:

```markdown
(the two issues it waited on, #480 and #531, are closed, so it is free once knowledge names the groups),
```
