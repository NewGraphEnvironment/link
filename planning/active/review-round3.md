# Code-check round 3, branch 566-habitat-map-tiles

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped). The headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" not read (26), since none names a tool or shape this diff uses.
- code-check-r.md: "`on.exit()` at a script's top level never fires", "A database driver's value is not a base R type — and it fails twice", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires". About 190 headings not read.
- code-check-shell.md: "`aws s3 cp` cannot tell a missing key from a missing bucket", "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count". The rest not read.
- code-check-spatial.md: "tippecanoe stamps its command line into the file and tiles past an input it cannot open". The rest not read.

## Mechanism

The five earlier findings share one assumption: a sentence describing a property of an artifact (what a function or driver mode can do, when a column arrived, what a timer spans, when a script exits non-zero, how the bucket is configured) was written from text one step removed from the artifact, the plan, the plan review, an earlier summary or a step's name, and not read from the artifact itself. Each time the wording carried the scope of its source, either wider (any host, every pre-0.85.0 build, "nothing sets CORS") or narrower (tippecanoe alone, the two gated conditions), and nothing re-derived it. The places that mechanism reaches are every sentence in this diff and in #566 and #577 that states what the driver, the export, the tiles builder, the bucket or the check script does. Each was checked against the code at `9950ec6e` (unchanged at HEAD for `R/` and the driver), the bucket (read-only `aws`), the published and trial manifests, and the trial root on this host:

