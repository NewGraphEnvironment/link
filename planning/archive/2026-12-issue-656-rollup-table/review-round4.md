## Checklist read

- `code-check.md` "Documentation Staleness", "Verification that reads its own output", "A proxy is not the property": read (the instance table under the second read with long rows cut at 900 characters).

Delta: `82f1d996..HEAD` (`5e1014fa`), `planning/` left out. Nothing in the repository or the bucket was written.

## Claims checked

| claim | probe | verdict |
|---|---|---|
| 1,078 rows, 9 zero rows, 126 kB, 2 s | table downloaded and counted: 1,078 rows, 9 with no waterbody and km 0, 125,525 bytes; `build.log` 1.8 s | true |
| 2,373 comparisons, 0 differ | `check.R` re-run on the downloaded table: output byte for byte `check.txt` | true (the scenario and species-set checks run too, but are not in the 2,373) |
| largest difference 2.7 mm | `check.R` leaves the #630 comparisons out of it; those reach 490 mm | **wrong as placed, finding 2** |
| half a millimetre a row against `lnk_rollup_wsg()`; the #630 comparison for the two tuned configs only | read `check.R`: `rows * 5e-7` km; `measured` holds only those configs | true (the #630 slack, 0.5 m, is not stated: finding 2) |
| seven edited copies each fail | seven in `check.R` and `check.txt`, as described; re-run | true |
| 0.037 km above a barrier, MORR sockeye spawning, `access` 0, a row of its own | three rows, one a config, 0.037118 each | true |
| 12 keys, 19 lines, CHWK, OKAN, REVL, SHUL; counted as `stream` | file tallied; equals `.lnk_rollup_keys_no_polygon`; line lookup run on the four groups gives the same keys, lines and edge types, all `stream`; the atlas has 246 groups | true (absence from the other groups not re-run) |
| province build: 241 groups, 5,546,370 segments, 9 species, all counts 0 | group, segment and nine habitat row counts equal; 0 missing lines, 0 edge types differ, 0 null lengths; BT has 0 null access and 0 missing tokens | true (repeated keys and the other eight species' zeros not re-run) |
| "No other refusal fires on real data either" | the same build is refused for its bundle | **wrong, finding 1** |
| written and published from a clean worktree at `fe648e06` | manifest `rollup` entry: that sha, `link_dirty` false | true |
| parts, tiles and bundle files are the same bytes as before | object versions listed: one ETag over all versions of every key but the manifest | true |
| "the publish added the table and replaced the manifest" | 28 other keys also have a new version | **incomplete, finding 3** |
| `rollup` entry names the md5 and version; downloaded file is the checked one; unsigned request refused; 27 parts, 27 sources | entry equals the object's ETag and VersionId; md5 equal; unsigned GET 403; 27 sources | true |
| `CLAUDE.md`: an export ships no copy of a bundle that has moved since the build | `.lnk_export_bundle()` compares the logged hash with today's; called with the province build's hash it returns no files, "bundle has changed since the build" | true |
| `R/lnk_scenario_rollup.R`: no polygon refuses, but for the 12, which count as stream | `.lnk_rollup_sums()` and the constant | true |
| `man/` matches the roxygen | `roxygenise()` on an archived copy: the `.Rd` is byte-identical | true |
| home or scratch paths, host names, private repositories, credentials | added lines scanned by pattern and read | none |

## Findings

- **[severity: bug]** data-raw/logs/tiles_rollup_631/README.md:26 - "No other refusal fires on real data either" is false, and the build it cites is the counterexample. That build (2026-11-03, 241 groups) logged `config_hash` `sha256:b2d2f561…`; `default` now hashes to `sha256:b10fcf19…`. `.lnk_export_bundle("default", <the logged hash>, <temp dir>)` returns no files, so an export of it today holds no bundle copy and `lnk_scenario_rollup()` refuses it ("the root holds no copy of its bundle"). The province's published root is refused too, for having no `mapping_code_barrier`. `CLAUDE.md`'s Owed line, changed in this same delta, says both. `refusals_province.txt` counts only the row-level refusals (its header, "What stops a roll-up", has the same reach). Fix: limit the sentence to refusals counted over rows, and say that this build could not be rolled up today because its bundle has moved.
  - **Rule:** code-check.md "Documentation Staleness" (copies of one fact, fixed together)

- **[severity: fragile]** data-raw/logs/tiles_rollup_631/README.md:16 - "largest difference | 2.7 mm" sits under a row counting the comparisons "against the schemas and #630's token measurement", but does not cover the second kind. `check.R`'s `near()` adds 0 to the maximum whenever `slack` is not 0, which is every #630 comparison. With that condition reversed in a scratch copy, the largest #630 difference is 490 mm. That is within the 0.5 m allowed because #630's file has three decimals, so nothing is wrong with the table. Line 18 gives the half-millimetre tolerance and not the 0.5 m one, and `check.txt` line 1 prints the same figure with no qualifier. Fix: say 2.7 mm is against the schemas, and that #630's figures are held to their three decimals (0.5 m).
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/tiles_rollup_631/README.md:30 - "the publish added the table and replaced the manifest" leaves out what `publish.log` line 4 says: it also put the 27 parts and the dependency map again. `list-object-versions` shows 28 keys (27 under `segment/`, one under `dependencies/`) with a second version from 2026-12-24 and an unchanged ETag. "Same bytes" holds, but the parts' version ids changed, and the manifest records those, so someone comparing the two manifests would find 27 changes this sentence does not explain. Fix: add that the parts and dependency map were put again with the same bytes, as new versions.
  - **Rule:** none
