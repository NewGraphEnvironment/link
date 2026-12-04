# Plan review for #566 (Plan agent, 2026-12-03, beside Phase 1)

Blockers raised: 0
Owner forks: 0

- Q1 BUILD on 0.78.2 builds: no refusal (missing log columns NA; streams_md5 "no digest"; untokened builds counted; NA discharge_source read as fwapg; moved config_hash gives a bundle reason and no config/ files). Confirmed by the build (exit 0, 2.8 min).
- Q2 PUBLISH to an empty prefix: the live-manifest block is skipped (head-object 404), an empty listing gives no rows; nothing is tied to habitat/fwa/v1 but --target's default. Accepted.
- Gap 1 (folded): .lnk_publish_refusals() refuses on fresh_dirty NA/TRUE and on recomputes with no run_uid or a dirty tree; run it locally on the root before PUBLISH (Phase 2, first step).
- Gap 2 (folded): "readable over HTTP" is not checked; the prefix is private. Phase 2 adds a read through `aws s3 presign` with GDAL /vsicurl/. A browser map also needs CORS, which nothing sets: owed, with the webmap. (Disproved in code-check round 2: the bucket's CORS rule already allows GET and HEAD from any origin.)
- Gap 3 (folded): with versioning on and no noncurrent rule outside habitat/, `aws s3 rm --recursive` leaves every version; the owed delete names a pass over list-object-versions. The bucket-wide Standard-IA rule moves the tiles after 30 days.
- Q3 (README): the two-group root's dependency map and barrier_holders cover the province while group_parts hold BULK and MORR only, so lnk_downstream_load() against it comes up short; the manifest's id and dataset names still say habitat/fwa/v1. Harmless for the tiles; said in the evidence README.
- Q4 (checked): check.R reads streams_access LEFT JOIN streams_habitat_<sp>; the export coalesces a missing habitat row to FALSE, and a tile 0 against a database NA would have counted as a difference: 0 differences, so the two agree for BULK and MORR. Matching the database proves the pivot and tippecanoe kept the export's values, not the model.
- Ordering: evidence written to the branch worktree by absolute path (as done). Assumptions (LINK_GIT_SHA unset, crate >= 0.19.0, zz_lnk_tiles scratch dropped, first pooled PUBLISH with version capture against this bucket): checked below where they matter.
