# Code-check round 5 (#593, Phase 3: 806077f4...HEAD)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: read "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "`sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words, ...", "`system2(stdout = TRUE)` warns on a non-zero exit ...", "`match()` treats NA as a matchable VALUE ...", "`ifelse()` with an all-NA test returns a logical vector ...", "Postgres row order is never fixed unless the query fixes it ...", "`read.delim()` quotes by default ..."; 128 headings not read.
- code-check-spatial.md: read "tippecanoe stamps its command line into the file and tiles past an input it cannot open"; 100 headings not read.
- code-check-shell.md: no heading read (the diff holds no shell code); 77 not read.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables skipped), and "Documentation Staleness"; 23 other headings not read.

What I ran: the publish tests (`test-lnk_publish.R`: 129 passed, 0 failed, 0 errors); read-only queries on the two scratch schemas (log, log_recompute, log_parameters_habitat_thresholds, streams); `ogrinfo` on the three PMTiles files in the export root; the driver's re-model logs beside the build worktree.

Verified and holding: the 71,399 / 42,531 / 28,868 segment counts and "none differing in line, measures, order or edge type" (an `EXCEPT` both ways over blue_line_key, both measures, stream_order, edge_type and linear_feature_id: 0 and 0); the GR thresholds both builds logged (0.0249 / 3 / 0.2 and 0.0549 / 1.5 / 0.021, identical); no `gr_` column in any of the three files; 13,715 changed; file sizes, BUILD 3.0 min, PUBLISH 0.4 min, md5s and 206/403 in readback.txt; every other net km figure in the README (ST, CH, CO, RB, SK, BT spawning, CM spawning); 43 min for `default_tuned`; 13 groups recomputed; the four PUBLISH refusals are BULK and MORR runs plus their two recomputes, all `link_dirty`, so the override's stated reason covers all four. `td_clause()` is right for zero (""), one ("1 of 1" / "1"), and several entries, and every `sprintf` in the three changed lines has as many arguments as conversions. `check.R`'s comparisons can fail (value cells, n_gained/n_lost, segment sets, missing-at-z14, both feature counts, sources), and its merge keys, suffixes and dedup are right for the contracts' columns.

## Findings

Mechanism: numbers and accounts in the evidence README and the planning text are retyped by hand from check.txt, the database's log tables and the driver's logs, and nothing derives the prose from those sources or checks it against them; check.R verifies the tiles, not the sentences about them. The same hand-listing appears in code: each summary line spells out the manifest's entry kinds itself, so a kind added to one line is missing from the next. Every place it reaches in this round is listed below.

- **[severity: bug]** data-raw/logs/tiles_tuned_593/README.md:46 — "BT −2,538 km net" does not reproduce. check.txt's BT rearing row gives 2,729.662 − 5,266.992 = −2,537.330 km (gained 10.503 less lost 2,547.835 gives −2,537.332), and the per-group rows in change_km.csv sum to the same. The README's own rounding of every other species is to the nearest km, so this one should read −2,537.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** data-raw/logs/tiles_tuned_593/README.md:59-60, planning/active/task_plan.md (Phase 1, first `[x]` build item: "KISP, KLUM, LSKE ... (7.2, 4.8, 5.5 min)"), planning/active/findings.md (dirty-stamp section: "KISP, KLUM, LSKE re-modelled in 7.2, 4.8 and 5.5 min") — the re-model minutes are paired with the wrong groups. Each sentence lists KISP, KLUM, LSKE and then 7.2, 4.8, 5.5, which reads as respectively; the driver's own lines (`[wsg_run_one] <WSG> done in`) and the `log` rows give LSKE 7.2, KLUM 4.8, KISP 5.5 (re-modelled in that order, 03:02, 03:09, 03:14 UTC). KISP and LSKE are swapped.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/tiles_tuned_593/readback.txt:11-12 — "the four refusals are listed there" points at findings, and findings.md lists none of them: it names the cause (run logs in the worktree root) but not the four refusals PUBLISH counted (`PUBLISH past 4 refusal(s)` in publish.log). They are BULK and MORR's `default` runs and their two recomputes, all `link_dirty` (checked against `.lnk_publish_refusals()` and the schema's `log`/`log_recompute`), so the reason is right; the pointer is not. List them in findings (or the README), or drop the pointer.
  - **Rule:** none

- **[severity: fragile]** planning/active/findings.md (section "The `default` build is stamped dirty by run logs, not code") — "All 13 `zz593_default.log` rows ... read `link_dirty` TRUE": `zz593_default.log` holds 17 rows over 13 groups (the three statement-bound attempts left open, and one LSKE row from the stopped first attempt, run `20261207_001159-09376aac`), all 17 dirty. The 23 `log_recompute` rows are right. This section is the record the README's dirty-stamp account rests on.
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/tiles_tuned_593/README.md:72 (Files, `build.log`) — the command given ends `--report=report`, but build.log records `report in data-raw/logs/tiles_tuned_593/report`, so the command written is not the one that ran (from the repo root, `--report=report` would write `./report`).
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/tiles_tuned_593/publish.log:3,11,19,27 — four lines carry the publishing host's R session temp path (kind: local temporary directory, no user name in it). build.log had the same duckdb lines redacted to `<tmp>`, and the root was redacted in both logs, so publish.log missed the redaction pass. Harmless in content, but it is a local machine path in a public repo, and the inconsistency shows the redaction is done by hand per file.
  - **Rule:** none

- **[severity: fragile]** data-raw/habitat_publish.R:491-495 (outside this round's diff; its output is build.log:"built 16 parts, 2 tiles and 94 provenance/bundle files") — the same hand-listed summary-line shape this round fixed in PUBLISH's put, versions and published lines: BUILD's closing line counts `m$tiles` and never `m$tiles_diff`, so a build that wrote three PMTiles files reports "2 tiles". `verify_tree()` does verify the change tiles, so nothing is unverified; only the summary undercounts. The round's `td_clause()` is local to the PUBLISH branch and cannot be reused here as written.
  - **Rule:** none

Not findings: `check.R`'s top-level `on.exit(DBI::dbDisconnect(conn))` never fires (code-check-r.md "`on.exit()` at a script's top level never fires"), but the only thing it would clean up is a connection the process exit closes anyway; `task_plan.md`'s `~/Projects/repo/link-593-build` path predates this round.

index, diff and changed files read from file
