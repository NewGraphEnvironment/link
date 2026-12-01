# Code-check enumeration that ends the loop, link#335

Rounds 2 to 5 each found a defect inside the previous round's fix, so the loop ends on an enumeration, not a quiet round (code-check step 3).

## The mechanism

Named by rounds 3 and 5: a tiles check, or the remedy it prints, was right for the case its author had in mind and wrong one axis over. That case was the current contract version, the running checkout, or the export's place in the flow. The other axes are another version's key, a later link, and the other place it prints.

## The sets, by construction

**Inputs × judges.** This is round 3's table (a), every input `lnk_tiles_build()`'s output depends on, crossed with table (b), every judge of a tiles entry. Round 4 re-walked both at `86d31635`: every row covered or accepted (`review-round4.md`). Rounds 4 and 5 changed only remedies, the Rd and the later-key stop, not what any judge compares, so those tables stand.

**Messages × cases.** This is round 5's table: every `stop()`, refusal and message in the tiles code, found by grep over `R/lnk_tiles_build.R`, `R/lnk_segment_lines.R`, the tiles parts of `R/lnk_scenario_export.R`, `R/lnk_publish.R` and `data-raw/habitat_publish.R`. Each message is crossed with:
- the key's version: earlier, current, later, or not a tiles key;
- whether the export names the config;
- where it prints: BUILD, carry-forward or PUBLISH.

Round 5 marked 6 cells wrong across 4 findings; every other cell was ok or unreachable. Below, each wrong cell is re-walked against the code at the commit that carries this file (round 5's fixes, plus the later-key carry-forward branch found while re-walking).

| Cell (round 5) | Now | Evidence |
|---|---|---|
| Carry-forward, earlier key missing or changed: remedy offered `LNK_PUBLISH_REPLACE=1`, which the export never reads, and assumed a `version_id` | Remedy: restore from the bucket "at its version_id where the entry has one", or name the config in the export, which drops the key. No REPLACE. A never-published key is dropped by naming the config, and PUBLISH then has no live key to lose. | `.lnk_tiles_key_remedy(where = "export")`; test-lnk_scenario_export.R ("in a root's carry-forward the same key comes back from the bucket") |
| Carry-forward, later key (found re-walking): "name the config" would end at PUBLISH's hard stop | Remedy: restore from the bucket, or build with the newer link that made it. Naming the config is not offered. | the `where == "export" && v > now` branch; test "in a root's carry-forward, a later key comes back from the bucket" |
| PUBLISH, earlier key, config named by the last export: "restore the file" could not clear it | "only LNK_PUBLISH_REPLACE=1 drops it, and a map still reading it would lose it" | test-lnk_scenario_export.R (`t0`, "only LNK_PUBLISH_REPLACE=1 drops it") |
| PUBLISH, earlier key, root not seeded | The same line, beside the parts' own "Seed the root" lines, which fire because the config's parts are missing too | the `.lnk_manifest_regressions()` lines in the same stop |
| PUBLISH trailer after a later-key line offered REPLACE | A later key stops before the REPLACE check, with its own line and no trailer; REPLACE does not pass it | `habitat_publish.R` `later` stop; stub test "PUBLISH will not drop a later contract version's tiles, even past REPLACE" (red with the stop removed: 4 failures) |
| Dirty-tiles refusal ended in the gate's "Re-model them in a dispatch" | The line names its remedy: build again from a clean checkout with BUILD `--configs` naming the config and `--tiles`. BUILD hands the builder the sha and dirty flag it read before writing the root. The gate's trailer now says a tiles line names its own remedy. | `R/lnk_publish.R` refusal; test "tiles from a dirty tree … are refused" (exact text) |

Every cell of the messages × cases set is now ok or unreachable. The inputs × judges set stands as round 4 left it. Nothing in either set is above its source of truth, the released fingerprint (`.lnk_tiles_fingerprints`), the manifest's parts (by key and md5) or the live manifest's keys, outside the accepted tradeoffs listed in the round prompts.
