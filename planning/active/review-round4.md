# Code-check round 4 (#583)

## Checklist read

- `code-check-python.md`: in full (no Python in the diff).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14), table rows skipped; rules-that-stand-alone and Security not read (a thresholds/docs diff).
- `code-check-r.md`: read by heading: "Tests that silently do not run", "`load_all()` refuses an installed dependency below the `Imports:` floor…"; the rest not read (no pattern in the diff's R beyond testthat basics and a read-only producer header).
- `code-check-shell.md`: none read (no shell in the diff).
- `code-check-spatial.md`: none read (round 3 covered the placement SQL; this round checked prose against artifacts).

## What was checked

- RUNBOOK §7 (lines 2261-2278) against `data-raw/logs/grayling_default_580/km.csv`, `totals.csv`, `default/` and `default_tuned/parameters_habitat_thresholds.csv`:
  - GR spawning −11.5 %: six focal groups `cw` 2,790.95 km, `mad` 2,468.98 km (km.csv sums equal totals.csv). True.
  - "`default_tuned` carries the same since #480, but for BT rearing": the two files differ in MAD columns for BT, GR, KO and RB only at BT `rear_mad_min` (0.021 / 0.35). True.
  - The width conversions (2 m → 0.041, 1.5 m → 0.021) match `habitat_thresholds_307/width_mad_conversion.csv`. True.
- `data-raw/query_width_mad_equivalent.R` header: it reads widths from `default`'s file (`th[...]`) and writes to `--out` defaulting to `habitat_thresholds_307`, as the header now says. True.
- A multi-line sweep of tracked .md/.R/.Rmd/.yaml/.Rd/.csv (outside planning/ and data-raw/logs/) for "agree within … 5", "stream size two ways", "width-converted", "converted to discharge / from its width", "own width minima", and GR … 4 m across a line break. Every hit carries the GR exception, is dated history (CLAUDE.md #307 status, NEWS #307 entry, `habitat_discharge.md`'s #307 before-and-after, `habitat_discharge_models.md`'s 2026-12-05 section), or is a file description. No further miss of round 3's kind.

## Findings

- **[severity: fragile]** `RUNBOOK.md:2274-2277` — the round-3 rewrite says "At `default`'s values the two models agree within about 5 % for these species (NATR, ADMS; #307), but for GR spawning since #583 (… `data-raw/logs/grayling_default_580/km.csv`)", naming GR spawning as the one exception and citing km.csv for it. km.csv itself (default vs default_mad, `default`'s MAD values on wet with the fill) shows BT and RB well outside 5 %, unchanged by #583 (before = after): PARS BT rearing 2,663.19 → 3,030.03 km (+13.8 %), spawning 1,682.66 → 1,794.33 (+6.6 %); PARS RB rearing 2,546.05 → 2,862.45 (+12.4 %), spawning +7.2 %; TESR RB spawning 800.45 → 725.04 (−9.4 %). #480's `data-raw/logs/default_mad_389/km_totals.csv` already read GR rearing on PARS at +7.3 %. So the present-tense agreement holds only for #307's NATR/ADMS build on fwapg without the fill; on the bundle that actually puts every group on `mad` (`default_mad`, wet plus fill) BT and RB depart by up to 14 % in PARS. A reader following the sentence's own citation finds it contradicted, and one moving a BT/RB group to `mad` on the strength of "within 5 %" is misled. Fix: scope the 5 % to #307's fwapg build without the fill, and say that on wet with the fill PARS reads BT and RB rearing 12–14 % higher under `mad` (km.csv), beside the GR spawning exception.
  - **Rule:** none

index, diff and changed files read from file
