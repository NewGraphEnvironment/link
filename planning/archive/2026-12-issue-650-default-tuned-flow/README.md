## Outcome

Backlog move 47 (batch 62, member #641): `default_tuned`'s `config.yaml` (description and the `discharge_source` comment), its `README.md` and `research/habitat_thresholds.md` now say its values were tuned on the minimal network's segments with wet's mean annual discharge, not fwapg's. Knowledge's evidence build reads wet's annual pick (`knw_link_flow()`), so the tune did too; the differences that remain are stated: knowledge's flow read gives a segment with no flow its parent line's and keeps a 0 m³/s as a value, where this bundle fills edge 1250 lines along the network and reads 0 as none. No output token moves; the `config_hash` of `default_tuned` and `default_tuned_xing` does. Three passages that describe the scored link build (`default_minimal_mad`'s README, `research/minimal_network.md`, `RUNBOOK.md`) were left as the issue's gate decided, though round 1 of the code check read them as still attributing the tuning flow to fwapg: if the owner wants them reworded, that is a small follow-up. knowledge#348's body still says v0.7.0 was tuned on the `q-fwapg` build while noting the evidence build reads wet, which is for that repository to settle.

## Owed

- [ ] `default_tuned` and `default_tuned_xing` builds made before this merge read as another bundle until re-modelled, move 44's BULK and MORR trial included; re-model on the operator's word
- [ ] The pre-run gate before the next provincial run: `data-raw/pretest_inputs.csv` maps every bundle `config.yaml` to the gate inputs, so this description-only edit voids the gate record for `default_tuned` and `default_tuned_xing` (review round 3)

Closed by: the pull request for branch 650-backlog-move-47-default-tuned-s-descript
