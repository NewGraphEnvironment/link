# Findings — Backlog sweep 2026-12-17 (#633)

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
#616
#623
#626
#627
#630
#631
#633

## Edits to `planning/backlog.md`

Each piece below goes in as written; `#637` and `#638` are the umbrellas step 7 filed (stand-ins `#9043` and `#9044` in the parked draft).

### A `**Verified:**` block, above "How to use this file"

**Verified:** 2026-12-17 against 28 open issues · **Produced by:** a read of the three open issues the file
did not place (#631, #630, #626) and their comments (none carried any); each premise against `origin/main`
(a32f1aa4, link 0.112.2): `lnk_presence()` still matches a `groups` member to the presence table's columns with
`intersect(groups[[grp_name]], species_cols)` (`R/lnk_presence.R`), case-sensitive, while `is_present()` has
folded case since move 41 (PR #629), so #626 is open and the same fold closes it; `outlet_drop` is already a
column the barrier rules read from `pscis_assessment` (`R/lnk_barrier_rules.R`; run in
`data-raw/logs/barrier_rules_341/rules_in_place.csv`), so #630's outlet-drop rule is
rule rows in a new bundle and no rule code; the habitat export's parts carry one long `access` column and the tiles `<sp>_access`, and neither a
mapping code (`R/lnk_scenario_export.R`, `inst/extdata/tiles_habitat_v1.yaml`), so drawing a crossing rule needs
a new column in the export, whose contract is crate's (`nge/habitat/fwa/v1/segment`, as `access` was added with
#423), and #631's access classes read that column; `default_tuned` declares no barrier rules of its own and
reads `default`'s; open work in the other repositories on these subjects (`repo:NewGraphEnvironment/crate
is:open habitat segment`, `... mapping code`; `repo:NewGraphEnvironment/knowledge is:open crossing`, `...
tiles`; the same for the Wedzin Kwa webmap's repository; `repo:NewGraphEnvironment/fresh is:open
lnk_presence`): none on a crossing-rule scenario, a mapping-code column or a roll-up table; the knowledge
repository's habitat-map umbrella and the webmap's umbrella, which draws link's tiles, list neither #630 nor
#631; the outside waits re-read: crate's snapshot contract (move 15), fwapg's decision on the default
downstream walk (#366) and fresh's move giving `id_segment` its identity at assignment (#203), all still open;
the research check (2 files flagged: `upstream_input_provenance.md` on age, placed in batch 56, and the
2026-05-11 parity record on sections, a historical file move 24 left as it is) · the pass's own issue, #633 ·
two umbrellas filed, for moves 43 and 44; #635 and #636, filed after the report, are left for the next pass

### Two Moves rows, below move 40's row

| - [ ] 43 | #637 | 57: upper-case codes in `lnk_presence(groups =)` (1 issue) | open | O | — | sonnet |
| - [ ] 44 | #638 | 58, 59: a crossing-rule scenario drawn on the tiles, and a roll-up table beside them (2 issues) | open | P | — | opus |

### Three Order rows, below batch 56's row

| 57 | #637 | upper-case codes in `lnk_presence(groups =)`: #626 | 1 | — | likely | one function, its test, its roxygen and the dictionary's line references to it; the package's own runs pass lower case (the bundle path folds first), so no output moves; folding matches `is_present()`, which move 41 folded, and a refusal would go to the owner, the build then not headless |
| 58 | #638 | a crossing-rule scenario drawn on the tiles: #630 | 1 | the bundle's name; whether exactly 0.5 m is a barrier; whether our own field assessments still decide over the outlet-drop rule; the mapping code's second token as an optional column of the export's v1 contract (a crate release first, as `access` was) or a new contract; tiles contract v2 (the v1 contract forbids a column change and `R/lnk_tiles_build.R` pins its fingerprint) unless the owner reverses that rule; the trial-prefix publish on the owner's word | — | one new export column, two two-group builds and one trial publish, which batch 59's table reads |
| 59 | #638 | a roll-up table beside the tiles: #631 | 1 | CSV or Parquet; whether lake and wetland km are split out as `lnk_rollup_wsg()` does; the function's name | — | the same publish driver, manifest and read-back as batch 58, and its access classes are batch 58's column |

### Three batch sections, above `## Singles`

### 57. Upper-case codes in `lnk_presence(groups =)`

- [ ] Carried by move 43, #637

**Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `inst/extdata/configs/dictionary_presence_groups.csv`, `inst/extdata/configs/README.md`

#626 (`lnk_presence()` matches each `groups` member to the presence table's species columns with
`intersect(groups[[grp_name]], species_cols)`, case-sensitive, so a hand-built group of upper-case codes promotes
nothing and raises nothing; with `ch` present and `cm` not, `list(salmon = c("ch", "cm"))` reports `cm` present
and `list(salmon = c("CH", "CM"))` does not). Found while planning move 41, which folded case in `is_present()`
(PR #629); the bundle path (`.lnk_presence_groups()`) lower-cases first and is not affected. The issue's two
options: fold case, or refuse a member that is not lower case. A mechanism, so the plan decides it and names it;
folding matches `is_present()`. Should the plan choose to refuse, an outside caller passing upper-case groups gets
an error where it got a silent no-op, so the plan puts that choice to the owner and the build is no longer one
to run headless. The package's own runs pass lower case, so no persisted output and no token moves. Done when: a
hand-built upper-case group promotes or errors, a test pins it, and the roxygen `groups` bullet says which.
`dictionary_presence_groups.csv` cites `R/lnk_presence.R:161` and `:162` (rendered in `configs/README.md`), which
any edit above them moves, and `test-dictionaries.R` checks those references from a source checkout only, so
the batch updates both. No open move touches these files.

### 58. A crossing-rule scenario drawn on the tiles

- [ ] Carried by move 44, #638

**Touches:** a new `inst/extdata/configs/default_tuned_outlet_drop/`, `R/lnk_scenario_export.R`, `R/lnk_tiles_build.R`, `man/lnk_tiles_build.Rd`, a new `inst/extdata/tiles_habitat_v2.yaml`, `R/lnk_publish.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `tests/testthat/test-lnk_scenario_export.R`, `tests/testthat/test-lnk_tiles_build.R`, `tests/testthat/test-lnk_publish.R`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_barrier_rules.R`, `tests/testthat/helper-export.R`, `RUNBOOK.md`, `research/barrier_rules.md`, a new `data-raw/logs/crossing_rule_630/`

#630: a config that is `default_tuned` plus barrier-rule rows under which, for an assessed PSCIS crossing,
an outlet drop of 0.5 m or more makes it a barrier and less makes it passable, whatever the province's result
says; a crossing with no outlet-drop measurement keeps its status, as does every modelled crossing and dam
(the issue's decisions). `outlet_drop` is already a column the rules read from `pscis_assessment`
(`R/lnk_barrier_rules.R`), and a rule's `applies_to` scopes it to PSCIS, so the scenario is rule rows and no
rule code; `default_tuned` declares no barrier rules of its own, so the new bundle declares the whole file
(`default`'s `dam_status` row kept, and its `status_unassessed` and `field_assessment` rows, scoped to PSCIS and modelled crossings together, split so modelled crossings keep them). A crossing rule never changes `access_<sp>`: it moves
barrier-below marks, the mapping code's second token (`ASSESSED`, `MODELLED`, `DAM`, `REMEDIATED`, `NONE`) and
per-crossing totals, so the rule reaches no output token (as with #557) and should resolve to `default_tuned`'s
tokens, which the plan checks. The export's parts carry one long `access` column and the tiles `<sp>_access`, and neither a mapping code, so the
tiles need the second token per species: a column added to the export (its contract is crate's, as `access` was
added with #423) and to the tiles contract. Then BULK and MORR built under the new config beside
`default_tuned` at one commit, each in its own persist schema, tiles for both published to the trial prefix
with a manifest entry, and read back at z14 against their rows as #593 did. Asked at the plan gate: a value of exactly 0.5 m; whether
our own field assessments still decide over the outlet-drop rule; the tiles contract, v2 (the v1 contract
forbids a column change) unless the owner reverses that rule; the bundle's name (the path here is a
placeholder); whether the export column waits on a crate release; and the publish itself, on the owner's word.
`research/barrier_rules.md` measured under `bcfishpass` a related rule on ADMS and BULK (outlet drop above 0.6 m
or slope times length above 120): in place of the province's result (kept where both measurements are null) it
took BULK's PSCIS crossings from barrier to not on 779 of 1,564; #630's rule is outlet drop alone, at 0.5 m. No open move touches these files.

### 59. A roll-up table beside the tiles

- [ ] Carried by move 44, #638

**Touches:** a new `R/lnk_tiles_rollup.R`, a new `tests/testthat/test-lnk_tiles_rollup.R`, a new `man/lnk_tiles_rollup.Rd`, `NAMESPACE`, `R/lnk_publish.R`, `R/lnk_scenario_export.R`, `R/lnk_catalog.R`, `man/lnk_catalog.Rd`, `man/lnk_db_load.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`, `man/lnk_scenario_export.Rd`, `man/lnk_tiles_build.Rd`, `man/lnk_tiles_diff_build.Rd`, `tests/testthat/test-lnk_publish.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, a new `data-raw/logs/tiles_rollup_631/`

#631: an exported function (name at the plan gate; the path here is a placeholder) that writes one roll-up
table from the published parts, one row per group, config, barrier scenario, species, habitat (spawning or
rearing) and access class, with its km, written beside the tiles with a manifest entry and read back against
`lnk_rollup_wsg()` on the same schema; the `default` against `default_tuned` rows first, batch 58's once that
scenario is built. Access class is the parts' `access` and the mapping code's second token, which batch 58 adds to the
parts, so this batch follows it. The issue's gate questions: CSV or Parquet, and whether lake and wetland km are
split out as `lnk_rollup_wsg()` does. It shares batch 58's publish driver, manifest and read-back, so the move
pays for one trial publish.

## Measurements at the read (2026-12-17, `origin/main` a32f1aa4)

- Open issues: 28 at the first listing and at the re-list; unplaced in the file: #633 (this pass), #631, #630,
  #626.
- `R/lnk_presence.R:115`: `grp_in_cols <- intersect(groups[[grp_name]], species_cols)`; line 130:
  `is_present = function(sp) tolower(sp) %in% tolower(present)` (move 41's fold).
- `outlet_drop` is read live from the province's view for `pscis_assessment` rules (`.lnk_barrier_rules_apply()`;
  `tests/testthat/test-lnk_barrier_rules.R` and `data-raw/logs/barrier_rules_341/rules_in_place.csv` run
  `pscis_assessment,outlet_drop`); `R/lnk_barrier_rules.R:336`, `:342` list it among link's own field-assessment
  columns.
- `inst/extdata/tiles_habitat_v1.yaml` and `R/lnk_scenario_export.R` name no mapping-code column; the tiles
  carry `<sp>_access`.
- `inst/extdata/configs/default_tuned/` holds no `parameters_barrier_rules.csv`.
- Lanes over the draft: every pair of moves 15, 17, 25, 42, 43, 44 `FREE`; `unplaced` over the draft against
  the frozen set prints only #633.
- Research check: `upstream_input_provenance.md` FLAG age (placed in batch 56); the 2026-05-11 parity record
  FLAG sections (historical, left as it is).
- Peer searches: no open crate, knowledge, fresh or webmap-repository work on a mapping-code column, a
  crossing-rule scenario or a roll-up table. The first fan-out of these searches hit GitHub's search rate
  limit and was re-run narrowed after the reset.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| GitHub search API rate limit (30 a minute) on a 48-query fan-out | waited for the reset, re-ran 8 narrowed queries with a pause between |
