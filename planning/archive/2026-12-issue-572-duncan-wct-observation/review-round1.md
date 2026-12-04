## Checklist read
code-check-python.md in full (nothing in the diff is Python); the "Claims in prose", "Verification that reads its own output", "One fact derived twice" and "A proxy is not the property" sections of code-check.md; CSV/YAML and testthat headings in code-check-r.md. Checked by hand: sha256 of observations_link.csv equals the new config.yaml checksum (1dfe0a3e...); the row has 18 fields matching the header and the dictionary's columns; the row passes `.lnk_observations_link()` validation (key `lnk_000001`, text columns); the test's accessors match the function's character output; WCT 9 to 10 in presence_check_542/cells.csv; moved.txt and the digests match the README's segment, access_wct and 19-table claims.

## Findings
- **[severity: bug]** CLAUDE.md:28 — "5,628 of 25,943 DUNC segments": the DUNC segment count in the committed digests is 25,993 (main) and 25,994 (branch) (`equal_default_digests.csv`, `moved.txt`), so 25,943 is wrong, and the 5,628 renumbered-segment count is in no committed evidence file (moved.sql matches on line and start measure and never counts renumbered `id_segment`s). A "Facts" bullet quoting a number with no producer.
  - **Rule:** code-check.md, "Verification that reads its own output" / agent-operations §3 "Derive every number in a release note from the artifact it describes" (a number with no producer).
- **[severity: fragile]** data-raw/logs/observations_link_572/README.md:7 — the WCT accessible-km figures (131.765 to 132.545, 989.385 to 988.605) appear in no committed file (only the README); moved.txt holds only the 0.780 km access_wct difference. The sums cannot be re-derived from the evidence directory.
  - **Rule:** code-check.md, "One fact derived twice" / "Never a number without its producer" (planning.md header rule).
- **[severity: fragile]** tests/testthat/test-lnk_observation_records.R (new test) — the token-unchanged assertions compare specs of `ld` with `observations_link` emptied; if `.lnk_vocabulary_specs()` does not read that table at all, they pass whatever the row is, so they pin nothing about the row. The record-field assertions are sound.
  - **Rule:** code-check.md, "Restore the bug and prove the guard fires".

No problem found in the checksum, the CSV row's parse, or the other prose figures (0.780 km, 9 to 10 records, one cut segment, 19 of 19 rerun digests).
