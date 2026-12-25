## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), and "Documentation Staleness". The other H3 sections were not read.
- code-check-r.md: "Read-back shape must match write-back shape", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "Never name a durable artifact by a hash the library reserves the right to change" (first part), "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's". The other headings were not read.
- code-check-shell.md: "An Actions `run:` step with no `shell:` has no `pipefail`". The other headings were not read.
- code-check-spatial.md: index lines only, no section read (the diff has no spatial code).

index, diff and changed files read from file (the generated CSVs were read by script, not line by line).

## Clean

No issues found.

What was walked back to its source:

- **The round 1 sentence in the run's README (261 tracker rows).** 261 tracker rows are absent from `presence_check_669/disagreements.csv`: 248 `add`, 12 `remove`, 1 `keep` (`MESI` `SK`).
  - `add`: 246 are marked by an overlay row, and `QUES` `ST` and `VICT` `DV` by the copy.
  - `remove`: 11 are unmarked by an overlay row, and `CARP` `KO` has no `ko` row.
  - `MESI` `SK`: its record `284b315bd7` is in `observation_exclusions_link.csv`.
- **The matching line in `task_plan.md`.** Same counts; correct.
- **The run's other numbers.** 96 flagged (84 `absent_recorded`, 12 `present_unsupported`). Against `presence_check_516/after/` (95), only `NAZR` `CO` is added, none is gone, and no shared cell changed flag. `NAZR` `CO` has 0 records.
- **`research/species_presence.md`.**
  - Tracker: 357 rows (249 `add`, 96 `keep`, 12 `remove`).
  - Overlay: 263 rows (129 `ko`, 121 other marks, 13 unmarked: 11 removals plus `LARL` `GR` and `UTRE` `CH`).
  - Flags: 95 `keep` and `NAZR` `CO` `add`.
- **The rule and the records.** Checked against the upstream file at the cited commit: the rule, the owner's date, the 1999 and 2001 figures, low reliability and the link anchor. In the loaded `default` table, `co` is marked in `NAZR`, `BOWR`, `WILL`, `BLAR`, `COTR`, `LCHL` and `NECR`, and unmarked in `FRAN`, `CHES`, `STUR`, `STUL`, `LTRE`, `MIDR`, `EUCL` and `LNRS`, as that file's rule gives them.
- **Other.**
  - The overlay's sha256 matches `config.yaml`.
  - No current `acc-v10` statement is left outside dated or historical text.
  - Recent scheduled runs of the sync workflow finished in under 6 minutes, well inside the 20 minute limit.
  - Private text: searched the added lines for home paths, host names, private repository names, addresses and local env files, and found none.
