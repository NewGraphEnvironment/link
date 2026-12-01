## Outcome

link#335 adds map tiles of the published habitat: `lnk_tiles_build()` writes one PMTiles file per config at `tiles/v1/config=<config>.pmtiles`, built by tippecanoe from the config's published parts. The parts are loaded md5-checked into a scratch table, pivoted species wide, and each segment's line is cut from its FWA feature by `linear_feature_id` (`.lnk_segment_lines_sql()`, shared with #332). The manifest lists each tiles entry with its sources' keys and md5s and its build. The export carries tiles forward for configs it does not name. `habitat_publish.R` BUILD `--tiles` and PUBLISH put, version, read back and keep the tiles from the stale delete. The owner answered the plan's five forks in the issue body: one tileset per config with species as columns; per-species flags and access plus six segment columns; tiles only; publish now and ask for a lifecycle exclusion; tippecanoe, not GDAL.

What was learned, mostly in a five-round review:
- **What a key holds is defined by code as much as by the YAML.** The contract's identity became a fingerprint of the YAML, the generated feature SQL and tippecanoe's arguments, held per version as a package constant.
- **Every check and every remedy has to hold for other contract versions' keys and for where it prints, not just the current case.** Each round found the previous round's fix right for the case its author pictured and wrong one axis over. The loop ended on an enumeration of every tiles message against key version and place.
- **tippecanoe writes its own command line into the file's metadata.** It is run with relative names, which also keeps machine paths out of a published file.
- **tippecanoe skips a missing input file with only a warning.**
- **`system2()` pastes arguments to the shell unquoted.**

## Measurement

From the root published 2026-11-14 (`default`, 9 species, before `access`), on m1:
- **Loading the parts into the scratch table:** 20,619,892 rows in 12.6 min.
- **Line cuts, BULK and MORR:** every row (470,492) cuts to one 2D line within 2.6e-10 m of `length_metre`. 9,195 rows sit past their feature's upstream measure by at most 9.1e-13 m and still cut.
- **Province build:** 5,457,601 segments. GeoJSONSeq written in 5.0 min (6.6 GB), tiled in 12.6 min, giving 1.46 GB of PMTiles, more than three times under `put-object`'s 5 GB single-put limit.
- **Read back at z14:** 60 segments missing, all among the 131 shorter than one tile unit. At every zoom the loss stays under the sub-unit count.
- **Tile size:** the largest tile is 304 KB (z6), so tippecanoe thinned nothing.
- **Same input, same bytes,** given the same output name, with or without `--read-parallel`. This is what lets PUBLISH skip an unchanged file by ETag.

Wrong turns: the province spike's first tippecanoe call passed `-N` unquoted, and tippecanoe tiled anyway with two words read as missing inputs. The first stats script held every line in memory and was rewritten to stream.

## Evidence

`data-raw/logs/tiles_335/` (its README indexes it); the review: `review-round*.md`, `review-enumeration.md`, `review-verdict.md` in this directory.

## Owed

- PUBLISH of the tiles (the operator's word)
- Browser read waits on #548; until then the map reads with credentials
- The lifecycle exclusion (answer 4), asked of the infrastructure repository
- tippecanoe in the cloud image the cyphers build from (answer 5), asked of the infrastructure repository
- The Wedzin Kwa map's habitat layer, its own work in the infrastructure repository, told the key and contract
- Drop the scratch table loaded in Phase 1

Closed by: the pull request for branch 335-webmap-of-published-habitat-pmtiles-per
