# Task: Backlog move 47: `default_tuned`'s description names the flow its values were tuned on (#650)

`default_tuned`'s `config.yaml`, `README.md` and `research/habitat_thresholds.md` say its values were tuned on
fwapg's discharge. The tune reads wet's: knowledge's evidence build takes each visit's mean annual discharge from
`discharge.fwa_v1_segment_monthly` (wet's annual pick, `historical`, month 0), with a parent fallback for a segment
with no flow of its own (knowledge's `R/link_flow.R`). The batch (batch 62, member #641) is one PR: say the values
were tuned on the minimal network's segments with wet's mean annual discharge, and keep what still differs.

## Decided at the gate

- No decision to take (issue body, "Decided at the gate"). Move 44 (PR #648, `default_tuned_xing`) has merged, so the
  batch edits `default_tuned` after it, as the move waited for.
- An edit to `default_tuned`'s `config.yaml` moves the `config_hash` of `default_tuned` and of `default_tuned_xing`
  (it hashes every `config.yaml` on the extends chain); no output token moves. The README and research file are not
  hashed. Earlier builds of both bundles read as another bundle until re-modelled (the export still ships their
  habitat, without the bundle's `config/` files and with the model read as NA).
- Three passages describing the scored link build, which did read fwapg's discharge (`default_minimal_mad`'s README,
  `research/minimal_network.md`, `RUNBOOK.md`), are true and stay.

## Phase 1: Batch 62, `default_tuned`'s description names the flow (member #641)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" origin 650 650-backlog-move-47-default-tuned-s-descript --batch 62` (T from `soul_published_tree`) prints `FREE #641`
- [x] `inst/extdata/configs/default_tuned/config.yaml`, `description:` last paragraph: "The values were tuned on the minimal network's segments with wet's mean annual discharge; this bundle runs them on the full network, on wet's annual pick with main stems filled." Keep "Evidence: research/habitat_thresholds.md."
- [x] Same file, the `discharge_source` comment: replace "knowledge's floors were tuned on fwapg's discharge; where both value a location they agree, and wet covers groups fwapg does not" with the remaining differences only: knowledge's evidence falls back to the parent line's flow where this bundle fills edge 1250 lines from neighbours on the same line; knowledge's flow read (`knw_link_flow()`) keeps a 0 m3/s as a value where link reads it as none (`nullif(q_m3s, 0)`, `R/lnk_discharge.R:236`); say it of that function, not of the evidence build in general. Leave out wet's load vintage (no readable source). Keep the cites (link#331, link#480) and the load script.
- [x] `inst/extdata/configs/default_tuned/README.md` last paragraph: knowledge tuned on the minimal network's segments and wet's discharge; this bundle classifies the full network on wet's annual pick with main stems filled; name the same remaining differences (parent fallback against link's fill; 0 m3/s, see the verify line; no load vintage) and that the scored build had every group on `cw`.
- [x] `research/habitat_thresholds.md` line 35 ("What the values were tuned on"): wet's discharge on `default`'s minimal network, not fwapg's; keep the run id and the knowledge#348 / #349 pointers; re-date the `**Verified:**` line (2026-12-21, this sentence). Net word change at or below 0 (the file reads 2,999 of 3,000 words).
- [x] Verify the knowledge-side claims before writing them: `R/link_flow.R` (annual pick `pick`, `historical`, month 0, parent fallback) and 0 m3/s: the review read `knw_link_flow()` as keeping a 0 (no zero filter at `link_flow.R:38-84`) while `knowledge/R/compare_rules.R:609` does `nullif(q.q_m3s, 0)`; word it for `knw_link_flow()` only. The load's date has no readable source: leave it out.
- [x] The `**Verified:**` line: put the new date first (`research_check.sh` reads the first ISO date), keep the older dated sub-verifications only as far as the word budget allows, and cut words elsewhere on that line or line 35 to pay for the additions.
- [x] `grep -rn -i "fwapg" inst/extdata/configs/default_tuned research/habitat_thresholds.md`: no remaining statement that the values were tuned on fwapg's discharge (`config.yaml`'s "not fwapg's ... which `default` and `bcfishpass` keep", and line 42's "its 0 read as no value", describe link and stay).
- [x] `bash "$T/skills/_shared/research_check.sh" research/habitat_thresholds.md` reads `OK`
- [x] Config hash: `lnk_config("default_tuned")` and `lnk_config("default_tuned_xing")` still load; the moved `config_hash` of both goes in the PR body (`Bump: patch`; `/gh-pr-merge` writes NEWS)
- [x] `devtools::test()` passes (no test pins the description text or a `default_tuned` `config_hash`; the `provenance:` block checksums the CSVs and `rules.yaml`, not `config.yaml`; no token moves)

## Owed at the end (reported, done after merge)

- [ ] `default_tuned` and `default_tuned_xing` builds made before this merge read as another bundle until re-modelled, move 44's BULK and MORR trial included; re-model on the operator's word
- [ ] The pre-run gate before the next provincial run: `data-raw/pretest_inputs.csv` maps every bundle `config.yaml` to the gate inputs, so this description-only edit voids the gate record for `default_tuned` and `default_tuned_xing` (review round 3)

## Validation

- [x] Tests pass (8,302 passed, 0 failed, 10 skipped, with fresh 0.61.3 from a scratch library)
- [ ] `/code-check` clean (once over the branch, `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] Done when: none of the three files says the values were tuned on fwapg's discharge, the research check reads `habitat_thresholds.md` `OK`, and the suite passes
