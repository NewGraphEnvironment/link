# Findings — Backlog move 50: A built package out of the repository, and the access research re-read (#664)

## Read while planning (2026-12-23)

Each read is a probe to be repeated by the phase that rests on it.

### Batch 65

- `link_0.48.0.tar.gz` (7,396,008 bytes) is tracked at the root, added by 01686c904. A search of `data-raw/` scripts
  and `.github/` finds no reader of it. Neither `.gitignore` nor `.Rbuildignore` names built packages.

### Batch 66

- **(a) Settled schemas.** In the local fwapg, all 241 groups' newest `fresh_default.log` row is run
  `20261103_163715-269b585a` (link 0.78.2, `4dfbfa49`), with no unfinished row, and each group's newest
  `log_recompute` row is 0.78.2. 7 of those have a NULL `habitat_gate_n` (to be confirmed as the groups that held
  only paused species), and no group has `habitat_gate_lifted` above 0. So the December provincial runs did not
  write to this database's `fresh_default`. `fresh.log` holds rows for 12 groups only (0.68.6, 0.69.1). The
  invariant (`accessible` AND `access_<sp>` = 0) was not counted.
- **(b) Tolerance.** The fresh issue the three files name was closed as not planned on 2026-12-03: "link fixed the
  case that prompted it on its own side, so nothing is built." fresh 0.61.3's classify still tests
  `b.downstream_route_measure <= s.downstream_route_measure` exactly, and link still rounds breaks to the metre
  (`R/lnk_pipeline_classify.R`), so mechanisms A and A' still exist at classify time and the gate settles them.
- **(c) Thresholds.** `default`'s loaded `parameters_fresh`: GR 2, KO 2 (since 1990-01-01, control applied), BT 1,
  RB 1. The persisted `fresh_default` was built at 0.78.2, before #427, at 5, so its rows do not show today's lifts.
  GR records since 1990 above the barriers of `groups_blocked.csv` (read with `fwa_upstream()`, not the lift step):
  1 above each of the three KOTL barriers on blue_line_key 356570348 (BULL, 2000), 3 above the UKEC falls at
  359571382 m 52.2 (TURN, 1996 and 1997). `default`'s barrier control table has no row on either line.
  That read applied no presence filter: BULL's GR cell is removed by the overlay (#402), so the BULL record
  does not count and the KOTL barriers have none (plan review, `review-plan.md`).
- **(d) Kokanee presence.** `default` marks KO in 129 groups (returned by #516), CARP not among them;
  `bcfishpass` in 4.
- **Also moved:** #479 (0.93.0) a gradient position is held only by the owning group; #501 steelhead codes count as
  RB where RB is present; #535 a second BT lift rule (`salmon`); #423 the export carries `access`.
- **Unchanged and re-confirmed:** classify's breaks are filtered to the group (B), and all four habitat flags are
  gated on `accessible` at classify.
- **Research check** today: `access_columns.md` words=1445, verified=2026-10-20, `FLAG age`.

### Left as they are

- RUNBOOK §5's dam design text still says the override rules "are just not wired into `lnk_pipeline_access` yet",
  and `CLAUDE.md` holds re-model "Owed" lines later runs paid. Neither is one of (a) to (d) or a statement of the
  research file: outside this move.

## Sweep after the corrections (2026-12-24)

Corrected in `CLAUDE.md`: `fresh_default` settled, shared-line copies, the KO record count and threshold of 5,
the fresh tolerance, the 5-record salmon lifts, "cannot be validated", logged thresholds, and the dam
placeholders line's "until the provincial run re-models it" (not one of (a) to (d), the same kind of stale
claim about which build `fresh_default` holds).

Left, and why:
- Release summaries that say what that release did: "KO stays paused" (0.91.0), the four `ko` overlay cells
  (#472), "Kokanee waits on" (#534).
- `fresh#258` used as the name of the metre-rounding family (RUNBOOK §2, the segmentation section,
  `research/bcfp_segmentation_parity.md`): the plan keeps these.
- RUNBOOK §5's "CH row = threshold 5": the `bcfishpass` bundle matching bcfishpass, not `default`.
- RUNBOOK §6d's "(2026-10-14: only DUNC in `fresh_default` ...)": dated.
- "No local schema has a compatible reader today" (#274): about code moved since a build, which still holds.
- `score284_<variant>` in RUNBOOK and `research/habitat_validation.md`: the method's schema names.
- `research/README.md`'s row: the file's scope did not move.

## Code-check round 1 (2026-12-24)

Five findings, all stale or false statements (`review-round1.md`), all fixed. The fifth was taken with a
change: a gradient position is not always held by the owning group (`.lnk_sql_gradient_held()` keeps it in
another scanning group where the owner would never hold it), so the copies of "only the owning group" written
by this move were too strong too. Missed by the sweep because it searched `CLAUDE.md` by schema name and
kokanee, not for the holding of copies, and because the "cannot be validated" line was retired on the table
existing rather than on the validator's own check. R file comments that describe the holder rule were not read:
the plan changes no R code.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `load_all()` refuses the shared R library's fresh, below link's 0.61.3 floor | run with `R_LIBS` pointing at a scratch library holding the pinned fresh alone |

## Issue context

**If we do it:** a clone of link no longer checks out a 7.4 MB built package, and `research/access_columns.md` says which column answers "is this segment accessible" as the code and the persisted schemas stand. **If we never do:** every clone keeps the old package, and the research file keeps telling a reader that `fresh_default` is not settled and that a tolerance in fresh is coming.

The batches and their order are in `planning/backlog.md`, move 50. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 50, and places it nowhere in `planning/backlog.md`.

## Batch 65: The built package out of the repository

**Why here:** one file and one ignore line, too small for a move of its own.

**Touches:** `link_0.48.0.tar.gz`, `.gitignore`

**Decided at the gate:** nothing to decide. History is not rewritten, as #660 says; `.Rbuildignore` needs nothing, since `R CMD build` leaves a package's own earlier builds out.

**Done when:** the file is out of the tree, and a package built at the root does not show in `git status`.

| issue | title |
|---|---|
| #660 | A built package, link_0.48.0.tar.gz, is tracked at the repo root |

## Batch 66: `research/access_columns.md` re-read against the code

**Why here:** the same stale statements in a research file, `RUNBOOK.md` and `CLAUDE.md`. No code moves, so it shares a plan and a pull request with batch 65.

**Touches:** `research/access_columns.md`, `research/README.md`, `RUNBOOK.md`, `CLAUDE.md`

**Decided at the gate:** nothing to decide: the file says what the code does.

**Done when:** the four stale statements `planning/backlog.md` lists under batch 66 are each corrected in `research/access_columns.md`, `RUNBOOK.md` and `CLAUDE.md`, wherever each states or rests on it, and the research check reads the file `OK`.

| issue | title |
|---|---|
| #658 | Re-verify `research/access_columns.md` |
