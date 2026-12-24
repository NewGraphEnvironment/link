# Task: Backlog move 50: A built package out of the repository, and the access research re-read (#664)

**If we do it:** a clone of link no longer checks out a 7.4 MB built package, and `research/access_columns.md`
says which column answers "is this segment accessible" as the code and the persisted schemas stand. **If we
never do:** every clone keeps the old package, and the research file keeps telling a reader that
`fresh_default` is not settled and that a tolerance in fresh is coming.

Members: #660 (batch 65), #658 (batch 66). One phase per batch, one PR.

## Decided at the gate

Drafted 2026-12-23 by the planning session; no one approved it in this pane.

- **No decision for the owner.** `planning/backlog.md` says neither batch has one: history is not rewritten
  (#660), and the research file says what the code does (#658).
- **The two facts the re-read rests on are measured, and the measurement is committed** under
  `data-raw/logs/access_columns_658/` (which schemas are settled; which grayling and kokanee barriers lift at
  today's threshold). A research file carries no number without its producer. Planning session.
- **Other statements the re-read finds stale are corrected too,** in the research file and wherever
  `RUNBOOK.md` or `CLAUDE.md` repeats them: #658 asks to correct what moved. Planning session.
- **Mentions of the fresh tolerance issue that only use it as a name for the metre-rounding family stay**
  (RUNBOOK §2, `CLAUDE.md`'s segmentation section, `research/bcfp_segmentation_parity.md`): none of them says a
  fix is coming. Planning session.
- **2026-10 measurements stay, dated as measurements.** #658.

## Phase 1: batch 65, the built package out of the repository (#660)

The plan review changed nothing here.

- [x] Before building: the backlog's members re-check for batch 65, as `/planning-init` step 4 gives it
- [x] `git rm link_0.48.0.tar.gz`
- [x] Add `link_*.tar.gz` to `.gitignore`, with a one-line comment
- [x] Prove it: build the package at the repo root (vignettes skipped) with an older `link_0.48.0.tar.gz`
      also sitting there. `git status --porcelain` names neither file; `git check-ignore -v` names the new
      rule; the new tarball lists no `link_*.tar.gz` inside it, so `.Rbuildignore` needs no row. Delete both
      files after

## Phase 2: batch 66, `research/access_columns.md` re-read against the code (#658)

The four statements `planning/backlog.md` lists, called (a) to (d) below: (a) which schemas are settled,
(b) the tolerance in fresh, (c) the lift threshold for grayling and kokanee, (d) the groups kokanee is
modelled in.

The plan review changed: both measurements (what counts as settled, how the lift step is run), the
grayling and kokanee corrections, and the `CLAUDE.md` sweep.

Loading the package needs `R_LIBS` set to a scratch library holding fresh at `DESCRIPTION`'s pin (0.62.0
since #657 merged, 0.61.3 at planning) alone, where the shared library is older.

- [x] Before building: the backlog's members re-check for batch 66, as `/planning-init` step 4 gives it
- [x] Measure which persisted schemas in the local fwapg are settled, SELECT only. Schemas: `fresh_default`,
      `fresh`, `fresh_default_mad`, `fresh_default_minimal`, `fresh_default_parent` (not the `_pretest_*`,
      `_dev_20261103`, `_history`, `_535_*` or score and `zz*` scratch). Per schema and group: the newest
      `log` and `log_recompute` rows (versions, `habitat_gate_*`, dates). Per schema, group and species: rows
      in `streams_habitat_<sp>`, `accessible` TRUE, rows with no `streams_access` row, rows with NULL
      `access_<sp>`, and `accessible` TRUE where `access_<sp>` = 0
  - a group is **settled** where its newest write was gated (`log.habitat_gate_n` not null, or a
        `log_recompute` that started after `log.date_end`), and **unknown** where it has no `log` row or no
        access rows. A zero count over no rows is not evidence: `fresh_default`'s RB and KO habitat tables
        are empty, and most of `fresh`'s BT habitat groups have no access rows
  - commit the script and its CSVs under `data-raw/logs/access_columns_658/`
- [x] Measure the grayling and kokanee barriers of `data-raw/logs/access_disagree_349/groups_blocked.csv` at
      `default`'s current rules, through the build's own lift step. Commit the script and its CSV
  - in a scratch `zz658_<wsg>` for each group holding a barrier (UKEC, KOTL, UPCE): `lnk_pipeline_setup()`,
        then `.lnk_pipeline_prep_load_aux()`, `_observations(cfg = cfg)`, `_gradient()`, `_natural()` and
        `_overrides()`. Drop the schemas after
  - never pass a persisted `barriers` table to `lnk_barrier_overrides()`: it creates indexes on it. Do not
        copy `data-raw/overrides_scope_time_349.R`'s call, which passes `parameters_fresh`; the build passes
        `.lnk_lift_rules(cfg, loaded)`
  - evidence rows exist only for lifted barriers, so also count, per barrier, the records above it in
        `<scratch>.observations_province` (every group's records, each kept by its own group's presence)
  - the rows: GR at TURN's UKEC falls (359571382 m 52.2) and at the three KOTL barriers on 356570348; KO at
        the three Peace barriers on 359572348 (held by UPCE)
  - expected, from the planning and review reads: TURN's falls lifts for GR (3 records since 1990), the
        KOTL barriers stay (0 counting records: the one record is in BULL, which no longer marks GR), the
        Peace rows lift for KO. This is what a re-model would do, not what `fresh_default` holds: it was
        built at a threshold of 5
- [x] `research/access_columns.md`, corrected in place:
  - (a) "Which schemas are settled": what the measurement shows for each schema, with the build version it
        holds. Expected for `fresh_default`: settled at 0.78.2, holding no RB or KO habitat, and built before
        #427 (thresholds) and #479 (one holder). `score284_*`, named there, no longer exists in the database
        measured
  - (b) the near-equal bullet: the tolerance issue was closed as not planned (2026-12-03), so the gate is what
        settles A and A′
  - (c) B's grayling conclusion ("GR in ELKR and BULL ... and TURN ... each with 1-3 GR records"): BULL no
        longer marks GR (presence overlay, #402), and the re-read at 2 takes the measurement's counts. KO's
        "threshold 5"
  - (d) the KO paragraph: "presence marks KO only in CARP, NATR and PARS", "by bcfishpass's rule 17 count"
        and "Most KO records upstream sit in groups the presence table lists without KO" are all false under
        `default` now (129 groups since #516; PCEA, FINA and FINL among them; CARP not). "KO in NATR, PARS
        and CARP" (mechanism B) and "CARP's KO and RB are no longer blocked" (verification build) stay, dated
        as measured then
  - also: a gradient position on a shared line is held only by the owning group since #479 (builds before it
        keep the copies); `default`'s RB rule counts steelhead records as RB since #501; BT has a second lift
        rule (#535); the export carries `access` beside `has_barriers_dnstr` (#423)
  - the 2026-10 table, verification build and parity paragraphs stay, each dated as what was measured then;
        the `**Verified:**` line takes the date of this re-read, #658 and the new log prefix
- [x] `RUNBOOK.md`: §3's bullet that a tolerance could fix A and A′ (b); §5's "persisted under each" and "only
      RB counting for RB"
- [x] `CLAUDE.md`: every present-tense statement that repeats or rests on (a) to (d), in the repo's
      "Superseded" style. Found so far: the 2026-10-20 status section (`fresh_default` is not settled; the
      fresh tolerance; shared-line copies; the KO record count and threshold of 5; the RB rule), the
      presence-check section's "needs 5 records", the 2026-10-21 section's "`fresh_default` ... cannot be
      validated under `default`" (it has `streams_near_river` now) and the export section's "In local
      `fresh_default` that is DUNC alone" for logged thresholds. The list is not closed: read every line
      `grep -n fresh_default CLAUDE.md` returns (60 at planning), and every line naming kokanee, KO or a
      lift threshold
- [x] Sweep the three files and `research/` again for each of (a) to (d) and each "also" item, and record in
      `findings.md` what was left and why. `research/README.md`'s row changes only if the file's scope moves
- [x] soul's `research_check.sh` reads `research/access_columns.md` `OK` (under 3,000 words)

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: Phase 1 by the build and `git status`; Phase 2 by the two committed measurements,
the sweep, and the research check. No R code changes. `RUNBOOK.md` ships with the package, so the PR states
`Bump: patch`, and closes #664, #660 and #658.
