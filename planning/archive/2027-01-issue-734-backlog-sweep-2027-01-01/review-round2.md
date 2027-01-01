# Code-check round 2, branch 734-backlog-sweep-2027-01-01 (at 9a10a87c, base origin/main 9557e8be)

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Process Visibility" and "Secrets in Committed Files". 20 of its 39 H3 headings not read.
- `code-check-shell.md`: "A verification command can be shadowed by a shell function or alias" and "`git check-ignore -v` prints the matching pattern, and its exit status is not a per-file verdict". 79 of 81 not read: the diff changes no shell.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package" and the opening of "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it". 142 of 144 not read: the diff changes no R.
- `code-check-spatial.md`: none of 103 read in full, index lines only. The diff changes no spatial code.
- index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:2008 to 2013 (batch 80 (4), the same text in #736; its sentence on the two run records was changed by round 1) — the batch presents a change of the `--floor` default as a change to how a loosening is judged. At this commit the flag decides nothing. `data-raw/habitat_variants_score.R` refuses every ladder row (lines 120 to 129, since #480), and with no ladder row it writes its stamp and quits at lines 1030 to 1036, before the only code that reads `floor_of_record` for a verdict (1303 to 1309). None of the eight committed `variants_*.csv` holds a ladder row. The one thing the default still reaches is the label in `stamp_score.txt` (lines 630 to 631). Three sentences mislead the builder:
  - "both readings are written whichever is named": the two readings lines 1226 to 1309 write go to `verdict.csv`, which no run reaches now. A model or bundle variant gets `model_verdict.csv`, whose decision of record is the size-adjusted one (lines 933 to 957) whatever the flag says. A structure variant gets no decision at all.
  - "The default becomes `expected`": a builder would look for a verdict that moves, or write a test of one, and find none.
  - "Both ran under `found`": their stamps say so, but both were judged by the model and bundle rule, expected locations of 10 or more (the next line of each `stamp_score.txt`). As written it says two shipped results rest on the floor that can hardly reject a loosening.

  The same gap is in #725's fourth box, and `research/habitat_scoring.md` (on Touches) says at line 18 that the flag picks which reading a run reports. The batch should say that the flag has chosen only the stamp's label since #480. The step is then either that label with the two sentences of the research file, or taking the unused flag out.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:1994 and 2026 (batch 80's Touches and "the last seven files on the Touches line are edited for this answer alone"; the same in #736) — answer (b) also changes at least one help page that Touches leaves out. The roxygen block of `lnk_scenario_export()` draws the export's folders, `barriers/` and `barrier_overrides/` among them (`R/lnk_scenario_export.R:891` to 893), so a third table changes it and `man/lnk_scenario_export.Rd:57` to 58 is written again. `R/lnk_downstream.R` names the two tables in its help as well (lines 20, 239 and 275), and a reader that takes both kinds of export but does not load the third has to say so there. Nine earlier batches list their help pages on Touches, batch 75 the latest, and the lanes are computed from that line, so a clash on those pages would not show. Add the page or pages, and change the count of seven with them.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** #723's body, third bullet (edited by this pass; read 2027-01-01) — "The file predates that rule" is false for `research/observation_breaks.md` as it stands. Since 55e965cd (2026-12-30) the file states that cutthroat aliases count as CT since #470 and share its top, and that its counts were made before that; "Owed" marks #398 and #400 done by #470. The plan review found the same sentence in the draft and batch 79 was reworded to say that only the measurements are older, but the issue was not. Batch 79 closes when "#723's list is met", so the issue's bullet asks for a passage the file already holds. Reword it as the batch has it. What is still missing in the file is only that a record's date can keep it out.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## What was worked out from the code, and agrees

| batch | what a builder would edit or meet | against the batch |
|---|---|---|
| 78 | the read at `study_area_run.sh:1452` to 1466 and its two messages; a function in `study_area_hosts.sh`; its tests, whose stub world already has a `tf` directory | all on Touches. No page outside the driver names the token's file, so no document goes stale |
| 78 | tests that read the driver's text (`test-study_area_finish.R`, `test-study_area_hosts.R`, `test-driver_config.R`, `test-pretest.R`) | none pins a line of the token check. `test-study_area_finish.R` also takes functions out by their first lines; the batch changes none of them |
| 78 | `test-recompute_parity.R`: the 100 tries, the 1 and 2 s holds, the two caps | as the batch says; the script's own 30 s wait for sessions is answered at once by the stub |
| 78 | #731's four proposals, its table, and the JSON and environment cases | the batch and the issue agree; the closing condition can be met |
| 79 | the stale passages of both files, and `research/README.md`'s two rows | on Touches. The link versions of the October builds are in the run records (0.69.1, 0.71.1, 0.72.0), so the closing condition can be met |
| 80 (1) | the hook's form, the script's three refusals (version, `NEWS.md` heading, tag), a run that fills nothing | fits the hook runner; a fill of 0 rows is no failure there |
| 80 (1) | `RUNBOOK.md` §5's sentence on the release's fill | stays true |
| 80 (2) | every read of `files$...$path` in `R/`: four, no fifth; tests and shipped bundles with an overlay on one of the four: none; the variants builder writes none | held, a parent's overlay included, since `.lnk_config_merge()` carries the entry |
| 80 (2) | sentences that become false: `RUNBOOK.md` §7 and one in `CLAUDE.md` | both on Touches |
| 80 (5) | KTSU and OKAN measured on 2026-11-02 and 2026-11-03; §6d's last sentence | held |
| 80 (6) | #203's audit run again over `R/` and `data-raw/`, each live hit read with the lines after it | `build_species_views.R:135` is the one; the join then takes the table's whole key, so the row count can be met |
| 80 gate | the pinned tests, the publisher's folder list (`habitat_publish.R:509`), the strict table check in `lnk_downstream_files()`, the two `date` columns | on Touches, except the help pages above |
| all | each line of the three sections is in #736's body, compared by script | held |
| bodies | #203, #725, #731, #735 against `planning/backlog.md` and the code | agree, apart from #725's fourth box above |
| round 1's changes | §6d silent on the records; #725's boxes counted as six; the four files; #723 taking in the second file whole | each holds now |

Private text: the added lines were searched for addresses, home paths, mail addresses, login commands, credentials and links to private repositories. None found.
