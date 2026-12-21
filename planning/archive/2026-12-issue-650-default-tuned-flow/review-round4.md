## Checklist read
- code-check.md: Mechanisms "One fact derived twice" and "A proxy is not the property" (re-read against the three folded fixes); standalone "Documentation Staleness". The R, shell, spatial and Python checklists do not apply (no code changed; only prose, one plan checkbox).

Checked against sources:
- `bash soul/skills/_shared/research_check.sh research/habitat_thresholds.md`: `words=2997 ... OK` (under 3,000).
- knowledge#348 (`gh issue view 348`): title "Retune the published flow thresholds on wet's discharge, on the minimal network"; its first Proposed step is "measure first whether the evidence must apply the main-stem fill itself ... `knw_link_flow()` gains the fill only if it must".
- `data-raw/pretest_inputs.csv:119-122`: `inst/extdata/configs/{config}/config.yaml` maps to inputs `any`, `segments`, `observations` and `dams` ("pipeline knobs").

## Findings

None. Verdicts, each read in its full paragraph:

1. **research/habitat_thresholds.md:35, "knowledge#348 retunes on wet's discharge, #349 on the full network."** Correct. It matches #348's title word for word and no longer asserts the fill, which #348 treats as conditional. It has an antecedent: the same paragraph says the values were tuned with wet's annual discharge as `knw_link_flow()` reads it, and that `default_tuned` runs on the full network with main stems filled. The sentence makes no contradictory claim about the fill. The `**Verified:**` line was not touched, and the file is 2,997 words, under the limit.
2. **inst/extdata/configs/default_tuned/README.md:31, closing "wet covers groups fwapg does not." dropped.** Correct. The paragraph now reads "Two differences ...: knowledge tuned on the minimal network's segments; this bundle classifies the full network. Both read wet's mean annual discharge ..., but knowledge's flow read gives ... its parent line's and keeps a 0 ...; this bundle fills main stems along the network and reads 0 as none. The research doc ... has the per-row evidence." fwapg appears nowhere, so no sentence is left without an antecedent. The sentence is still kept in config.yaml, where it follows "not fwapg's". The markdown is intact (the table rows above it and the "When the table moves" heading below it are unchanged).
3. **planning/active/task_plan.md Owed item.** Correct. `data-raw/pretest_inputs.csv:119-122` maps every bundle `config.yaml` to the gate inputs, as the item says. `default_tuned_xing` extends `default_tuned`, and round 3 confirmed that `pretest_changed_link()` keeps a bundle's file when the bundle is on the run's `extends:` chain. The checkbox is still unchecked, which is right because the item is owed after the merge.

No new contradiction with the accepted passages (`default_minimal_mad/README.md:14`, `research/minimal_network.md:96`, `RUNBOOK.md:2457-2459`), which are not re-flagged. The three round-4 files are plain markdown with no YAML.

## Clean