- CLAUDE.md block, run facts (commit `9950ec6e` is 0.103.0; 2.8 / 0.2 min; 71,339 segments; 20.1 MB; z14 read-back; md5 equal): hold (DESCRIPTION at the commit, build.log, publish.log, check.txt, readback.txt).
- CLAUDE.md, "the published root ... is a scheduled cloud run (`cyphersched202611141703-…`, 241 groups), newer than m4's": holds (published manifest: exported 2026-11-14 by 0.82.0, 241 runs, date_start 2026-11-14; the manifest key has one version).
- CLAUDE.md, the driver's BUILD `--tiles` always exports first, so the regression judgement refuses older builds: holds (habitat_publish.R:410-425; `.lnk_manifest_regressions()` R/lnk_scenario_export.R:1318-1327 compares `date_start` per group). An escape hatch exists (`--replace`), but the sentence names the refusal, not impossibility.
- CLAUDE.md, `lnk_tiles_build()` tiles any catalog's parts, the published root's included, and the driver has no mode that adds tiles without exporting: holds (lnk_tiles_build loads `catalog` parts by md5; its example reads the bucket's manifest; #335's spike measured the published root; no driver flag skips `lnk_scenario_export()`).
- CLAUDE.md / RUNBOOK, a tiles entry names every part of its config: holds (`.lnk_manifest_tiles_stale()`).
- CLAUDE.md, "no digest" reported not refused; moved `config_hash` ships no `config/`: holds (round 2's read of the code; `.lnk_publish_refusals()` gave 0 on this root).
- CLAUDE.md / RUNBOOK / README, only named prefixes have noncurrent expiry, `habitat-trial/` none, Standard-IA bucket-wide: holds (lifecycle rules: `habitat/` literal prefix; no rule prefix that `habitat-trial/` begins with; `transition-to-standard-ia` prefix "").
- CLAUDE.md / README / #566 / task_plan, the bucket's CORS rule allows GET and HEAD from any origin: holds (`get-bucket-cors`: methods GET, HEAD; origins `*`; headers `*`, so `Range` passes; `ETag` exposed). But see finding 2 on what a presigned URL buys.
- RUNBOOK bullet, an empty target has no live manifest so nothing is compared or replaced; a host whose builds are **older** cannot BUILD `--tiles` into a copy: holds (scoped by "older").
- README environment (fresh 0.57.1, tippecanoe v2.79.0 Homebrew, GDAL 3.13.3, run `20261103_163715-269b585a`): holds (this host's versions; report/runs.csv).
- README measurement table, including "the tiles step (parts into a scratch table, GeoJSONSeq, tippecanoe)": holds (`t1` wraps the whole `lnk_tiles_build()` call).
- README, CM modelled in BULK only, MORR `cm_*` absent: holds (parts.csv CM `wsgs` BULK; check.txt NA=28881).
- README, the two-group root's dependency map and barrier holders cover the province, id still `habitat/fwa/v1`: holds (round 2 read the manifest).
- check.R exit: holds (the `fail` vector covers every condition the script prints; its column-name dependence on `watershed_group_code.tile` would pass vacuously only if the tiles lost that contract column, and check.txt's per-group counts show it present in this run).
- #566 body (why not the published root, scoped to m4; done-when; CORS): holds.
- #577 bullet 1, "#502's provincial builds, or the next scheduled run, would carry it": conditional and not wrong about mechanics; not verifiable from this repo (the published manifest has had one version since 2026-11-14, so no scheduled run has published since). Not flagged.
- #577 bullet 2 (30 min, 7 GB): holds (round 2).
- #577 bullet 4, "A host that does not hold the published root's runs cannot BUILD `--tiles` into it": does not hold (finding 1). Same sentence in task_plan.md:54.
- #577 bullet 3 and task_plan.md:21, 54, "the lifecycle exclusion for `tiles/`": ambiguous against the bucket (finding 3).

## Findings

- **[severity: bug]** #577 body, "Before it", fourth bullet (and the draft it was filed from, planning/active/task_plan.md:54) — "A host that does not hold the published root's runs cannot BUILD `--tiles` into it: the export would put older builds in place of newer ones, and PUBLISH refuses that." The judgement that refuses is per group and by age: `.lnk_manifest_regressions()` (R/lnk_scenario_export.R:1318-1327) flags a group only where the run ids differ **and** the new build's `date_start` is earlier, beside dropped group:species pairs and per-group parts. A host holding newer builds of every group does not hold the published root's runs and is not refused; that is exactly the route the same issue's first bullet names for `access` (#502's provincial builds). Read as written, #577 says its own route is blocked. This is round 1's first finding again: CLAUDE.md and RUNBOOK were rescoped to "older" builds, the issue and the draft were not. Fix: "A host whose builds are older than the published root's (m4's `fresh_default`, 2026-11-03, for the 2026-11-14 root) cannot ...".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/tiles_trial_566/README.md:55-57, CLAUDE.md:24, #566 body ("Then:"), planning/active/task_plan.md:62 — the hand-off to the webmap says a browser reads the private prefix through a presigned URL, with no bound. An `aws s3 presign` URL lasts 3,600 s by default and at most 7 days (SigV4's limit; this host signs with long-term keys, so 7 days is reachable), so a map given one stops reading within a week, and the README itself says #548's public read covers `habitat/` only, never `habitat-trial/`. Written in round 2 as the replacement for the CORS claim, from the CORS rule alone, without the URL's lifetime. Fix: say the URL expires (at most 7 days), so the map needs a re-signing step or waits on the province publish under `habitat/`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** #577 body, "Before it", third bullet (and planning/active/task_plan.md:21, 54) — "The lifecycle exclusion for `tiles/`" names a prefix that already exists at the bucket's top level, holding other products (`tiles/bcgw/`, `tiles/discharge/`, `tiles/floodplains/`) under its own `noncurrent-30d-tiles` rule, while the habitat tiles live at `habitat/fwa/v1/tiles/` (and the trial's at `habitat-trial/fwa/v1/tiles/`). The wording is #335's relative key (RUNBOOK:1819, CLAUDE.md:58, outside this diff), copied into the new issue without checking it against the bucket's layout; an infrastructure change made from #577 as written can land on the wrong prefix and leave the habitat tiles moving to Standard-IA. Fix: name the full prefix, `habitat/fwa/v1/tiles/`.
  - **Rule:** none

index, diff and changed files read from file
