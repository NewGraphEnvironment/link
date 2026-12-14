# Code-check round 4 (#584)

## Checklist read

- `code-check-python.md`: in full (no Python in the diff).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14), table rows and evidence blocks
  skipped; under Rules that stand alone, "Documentation Staleness" and "Bare `y`, `n`, `on`, `off`,
  `yes`, `no` are booleans in YAML 1.1" (index lines).
- `code-check-r.md`, by heading (5 read in full): "Rscript reads a script as it runs, so never edit a
  script while a run of it is in flight"; "`$` on a list partial-matches, so a longer sibling key
  answers for a missing one"; "A `function(...)` mock hides arguments the real callee no longer
  accepts"; "Inserting a helper between a roxygen block and its function rebinds `@export`";
  "`match()` treats NA as a matchable VALUE". The rest (about 195 headings) not read: no tool or shape
  in this diff.
- `code-check-shell.md`: index lines only, for `wait` with no argument, a failed `cd`, `local`,
  `pipefail`, `a && b || c`, `set -u`; no section read in full (about 115 headings not read).
- `code-check-spatial.md`: index lines for the FWA measure rules only; no section read in full
  (about 120 headings not read).

## Checked and holding

- Code: `.lnk_range_pred()` is text-identical to fresh v0.60.1's `.frs_range_pred()`
  (`R/utils.R:1857`); every `lnk_habitat_gate()` caller (`lnk_pipeline_run()`,
  `wsg_recompute_one.R`, both `habitat_variants_build.R` sites) goes through
  `.lnk_habitat_gate_overlay()`; the `range_mode` default is forced before `overlay` is touched;
  `frs_habitat_connect()` reads `known_upstream = NULL` as all and `character(0)` as none, as the
  config check returns them, and reads `cluster_rearing` with the same `isTRUE` link refuses on;
  `<schema>.user_habitat_classification` exists whenever the config check lets the trigger through;
  the overlay is additive FALSE to TRUE on any truthy row, so the "trigger is a no-op under the
  overlay" claim holds by mechanism as well as by measurement; `.frs_run_connectivity` is a wrapper of
  `frs_habitat_connect()` at v0.60.1; no `getFromNamespace(".frs_run_connectivity")` remains; the
  dictionary `file:line` refs land on their tokens at HEAD and fresh v0.60.1; `frs_habitat_classify()`'s
  `overwrite` defaults TRUE, so RUNBOOK's "`overwrite` TRUE" holds without link passing it.
- Every number in NEWS, the CLAUDE.md block, RUNBOOK, both research files and the README's Results
  section against `km_bcfp_before_vs_after.csv`, `km_default_arms.csv`, `cmp_*.csv` (10 of 55, 22, 28,
  9 of 11), `babl_sk_*.csv` (96.64 / 97.73 / 97.76 / 100.47), `morr_st_*.csv` (−6.6, −0.8),
  `round_only_matches.txt`, `elkr_wct_changed.txt` (the three lines hold one WCT row each in the
  bundle's CSV, checked directly), `dupkeys.csv`, and the `done in` lines of every log (BABL
  `bcfishpass` 70.2 to 73.2 min; `default` serial 4.7 to 5.9).
- `b81c98c4` to HEAD changes only a comment in `R/` and the `bcfishpass` config, so NEWS's "at this
  release ... with neither key set" rests on the keys-absent arm.

## Mechanism

Round 3's mechanism (a sentence written from the story of the run rather than from the file it
cites) still holds in the stall account, the dupkey account, and three producer claims. The code is
clean apart from one stale count.

## Findings

