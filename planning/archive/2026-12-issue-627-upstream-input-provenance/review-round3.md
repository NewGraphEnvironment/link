## Checklist read

- code-check-python.md: in full.
- code-check.md: all 14 H3s under `## Mechanisms` (prose), plus "Documentation Staleness" and "Public bucket ≠ listable" (16 headings read, 27 not; evidence blocks and table rows skipped).
- code-check-shell.md: "On a fork, `main` may track upstream by design", "A verification command can be shadowed", "A failed `git fetch`", "`gh api` prints an HTTP error's body" (4 read, 73 not).
- code-check-spatial.md: "sf and terra can link different GDALs", "GDAL caches a failed `/vsicurl/` open" (2 read, 99 not).
- code-check-r.md: "A database driver's value is not a base R type" (1 read, 135 not).

index, diff and changed files read from file.

## Findings

Mechanism behind the earlier rounds: a true statement about one member (caller, mode, recorder, input, period) written as a statement about the whole set. Two places it still reaches:

- **[severity: fragile]** research/upstream_input_provenance.md, "What the wrapper's rows would not show", last sentence: "The cross-host checks compare the four snapshot primitives only, not FWA." This is new in this diff. "Not FWA" holds; "only" does not. For a bundle with `discharge_source: wet`, the driver also compares wet's discharge load across hosts. It takes the dispatcher's load id from the table comment (`data-raw/study_area_run.sh:602-627`). Cloud prep reloads with `--expect-load` and fails on a mismatch (`data-raw/cypher_prep.sh:280-295`), and worker prep refuses a different load (`data-raw/worker_prep.sh:175-192`). A reader would conclude that nothing stops two hosts classifying on different wet discharge. The pre-run parity check also compares code identities and `config_hash`, so "only" needs to be limited to the DB primitive comparisons, or dropped ("do not compare the FWA tables").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/upstream_input_provenance.md, "What pins each input today", row "discharge from wet": "pinned by `log_input.table_comment` and the manifest URL". The manifest URL is one fixed address (`.lnk_discharge_wet_manifest()`, `R/lnk_log.R:895-897`), and `data-raw/discharge_wet_load.R` says "The published manifest can move on between loads". It is the same string on every run whatever build was loaded, so it pins nothing; only the table comment names the build. The row is new in this diff.
  - **Rule:** code-check.md "A proxy is not the property"

Other places the mechanism reaches, checked and found to hold:

- Fork table and "default branches carry no local commits": the four compares and both default branches.
- "Of 11 commits": 11 distinct fwapg SHAs under `data-raw/logs/`, all 11 in the fork, 10 not in upstream `main`, `e6e1eb0` in it.
- "Recording what a load fetched needs no commit": each recorder is now named with its own fork.
- Vintages and URL templates: the dates for the two CSVs, observations, modelled crossings, four whole-table parquets and one per-group object; `load.sh` blocks and line numbers.
- Probe and loader replacement rules: match the `ON CONFLICT` clause. "Which is a reload outside the wrapper" leaves out a wrapper run that fails part-way (it records nothing), too marginal to list as a finding.
- Change detection: `loader` rows only, the two ETag objects, a failed HEAD on age, FWA outside the gate.
- md5 before link#465: the pre-run compare falls back to row counts, and `study_area_verify.sql` only notes it.
- `study_area_verify.sql` "fails a run": the arm has its own `RAISE` in the DO block.
- Wrapper `--trace=` against `--start=`: matches the script.
- `bcfishobs_sha` span (0.50.0 to 0.82.0): matches git history and NEWS.
- bcfp pin order, and `bcfp_pin_source` values: match `.lnk_bcfp_log_current()`.

No private infrastructure identity is added by the diff.
