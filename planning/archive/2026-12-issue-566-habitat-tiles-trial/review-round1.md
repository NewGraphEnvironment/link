# Code-check round 1, branch 566-habitat-map-tiles

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Not read: the 26 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs", since none names a tool or shape this diff uses (Security, "Secrets in Committed Files" and "Credentials" were checked against the logs by grep instead).
- code-check-r.md: "`on.exit()` at a script's top level never fires", "A database driver's value is not a base R type — and it fails twice", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`read.delim()` quotes by default, so a `"` in a field silently swallows rows". About 190 headings not read.
- code-check-shell.md: no heading read (the diff adds no shell). All its headings not read.
- code-check-spatial.md: no heading read beyond the tippecanoe index line, which the diff's evidence already follows. All its headings not read.

What I checked, besides reading: the trial root's manifest on m4, `fresh_default.log` for the two builds' token and discharge columns, the bucket's lifecycle rules, a `head-object` on the published tiles key (size, version id and ETag match readback.txt and the manifest), and the code in `R/lnk_tiles_build.R`, `R/lnk_scenario_export.R` and `data-raw/habitat_publish.R` behind each mechanism claim.

## Findings

- **[severity: bug]** CLAUDE.md:27 — "Only a host holding the published runs, or a newer build, can tile the published root" is not true of link. `lnk_tiles_build()` (exported) tiles the parts a catalog lists, loading them by md5 into a scratch table, and its own example builds tiles from `lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")`. Any host with the FWA stream network can tile the published root's parts that way, without exporting again. Only the driver's BUILD `--tiles` is restricted, because it always runs `lnk_scenario_export()` first (habitat_publish.R:410-425), and that export is what the regression judgement refuses. RUNBOOK's new bullet keeps the scope ("cannot BUILD `--tiles` into a copy of that root"). The CLAUDE.md fact drops it, and it is the line #577's planning will read: it says the province tiles must wait for a newer build or a host holding the cloud runs. The tiles would lack `<sp>_access` (the root predates it), and attaching them takes an internal (`.lnk_manifest_tiles_set()`), but they are possible today. Scope the sentence to BUILD `--tiles`, or say what it takes.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** CLAUDE.md:29 — "A build logged before `streams_md5` (0.85.0) exports with 'no digest', and its missing token and discharge columns read as untokened and `fwapg`" ties two other column ages to the 0.85.0 boundary. The trial's own two builds (link 0.78.2, before 0.85.0) carry all four token columns (`cut-full-top acc-v5 grad-seg q-fwapg`) and `discharge_source = fwapg` in `fresh_default.log` (read on m4). Token columns came with #414 and `discharge_source` with #331, both before 0.78.2. So a build before 0.85.0 does not, as such, have missing token or discharge columns. The NA handling exists in the code (`.lnk_export_discharge_source()`, the `untokened` count), but it applies to builds older than those columns, not to this one. As written, the "fact" says this trial exported untokened builds, and it did not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** data-raw/logs/tiles_trial_566/README.md:31 — "tippecanoe alone | 0.3 min" mislabels the figure. The 0.3 min in build.log is the driver's timing around the whole `lnk_tiles_build()` call (habitat_publish.R:418-422, `t1` before the call). That covers loading the parts into the scratch table, writing the GeoJSONSeq and running tippecanoe. CLAUDE.md's #335 block splits the province figure into those three steps (load 12.6, GeoJSONSeq 5.0, tippecanoe 12.6), so "tippecanoe alone" will be read as comparable with that 12.6, and it is not. Label it "tiles build (load, features, tippecanoe)".
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/tiles_trial_566/check.R:104 — the exit status covers only `bad_total` and `extra`. A segment missing from z14 (line 61), a sources-to-parts mismatch (line 50, `md5s equal: FALSE`) or a database count other than the entry's `features` each print and still exit 0. A missing segment is also dropped from the species comparison (`j` keeps only matched rows), so its values are never compared. On this run check.txt shows 0 missing and `TRUE`, so the recorded claims hold. A re-run that gates on the script's exit (as "every segment matches the database" implies) would pass with segments missing. Either fold `nrow(miss)` and the md5 test into the `quit()` condition, or say in the header that those lines are read, not gated.
  - **Rule:** code-check.md "A guard that fails toward pass"

No leaked private information found. The logs carry `~` and `<tmp>` in place of home and temp paths, and no address, account id or credential. The S3 version ids and bucket name are not secrets. Host labels and run ids (m4, cypherjob1) follow the repo's accepted use. Lifecycle claims (no noncurrent rule covers `habitat-trial/`, because `habitat/` is a literal prefix; Standard-IA is bucket-wide) match the bucket's configuration. Every other number in README.md, the RUNBOOK bullet and the CLAUDE.md block matches check.txt, stats.txt, publish.log, readback.txt or the manifest.

index, diff and changed files read from file