- **[severity: fragile]** `data-raw/logs/known_habitat_573/README.md:68-74` ("The stall") and
  `CLAUDE.md:30` — the stall account names the wrong neighbours. `stream_babl.log` has BABL's
  `default_branch` starting 06:35:22Z, and `glog_BABL_default_branch.log` dates its near-river walk
  from 06:37:21Z; `stream_morr.log` has MORR's `default_before` running 05:17:12Z to 09:32:35Z and
  MORR's `default_branch` starting only at 09:38:39Z.
  - So "MORR's `default_before` ... beside BABL's `default_before` and then its `bcfishpass` build"
    leaves out the build it ran beside for about 175 of its 255 minutes: BABL's `default_branch`,
    sitting in the stalled walk.
  - "Two `default` builds at once (BABL and MORR's `default_branch`) each sat ... for 3.8 h and
    0.75 h" pairs the two `default_branch` builds for BABL's whole 3.8 h. For the first ~3 h of it the
    other build was MORR's `default_before`.
  - The same logs hold a counterexample to "two `default` builds at once stalled": both groups'
    `default_before` builds ran at once from 05:17 to 05:24, and BABL's finished in 6.9 min.
  - CLAUDE.md's "(CPU-bound, no waits, hours)" fits BABL's walk (3.8 h); MORR's sampled walk was
    0.75 h.
  - Fix: state the timeline the three logs give.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `data-raw/logs/known_habitat_573/README.md:34-36` — "The 0.58.0 counts
  failed (no near-river table under `bcfishpass`; the first query grouped near-river by `species_code`
  ...); `build.sh` was fixed before the 0.60.1 builds." Neither cause is in any committed file:
  `dupkeys.csv` carries only `dupkey query failed`.
  - The committed `build.sh` is not the version that wrote those rows. It sends psql's stderr into
    `dupkeys.csv` (`>> ... 2>&1`), and none of the failed rows has error text beside it.
  - `build.sh`'s mtime is 05:24:56Z (committed in `6d5da45c` at 05:25:57Z). BABL's `bcfp_keysabsent`
    build, a 0.60.1 build, started under `build.sh` at 05:24:12Z (`stream_babl.log`), and MORR's
    `default_before` at 05:17:12Z. Both invocations were in flight when the file was edited, and bash
    parses each `for` loop when it reaches it, so both ran the earlier text. "Fixed before the 0.60.1
    builds" does not hold for BABL's keys-absent build. Its row comes out right only because that
    version already handled a build with no near-river table.
  - Editing a script two runs were executing is the hazard this rule names (bash, like Rscript, reads
    the rest of the file from a byte offset).
  - Fix: name what the file timestamps show, and say the 0.58.0 failure causes are not recorded.
  - **Rule:** code-check-r.md "Rscript reads a script as it runs, so never edit a script while a run
    of it is in flight"

- **[severity: fragile]** `data-raw/logs/known_habitat_573/README.md:3-4` and `:10-12` — three
  statements have no committed file behind them. `grep` finds each only in the README.
  - "FWA `fwapg_sha` 9d1ed83b" and "bcfishpass primitives `v0.7.15-52-gc9c26cd`, as stamped in each
    build's `log`": the `log` rows are in the scratch schemas, and no committed file copies them.
  - "`zz584_bcfp_arm` was seeded for BULK and ELKR (19 groups from `fresh`, MORR among them ...)": the
    README itself says the seed line went to the terminal, so the count and the membership are from
    memory.
  - The MORR membership matters to the arm. In `bcfp_before` and `bcfp_after`, BULK was built before
    MORR, and MORR was a target the seed left out, so BULK read no MORR rows. If the arm's seed held
    MORR, its BULK build read rows the after-build's did not.
  - Fix: commit the stamps and the arm's seed line (or re-run `seed.R`'s `need` computation, which
    writes nothing), or drop the figures.
  - **Rule:** none

- **[severity: fragile]** evidence script headers. Two claim more than the files show.
  - `data-raw/logs/known_habitat_573/run_arm.sh:3-5` says "As run 2026-12-07 after run_serial.sh;
    its build log is build_bcfp_arm.log". The script was first committed in `44c282e8` (round 3),
    after that build (`build_bcfp_arm.log` starts 12:42:24Z). It is a reconstruction of what was run,
    and no file records the invocation; say so.
  - `data-raw/logs/known_habitat_573/seed.R:4-5` says the seed exists "so the before and after builds
    of link#584 read the same downstream rows". The README (lines 6-12) says the rows were not the
    same in every arm. And BULK's rows in `bcfp_before` and `bcfp_after` came from each schema's own
    build, not from the seed.
  - **Rule:** none

- **[severity: fragile]** `data-raw/logs/known_habitat_573/measure.R:111-116` — the category
  `'contained, cleared by connectivity'` is assigned to every contained, uncredited segment whose
  `access_sk` is not 0. Nothing in the query tests connectivity.
  - Under `bcfishpass` the overlay is off, so those segments may never have been classified as
    spawning. `babl_sk_bcfp_before.csv` and `babl_sk_bcfp_after.csv` still publish 71.785 km on 300
    segments as "cleared by connectivity", a cause nobody measured.
  - Related: README:55-56 says `default` "credits 96.64 km by exact containment". 0.213 km of that
    lies on segments the containment test does not match (`straddling` TRUE 0.001, `sub-metre end`
    TRUE 0.212, `babl_sk_default_branch.csv`), which the build credits by its rules.
  - Fix: name the category for what it tests ("contained, not credited, accessible").
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `R/lnk_preflight_fresh.R:235` — "data-raw/query_habitat_thresholds_mad.R
  reaches a fifth internal". This branch drops the pinned internals to three, and link no longer
  reaches `.frs_run_connectivity`, so `.frs_rule_to_sql` is the fourth internal link reaches. It is
  the same class as round 2's "fifth" in `R/lnk_habitat_gate.R`, one comment block over.
  - **Rule:** code-check.md "Documentation Staleness"

index, diff and changed files read from file
