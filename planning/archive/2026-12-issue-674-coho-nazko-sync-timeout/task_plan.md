# Task: Backlog move 51: Coho in the Nazko, and a timeout on the weekly CSV sync (#674)

**If we do it:** `default` models coho in the Nazko (NAZR) by the rule the owner decided for the upper Fraser, in time for the province-wide builds, and a stuck run of the weekly override-CSV sync ends in 20 minutes. **If we never do:** coho stays off the map in the Nazko, or the province-wide builds are made without it and owed again, and a stuck sync holds a runner for six hours.

Batch 67 is #669, batch 68 is #668 (`planning/backlog.md`, move 51). One phase per batch, one PR, `Bump: minor` (a token release); no version or NEWS change on the branch.

## Decided at the gate

- **The rule and the cell** (the owner, 2026-12-24): upper Fraser coho come into a group on surveys in two or more years, or on one survey confirmed by a photo, a genetic or an eDNA sample; a group already in stays. NAZR comes in, on weak records the owner accepted. It is the only cell that moves.
- **DFO's counts do not go into `observations_link.csv`** (the backlog, batch 67): the overlay row is enough to model coho, and a record row would feed breaks and lifts and needs a stream and a measure the counts do not give.
- **Mechanism** (the planning session, 2026-12-25): the overlay row, checksum, tracker row, vocabulary rows, test pins and READMEs land in one commit, because a config whose spec matches no token is refused. The presence check then runs from that clean tree. A tracker row it adds for any other cell is committed as it writes it (`pending`) and named in the PR, not decided. R runs with fresh at link's `DESCRIPTION` pin on its library path; nothing is installed over a shared library for this. No NAZR model build: neither issue asks for one, and the next provincial run builds it.
- **The knowledge repository's rule is cited** as `research/coho_upper_fraser.md` at commit `989af3297a14fe976bbaf696cb712fae8c64c6b0`, its default branch (merged 2026-12-25).

## Phase 1: Coho in the Nazko (batch 67, #669)

The Plan review (`review-plan.md`) changed this phase: how R is run, the tracker row's exact form, a commit step, what the check run is expected to print, and the research statements and `config_hash` to check.

- [x] Before building: the backlog's members re-check for batch 67, as /planning-init step 4 gives it
- [x] R has fresh at link's `DESCRIPTION` pin (0.62.0 or later allowed by it) and the local fwapg is up with `fresh_default` (the check reads its barriers). Every R command starts with `pkgload::load_all(".")`: never `library(link)` or `link::`, because the installed link is far older. Before any edit, save (scratch, not committed) for the seven `default`-family bundles and `bcfishpass` the loaded presence table and the vocabulary tokens, and `.lnk_config_hash(lnk_config(b))` for those and `default_extrabreaks` and `default_rearbreaks`
- [x] Add `NAZR,co,t` to `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, immediately before the `NAZR,ko` row, with a reason naming the owner's decision, the rule, the records (DFO: present in 1999 beside a spawner count of 0, low reliability; 6 spawners in 2001), the cited file and commit, and issue `#669`
- [x] Write the overlay's `checksum` and `synced` by hand in `default/config.yaml` (`shasum -a 256`; `shape_checksum` unchanged). Do not run `regen_provenance.R`
- [x] Add the tracker row to `inst/extdata/configs/default/wsg_species_presence_review.csv`, immediately before the `"NAZR","KO"` row, all nine fields double-quoted with embedded quotes doubled (the run rewrites the file with `write.csv`, which leaves it byte for byte only in that form):
  - `NAZR`, `CO`, `present_unsupported`
  - rule, exactly: `at least 1 record dated 1950 or later; releases and excluded records out; pooled per species_pooling.csv`
  - story: `Decided (2026-12-24, #669, the knowledge repository's upper Fraser coho rule, research/coho_upper_fraser.md): <the rule and the two DFO years>. Marked present with no record of CO in the group.`
  - `add`, `almac2022`, `2026-12-24`, `#669`
