# Findings — Backlog move 33: Grayling's default thresholds from the evidence (#583)

## Issue context

**If we do it:** `default`'s grayling rearing gradient and spawning width rest on the evidence the knowledge repository gathered, each recorded with what it rests on, before the provincial runs read `default`. **If we never do:** they stay as set to get the work started, and rearing stops at 3.49 % where the grayling catch rate holds to 5.49 %.

Backlog move 33 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 33.

## Batch 43: Grayling's `default` thresholds from the evidence

**Why here:** one thresholds edit and one measured build, before move 17's provincial runs read `default`. The values reach `default`, `default_minimal`, `default_parent` and `default_mad`, which read `default`'s thresholds file. `default_tuned` carries its own copy, written by `data-raw/thresholds_knowledge_fill.R` from `default`'s file with knowledge's fitted cells on top (its GR rearing gradient is already 0.0549, its spawning width 4, copied from `default`), so the move re-runs the fill and commits its file and checksum, or says why `default_tuned` keeps 4. `default_tuned` and `default_mad` put every group on `mad`, where GR spawning is sized by `spawn_mad_min` (0.2, converted from 4 m), so the width change reaches them only if that minimum is reconverted. `config_hash` moves for every `default`-family bundle, since each hashes `default`'s `config.yaml`, which holds the thresholds file's checksum. No output token moves.
**Touches:** `inst/extdata/configs/default/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default_tuned/config.yaml`, `README.md`, `research/habitat_discharge.md`, a new `data-raw/logs/grayling_default_580/`
**Decided at the gate:** the owner's yes to the two values; the evidence cited at the knowledge repository's merged commit, not the branch commit the issue names; whether `spawn_mad_min`, converted from the old 4 m width (#307), is reconverted from 3 m or kept as #580's placeholder. The move does not wait on that repository's open read of grayling's FISS workbook records (the owner, at the 2026-12-04 pass's go). `README.md` prints GR's values in force; the PARS vignette prints its cached run's, which move 12 rebuilt (PR #586). Move 17 waits on this move.

| issue | title |
|---|---|
| #580 | Grayling: adopt a proposed default from the evidence (rearing gradient 5.49 %, spawning width 3 m) |

## Member #580 (read 2026-12-05; no comments)

Proposes two changes to `default`'s GR row, the other four kept: `rear_gradient_max` 0.0349 →
0.0549 (biological, grounded), `spawn_channel_width_min` 4 → 3 (biological, placeholder).
`rear_channel_width_min` 1.5 and `rear_mad_min` 0.021 screening placeholders, `spawn_gradient_max`
0.0249 grounded, `spawn_mad_min` 0.2 biological placeholder. Evidence cited at the knowledge
repository's branch commit `a6211b35`.

## Exploration (2026-12-05, link `ea11aec8`, 0.106.0)

- `default` GR row: `0.0249,4,9999,0.2,9999,0.0349,1.5,9999,0.021,9999,NA,"stream,canal",...`;
  `default_tuned` GR row the same but `rear_gradient_max` 0.0549 (knowledge's v0.7.0 table fits
  GR rearing gradient; GR spawning is `no_response`, so the fill copies `default`'s width).
- `default_minimal`, `default_parent`, `default_mad` carry no thresholds file: they read
  `default`'s. `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` carry their own copies
  with GR 0.0349 / 4 and are not touched.
- `default/config.yaml` provenance entry `parameters_habitat_thresholds.csv` (line ~243):
  `checksum: sha256:29afa9c2…`, `shape_checksum: sha256:b837e5da…`; `default_tuned/config.yaml`
  entry (line ~61) `checksum: sha256:0642795d…`, same shape checksum.
- Knowledge register: `d0dd22a0` (merge, 2026-12-04) is 2 commits ahead of `a6211b35`, the diff
  touching only `CLAUDE.md`. Knowledge main `752bf465` (2026-12-05) added six CH rows to
  `inst/method/baselines.csv`; the GR rows are unchanged. GR `spawn_mad_min` 0.2 is kept there on
  "peak-spawning flows of 0.21 and 0.25 m3/s in that 3 m channel (rows 1224, 1225); spawning flows
  from 0.096 m3/s (row 1223); none of them is a MAD".
- `data-raw/query_width_mad_equivalent.R` reads the width minima from `default`'s thresholds file
  (`cfg$files$parameters_habitat_thresholds$path`), so after the edit it converts 3 m without a
  code change; it needs `fresh_default` with modelled widths and fwapg discharge on the host.
- Statements of the old values outside the touched files: `research/habitat_thresholds.md:28`
  (table, `default` 0.0349 against `default_tuned` 0.0549), `tests/testthat/test-lnk_config.R:471`
  (default-vs-tuned diff list), `test-lnk_config.R:481` (#307 MAD test, GR `spawn_mad_min` 0.2),
  `inst/extdata/configs/default_mad/README.md:14` (GR spawning 4 m → 0.20),
  `inst/extdata/configs/default/README.md:14,30`. History lines (NEWS 794, RUNBOOK 2251) stay.
  `vignettes/pars-habitat-connectivity.Rmd:99` prints its cached run's values (move 12's rebuild,
  PR #586), left as the issue says.
- `README.md`: lines 36–42 print `lnk_config("default")`'s BT and GR thresholds (moves);
  lines 50–59 print a PARS rollup taken 2026-10-30 (#403) at older code; the figure
  (`data-raw/readme_figure.R`) is BT only.
- `rules.yaml` carries no threshold number but `rear_lake_ha_min` (GR NA), so no rules rebuild.
- m4 holds `score480_default` (built at `7ddccb74`; `R/lnk_discharge.R`, `R/lnk_log.R`,
  `R/lnk_preflight_discharge.R` and `data-raw/habitat_variants_build.R` changed since), so the
  variants harness would not reuse it as this branch's base. The harness refuses ladder rows
  (a `column`) since #480 but classifies bundle variants, and `lnk_config()` takes a directory
  path, so the "before" is a scratch bundle holding main's thresholds (Phase 2, from the Plan
  review).
- The issue body's "since each hashes `default`'s `config.yaml`" (above): `config_hash` hashes the
  thresholds file's own bytes too (`R/lnk_log.R`); the conclusion holds.
- `data-raw/barriers_seed.R` refuses a source build whose `config_hash` is not the bundle's now,
  so it cannot seed `zz583_after` from a build at main.
- GR is present in 83 groups under `default`'s presence table; PARS and NATR among them.

## Resume, 2026-12-06 (m4, link `a8b4bd19` on origin/main `ea11aec8`)

- Nothing the plan names moved on main since the park; no merge needed.
- Gate answers in #583's body (OWNER): 1 yes to both GR values; 2 keep `spawn_mad_min` 0.2;
  3 "#588 folded in, chinook spawning MAD floor: 0.5 m3/s". Answer 3 named no plan decision and
  disagreed with #588 (which moves **rearing** 0.28 → 0.5 and leaves spawning 0.46), so it was
  asked: the owner chose rearing 0.28 → 0.5.
- knowledge merged #588's evidence at `cd0208c4` (knowledge PR #367, 2026-12-05). Its CH
  `rear_mad_min` row reads 0.5, `link_version` `proposed`; its six GR rows are byte-identical to
  `d0dd22a0` and to main `78bbd2ab` (md5 of the GR lines equal). One commit cited for both.
- `members_check.sh` for batch 43: `FREE #580`.
- The fill (`thresholds_knowledge_fill.R`) moved only GR `spawn_channel_width_min` 4 → 3 in
  `default_tuned`; CH `rear_mad_min` stays knowledge's fitted 0.75 there.
- `config_check.R` (both trees): `lnk_config_verify()` 0 drift rows in all eight bundles before and
  after; tokens unchanged in all; `config_hash` moved for `default`, `default_mad`,
  `default_minimal`, `default_parent`, `default_tuned`, and not for `bcfishpass`,
  `default_extrabreaks`, `default_rearbreaks` (`config_before.csv`, `config_after.csv`).
- `rules_check.R`: `default`, `default_tuned` and the top-level sample's rules bodies identical when
  rebuilt from the new thresholds.
- The provenance `path: inst/extdata/parameters_habitat_thresholds.csv` in `default/config.yaml` is
  kept: it names the upstream file's path in fresh (beside `upstream_version: fresh@v0.33.0`, and
  the same in `bcfishpass`, `default_extrabreaks`, `default_rearbreaks`); no code reads a
  provenance entry's `path`.
- The new GR/CH pin and the default-vs-tuned list both fail on a GR width put back to 4 (mutation,
  file restored by checksum).
- Grep hits kept: `CLAUDE.md:1060`, `NEWS.md:794`, `RUNBOOK.md:2251` (history of #307); the frozen
  `bcfishpass`, `default_extrabreaks`, `default_rearbreaks` copies; `planning/backlog.md`'s move-33
  lines; `vignettes/pars-habitat-connectivity.Rmd:99` (its cached run, owed); new text stating the
  old values as history ("was", "until #583", "converted from its earlier 4 m width") in the bundle
  READMEs, `config.yaml`, the test comment and both research files;
  `research/habitat_discharge_scoring.md:27` and `research/habitat_discharge.md:45` are false
  positives (`GR's P95 is 114 m`; KO's AMEC flows).
- Phase 2 pricing (minutes of each group's newest finished `fresh_default.log` row, the 0.78.2
  provincial run `20261103_163715-269b585a`; closure plus one level of the line rule): PARS 7
  groups 18.8 min; groups holding both GR and CH: SWIR 2 / 2.8, CAMB 1 / 3.0, GLAR 3 / 4.0, …,
  TESR 6 / 11.5, MSKE 9 / 41.4. Yukon records are thin (GR+CH locations: TESR 20+15, GLAR 42+10,
  SWIR 16+3, JENR 6+3, UJER 3+2), so focal = PARS plus TESR's closure (TESR, GLAR, JENR, SWIR,
  UJER; NAHR added by the line rule): about 30 min of provincial modelling.

- origin/main moved during the build (0.106.1, #566's tiles trial; #589's sweep, which folded #588
  into batch 43 as the owner's answer did). Merged at `33637b1f`; no file this move edits moved but
  `NEWS.md`, `CLAUDE.md`, `planning/backlog.md`. The sweep's Touches line forecasts a separate
  `data-raw/logs/chinook_default_588/`; one build paid for both, so #588's evidence is in
  `grayling_default_580/`.
- `research/habitat_thresholds.md` reached 3,534 prose words with the new sections (research check
  limit 3,000); the register section moved to a new topic file, `research/habitat_baselines.md`,
  and `habitat_thresholds.md` ends at 2,999.
- The build: 61.4 min base and three variants, plus a 7.4 min `default_mad_before` pass; the
  harness's base re-classify matched the base digest in both. `score583_*` and
  `working_score583_*` dropped after `e84b814f`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `trace.sql`: column reference "sp" is ambiguous (PL/pgSQL variable against the column) | Qualify the columns with the table alias in the UPDATE |
| Full suite: `test-thresholds_knowledge_fill.R` expected `GR:rear_gradient_max` among filled cells | It reads `default`'s real file; GR now equals the fit, so the cell left the list |
