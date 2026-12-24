## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (table rows skipped), and `Documentation Staleness`. The other headings were not read in full.
- `code-check-r.md`: `A data-raw/ script must load the source tree`, `A database driver's value is not a base R type`, `Postgres row order is never fixed`, `An information_schema lookup by the literal table name`, `R CMD build ships every top-level directory`, `match() treats NA` (some seen only in their first part). The rest were not read.
- `code-check-shell.md`, `code-check-spatial.md`: no full sections; the diff uses none of their tools or shapes.
- index, diff and changed files read from file (the two large CSVs checked by script)

## Findings

- **[severity: bug]** CLAUDE.md:974 (and CLAUDE.md:950) — The new "Superseded" note retires "`fresh_default` ... cannot be validated under `default`" on the grounds that the schema now has `streams_near_river`, `log.near_river` and logged thresholds. It still cannot be validated. `fresh_default.streams_near_river` has no `linear_feature_id` column (read from `information_schema`: columns `id_segment, watershed_group_code, measure, threshold, distance_max, dist_m`; 473,073 rows). `default`'s rules read a near_river pair (the log holds `channel_width:15:1000`), so `.lnk_hv_check_schema()` (`R/lnk_habitat_validate.R`, about lines 436-440) stops with "streams_near_river has no linear_feature_id: run lnk_persist_init()". The schema was built at 0.78.2, before the column arrived (0.87.0), and that migration is still the 0.87.0 section's "Owed" item. `settled.R` tests only that the table exists, which stands in for "the validator accepts it". The present-tense line 950, "The validator accepts `fresh_default` under `default` again", is false for the same reason and was not touched. A reader is told a validator run will work when it stops.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "Documentation Staleness"

- **[severity: bug]** research/access_columns.md:92 — "`default` then marked KO only in CARP, NATR and PARS". It also marked KOTL. `wsg_species_presence.csv` as of 2026-10-19 (commit before 2026-10-20) has `ko` true in exactly CARP, KOTL, NATR and PARS, and `research/kokanee_presence.md` lists the four test values. The sentence this replaced had the same omission, and the re-read restated it as a verified past fact. The 17 count is unaffected (PARS 12 + NATR 5; KOTL has no record above the barrier).
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: bug]** CLAUDE.md:985 — "has 241 of 241 groups gated". 234 were gated. BRID, GRNL, LEUT, LNRS, MURT, PITR and UISR have `habitat_gate_n` NULL in `fresh_default.log_recompute`, because `wsg_recompute_one.R` calls the gate only when `length(active) > 0L`. `settled.R` counts any later finished recompute as settled without reading `rc_gate_n`. Those seven have no habitat rows at all (`settled_species.csv`), so nothing disagrees there, but "gated" is not what the database records. The "241 of 241" rows for `fresh_default` and `fresh_default_minimal` in research/access_columns.md:171-172 rest on the same seven, by the definition "or a recompute", with no note that seven of them had nothing to gate.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: bug]** RUNBOOK.md:3733-3737, CLAUDE.md:873, research/study_area_run.md:34 — These still say in the present tense that gradient barriers are "persisted under its code" / "persisted under every group touching a line", so a group owning no segment of a path can hold a row on it. That has been false since #479 (0.93.0). This diff corrects the same fact at RUNBOOK §5 (line ~777) and CLAUDE.md:987, and RUNBOOK §8c and "One holder per position" say the opposite of line 3736. The plan lists "a gradient position on a shared line is held only by the owning group" among the statements to correct wherever repeated, and `findings.md`'s "Left, and why" does not mention these three.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: bug]** RUNBOOK.md:3840-3841 and CLAUDE.md:724 — "Every local schema was built before `R/` last changed (`fresh_default` at 0.68.0)" ("What it means today") and "`fresh_default` is at 0.68.0 (`1d00c04c`)". `fresh_default` is at 0.78.2, as this diff's `settled.txt` and research file state. `findings.md` kept the #274 line because the conclusion (no compatible reader) still holds, but the version it states as current is false.
  - **Rule:** code-check.md "Documentation Staleness"

Checked and found consistent with their sources: the `settled.txt` totals against the two CSVs (including `fresh`'s 205 unknown groups and 15,378,163 rows with no access row); no `score284*` schema exists; the KO counts of 172 and 17 against the database; `lift.csv` against the research bullets; `default`'s lift thresholds now and at `4dfbfa49`; fresh#258 closed as not planned on 2026-12-03; and fresh v0.62.0 still testing `<=` in classify. A search of the diff for home paths, host names and env-file names found nothing.
