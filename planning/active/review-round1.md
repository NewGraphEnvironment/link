## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), and "Documentation Staleness". The other H3 sections were not read.
- code-check-r.md: "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "Read-back shape must match write-back shape". The other headings were not read.
- code-check-shell.md: "An Actions `run:` step with no `shell:` has no `pipefail`". The other headings were not read.
- code-check-spatial.md: index lines only, no section read (the diff has no spatial code).

index, diff and changed files read from file (the generated CSVs were read by script, not line by line).

## Findings

- **[severity: fragile]** data-raw/logs/presence_check_669/README.md:20 (the sentence "The run also lists 261 tracker rows as no longer flagged. Those are the cells the reviews have already added or removed, so their flags are gone.") is false for one of the 261.
  - Counting `wsg_species_presence_review.csv` against `presence_check_669/disagreements.csv`, the unflagged rows are 248 `add`, 12 `remove` and **1 `keep`**: `MESI` `SK`.
  - That cell was neither added nor removed. It is kept absent, and its flag went because its one counting record was excluded (`observation_exclusions_link.csv`, record `284b315bd7`).
  - Why it matters: this is the committed evidence record, and a reader would conclude that no kept-absent cell has lost its flag.
  - Fix: say 260 are cells the reviews added or removed, and `MESI` `SK` was kept absent with its record since excluded.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing else found. What was checked against its source:

- **Tokens and hashes, base against HEAD:**
  - `acc-v10` becomes `acc-v11` for exactly the seven `default`-family bundles, with `cut`, `grad` and `flow` unchanged.
  - `config_hash` moves for those seven only, not for `bcfishpass`, `default_extrabreaks` or `default_rearbreaks`.
  - `lnk_pipeline_species()` for NAZR gains CO alone, in those seven.
- **Counts:**
  - Overlay: 263 rows (129 `ko`, 121 other `t`, 13 empty).
  - Tracker: 357 rows (249 `add`, 96 `keep`, 12 `remove`).
  - Flags: 96 (84 `absent_recorded`, 12 `present_unsupported`), 95 of them `keep` and NAZR `CO` `add`.
  - Against `presence_check_516/after/` (95 flagged), only NAZR `CO` is added and none is gone.
- **Upstream file:** the rule wording, the 1999 and 2001 Nazko River figures, the owner's date and the link anchor match the cited commit. The cited repository is public.
- **Database (read only):** no coho record in NAZR.
- **Checksum:** the overlay's sha256 matches `config.yaml`.
- **Private text:** no home path or user-directory path in the added lines.
