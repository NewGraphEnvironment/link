## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "\"Public bucket\" ≠ listable: GetObject vs ListBucket", "Documentation Staleness", "Secrets in Committed Files", "A link to a repo-hosted artifact must be *tracked*, not merely present". 18 of 39 headings read, 21 not.
- code-check-r.md: "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "An `information_schema` lookup by the literal table name misses what Postgres resolves". 2 of 136 read, 134 not.
- code-check-shell.md: "`git diff a..b` compares TIPS", "An S3 multipart ETag depends on the uploader's part size", "On a fork, `main` may track upstream by design". 3 of 77 read, 74 not.
- code-check-spatial.md: "GDAL caches a failed `/vsicurl/` open", "Test HTTP range support by a 206", "An ogr2ogr load's column order depends on whether it was the database's first", "bcdata's error text does not carry a WFS failure's cause", "The BC WFS caps an un-paged `GetFeature`". 5 of 101 read, 96 not.

index, diff and changed files read from file.

## Findings

- **[severity: bug]** research/upstream_input_provenance.md:197 — "rows logged before 0.82.0 hold a checkout's SHA" is false for the older rows. The `bcfishobs_sha` column was added by 3fbf9b266 (link#264), first tagged v0.50.0, and link#264's body says the column did not exist before that. Rows logged before 0.50.0 hold NULL. A reader tracing an early build's bcfishobs code would expect a SHA that is not there. It should read "rows logged from 0.50.0 until 0.82.0". The roxygen in `R/lnk_stamp.R` carries the same wording (code, outside this diff).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/upstream_input_provenance.md:131-132 — "A load recorded before link#465 has no md5, and the cross-host check then compares row counts." Only the pre-run check does (`.lnk_inputs_agree()` in `R/lnk_artifact.R`, the `n_rows` branch). The post-run check, `data-raw/study_area_verify.sql` section 2c and its RAISE, compares no row counts: an API table with no md5 gets a NOTE and passes, whatever the hosts' row counts. A reader would believe a verified run had at least matching row counts on every host. Name the pre-flight.
  - **Rule:** none

- **[severity: fragile]** research/upstream_input_provenance.md:200 — "a note marks an object that changed while it loaded" holds only when the wrapper runs the load itself, or `--start=` is given. In the `--trace=` mode, `data-raw/fwapg_load_capture.sh` defaults both `START` and `END` to the trace file's mtime, about the end of the load, and `.lnk_fwa_load_record()` flags only `Last-Modified > load_start`. An object replaced during the load is then recorded as a `loader` row, carrying the newer version id, with no note.
  - **Rule:** none

Probed and found to hold: the four fork compares and both default branches; the 11 recorded `fwapg_sha` values (10 not in upstream `main`, `e6e1eb0` in it); the object headers, `?versionId=` (200, bad id 404), `AccessDenied` on both listings and the `log.json` 404; every filled cell of the URL table; the 246 per-group objects and six whole-table objects (all with a version id) and their dates; GDAL 3.13.3 sending `?versionId=` on the HEAD and GETs of a parquet; the catalogue stamps; the CABD and WFS response headers; the `load.sh` line numbers on fwapg `main`; the `ON CONFLICT` behaviour; and the vintage gate's ETag logic.

The other planning notes: no leaked infrastructure identity found, and no false statement found.
