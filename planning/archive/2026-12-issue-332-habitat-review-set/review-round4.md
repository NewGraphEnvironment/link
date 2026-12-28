# Code review, round 4 (closing): round 3's fixes, the real build and the upload (#332)

## Checklist read

Index and diffs read from file. Sections were read with their evidence rows skipped and their longest lines cut.

- `code-check.md`: the prose of all 14 headings under `## Mechanisms`; Documentation Staleness, Process Visibility, "Public bucket" is not listable.
- `code-check-r.md`, opening paragraphs only: regenerated binaries; `system2(stdout = TRUE)`; jsonlite and an empty name; Rscript reads as it runs; naming an artifact by an unstable hash; verifying a float format.
- `code-check-shell.md`, opening paragraphs only: `aws s3 cp` and a missing key; `aws s3` progress lines; macOS `sed` and an invalid byte; a skill's bash blocks.
- `code-check-spatial.md`, opening paragraphs only: geoarrow is not GeoParquet; sf and terra link different GDALs.
- `code-check-python.md`: not read; diff4 holds no Python.

## Enumeration

**The 13 marked FALSE: 13 of 13 now true, in every copy.**

| round 3 finding | claims | now |
|---|---|---|
| 1, `accessible` | 30 | The contract drops the clause about the habitat step. In the built file the two disagree on 64 rows only, all `access` 1 with `accessible` false; none draws habitat or holds a grade. |
| 2, a count for every refusal | 66, 84, 194, 211 | RUNBOOK, NEWS, the roxygen, the `.Rd` and the file's comment now promise a named cause, and a count only where rows are at fault. The roxygen and the `.Rd` agree. |
| 3, rows per key | 59, 322 | RUNBOOK and #332's live body: every segment in PINE has 4 rows (46,777) and every one in BULK, MORR and SETN has 10 (152,412), counted in the file. |
| 4, the driver's header | 141, 151 | It names the temporary table, and says PUBLISH, not the next build, refuses. |
| 5, internal comments | 243, 246, 286, 307 | Each matches the code beside it. |

No rewording made a new false statement. A search of the listed files for the old wordings found none left.

**The 14 marked STATE-AT-MERGE.** 12 are settled by the build and upload, and all 12 are true. 2 are still open by nature: 81 (the map is another repository's) and 94 (work owed after the merge).

- Published (2, 56, 82, 89, 101, 103, 320): the three objects are in the bucket, current, with the version ids in `publish.log`. `segments.parquet` and `receipt.json` streamed back from the bucket have the sha256 of the local files; `keys.parquet` has the same size. The bucket keeps versions. An unsigned request for each of the three answers 403.
- Evidence (124, 129, 136, 137, 138): every file named exists. `receipt.json` is byte-identical to the built set's, its commit is `98640e6f` with `dirty` false, and the sha256 it gives for the contract and the CRS text are those of the files at HEAD. Nothing but evidence and planning files changed after that commit.

**The numbers, recomputed from the built file:** 1,711,228 rows, 199,189 segments, 12 keys, 902,391 rows with a grade row. The km per key match `km.csv`, `build.log`, the README's table and the receipt (at most 3e-11 km apart). The 36 rows of `grade_counts.csv` match. `verdict.csv` and `proof.log` hold the same 19 passes. The file is byte-identical to the trial set, as `progress.md` says.

**`lines.png`:** its four panels show grey stretches with no segment. The atlas has 3, 2, 3 and 2 features with no local watershed code on those streams, which is the stated reason a line has no row.

**Private text in diff4, the image's metadata and #332's body:** searched for home and temporary paths, host names, network addresses, access key ids, private keys and database credentials; none found. Both other repositories #332's body names are public.

## Clean

No issues found.
