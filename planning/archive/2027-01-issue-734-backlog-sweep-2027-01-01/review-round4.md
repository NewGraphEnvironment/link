# Code-check round 4, branch 734-backlog-sweep-2027-01-01 (at 85c8bb12, base origin/main 9557e8be)

The set: every sentence round 3's fixes wrote or changed, and every other copy of the four facts they changed. Bodies read from GitHub 2027-01-01 about 05:40 UTC.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: "A guard that fails toward pass", "A fixture that cannot reach the failure mode" and "Documentation Staleness" in full (evidence tables skipped), the opening of "A proxy is not the property". The other headings: the index only, 35 of 39.
- `code-check-shell.md`, `code-check-r.md`, `code-check-spatial.md`: the index only. The fixes change no shell, R or spatial code.
- index, round 3's diff and changed files read from file; the whole branch's diff was not read again

## Clean

No issues found.

**The edit script replays.** Run on a copy of `git show origin/main:planning/backlog.md`, `planning/active/backlog_edits.py` printed "8 edits applied"; with #90001 and #90002 replaced by #736 and #735, `cmp` finds the copy the same, byte for byte, as `planning/backlog.md`.

**Old wordings.** Searched in `planning/backlog.md`, #203, #723, #725, #731, #735, #736 and `planning/active/`: none of the four is left where a builder reads. `findings.md` quotes two of them (lines 60 and 143) in the drafts of text now filed and corrected; the move is built from #736 and the backlog, so neither would be acted on. Single #203's old clause stands only as the edit script's anchor (`backlog_edits.py:138`).

One old phrase in #203, not a finding: "each value repeats ~19x across WSGs" (2026-05-24) is the mean, 1,542,427 rows over 80,555 numbers. No edit or closing condition rests on it, and the pass did not write it.

## Enumeration

| id | claim | source opened | verdict |
|---|---|---|---|
| D1 | backlog:559, Order row 78: the test copies the driver | `tests/testthat/test-recompute_parity.R:18` copies `study_area_run.sh` into the stub world | held |
| D2 | same: the script it tests takes its pool from the driver | `data-raw/recompute_parity.sh:73` to 75, `sed` and `awk` over `$RUN_SH` | held |
| D3 | same: both are proved by stub tests of the driver's scripts | #731: `data-raw/study_area_hosts.sh`, run over `hosts_world()` (`helper-study_area_hosts.R:7`); #732: `parity_world()` in its own file. Two stub worlds, and the sentence no longer says one | held |
| D4 | #736, batch 78 "Why here": D1 to D3 | the same text as the Order row, compared by script | held |
| D5 | backlog:2014, batch 80 (6): the `--bcfp` views join on `id_segment` alone | `data-raw/build_species_views.R:134` and 135 | held |
| D6 | backlog:2015: a segment repeats once for each group that uses its number | each group is numbered 1 to n (`R/lnk_pipeline_break.R:291` to 296), and a left join on the number returns one row for each group's match, its own among them. So "repeats once for each" is the count of rows, not of extra rows. It assumes each group has its mapping codes persisted | held |
| D7 | same: with `watershed_group_code` a view has as many rows as `streams` | the pair is the persisted table's primary key (`R/lnk_persist_init.R`, `CREATE TABLE ... streams_mapping_code` with `pk`, line 678), so a left join adds no row | held |
| D8 | #736, batch 80 (6): D5 to D7 | every line of the three batch sections but the headings and the "Carried by" lines is in #736, compared by script | held |
| D9 | backlog:2034, single #203: re-models every persist schema | `id_segment` is in the key of the persisted tables; #203, "Blast radius" | held |
| D10 | same: the export's key is the stream line and its measures, and stays | `R/lnk_scenario_export.R:903` to 906; the query selects no `id_segment` (243 to 268; joins only at 266, 294, 300); `RUNBOOK.md:1596`. The two per-group tables hold no `id_segment` (`R/lnk_persist_init.R:144`, 171), and the tiles are keyed on the line and its lower measure (`R/lnk_tiles_build.R:173`) | held |
| D11 | same line: one live join still uses the number alone, batch 80 mends it | D5 | held |
| D12 | #725, first paragraph: six small gaps close, and the three it names | six boxes: three, two and one; the three are the hook, the overlay and the export boxes | held |
| D13 | #725, "If we never do": a hand step, an overlay ignored without warning, barriers with no record of the lift | `CLAUDE.md`'s rule on `next`; #725's overlay box; `.lnk_export_group_tables()` (`R/lnk_export_groups.R:17`) lists two tables and not the evidence | held |
| D14 | #725, second paragraph: the first two were in a status section and in no open issue | old `CLAUDE.md` (d77b2957): line 530 for the export, with #473 since closed; line 364 for the hook | held |
| D15 | same: the third came from #695's review | archive of #713, `progress.md` ("#725 gained a fifth step from the review") and `findings.md:139`; that branch closed #695; the box says the same | held |
| D16 | #725, second paragraph, last sentence: two more that were, now #735 | old `CLAUDE.md`: line 200 for the eleven calls, 727 and 751 for the native-range table; #735 holds both | held |
| D17 | #725's two later lead-ins: two more seen in #695's review, one more from #722's | one box list each, apart from the third box; the counts add to six | held |
| D18 | #736 and backlog, batch 80's opening: steps that stood in the old `CLAUDE.md` or came out of its reviews | agrees with D14, D15 and D17 | held |
| D19 | backlog, Verified block: #725's first two boxes wait for a book | dated, of #725 before this pass split it; the "first two" of D14 are other boxes, and #725 names these two as #735 | held |
| D20 | #203, "Where it stands": one live join on the number alone; batch 80 mends it; stays open | D5; says nothing of the export's key or of how often a segment repeats | held |
| D21 | #723, #731, #735: a copy of one of the four facts | read whole: none | no claim |
| D22 | `backlog_edits.py`: its copies of D1 to D3, D5 to D7, D9 and D10 | the replay above | held |

22 of 22 sentences read, 0 false
