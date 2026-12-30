# Upstream input provenance — what pins fwapg, bcfishobs and bcfishpass

Measured 2026-09-01 while scoping link#262's follow-ups (link#264, link#265).
When written, neither fact was visible from the code, and both cost real probing.
**Verified:** 2026-12-19 (every section, against link 0.112.3 and live
read-only probes) · **Issues:** link#262, #264, #265, #266, #270, #273, #276,
#446, #451, #465, #494, #623 · **Produced by:** `gh api` compares and
`curl -I` probes, 2026-12-19; `data-raw/snapshot_bcfp.sh` and
`lnk_artifact_probe()` live on m1, 2026-10-13
(`planning/archive/2026-10-issue-265-source-artifact-identity/`). Not
re-checked: the counts in the 2026-09-02 corrections, the 70-commit gap
(link#265) and the WFS-fallback md5 comparison (2026-11-13).

## fwapg and bcfishobs are **forks** of `smnorris/*`

**Verified:** 2026-12-19 (`gh api repos/smnorris/<repo>/compare/...`).

| repo and branch | against upstream's `main` |
|---|---|
| fwapg `main` (the fork's default) | 0 ahead, 1 behind |
| fwapg `newgraph` | 313 ahead, 1 behind |
| bcfishobs `master` (the fork's default) | identical |
| bcfishobs `nge-setup` | 4 ahead, 0 behind |

The default branches carry no local commits; other branches do. That matters for
`fwapg_sha`, which is a checkout's HEAD: a checkout on `newgraph` stamps a commit
upstream does not hold. Of 11 commits found recorded as `fwapg_sha` under
`data-raw/logs/`, ten are in the fork and not in upstream `main`; only `e6e1eb0`
(2026-04-17) is in upstream. So resolve a `fwapg_sha` against
`NewGraphEnvironment/fwapg`. A commit never pushed there resolves only in the
checkout that made it. The study-area launch checks that the checkout is clean,
not that its commit was pushed.

Recording what a load fetched needs no commit on either fork. link does it from
its own side: `data-raw/snapshot_bcfp.sh` for the observations (link#265), and
`data-raw/fwapg_load_capture.sh` for fwapg (link#270).

## The FWA object store is versioned, and asymmetrically readable

**Verified:** 2026-12-19 (anonymous `curl -I` and `GET`).

`fwapg/load.sh` pulls from
`https://nrs.objectstore.gov.bc.ca/bchamp/fwapg/…` — BC gov ECS
(`Server: ViPR/1.0`), S3-compatible, **versioning on**. An anonymous `HEAD`
returns three identity handles for free:

```
x-amz-version-id: 1776306159523
ETag: "da5ba121842036c6f494a1eef0ac41f4-18"
Last-Modified: Thu, 16 Apr 2026 02:22:39 GMT
```

| capability | result |
|---|---|
| re-fetch an exact version — `?versionId=` | ✅ 200, same ETag |
| list version history — `?versions` | ❌ `AccessDenied` |
| list the prefix — `?list-type=2` | ❌ `AccessDenied` |
| a manifest, like bcfp's `log.json` | ❌ 404 |

**This sets a deadline, not a preference.** We can re-fetch a version we can
name and can never enumerate the ones we did not record, so a version-id not
recorded *at load time* is gone. Same argument as link#262 one layer down:
provenance that cannot be retrofitted. It is also a concrete instance of
`CLAUDE.md`'s "Public bucket ≠ listable: GetObject vs ListBucket".

### Recording it

**Verified:** 2026-12-19 (`R/lnk_artifact.R`, `R/lnk_preflight_vintage.R`,
`data-raw/snapshot_bcfp.sh`; GDAL 3.13.3).

`provenance.source_artifact` records it, and each run copies what it read
into `log_input.artifact_*`.

- **A loader can pin its read to the version it recorded.** GDAL keeps a
  query string on a `/vsicurl/` URL and sends `?versionId=` on the HEAD and
  every range GET (`CPL_CURL_VERBOSE=YES`). A bad id is a 404, not a fallback
  to the current object, and the layer name still comes from the basename. So
  `snapshot_bcfp.sh`'s HEAD-then-read-that-version makes "recorded" equal
  "loaded" by construction. It also stops a mid-read replacement mixing two
  versions across range requests. When the HEAD fails or returns no version
  id, the load is unpinned and the row's notes say so.
- **The store's vintages, 2026-12-19.**
  - The lakes, wetlands, rivers and obstructions parquets and all 246
    per-group stream-network objects are dated 2026-04-16.
  - `channel_width` / `discharge` `.csv.gz`: 2026-01-16.
  - `bcfishobs/observations.parquet`: 2026-12-15 (2026-09-22 when read on
    2026-10-13).
  - `modelled_stream_crossings.gpkg.zip`: 2026-12-15 (2026-10-06 then).

  The 252 FWA objects link records (the first two bullets) all
  answered a HEAD with a version id.
- **A probe is weaker than it looks.** A HEAD after the fact says what is
  current *now*. `lnk_artifact_probe()` keeps an earlier probe that named
  another version while the row count is unchanged, so a store that moved on
  does not relabel what is loaded. A reload that keeps the row count is still
  invisible to it. An equal FWA version id on two `probe` rows is evidence,
  not proof.
- **A `loader` row is not permanent for an FWA table.** A probe replaces it
  when the table's row count has changed, which is a reload outside the
  wrapper. Such a reload that keeps the row count leaves the old row, still
  labelled `loader`.
- **Change detection (link#273) reads `loader` rows only.**
  `lnk_preflight_vintage()` HEADs each snapshot object whose load recorded an
  ETag (observations, modelled crossings): a different ETag is stale at any
  age, the same one current at any age, and a failed HEAD leaves the table on
  the age of its load stamp. PSCIS and CABD hold no ETag and stay on age. The
  FWA tables are not in that gate at all.

## PSCIS and CABD have no version handle, and the catalogue's dates are not one

**Verified:** 2026-12-19 (`package_search` on the CKAN API; response headers;
`R/lnk_artifact.R`, `data-raw/snapshot_bcfp_lib.sh`).

PSCIS loads from the BC Data Catalogue (`bcdata bc2pg`, or the WFS read
directly when its attempts are spent) and CABD from the CABD API. Neither
service returned an `ETag`, `Last-Modified` or version header. The catalogue
does carry dates, but on each read all four PSCIS records showed one shared
`record_last_modified` date and their resources one shared `last_modified`
stamp (2026-10-13T03:23:22, then 2026-12-18T03:22:12), so a catalogue date
cannot tell two loads apart. `bcdata.log` holds
`latest_download` for a table `bcdata bc2pg` loaded, which says when, not what.
CABD has none there, and a WFS fallback writes none, so an older date can
remain.

`provenance.source_artifact` records these as `kind = api`: URL, load time, row
count and, on a `loader` row, a `content_md5` of the table as loaded
(link#465), which each run copies into `log_input.artifact_content_md5`. It
says whether two loads hold the same rows. It is not a version: nothing can be
re-fetched from it. The md5 is over each row's text in column order, so the
layout matters: `cabd_load()` rebuilds `cabd.dams` as `ogc_fid, geom`, then
CABD's fields, on every host (0.88.0, link#494). So does the row number: the API
can send the same dams in more than one order (seen 2026-12-22, link#661), so
`ogc_fid` is numbered by `cabd_id`, not by arrival, and a digest recorded before
that rule matches none recorded after it. A PSCIS table loaded by the
WFS fallback keeps another md5 than a `bc2pg` one holding equal values, and
only `source_artifact.notes`, which `log_input` does not copy, says which path
loaded it. A load recorded before link#465 has no md5: the pre-run check across
hosts (`.lnk_inputs_agree()`) then compares row counts, and
`study_area_verify.sql` after the run only notes it.

## The FWA artifacts have no single URL convention

**Verified:** 2026-12-19 (a `HEAD` of each filled cell; `load.sh` on fwapg
`main`, which the line numbers below are from).

link keeps one URL template per primitive (`.lnk_input_primitives()`), and a
HEAD of one says what is current, not what a load fetched. `load.sh` has
**five** fetching blocks with five URL templates:

| primitive | whole `.parquet` | per-WSG | `.csv.gz` | reality |
|---|---|---|---|---|
| `fwa_stream_networks_sp` | 404 | **200** | — | per-WSG only, 246 objects |
| `fwa_stream_networks_channel_width` | 404 | 404 | **200** | different format |
| `fwa_stream_networks_discharge` | 404 | 404 | **200** | like `channel_width` |
| `fwa_stream_networks_order_parent` | 404 | 404 | 404 | **derived in-DB** — `load/fwa_stream_networks_order_parent.sql` |
| `fwa_lakes_poly` | **200** | 404 | — | |
| `fwa_wetlands_poly` | **200** | 404 | — | |
| `fwa_rivers_poly` | **200** | 404 | — | |
| `fwa_obstructions_sp` | **200** | 404 | — | *(listed here as `fwa_obstacles_sp` until 2026-09-02 — see below)* |

One consequence worth not re-deriving:

- **`order_parent` is derived, not downloaded.** A NULL artifact there is correct
  and permanent; the record marks it `kind = derived`, so it does not read as a
  gap.

### Two corrections, 2026-09-02

Both claims below were stated here as measured fact and were wrong. Each had also
propagated into link#265 and into machine-local memory — one source, three
restatements, which is why agreeing copies are not corroboration.

- **"Only the loader knows the URL it built"** — used to argue that probing was
  impossible and the fork-divergence question was therefore on the critical path.
  **False.** `fwapg/load.sh:2` is `set -euxo pipefail`, so the loader already
  traces every fully-expanded URL to stderr, including all 246 per-WSG
  `fwa_stream_networks_sp/$WSG.parquet` fetches. `./load.sh 2> run.log` is a
  complete, ordered record with **no change to fwapg at all** — no fork commit, no
  upstream PR. That is link#270, and `data-raw/fwapg_load_capture.sh` does
  it. The watershed-group list comes from an OGR query against the remote
  parquet (`load.sh:40-43`), so neither path rebuilds it: the probe takes the
  groups loaded in the database, and the wrapper reads the trace. A trace
  taken by hand holds `DATABASE_URL`, password included, so do not commit one as
  written; the wrapper gives `load.sh` an address without it.
- **"`obstacles_sp` is a stale entry … absent from the bucket"** — the symptom was
  right and the cause was not. It is a **naming error**: no `fwa_obstacles_sp`
  exists anywhere in fwapg (repo-wide grep, zero hits), the real table is
  **`fwa_obstructions_sp`**, it *is* downloaded (`load.sh:20`), and it holds
  **32,541 rows** in our database. So the 39 NULL `log_input` rows were honest
  about a question asked wrongly. Fixed in link#271, first released in v0.51.0.

## What pins each input today

**Verified:** 2026-12-19 (`R/lnk_log.R`, `R/lnk_stamp.R`, `R/lnk_artifact.R`,
`data-raw/study_area_run.sh`, `data-raw/study_area_verify.sql`).

| input | pinned by | resolvable? |
|---|---|---|
| bcfishpass (the reference build) | `log.bcfp_model_version`, `bcfp_date_completed`, `bcfp_pin_source` | yes: the version ends in its commit (link#262), and the completion time tells apart rebuilds of one commit (link#446) |
| fwapg (the code) | `log.fwapg_sha` | in the fork, if pushed (above). It is a checkout's HEAD **at run time** (on a study-area run the dispatcher's, handed to every host), not the commit that ran `load.sh`: 70 commits apart over identical FWA tables (link#265) |
| FWA (the data) | `log_input.artifact_*`, `probe` rows | evidence, not proof (above). `data-raw/fwapg_load_capture.sh` (link#270, shipped in 0.82.0) writes `loader` rows from `load.sh`'s trace and has not yet run against a real load |
| discharge from wet (`discharge_source: wet`) | `log_input.table_comment` | the comment on wet's table names the build loaded (the manifest URL logged beside it is one fixed address). A study-area run holds its hosts to the dispatcher's load |
| observations, modelled crossings | `log_input.artifact_*`, `loader` rows | yes, by version id; none when the load was unpinned (above) |
| PSCIS, CABD | `log_input.artifact_*`, `loader` rows | by content only (`artifact_content_md5`); there is no version to re-fetch |
| bcfishobs (the code) | nothing: `bcfishobs_sha` is retired (link#451), and rows logged from 0.50.0 until 0.82.0 can hold a checkout's SHA | no. The object's version names the data, not the commit that built it |

**What the wrapper's rows would not show.** Its HEADs run after the load and
pin no version. A note marks an object that changed during the load when the
wrapper runs the load or is given `--start=`; from `--trace=` alone both times
are the trace file's, and such a change goes unmarked. The fwapg
commit goes in `source_artifact.notes`, which `log_input` does not copy, and
`order_parent` gets no `loader` row. Neither the driver's cross-host checks nor
`study_area_verify.sql` compares the FWA tables.

**One rule picks the bcfishpass build** (link#266, link#446). Each run takes the
first of: `LNK_BCFP_MODEL_VERSION` and `LNK_BCFP_DATE_COMPLETED`, which a
study-area run resolves once and hands to every host; the newest `LINEAR` build
by `date_completed` in `bcfishpass.log`; this host's newest baseline-ledger row
that loaded the reference views. `bcfp_pin_source` records which answered
(`env`, `db`, `ledger`). It pins the reference a run is compared with, not an
input to the model. The reference views come from one bucket and the build
identifier in the ledger from another's `log.json`, read separately, so a ledger
pin is not by construction the views' build.

`bcfishobs` is a *pipeline*, not a dataset: it matches observations onto the
stream network, and `lnk_barrier_overrides()` counts those upstream of each
barrier to decide which barriers are skipped. Different matching → different
barriers → different access. No link run runs that code: it reads the matched
result, `bcfishobs/observations.parquet`, so what names a run's upstream
observations is the object's version id. `study_area_verify.sql` fails a run in
which a finished group's `log_input` has none. The records a bundle adds beside
them (`overrides/observations_link.csv`, link#552) are not in that object; they
are a bundle file, which `config_hash` covers.

## Related

- link#264 — `fresh_sha` unread from DESCRIPTION rather than absent,
  `fresh_dirty` never set, `bcfishobs` unpinned (closed; #451 then retired the
  bcfishobs field)
- link#265 — record source-artifact identity (this document is its evidence base)
- link#266, link#446 — one rule for the bcfp reference build
- link#247 — `snapshot_stamp`, absorbed by #265 (the vintage gate reads load
  stamps)
- link#270 — `loader` rows for the FWA tables, from a wrapper around `load.sh`;
  open until it has run against a real load
- link#273 — change detection: a recorded loader ETag against a HEAD now
- link#276 — a run refuses hosts that hold different snapshot primitives
- link#451 — `bcfishobs_sha` retired
- link#465 — content md5 for the `api` primitives
- link#494 — one `cabd.dams` column layout on every host
