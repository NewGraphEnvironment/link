# Findings — Backlog move 47 (#650)

## Issue context

Move 47 of `planning/backlog.md`: batch 62, member #641 (`default_tuned`'s description says its values were tuned
on fwapg's discharge; the tune reads wet's). Files: `inst/extdata/configs/default_tuned/config.yaml`,
`inst/extdata/configs/default_tuned/README.md`, `research/habitat_thresholds.md`.

## Read at planning (2026-12-21)

- knowledge's `R/link_flow.R` (read from the local checkout): the flow is month 0 (the annual mean) of
  `discharge.fwa_v1_segment_monthly`, scenario `historical`, `pick` rows, as `wet::wet_db_load()` loaded it; a segment
  with no picked flow takes the picked flow of its parent line (`flow_from` own / parent). So the tune reads wet.
- The statements to change: `config.yaml` `description:` (line 20-21) and the `discharge_source` comment (lines
  54-56); `README.md` line 31; `research/habitat_thresholds.md` line 35 (and the `Verified:` line 3).
- PR #648 (move 44) has merged: `default_tuned_xing` extends `default_tuned`.
- `research/habitat_thresholds.md` reads `words=2999 ... OK` under `research_check.sh`.
- knowledge's `research/tuning/chinook_rearing.md`, cited by #641, is not in the local checkout; the claim rests on
  `R/link_flow.R`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
