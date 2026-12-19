## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), plus "\"Public bucket\" ≠ listable: GetObject vs ListBucket" and "Documentation Staleness".
- code-check-r.md: "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's".
- code-check-shell.md: "On a fork, `main` may track upstream by design", "An S3 multipart ETag depends on the uploader's part size".
- code-check-spatial.md: "Test HTTP range support by a 206", "GDAL caches a failed `/vsicurl/` open", "An ogr2ogr load's column order depends on whether it was the database's first".
- The other headings of those four files were read in the index only.

index, diff and changed files read from file.

## Claim table

`research/upstream_input_provenance.md` as it stands. H = HOLDS, NC = NOT CHECKABLE, F = FALSE/OVERSTATED. "probe" means run read-only for this round.

| # | line | claim | verdict | ground |
|---|---|---|---|---|
| 1 | 3 | measured 2026-09-01 while scoping #262 follow-ups | NC | dated history |
| 2 | 4 | neither fact was visible from code, both cost probing | NC | dated history |
| 3 | 5-6 | verified 2026-12-19, every section, against link 0.112.3, live probes | H | DESCRIPTION is 0.112.3 |
| 4 | 8-10 | produced by `gh api`, `curl -I`, live snapshot and probe runs 2026-10-13 | H | #265 archive README |
| 5 | 10-12 | list of things not re-checked | H | those three were not repeatable here either |
| 6 | 14 | both are forks of `smnorris/*` | H | `gh api` fork/parent |
| 7 | 16 | verified by compare | H | probe |
| 8 | 20 | fwapg `main` 0 ahead, 1 behind | H | probe |
| 9 | 21 | fwapg `newgraph` 313 ahead, 1 behind | H | probe |
| 10 | 22 | bcfishobs `master` identical | H | probe |
| 11 | 23 | bcfishobs `nge-setup` 4 ahead, 0 behind | H | probe |
| 12 | 20,22 | `main` and `master` are the forks' defaults | H | probe |
| 13 | 25 | default branches carry no local commits | H | both members: 8, 10 |
| 14 | 25 | other branches do | H | 9, 11 |
| 15 | 26 | `fwapg_sha` is a checkout's HEAD | H | `.lnk_fwapg_sha()` (env override carries the dispatcher's HEAD) |
| 16 | 26-27 | a checkout on `newgraph` stamps a commit upstream lacks | H | 9 |
| 17 | 27-28 | 11 commits recorded under `data-raw/logs/` | H | enumerated: 11 |
| 18 | 28-29 | ten in fork and not upstream `main`; only `e6e1eb0` upstream | H | compared all 11 |
| 19 | 29 | `e6e1eb0` is 2026-04-17 | H | probe |
| 20 | 29-30 | resolve against the fork | H | all 11 resolve there |
| 21 | 30-31 | an unpushed commit resolves only where made | H | by construction |
| 22 | 31-32 | launch checks clean, not pushed | H | fwapg gate in `study_area_run.sh` |
| 23 | 34 | recording needs no commit on either fork | H | 24, 25 |
| 24 | 35 | `snapshot_bcfp.sh` records observations | H | script |
| 25 | 36 | the capture wrapper records fwapg | H | script (not yet run: 124) |
| 26 | 40 | verified by anonymous HEAD and GET | H | probe |
| 27 | 42-43 | `load.sh` pulls from `bchamp/fwapg/` | H | every URL in `load.sh` |
| 28 | 43-44 | ECS ViPR/1.0, S3-compatible, versioning on | H | Server header, version ids, `?versionId` |
| 29 | 44-45 | anonymous HEAD gives three handles | H | probe |
| 30 | 48-50 | example header values | H | exact match on `fwa_lakes_poly` |
| 31 | 55 | `?versionId=` 200, same ETag | H | probe |
| 32 | 56 | `?versions` AccessDenied | H | probe |
| 33 | 57 | `?list-type=2` AccessDenied | H | probe |
| 34 | 58 | no `log.json`, 404 | H | probe |
| 35 | 60-61 | can re-fetch what is named, never enumerate | H | 31-33 |
| 36 | 61-63 | an unrecorded version id is gone | H | inference from 35 |
| 37 | 63-64 | instance of the public-bucket rule | H | heading exists |
| 38 | 68-69 | verified against code and GDAL 3.13.3 | H | `gdalinfo --version` |
| 39 | 71-72 | recorded in `source_artifact`; each run copies into `log_input.artifact_*` | H | `.lnk_log_inputs()` |
| 40 | 75-76 | GDAL sends `?versionId=` on HEAD and every GET | H | probe, `CPL_CURL_VERBOSE` |
| 41 | 76-77 | bad id is 404, no fallback | H | probe |
| 42 | 77 | layer name from basename | H | probe opened layer `observations` |
| 43 | 77-79 | HEAD then pinned read makes recorded equal loaded | H | both object fetches, both observation readers |
| 44 | 79-80 | stops mid-read mixing | H | all requests carry the id |
| 45 | 80-81 | HEAD failure or no id: unpinned, noted | H | `artifact_head()`, all three arms |
| 46 | 83-84 | "The FWA parquets" are dated 2026-04-16 | **F** | finding 3 |
| 47 | 83-84 | all 246 per-group objects dated 2026-04-16 | H | probed all 246 |
| 48 | 85 | channel_width and discharge 2026-01-16 | H | probe |
| 49 | 86 | observations 2026-12-15 | H | probe |
| 50 | 86-87 | read as 2026-09-22 on 2026-10-13 | H | archive README |
| 51 | 88 | crossings 2026-12-15 | H | probe |
| 52 | 88 | 2026-10-06 then | H | archive README |
| 53 | 90 | all 252 FWA objects gave a version id | H | 246 + 6 probed |
| 54 | 91-92 | a probe says what is current now | H | code |
| 55 | 92-94 | keeps an earlier probe naming another version while row count unchanged | H | `ON CONFLICT ... WHERE` |
| 56 | 94-95 | reload keeping row count is invisible | H | same |
| 57 | 95-96 | equal id on two probe rows is not proof | H | same |
| 58 | 97-98 | a probe replaces an FWA loader row on row-count change | H | same; `--clear` removes snapshot tables only |
| 59 | 98-99 | such a change is a reload outside the wrapper | H | the wrapper writes its own row |
| 60 | 99-100 | reload keeping count leaves the row labelled loader | H | same |
| 61 | 101 | change detection reads loader rows only | H | `.lnk_vintage_stamp()` |
| 62 | 102-103 | HEADs observations and crossings, which recorded an ETag | H | snapshot records ETag for those two |
| 63 | 103-105 | different stale, same current, failed HEAD on age | H | `lnk_preflight_vintage()` |
| 64 | 105 | PSCIS and CABD stay on age | H | empty ETag |
| 65 | 105-106 | FWA tables not in that gate | H | `.lnk_vintage_primitives()` |
| 66 | 108 | PSCIS and CABD have no version handle | H | 70 |
| 67 | 110-111 | verified line | H | probe |
| 68 | 113-114 | PSCIS by `bc2pg`, or WFS when attempts are spent | H | `bc2pg_load()` |
| 69 | 114 | CABD from its API | H | `cabd_load()` |
| 70 | 114-115 | neither service returned ETag, Last-Modified or version header | H | probe |
| 71 | 115-116 | the catalogue carries dates | H | probe |
| 72 | 116-117 | on each read all four records AND their resources carried one shared stamp with a time | **F** | finding 2 |
| 73 | 117-118 | so a catalogue date cannot tell two loads apart | H | the resources' stamp is shared across datasets |
| 74 | 118-119 | `bcdata.log` holds `latest_download` for a `bc2pg` load | H | bcdata source |
| 75 | 119 | says when, not what | H | same |
| 76 | 120-121 | CABD has none; WFS fallback writes none; older date can remain | H | code; local table has no CABD row |
| 77 | 123-124 | `kind = api`: URL, load time, row count | H | `lnk_artifact_record()` |
| 78 | 124-125 | loader row has `content_md5`, copied to `log_input` | H | code |
| 79 | 125-127 | says whether two loads hold the same rows; not a version | H | qualified by 80, 82 |
| 80 | 127-128 | md5 over row text in column order | H | `.lnk_table_content_md5()` |
| 81 | 128-129 | `cabd_load()` rebuilds `ogc_fid, geom`, fields (0.88.0) | H | code; first in tag v0.88.0 |
| 82 | 129-130 | WFS-fallback md5 differs for equal values | NC | listed as not re-checked |
| 83 | 131-132 | only `notes`, not copied to `log_input`, says which path | H | `log_input` columns |
| 84 | 132-133 | no md5 before #465; pre-run compares row counts | H | `.lnk_inputs_agree()` |
| 85 | 134 | `study_area_verify.sql` only notes it | H | section 2c |
| 86 | 136 | no single URL convention | H | 91-98 |
| 87 | 138-139 | HEAD of each filled cell; line numbers from fwapg `main` | H | probe |
| 88 | 141 | one URL template per primitive | H | `.lnk_input_primitives()` |
| 89 | 141-142 | a HEAD says current, not fetched | H | code |
| 90 | 142-143 | five fetching blocks, five templates | H | five load loops; the two group-list queries (40-43, 131-134) also read a parquet of the first shape |
| 91 | 147 | stream networks: 404, 200, per-group only, 246 | H | probe |
| 92 | 148 | channel_width: 404, 404, 200 | H | probe |
| 93 | 149 | discharge: same | H | probe |
| 94 | 150 | order_parent: all 404, derived in-DB | H | probe; `load.sh` |
| 95 | 151 | lakes 200 / 404 | H | probe |
| 96 | 152 | wetlands 200 / 404 | H | probe |
| 97 | 153 | rivers 200 / 404 | H | probe |
| 98 | 154 | obstructions 200 / 404 | H | probe |
| 99 | 154 | listed as `fwa_obstacles_sp` until 2026-09-02 | H | commit f9dae7ef5 (committed 09-03) |
| 100 | 158-160 | order_parent derived; NULL correct; `kind = derived` | H | code and local rows |
| 101 | 164 | both claims were stated here | H | f9dae7ef5 diff |
| 102 | 165-166 | both had propagated into #265 and memory | NC | history |
| 103 | 168-169 | how claim 1 had been used | NC | history |
| 104 | 170 | `load.sh:2` is `set -euxo pipefail` | H | probe |
| 105 | 170-172 | traces every expanded URL, incl. 246 partitions | H | xtrace over `load.sh` |
| 106 | 172-174 | `2> run.log` is complete, no fwapg change | H | same |
| 107 | 174-175 | that is #270; the wrapper does it | H | script |
| 108 | 175-176 | group list from OGR query at 40-43 | H | probe |
| 109 | 176-177 | probe takes DB groups, wrapper reads trace | H | `.lnk_artifact_wsgs()`, `.lnk_fwa_trace_urls()` |
| 110 | 177-178 | trace holds `DATABASE_URL` with password | H | `load.sh` expands it |
| 111 | 179-180 | symptom right: absent from bucket | H | 404 |
| 112 | 180-181 | no `fwa_obstacles_sp` anywhere in fwapg | H | `git grep`, zero |
| 113 | 182 | `fwa_obstructions_sp` downloaded at `load.sh:20` | H | probe |
| 114 | 182-183 | 32,541 rows in our database | H | counted here |
| 115 | 183 | 39 NULL `log_input` rows | NC | listed as not re-checked |
| 116 | 184 | fixed in #271 / v0.50.0 | **F** | finding 1 |
| 117 | 188-189 | verified line | H | files read |
| 118 | 193 | bcfishpass pin columns; resolvable (version ends in commit; time separates rebuilds) | H | all recorded values end `-g<sha>`; `git describe` at a tagged commit would give the tag, which still resolves |
| 119 | 194 | fwapg: fork if pushed; HEAD at run time; dispatcher's to every host | H | gate, leg env, `worker_prep.sh` refuses its own |
| 120 | 194 | 70 commits apart | H | `rev-list --count` = 70 |
| 121 | 194 | over identical FWA tables | NC | listed |
| 122 | 195 | FWA data: probe rows, evidence not proof | H | 55-57 |
| 123 | 195 | wrapper shipped 0.82.0, writes loader rows | H | first in tag v0.82.0 |
| 124 | 195 | not yet run against a real load | H | #270 open; no FWA loader row here |
| 125 | 196 | wet: table comment names build; manifest URL fixed | H | `.lnk_input_primitives_run()`, `.lnk_discharge_wet_manifest()` |
| 126 | 196 | study-area run holds hosts to dispatcher's load | H | `cypher_prep.sh`, `worker_prep.sh` |
| 127 | 197 | observations, crossings: version id; none when unpinned | H | 43, 45 |
| 128 | 198 | PSCIS, CABD by content only | H | 66, 78 |
| 129 | 199 | bcfishobs field retired; 0.50.0 to 0.82.0 rows can hold a SHA | H | checked at tags v0.49.0, 0.50.0, 0.81.0, 0.82.0 |
| 130 | 199 | object version names data, not commit | H | nothing records the commit |
| 131 | 201-202 | HEADs after load, pin nothing | H | `.lnk_fwa_load_record()` |
| 132 | 202-203 | change noted when wrapper runs the load or `--start=` | H | script |
| 133 | 203-204 | `--trace=` alone: both times the file's, change unmarked | H | script |
| 134 | 204-206 | commit in notes, not copied; order_parent no loader row | H | code |
| 135 | 206-207 | neither driver cross-host checks nor verify SQL compares FWA | H | parity keys, `compare_inputs`, 2c list |
| 136 | 209-214 | one rule: env, then db LINEAR by date, then ledger with views | H | `.lnk_bcfp_log_current()` |
| 137 | 211 | study-area run resolves once, hands to hosts | H | preflight export |
| 138 | 214-215 | `bcfp_pin_source` records env/db/ledger | H | code |
| 139 | 215 | pins the reference, not a model input | H | code |
| 140 | 215-217 | views one bucket, ledger id another's `log.json` | H | `newgraph` against `fresh-bc` |
| 141 | 219-220 | bcfishobs is a matching pipeline | H | its repo |
| 142 | 220-221 | overrides count observations upstream to skip barriers | H | `lnk_barrier_overrides()` |
| 143 | 221-222 | different matching gives different access | H | inference |
| 144 | 222-223 | no link run runs that code; reads the parquet result | H | snapshot load |
| 145 | 223-224 | the version id names upstream observations | H | 43 |
| 146 | 224-225 | verify SQL fails a finished group with no id | H | DO-block RAISE |
| 147 | 225-227 | bundle records not in object; `config_hash` covers | H | declared file |
| 148 | 231-233 | #264 summary, closed, #451 retired field | H | `gh issue view` |
| 149 | 234 | #265 | H | same |
| 150 | 235 | #266, #446 one rule | H | same |
| 151 | 236-237 | #247 absorbed by #265 | H | vintage gate code |
| 152 | 238-239 | #270 open until a real load | H | open |
| 153 | 240 | #273 | H | 61-63 |
| 154 | 241 | #276 refuses differing hosts | H | `compare_inputs` |
| 155 | 242 | #451 | H | code |
| 156 | 243 | #465 | H | code |
| 157 | 244 | #494 | H | 81 |

