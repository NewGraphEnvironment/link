## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus "\"Public bucket\" ≠ listable: GetObject vs ListBucket", "Documentation Staleness", "Secrets in Committed Files". 17 of 39 headings read, 22 not.
- code-check-r.md: "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "An `information_schema` lookup by the literal table name misses what Postgres resolves". 2 of 136 read, 134 not.
- code-check-shell.md: "On a fork, `main` may track upstream by design", "An S3 multipart ETag depends on the uploader's part size". 2 of 77 read, 75 not.
- code-check-spatial.md: "GDAL caches a failed `/vsicurl/` open", "Test HTTP range support by a 206", "An ogr2ogr load's column order depends on whether it was the database's first". 3 of 101 read, 98 not.

index, diff and changed files read from file.

## Findings

Neither finding is in one of the three sentences earlier rounds changed.

- **[severity: fragile]** research/upstream_input_provenance.md:34-35 — "Recording what a load fetched needs no commit on either fork: link#270 does it from link's side." This does not hold for bcfishobs. link#270 is the wrapper around fwapg's `load.sh`, and `.lnk_fwa_trace_match()` keeps only primitives whose source is `fwapg/`. What records the bcfishobs observations load is `data-raw/snapshot_bcfp.sh` (link#265). That also needs no fork commit, but it is not link#270. A reader would believe link#270 covers both forks. Name each: link#270 for fwapg, the snapshot script (link#265) for the observations.
  - **Rule:** none

- **[severity: fragile]** research/upstream_input_provenance.md:222-223 — "so what names a run's observations is the object's version id." Since link#552 a run also reads link's own records from the bundle beside `bcfishobs.observations` (`.lnk_observation_source()` in `R/lnk_pipeline_prepare.R`). `default`'s `overrides/observations_link.csv` holds a row (`lnk_000001`, in DUNC), and that file is declared in `default`'s `config.yaml`. The object's version id does not name that row; the bundle's files do. A reader reproducing a `default`-family run from the version id alone would miss it. Say the version id names the upstream observations.
  - **Rule:** none

Everything else the diff wrote or changed was checked against the code or a read-only probe and held:

- **Forks:** the four compares and both default branches. The 11 recorded `fwapg_sha` values are all in the fork, and only `e6e1eb0` is in upstream `main`.
- **Object store:** `?versionId=` with a bad id returns 404. Both listings return `AccessDenied` and `log.json` returns 404. Every filled cell of the URL table answers as stated. All 246 per-group objects return 200 with a version id and are dated 2026-04-16. The dates of the other six FWA objects, the observations and the crossings match.
- **Catalogue and APIs:** the four PSCIS records' resources share one stamp. The WFS and CABD responses carry no `ETag`, `Last-Modified` or version header.
- **`load.sh`:** the five fetching blocks, and lines 2, 20 and 40-43, on fwapg `main`.
- **Code:** the `ON CONFLICT` rule, the vintage gate, the pre-run and post-run cross-host checks, the bcfp pin tiers, the `bcfishobs_sha` version range and the wrapper's "changed during the load" note.
- **Capture wrapper:** the local provenance table holds no FWA `loader` row, which is consistent with "has not yet run against a real load" (this host only).
- **Public repo:** no new host or infrastructure identity in the diff.
