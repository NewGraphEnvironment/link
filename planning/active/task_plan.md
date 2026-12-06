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

- **Evidence commit** (superseded at the resume by `cd0208c4`, below). The knowledge repository's grayling baseline merged at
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

- **Decision 1 (owner, plan gate 2026-12-06, #583 body):** yes to both values: GR
  `rear_gradient_max` 0.0349 → 0.0549 and `spawn_channel_width_min` 4 → 3. This takes knowledge's
  reading of the gradient over link's #480 use-rate read (367 km added in PARS, 0 of 48 GR
  locations expected); `research/habitat_thresholds.md` says so.
- **Decision 2 (owner, plan gate 2026-12-06):** keep GR `spawn_mad_min` 0.2, as a kept placeholder
  (no longer width-converted: link's retired observed GR spawning floor was 0.96 m³/s, and the
  register's 0.21 / 0.25 m³/s are spawning-time flows, not MAD). `default_tuned` and `default_mad`
  move no GR spawning; their GR rearing moves. `default`'s `cw` and `mad` stop testing one stream
  size two ways for GR spawning, which the bundle README says.

- **Decision 3 (owner, plan gate 2026-12-06, then asked at the resume):** #588 folded in. The
  gate's answer read "chinook spawning MAD floor: 0.5 m3/s", which disagreed with #588; asked at the
  resume, the owner chose **CH `rear_mad_min` 0.28 → 0.5** as #588 proposes; `spawn_mad_min` stays
  0.46. `default_tuned` keeps its fitted 0.75 (the fill overwrites it with knowledge's pick).
  Under `cw` (`default`'s groups) the rearing MAD is not read; it moves CH rearing under `mad`
  (`default_mad`). The PR closes #588 too.
- **Evidence commit, revised at the resume (mechanism):** cite knowledge's register at
  `cd0208c48773e531941cf227bfc6959d1608a900` (merge of knowledge PR #367, 2026-12-05), which holds
  CH's proposed rearing MAD and GR's six rows byte for byte as merged at `d0dd22a0` (md5 of the GR
  rows equal at both and at main `78bbd2ab`). One commit for both species.

## Phase 1: `default`'s GR row from the evidence, and `default_tuned` re-filled (batch 43, #580; one commit)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 583 583-backlog-move-33-grayling-s-default-thres --batch 43` (T from `soul_published_tree`); on a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop
- [x] Read the owner's answers first: the issue body's last `### Answered at the plan gate` subsection; record each under "Decided at the gate", take it out of `## Open decisions`, and ask what is still listed before this phase
- [x] Edit `inst/extdata/configs/default/parameters_habitat_thresholds.csv`'s GR row: `rear_gradient_max` 0.0549, `spawn_channel_width_min` 3, `spawn_mad_min` 0.2 kept (decision 2); its CH row: `rear_mad_min` 0.5 (decision 3, #588); every other cell and every other row byte for byte (`git diff --word-diff` shows only those cells; the file survives `thresholds_knowledge_fill.R`'s read-write round trip)
- [x] `inst/extdata/configs/default/config.yaml`: the thresholds entry's `checksum:` (sha256 of the new file), its `source:` text naming GR's and CH's values from the knowledge register at `cd0208c4` (#580, #588), `synced:` today; nothing else in the file moves
- [x] `lnk_config_verify()` clean for every shipped bundle; `lnk_vocabulary_resolve()` gives the same four tokens for `default`, `default_minimal`, `default_parent`, `default_mad` and `default_tuned` before and after (no vocabulary row); `config_hash` moves for each, recorded in the evidence dir
- [x] Rules unchanged: for `default` and `default_tuned`, `lnk_rules_build(<bundle dimensions.csv>, to = tempfile(), thresholds = <bundle thresholds>)` and diff its body (without the `# Generated:` line) against the bundle's `rules.yaml`, and the same for the top-level sample; empty. Reason: thresholds reach rules only through `rear_lake_ha_min` and, where `rear_wetland_flow = gradient`, `rear_gradient_max` (`R/lnk_rules_build.R`); GR has `rear_lake_ha_min` NA, `rear_wetland` `no`, `rear_wetland_flow` `free`. Nothing regenerated in place
- [x] Re-fill `default_tuned` (the steps under "`default_tuned` re-filled" below) before the tests, in this commit
- [x] Tests (also `test-thresholds_knowledge_fill.R`'s changed-cell list, which reads `default`'s real file and lost `GR:rear_gradient_max`): `test-lnk_config.R`'s default-vs-tuned list loses `GR,rear_gradient_max`, and its `CH,rear_mad_min` row reads 0.5 against 0.75; the #307 MAD test reads GR `spawn_mad_min` per decision 2, and its title stops claiming GR's is width-converted if 0.2 is kept; a test pinning `default`'s GR row to the register's six values and CH's six at `cd0208c4`; `devtools::test()` green
- [x] Docs: `inst/extdata/configs/default/README.md` (its MAD-minima bullet and the thresholds row of its file table, both naming GR's 4 m → 0.20); `inst/extdata/configs/default_mad/README.md` (its GR 4 m → 0.20 sentence); `default/config.yaml`'s thresholds `source:` ("converted from the width minima" no longer true for GR if 0.2 is kept), and its `path:` naming `inst/extdata/parameters_habitat_thresholds.csv`, which does not exist (correct it, or say in findings why provenance keeps it); `README.md`'s threshold print (rows from `lnk_config("default")` at the branch, pasted from a real run); `research/habitat_discharge.md` (GR rows of its minima table, the "width-converted, #307" column header, the conversion paragraph, the header's `**Verified:**`); `research/habitat_thresholds.md` (the GR row of the knowledge table, and the #480 tables whose `default` column holds GR at 0.0349: date them as built before this move)
- [x] CH docs: every statement of CH's 0.28 rearing MAD in force (`research/habitat_discharge.md`, the bundle READMEs, `README.md`'s threshold print if it shows CH) says 0.5, sourced to Woll 2015 through the register
- [x] Grep, its output empty but for listed history lines (NEWS, RUNBOOK history, `CLAUDE.md` status blocks, the move-33 lines of `planning/backlog.md`, the frozen `bcfishpass` / `default_extrabreaks` / `default_rearbreaks` copies, the vignette): `git grep -n -E '0\.0349|3\.49 ?%|0\.28\b|GR[^|]{0,60}(4 m|0\.20?\b)' -- . ':!planning/archive' ':!data-raw/logs'`; each hit kept is named in `findings.md` with its reason

### `default_tuned` re-filled (same commit as Phase 1)

- [x] `Rscript data-raw/thresholds_knowledge_fill.R` at the pinned tag and md5; the diff of `inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv` is GR `spawn_channel_width_min` 4 → 3 and nothing else (CH's `rear_mad_min` stays knowledge's fitted 0.75); log copied into `data-raw/logs/grayling_default_580/`
- [x] `inst/extdata/configs/default_tuned/config.yaml`: thresholds `checksum:` and `synced:`; its `description:` and `inst/extdata/configs/default_tuned/README.md` say GR spawning's width is `default`'s 3 (not read under `mad`)
- [x] `test-lnk_config.R`'s default-vs-tuned list holds exactly the expected rows; `lnk_config_verify()` clean

## Phase 2: One measured build (evidence in `data-raw/logs/grayling_default_580/`)

- [x] (Route (c) taken: the harness took both scratch bundles by path; a fourth variant, `default_mad_before`, gives `mad` its own before.) Groups: PARS (the vignette's and README's group) and one group holding both GR and CH outside the Peace (so CH rearing under `mad` is measured too; else a GR group outside the Peace plus the cheapest CH group), the cheapest by its closure plus one level of the line rule (`study_area_wsgs.R`, `--line-added`), priced from the last provincial run's group minutes; the pick and its cost in `findings.md`
- [x] Route (c): on the branch, `habitat_variants_build.R --base=default` over that closure into `score583_*` (its own `--prefix` and `--working-prefix`, never another session's schemas), with bundle variants: `default_before`, a scratch bundle outside the repo (`extends:` the branch's `default` by absolute path, holding main's thresholds file bytes, `git show origin/main:inst/extdata/configs/default/parameters_habitat_thresholds.csv`), and `default_mad` (shipped). Check first that the harness accepts the scratch bundle (`lnk_config()` takes a directory path; `bundle_cfg()` requires the base's species, override files and cut / acc / grad tokens). Only if it refuses: two closure builds (`zz583_before` from a `git worktree` of `origin/main`, `zz583_after` on the branch), compared by line and start measure, with the PSCIS tie named as a possible non-GR difference
- [x] Compare: the harness asserts segments and access equal by construction; every species but GR identical in habitat flags between base and `default_before` under `cw`, and every species but GR and CH under `mad`; GR spawning and rearing km and CH rearing km per group under `default_before`, `default` and `default_mad` (CH expected to move only under `mad`) (against #480's PARS `default_mad` 1,588 km / `default_tuned` 1,828 km rearing, the same GR row on `mad`); `mapping_code_gr` changes counted
- [x] Band trace per segment: km of GR rearing gained or lost on segments whose gradient is in (0.0349, 0.0549], km of GR spawning on segments whose modelled width is in [3, 4), and every changed segment outside its band listed and named as a rearing cluster joining or splitting (or explained); no unexplained km
- [x] Use rate of the added GR habitat (the harness score, size-adjusted, in sample), beside #480's 0 of 48
- [x] Stamp (`lnk_stamp()`, fresh version and sha, fwapg, loads), the commands, the CSVs and SQL, and a `README.md` indexing them; drop the `score583_*` schemas and the scratch bundle after the evidence is committed (named in `progress.md`)
- [x] `research/habitat_baselines.md` (new: `habitat_thresholds.md` stood at 2,977 of the research check's 3,000 words), pointers from `habitat_thresholds.md` and `habitat_discharge.md` (the MAD side): what moved, with the numbers and the evidence dir; `**Verified:**` dated

## Phase 3: Release text and wrap

- [x] NEWS bullet under the development heading (no version change; PR body `Bump: minor`, as a `config_hash`-moving release); cite #580, #588 and the register at `cd0208c4`
- [x] `CLAUDE.md` status block (date, what landed, owed, facts not worth re-deriving)
- [ ] `/code-check branch` (three-round floor), then `/planning-archive`, then `/gh-pr-push` with `Closes #580`, `Closes #588` and `Closes #583`

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changed); move 17's re-model moves every `default`-family group to the new `config_hash`
- [ ] `README.md`'s PARS rollup re-taken from the README's own code once move 17's provincial `default` run has re-modelled PARS
- [ ] The PARS vignette re-cached (`data-raw/wsg_vignette_data.R`): its `default` panel prints GR at 0.0349 and 4 (`vignettes/pars-habitat-connectivity.Rmd`) until then
- [ ] Tell the knowledge repository its two proposed GR rows and CH's rearing MAD are in `default` at the release (its register's `link_version` column reads `proposed` for them); drafted in the PR body, sent on the owner's word

## Validation

- [x] Tests pass (full suite 2026-12-06: 7,840 pass, 1 fail fixed in `test-thresholds_knowledge_fill.R`, 11 skip)
- [x] `/code-check branch`: 8 rounds, ended on an enumeration (round 5: 103 statements, every current copy of the 7 changed facts); round 4 found a defect inside round 3's fix
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the thresholds diff is exactly the decided cells (word diff); `lnk_config_verify()`
clean for every bundle; tokens unchanged and `config_hash` moved, both printed; the fill's diff is
the expected cells only; the measured build shows only GR habitat moving, each change in its band.