Total: 157 claims. HOLDS 147, NOT CHECKABLE 7 (1, 2, 82, 102, 103, 115, 121), FALSE/OVERSTATED 3 (46, 72, 116).

## Findings

- **[severity: bug]** research/upstream_input_provenance.md:184 — "Fixed in link#271 / v0.50.0" is false. Tag `v0.50.0` still names `fwa_obstacles_sp` in `R/lnk_log.R` and has no `fwa_obstructions_sp`. The #271 fix (b096d0682, merged by #272) landed about an hour and a half after that tag, while DESCRIPTION still read 0.50.0, and first ships in `v0.51.0`. A reader would believe a build from 0.50.0 fingerprinted the obstructions table. Say "first released in v0.51.0". The error dates from f9dae7ef5 and survived on a line this diff rewrote.
  - **Rule:** code-check.md "A proxy is not the property" (the version DESCRIPTION read stands in for the release that carried the fix)

- **[severity: fragile]** research/upstream_input_provenance.md:116-117 — "all four PSCIS records and their resources carried one shared stamp (2026-10-13T03:23:22, then 2026-12-18T03:22:12)" holds for the resources only. The records' `record_last_modified` is a bare date (2026-12-18, and 2026-10-13 in the text this replaced), and their `metadata_modified` stamps differ from one another (13:42:44, :49, :50, :56). Say the records shared one date and every resource's `last_modified` one stamp.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/upstream_input_provenance.md:83-84 — "The FWA parquets ... are dated 2026-04-16": `bchamp/fwapg/fwa_watersheds_xborder_poly.parquet`, one of the whole-table parquets `load.sh` fetches, has `Last-Modified` 2026-01-09. The other 13 whole-table parquets are 2026-04-16. It is not a table link records, so name the set that was meant (the four whole-table parquets link records: lakes, wetlands, rivers, obstructions).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
