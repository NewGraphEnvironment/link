## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (14, table rows skipped), plus "Do not edit files a long test run is reading", "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". 22 headings not read.
- code-check-r.md: "testthat counts an uncaught error under `error`, not `failed`", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests". 134 headings not read.
- code-check-shell.md: "An Actions `run:` step with no `shell:` has no `pipefail`", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`". 75 headings not read.
- code-check-spatial.md: index lines only, no section read (the diff has no spatial code).

index, diff and changed files read from file (the generated CSVs were read by script, not line by line).

## The mechanism behind the round 1 finding

A count was read from its producer (the run's stamp: 261 tracker rows no longer flagged), and its members were then described from the process believed to produce them (the reviews add or remove a cell, so its flag goes), not from the members themselves broken down by the column that records it (`decision`). Two lists were taken to be one: the rows no longer flagged, and the rows decided `add` or `remove`. They agree on 260 of 261. The nearest checklist heading is code-check.md "One fact derived twice".

It reaches any sentence that pairs a count or a quantified word (every, all, none, no other, the seven, gains and nothing else) with a description of the members. Each was walked from its members below.

### Places the mechanism reaches

| place | claim | members listed | verdict |
|---|---|---|---|
| run README, 261 rows (the round 1 line) | 248 `add` and 12 `remove` answered by the decision; 1 `keep`, `MESI` `SK` | tracker minus `disagreements.csv`: 248 `add` (all flagged `absent_recorded`, all now marked with a counting record), 12 `remove` (all `present_unsupported`, all now unmarked), `MESI` `SK` (one record excluded, one undated) | holds |
| `task_plan.md`, console list (the other round 1 line) | 248, 12, `MESI` `SK` | same | holds |
| run README table | 96 = 84 + 12; only `NAZR` `CO` added against 95; no `CO` record; tracker unchanged | counted from both CSVs; no shared cell changed flag; DB holds 32 `CH` records in `NAZR` and no `CO` | holds |
| run README, "which is why the cell flags"; `CLAUDE.md`, "since it does not read DFO's counts"; research rule paragraph, "so it counts no coho record there" | why the one cell flags | what the check reads holds no `CO` record there | holds |
| `stamp.txt` | 96, 0 added, 0 refreshed, 261 | same CSVs | holds |
| `CLAUDE.md`, commit 8e37e3a8 | seven bundles move to `acc-v11`, `config_hash` moves for them; no other cell, token or bundle | base package against HEAD package, all 10 bundles: `default`, `default_mad`, `default_minimal`, `default_minimal_mad`, `default_parent`, `default_tuned`, `default_tuned_xing` move one cell (`NAZR co`), `acc` and hash; `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` move nothing | holds |
| `CLAUDE.md`, "first models coho in NAZR" | no earlier build had it | at base no bundle's species list for `NAZR` held `CO` | holds |
| vocabulary rows | `acc-v11` is `acc-v10` plus the one cell | `acc-v11` spec equals HEAD's; with the cell restored to its base value the spec equals `acc-v10`'s | holds |
| overlay reason, tracker story, vocabulary definition | rule, owner's date, 1999 and 2001 figures | read against the cited file at its commit | holds |
| research status line | 249 added, 12 removed, 96 kept; 96 flagged, 95 `keep` | tracker by decision; flags joined to tracker | holds |
| research overlay sentence | 263 = 120 + `NAZR` + 11 + 2 + 129 | overlay by value and reason: 120 added (110 + 9 + 1), `NAZR` 1, removed 11 (9 + 2), kept absent 2, `ko` 129 | holds |
| research, "one row per flagged cell (357 rows)" | 357 | 96 flagged now, 261 flagged earlier | holds read as "ever flagged" (the next sentence says rows no longer flagged are kept); wording predates the branch |
| research, "a decision that agrees with bcfishpass's copy has no row (QUES ST and VICT DV)" | decisions with no overlay row | three: `QUES` `ST`, `VICT` `DV`, `CARP` `KO` (the copy has no `ko` column) | same shape, a list short by one; the sentence predates the branch and nothing depends on it, so not raised as a finding |
| research, last "flags 96 cells" sentence | 95 `keep`, `NAZR` `CO` `add` | joined | holds |
| `habitat_thresholds.md`, the three bundle READMEs | `acc-v11`, and which tokens are shared | resolved tokens above | holds |
| test comments | moved exactly one cell; `default_parent` shares cut, access and flow | old digest pin reproduced from the base tables, one cell differs; tokens above | holds |
| `findings.md` | six bundles tried in memory; `CO` already promoted, so the move adds classification, access and mapping code; 262 rows, 356 rows before | promoted through `CH`; cut token unchanged; counts follow from HEAD minus the one row | holds |
| `progress.md`, `review-plan.md`, `review-round1.md`, `review-round2.md` | the same counts | as above | holds |
| commit messages c23a834d, b082b5c4, 3037ad61, e998832e, 6f465ac3 | 96 flagged with one new; tracker row unchanged; the others carry no count | as above | holds |

## Clean

No issues found.

Also checked: the overlay's sha256 matches `config.yaml`; the research length check reads both research files `OK`; the workflow has one job, so the timeout covers it. Private text: searched the added lines for home paths, host names, private repository names, network addresses and local env files. The only hit is the default loopback database address in the generated `stamp.txt`, the same line every earlier committed run holds; nothing to change.