- [x] `inst/extdata/vocabulary.csv`: a new `acc-v11` row (`introduced` `next`; definition: as `acc-v10` but `default`'s presence table marks coho present in NAZR) and `acc-v10` `retired` `next`. The spec is read after the overlay and checksum edits, since resolving refuses until the row exists: `cfg <- lnk_config("default"); .lnk_vocabulary_specs(cfg, lnk_load_overrides(cfg))[["acc"]]`. Check no open branch or PR has minted `acc-v11` (none at plan time)
- [x] Tests: `test-lnk_vocabulary.R` (the six `acc-v10` lines to `acc-v11`, and a new line for `default_parent`), `test-lnk_log.R` (the `acc` value), `test-lnk_csv_sync.R` (re-pin the presence digest, its comment naming the one cell). Before re-pinning, show the old and new loaded tables of `default` and `default_tuned` differ in NAZR `co` alone
- [x] `default_mad`, `default_minimal_mad` and `default_tuned_xing` READMEs: `acc-v10` to `acc-v11`. Leave the `acc-v5` in `default_parent`'s README and in `research/output_vocabulary.md`, which predate this move
- [x] Prove it: all seven `default`-family bundles resolve at `acc-v11` with `cut`, `grad` and `flow` unchanged; `config_hash` moves for those seven and for none of `bcfishpass`, `default_extrabreaks`, `default_rearbreaks`; `bcfishpass`'s tokens and presence table are unchanged; `lnk_pipeline_species()` for NAZR gains CO and nothing else; with the overlay row taken out in a scratch copy the new pins fail
- [x] `devtools::test()` passes and lint shows nothing new in the files touched
- [x] Commit the edits above together, as named files (`/code-check` runs once over the whole branch before the pull request, its fixes as follow-up commits): a commit holding only part of them is a config that resolves to no token, and the check run needs a clean tree. Do not amend or rebase that commit afterwards, because the run's `stamp.txt` records its sha
- [x] From that committed tree: `data-raw/wsg_species_presence_check.R --seed-tracker --out=data-raw/logs/presence_check_669 --evidence=data-raw/logs/presence_check_402/evidence` (without `--out` it overwrites the dated record). Expected, as tried in memory on 2026-12-25:
  - `stamp.txt` reads `tracker: 0 added, 0 pending refreshed, 261 no longer flagged`; the long console list is normal: it names the decided rows no longer flagged (248 `add`, 12 `remove`, and `MESI` `SK`, `keep`, its record since excluded)
  - `git diff --exit-code` on the whole tracker passes
  - `disagreements.csv` flags 96 cells (84 `absent_recorded`, 12 `present_unsupported`): the set in `presence_check_516/after/` plus NAZR `co`
  - report only differences from these; a `pending` row added from newer records is kept and named in the PR, not decided. Commit the outputs with a short `README.md`
- [x] `research/species_presence.md`, within 3,000 words (2,840 by the research check now):
  - the status line: 249 cells added, 96 cells flagged (95 `keep`, NAZR `co` `add`), `#669` among its issues, `presence_check_669/` among its dated measurements, `Verified` date
  - the overlay at 263 rows, 121 cells added by the reviews; the tracker's row count as the run leaves it (357 expected)
  - no longer that every flagged cell is `keep`
  - under `## The rule`: the upper Fraser coho exception with the cited file at its commit, and that the check does not read DFO's counts, which is why NAZR `co` flags
- [x] `research/habitat_thresholds.md`: the `acc` token swapped in place (it holds 2,997 words, so add none)
- [x] The research check reads both files `OK`
- [x] `CLAUDE.md`: a status block for move 51 (what moved; `config_hash` moves for the `default` family; owed: the pre-run gate before the next provincial run, which re-models the family at `acc-v11`)

## Phase 2: A timeout on the weekly CSV sync (batch 68, #668)

- [x] Before building: the backlog's members re-check for batch 68, as /planning-init step 4 gives it
- [x] `.github/workflows/sync-bcfishpass-csvs.yml`: `timeout-minutes: 20` on its one job, `sync`
- [x] The file still parses as YAML and `jobs.sync.timeout-minutes` reads 20

## Owed at the end (reported, done after merge)

- [ ] At the release, the version replaces `next` in the two vocabulary rows, before the release commit and tag
- [ ] After the release, name its version on the knowledge repository's waiting issue that #669 names
- [ ] After the merge, start the weekly CSV sync by hand from main and confirm it ends within 20 minutes. It does what the Wednesday run does, including opening and merging a pull request when only CSV bytes changed; a red exit for shape or review drift is the sync's own result

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Each change is proved as its phase says: the two loaded tables differ in one cell, the tokens move on `acc` alone, the check flags the cell and leaves the decided row, and the workflow file parses with the timeout.
