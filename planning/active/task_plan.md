# Task: Backlog move 33: Grayling's default thresholds from the evidence (#583)

**If we do it:** `default`'s grayling rearing gradient and spawning width rest on the evidence the
knowledge repository gathered, each recorded with what it rests on, before the provincial runs read
`default`. **If we never do:** they stay as set to get the work started, and rearing stops at 3.49 %
where the grayling catch rate holds to 5.49 %.

One batch (43), one member: #580 (rearing gradient 0.0349 → 0.0549, spawning width 4 → 3 in
`default`'s GR row; the other four GR values stay). One PR.

## Decided at the gate

No plan gate ran in this pane: a `/coordinator` dispatched this `park review` (claim
`dispatch:link_583`, lease recorded), so the gate is the coordinator's plan gate at the resume.
What the plan settles itself (mechanism, decided here and named for the review):

- **Evidence commit.** The knowledge repository's grayling baseline merged at
  `d0dd22a01dff7dfeb9fcebb57cba3680a14a24e7` (2026-12-04), two commits after the branch commit
  #580 cites (`a6211b35`), touching only that repository's `CLAUDE.md` between them. Every cite
  (`config.yaml` provenance, the bundle README, `research/`, NEWS) names `d0dd22a0`'s
  `inst/method/baselines.csv` and `research/grayling_habitat.md` ("The baseline we propose").
  Its main (`752bf465`, read 2026-12-05) has added CH rows to the register and left the six GR
  rows byte for byte as merged.
- **`default_tuned`.** Re-run `data-raw/thresholds_knowledge_fill.R` and commit its output and
  checksum, rather than keep 4 there: knowledge's v0.7.0 table holds GR spawning as
  `no_response`, so by the script's rule `default_tuned` carries `default`'s spawning width; its
  GR rearing gradient is already the fitted 0.0549. Under `mad` (every group in `default_tuned`)
  the width is not read, so no `default_tuned` output moves unless `spawn_mad_min` moves.
- **Checksums by hand**, as #572 did: `regen_provenance.R` would also move `bcfishpass`'s
  entries. Only the `checksum:` line of the thresholds entry moves in each `config.yaml`
  (`shape_checksum` unchanged: same columns), plus the provenance `source:` text and `synced:`.
- **README rollup left as it is.** `README.md`'s threshold print is `lnk_config()` output and is
  updated; its PARS rollup was taken on 2026-10-30 (#403) and is already at older code, so it is
  re-taken from the README's own code after move 17's provincial `default` run (owed below), not
  patched with one row from a scratch build.
- **`research/habitat_thresholds.md`'s table** (GR rearing gradient, `default` 0.0349 against
  `default_tuned` 0.0549) and **`test-lnk_config.R`'s default-vs-tuned diff list** are updated in
  the same commit as the value; neither is in the batch's Touches line, both state the value.
- **Measured build route** (from the Plan review): one base build on the branch, plus bundle variants
  re-classified on its segmentation by `data-raw/habitat_variants_build.R` (Phase 2), not two closure
  builds: two full runs are not promised bit-identical (the harness header says so), and a second
  build would mix that into the comparison.
- **`default` and `default_tuned` change in one commit**: `test-lnk_config.R`'s default-vs-tuned list gains a
  `GR,spawn_channel_width_min,3,4` row between them, so the suite is green only with both.

## Open decisions

1. **The owner's yes to the two values** (#580): GR `rear_gradient_max` 0.0349 → 0.0549
   (grounded in the register: the catch rate in the electrofishing records holds to 5.49 % and
   falls at 5.49–8 %, 2 of 152 visits; partly the same visits the tuning scores, so not
   independent). **Against it, link's own read:** in #480's build the GR rearing `default_tuned`
   adds over `default` in PARS (in sample, mixed with the switch to `mad`) was 367 km holding 0
   GR locations where 48 were expected at the core's rate, read as "unused: against the gradient
   loosening" (`research/habitat_thresholds.md`, `data-raw/logs/default_tuned_480/`); it is one of
   the three picks link disagrees with knowledge on. Adopting 0.0549 in `default` takes knowledge's
   reading over link's; the research file says so. And
   `spawn_channel_width_min` 4 → 3 (placeholder: one constructed channel averaging 3.0 m drew
   spawners; no source gives a minimum). Nothing is edited before this answer.
