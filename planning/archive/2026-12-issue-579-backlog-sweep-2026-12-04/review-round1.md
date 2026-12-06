## Checklist read

- code-check-python.md: in full (the diff holds no Python; nothing applies).
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (tables skipped), plus "Documentation Staleness"; the other stand-alone and security headings not read (no tool, shape or pattern of theirs in this diff).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the diff is planning text only and uses none of their tools (the parser was run, not changed).

Checks run: `backlog_moves.sh list`, `next`, `lanes`, `free`, `prwaits`, `unplaced` (50 open issues piped in; only #579, exempt, comes back) on the branch file; `tick` of #583, #584 and #585 on a copy outside the repo (each ticks its batches 43, 44, 45 and 46; `next` then reads #480). Every Moves and Order row has eight pipes. Every Touches path in batches 43 to 46 exists at HEAD, bar the two "a new" log directories. #580, #582 to #585 read with `gh`; fresh releases and NEWS read at their tags; move 12's in-flight branch on origin diffed against main.

## Findings

- **[severity: bug]** planning/backlog.md:791-792 (also #583's body, "Why here", and planning/active/task_plan.md:41 and :101) — "`config_hash` moves for those three" (`default`, `default_minimal`, `default_parent`) is false. `.lnk_config_files()` (R/lnk_log.R:84-87) hashes every `config.yaml` on the extends chain, and batch 43 touches `inst/extdata/configs/default/config.yaml`, whose provenance entry for the thresholds file carries the file's `checksum` (config.yaml:243-250). So `default_tuned`'s `config_hash` moves as well, even though its thresholds file overrides `default`'s values. On top of that, move 12's in-flight branch (`origin/480-backlog-move-12-thresholds-from-knowledg`) adds `inst/extdata/configs/default_mad/` with `extends: default` and no thresholds file of its own. Once move 12 merges, #580's values, and the `spawn_mad_min` choice at batch 43's gate, also reach `default_mad`, where MAD is grayling's spawning size test in every group. A planner reading "those three" will under-count which builds go stale, and will miss that the reconversion question decides `default_mad`'s grayling spawning.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** planning/backlog.md:68 and :810 (also #584's body and title, planning/active/task_plan.md:46 and :117, findings.md:64) — "v0.60.0 (2026-12-04) is the latest" / "v0.60.0, the latest" was false when this was written. fresh v0.60.1 was released 2026-12-04T17:33Z (`gh release list`), and the pass commit 456a4087 is 2026-12-05T07:33Z. v0.60.1 changes no function, but it adds a contract test pinning the four fresh internals link calls through `getFromNamespace()`, and `.frs_run_connectivity` is one of them, the internal batch 44 removes from the pin list. The gate offers "0.60.0 once …, else 0.59.0" and never names the latest tag, which is what a pin move would normally take. The `**Verified:**` line states the latest release as a checked fact.
  - **Rule:** none

- **[severity: fragile]** planning/backlog.md (batch 17 to 19 Touches, against the new moves 33 and 34) and planning/active/findings.md:79 — "the two moves share no file" and the parser's `FREE 33 12` / `FREE 12 34` rest on move 12's Touches lines, which no longer describe its in-flight branch. That branch, on origin since before the pass was written (commit 3567eba4, 2026-12-04 17:55 local), edits `README.md` (a batch 43 Touches path), `RUNBOOK.md` and `tests/testthat/test-lnk_config.R` (both batch 44 Touches paths), and `research/habitat_discharge.md` (the file batch 43 says changes if `spawn_mad_min` is reconverted). The pass knew move 12 was in flight on that branch (findings.md:79) but checked file overlap only against the vignette. As written, `free` offers moves 33 and 34 beside move 12 with no clash recorded, so `/backlog-dispatch` can start them in parallel on files move 12 is rewriting.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:787 and :794-795 (batch 43) — `research/habitat_discharge.md` is named as a file the move changes when `spawn_mad_min` is reconverted (its table at line 15 carries GR's `default` 0.20), but it is not on the `**Touches:**` line. `lanes` reads only Touches, so it cannot see that conditional edit, and it is the one file batch 43 shares with move 12's branch, which rewrites it (30 lines).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:833-837 (batch 46; also #582's and #585's bodies) — the batch says `data-raw/wsg_species_presence_map.R` is the reference that cites a section of `research/species_presence.md`, "so the citation follows the heading". It is not the only one. `CLAUDE.md` cites three of the file's sections by heading: "The six cells left to the literature" (line 116), "The first review" (line 482) and "Measures before a record counts" (line 506). `data-raw/logs/presence_range_515/README.md:7` cites one too. A consolidation that folds or deletes superseded sections, as the batch asks, leaves those citations pointing at headings that no longer exist. `CLAUDE.md` is not on batch 46's Touches.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: security]** planning/active/progress.md:63 — names the machine the session resumed on, a private host name, in committed `planning/` text of a public repo. The global instructions keep host names out of `planning/`, and here the machine is not the subject of a measurement. Drop the host from the line.
  - **Rule:** none

index, diff and changed files read from file
