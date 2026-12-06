# Code check, round 1 (#583)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things), table rows skipped; the remaining Mechanisms H3s and every heading under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" not read (the diff is config values, prose, two small R scripts and two SQL files).
- code-check-r.md: by heading, from the index: "A `data-raw/` script must load the source tree, not the installed package", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "testthat counts an uncaught error under `error`, not `failed`", "`identical()` on two reader results tests the reader, not the file", "Postgres row order is never fixed unless the query fixes it", "An `information_schema` lookup by the literal table name misses what Postgres resolves" (index lines read; applied to config_check.R, rules_check.R, km.sql, trace.sql). All other headings not read.
- code-check-shell.md: by heading: "psql does not interpolate `:'var'` inside a dollar-quoted string, and `\quit N` exits 0" (index line; trace.sql/km.sql use `format()` inside DO blocks, no psql variables). All other headings not read.
- code-check-spatial.md: none read (no spatial code; the trace reads FWA attributes only).

## Verified, no finding

- `default` and `default_tuned` thresholds checksums in `config.yaml` equal `shasum -a 256` of the files (43e2f0e6…, 699ef96d…); both scratch `*_before` thresholds files equal origin/main's `default` file (29afa9c2…).
- `config_before.csv` / `config_after.csv`: verify drift 0 everywhere, tokens unchanged, `config_hash` moved for exactly `default`, `default_mad`, `default_minimal`, `default_parent`, `default_tuned`.
- km.csv: `cw` GR rearing +934.53 km and spawning +276.30 km; `mad` GR rearing +712.58, CH rearing −217.09; GR and CH `mad` spawning unchanged; BT and RB unchanged. trace.csv: 693.99 km in band, losses 214.96 + 2.82 = 217.78, gains 0.56 + 0.13 = 0.69. Every NEWS / CLAUDE.md / research number matches.
- model_verdict.csv and totals.csv: 940.0 km / 3 found / 21.85 expected / 0.137; 276.3 km / 1 / 22.64 / 0.044; GR on rearing 224 → 227 of 244, on spawning 206 → 207.
- `test-lnk_config.R` and `test-thresholds_knowledge_fill.R` run green on the branch (256 and 41 passes, 0 failed, 0 error), with fresh 0.58.0.

## Findings

- **[severity: fragile]** CLAUDE.md:28 and data-raw/logs/grayling_default_580/README.md:42 — both state that every changed segment outside its band passes both values' size and gradient tests, which the committed `trace_other.csv` contradicts.
  - CLAUDE.md:28 says this of every changed segment outside its band, CH included ("…passes both values' size and gradient tests, so it moved through connectivity …; the CH ones lie in wetland polygons"). All 14 CH "other" rows have `mad_m3s` below 0.28, so they fail CH's stream size test under both values. One of them (gradient 0.0631) also fails CH's 0.0549 rearing gradient. The logs README describes the same rows correctly ("flow below both minima"), so the two published texts disagree.
  - The logs README (line 42, "Every 'other' GR segment passes the rearing size and gradient tests at both values") is wrong for the GR lake lines. Of the GR "other" rows, 121 under `cw` are on edges 1200/1450 with modelled width below 1.5 m or NULL. Under `mad`, 10 lake-line rows have `mad_m3s` below 0.021. These rows rear through the lake rule (no size test), not by passing one. The gradient half of the claim holds: no GR "other" row has gradient above 0.0349.
  - The wetland-polygon claim for the CH rows (CLAUDE.md:28 and README:42–43) has no committed artifact behind it. `trace.sql` records no waterbody, and the 14 rows are on edges 1000/1100. If it was checked by hand, say how, or drop it.
  - Fix: scope the sentence to the GR stream segments and say the lake lines and CH wetland lines rear through their waterbody rules.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