2. **`spawn_mad_min` for GR: keep 0.2, or reconvert from 3 m.** 0.2 is #307's conversion of the
   old 4 m width. **Recommended: keep 0.2**, as a kept placeholder: the register's flows (0.21
   and 0.25 m³/s peak spawning in that 3 m channel) are spawning-time freshet flows, not MAD, so
   they do not ground it either way; but link's retired observed floor for GR spawning was 0.96
   m³/s (`research/habitat_discharge.md`), so 0.2 already sits far below where grayling were
   recorded spawning, and a 3 m reconversion would only push it lower on a placeholder width.
   Under either answer GR rearing under `mad` moves (the gradient is read there too).
   Consequence of keeping: `default_mad` and
   `default_tuned` (every group on `mad`) move no GR spawning (their GR rearing still moves); `default`'s `cw` and `mad` stop
   testing one stream size two ways for GR spawning, which the bundle README says. Consequence
   of reconverting: Phase 1 runs `data-raw/query_width_mad_equivalent.R --species=GR` (median
   MAD at 3 m, floored to two significant figures, into `data-raw/logs/grayling_default_580/`),
   the value lands in `default` and, through the fill, `default_tuned`, and Phase 2's `default_mad` variant
   shows GR spawning under `mad` moving too.

## Phase 1: `default`'s GR row from the evidence, and `default_tuned` re-filled (batch 43, #580; one commit)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 583 583-backlog-move-33-grayling-s-default-thres --batch 43` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop
- [ ] Read the owner's answers first: the issue body's last `### Answered at the plan gate` subsection; record each under "Decided at the gate", take it out of `## Open decisions`, and ask what is still listed before this phase
- [ ] Edit `inst/extdata/configs/default/parameters_habitat_thresholds.csv`'s GR row: `rear_gradient_max` 0.0549, `spawn_channel_width_min` 3, `spawn_mad_min` per decision 2; every other cell and every other row byte for byte (`git diff --word-diff` shows only those cells; the file survives `thresholds_knowledge_fill.R`'s read-write round trip)
- [ ] `inst/extdata/configs/default/config.yaml`: the thresholds entry's `checksum:` (sha256 of the new file), its `source:` text naming GR's values from the knowledge register at `d0dd22a0` (#580), `synced:` today; nothing else in the file moves
- [ ] `lnk_config_verify()` clean for every shipped bundle; `lnk_vocabulary_resolve()` gives the same four tokens for `default`, `default_minimal`, `default_parent`, `default_mad` and `default_tuned` before and after (no vocabulary row); `config_hash` moves for each, recorded in the evidence dir
- [ ] Rules unchanged: for `default` and `default_tuned`, `lnk_rules_build(<bundle dimensions.csv>, to = tempfile(), thresholds = <bundle thresholds>)` and diff its body (without the `# Generated:` line) against the bundle's `rules.yaml`, and the same for the top-level sample; empty. Reason: thresholds reach rules only through `rear_lake_ha_min` and, where `rear_wetland_flow = gradient`, `rear_gradient_max` (`R/lnk_rules_build.R`); GR has `rear_lake_ha_min` NA, `rear_wetland` `no`, `rear_wetland_flow` `free`. Nothing regenerated in place
- [ ] Re-fill `default_tuned` (the steps under "`default_tuned` re-filled" below) before the tests, in this commit
- [ ] Tests: `test-lnk_config.R`'s default-vs-tuned list loses `GR,rear_gradient_max` and gains nothing; the #307 MAD test reads GR `spawn_mad_min` per decision 2, and its title stops claiming GR's is width-converted if 0.2 is kept; a test pinning `default`'s GR row to the register's six values at `d0dd22a0`; `devtools::test()` green
- [ ] Docs: `inst/extdata/configs/default/README.md` (its MAD-minima bullet and the thresholds row of its file table, both naming GR's 4 m → 0.20); `inst/extdata/configs/default_mad/README.md` (its GR 4 m → 0.20 sentence); `default/config.yaml`'s thresholds `source:` ("converted from the width minima" no longer true for GR if 0.2 is kept), and its `path:` naming `inst/extdata/parameters_habitat_thresholds.csv`, which does not exist (correct it, or say in findings why provenance keeps it); `README.md`'s threshold print (rows from `lnk_config("default")` at the branch, pasted from a real run); `research/habitat_discharge.md` (GR rows of its minima table, the "width-converted, #307" column header, the conversion paragraph, the header's `**Verified:**`); `research/habitat_thresholds.md` (the GR row of the knowledge table, and the #480 tables whose `default` column holds GR at 0.0349: date them as built before this move)
- [ ] Grep, its output empty but for listed history lines (NEWS, RUNBOOK history, `CLAUDE.md` status blocks, the move-33 lines of `planning/backlog.md`, the frozen `bcfishpass` / `default_extrabreaks` / `default_rearbreaks` copies, the vignette): `git grep -n -E '0\.0349|3\.49 ?%|GR[^|]{0,60}(4 m|0\.20?\b)' -- . ':!planning/archive' ':!data-raw/logs'`; each hit kept is named in `findings.md` with its reason

### `default_tuned` re-filled (same commit as Phase 1)

- [ ] `Rscript data-raw/thresholds_knowledge_fill.R` at the pinned tag and md5; the diff of `inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv` is GR `spawn_channel_width_min` 4 → 3 (and `spawn_mad_min` if decision 2 reconverts) and nothing else; log copied into `data-raw/logs/grayling_default_580/`
- [ ] `inst/extdata/configs/default_tuned/config.yaml`: thresholds `checksum:` and `synced:`; its `description:` and `inst/extdata/configs/default_tuned/README.md` say GR spawning's width is `default`'s 3 (not read under `mad`)
- [ ] `test-lnk_config.R`'s default-vs-tuned list holds exactly the expected rows; `lnk_config_verify()` clean

## Phase 2: One measured build (evidence in `data-raw/logs/grayling_default_580/`)

- [ ] Groups: PARS (the vignette's and README's group) and one GR group outside the Peace drainage (Liard or Yukon), the cheapest by its closure plus one level of the line rule (`study_area_wsgs.R`, `--line-added`), priced from the last provincial run's group minutes; the pick and its cost in `findings.md`
- [ ] Route (c): on the branch, `habitat_variants_build.R --base=default` over that closure into `score583_*` (its own `--prefix` and `--working-prefix`, never another session's schemas), with bundle variants: `default_before`, a scratch bundle outside the repo (`extends:` the branch's `default` by absolute path, holding main's thresholds file bytes, `git show origin/main:inst/extdata/configs/default/parameters_habitat_thresholds.csv`), and `default_mad` (shipped). Check first that the harness accepts the scratch bundle (`lnk_config()` takes a directory path; `bundle_cfg()` requires the base's species, override files and cut / acc / grad tokens). Only if it refuses: two closure builds (`zz583_before` from a `git worktree` of `origin/main`, `zz583_after` on the branch), compared by line and start measure, with the PSCIS tie named as a possible non-GR difference
- [ ] Compare: the harness asserts segments and access equal by construction; every species but GR identical in habitat flags between base and `default_before`; GR spawning and rearing km per group under `default_before`, `default` and `default_mad` (against #480's PARS `default_mad` 1,588 km / `default_tuned` 1,828 km rearing, the same GR row on `mad`); `mapping_code_gr` changes counted
- [ ] Band trace per segment: km of GR rearing gained or lost on segments whose gradient is in (0.0349, 0.0549], km of GR spawning on segments whose modelled width is in [3, 4), and every changed segment outside its band listed and named as a rearing cluster joining or splitting (or explained); no unexplained km
- [ ] Use rate of the added GR habitat (the harness score, size-adjusted, in sample), beside #480's 0 of 48
- [ ] Stamp (`lnk_stamp()`, fresh version and sha, fwapg, loads), the commands, the CSVs and SQL, and a `README.md` indexing them; drop the `score583_*` schemas and the scratch bundle after the evidence is committed (named in `progress.md`)
- [ ] `research/habitat_thresholds.md` (and `habitat_discharge.md` for the MAD side): what moved, with the numbers and the evidence dir; `**Verified:**` dated

## Phase 3: Release text and wrap

- [ ] NEWS bullet under the development heading (no version change; PR body `Bump: minor`, as a `config_hash`-moving release); cite #580 and the register at `d0dd22a0`
- [ ] `CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)
- [ ] `/code-check branch` (three-round floor), then `/planning-archive`, then `/gh-pr-push` with `Closes #580` and `Closes #583`

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changed); move 17's re-model moves every `default`-family group to the new `config_hash`
- [ ] `README.md`'s PARS rollup re-taken from the README's own code once move 17's provincial `default` run has re-modelled PARS
- [ ] The PARS vignette re-cached (`data-raw/wsg_vignette_data.R`): its `default` panel prints GR at 0.0349 and 4 (`vignettes/pars-habitat-connectivity.Rmd`) until then
- [ ] Tell the knowledge repository its two proposed GR rows are in `default` at the release (its register's `link_version` column reads `proposed` for them); drafted in the PR body, sent on the owner's word

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the thresholds diff is exactly the decided cells (word diff); `lnk_config_verify()`
clean for every bundle; tokens unchanged and `config_hash` moved, both printed; the fill's diff is
the expected cells only; the measured build shows only GR habitat moving, each change in its band.
