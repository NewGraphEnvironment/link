# Code-check round 3: branch 571-backlog-move-31-fresh-0-58-0-and-lnk-agg (base 5c714fef)

## Checklist read

- code-check-python.md: index lines only (9 headings); the diff holds no Python, so none was applied and the file was not read in full.
- code-check-r.md: read "Postgres row order is never fixed unless the query fixes it…" in full; "`load_all()` refuses an installed dependency below the `Imports:` floor…" and "`stats::aggregate()` has three separate silent behaviours…" by index line; 133 of 136 headings not read (no matching shape in the diff).
- code-check-shell.md: by index line only ("Two bash 3.2 traps under `set -u`", "A failed `cd` lets every later command run…", "`a && b || c` runs `c`…", "psql does not interpolate `:'var'`…"); 73 of 77 not read.
- code-check-spatial.md: read "FWA `upstream_route_measure` misses the next segment's start" in full; "A relation between FWA watershed codes is not a place" by index; 99 of 101 not read.
- code-check.md: every H3 title under `## Mechanisms` (14) and each one's bold rule sentences (table rows skipped); the full prose was not read end to end (68 KB). Standalone rules by index only.

Index, diff and changed files read from file.

## Findings

- **[severity: fragile]** R/lnk_preflight_fresh.R:173 — the new comment says the 0.58.0 floor "refuses a fresh that would double a crossing at an overlap". That is round 1's finding 2 surviving in a code comment: an older fresh doubles a point's totals only where the two overlapping segments share their codes. Where the lower segment carries another `localcode` it adds a different set: ADMS SK `syn_700262505` kept its total (`overlap_points.csv`, 0.067 / 0.067), and 823 rows with an arm-A total of zero gained habitat (`arms.csv` `c_moved_zero_total` 61 + 39 + 694 + 29). fresh's own 0.57.2 NEWS says the same: "exactly double where the two segments share their codes". NEWS and CLAUDE.md were corrected; this comment was not. Suggested wording: "…a fresh that would count a crossing's upstream habitat once per segment holding it (twice where the two share codes)".
  - **Rule:** none

- **[severity: fragile]** data-raw/logs/fresh_pin_564/README.md:24 — "BBAR, the group with the most crossings at an overlap in fresh's `crossings.csv` (5) whose last build took under 15 minutes and that held no `working_<wsg>`" says BBAR is the only group meeting the rule. It is not. Recounted from fresh v0.58.0's `inst/extdata/crossings.csv` against the local `fwa_stream_networks_sp` (`[ds, us)` held by more than one segment), COLR, BRKS and CLAY also have 5. COLR and CLAY hold no `working_<wsg>`, and their newest `fresh_default.log` builds took 2 to 5 minutes. (BRKS holds `working_brks`.) So BBAR is one of three eligible groups tied at 5, picked by a tie-break the README does not give. The other counts in the sentence hold (OKAN 13, ELKR 7, ALBN/COTR/GUIC/UBTN 6), and each of those groups holds a `working_` schema. Say "one of three groups tied at 5 (with COLR and CLAY)" and name the tie-break.
  - **Rule:** none

No defect in `R/lnk_aggregate.R`, `DESCRIPTION` or the test change:
- fresh v0.58.0's `frs_aggregate()` (`R/frs_aggregate.R`, the `CROSS JOIN LATERAL … ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1` over `[ds, us)` on `whse_basemapping.fwa_stream_networks_sp`) reads the same table with the same predicate and total order as `lnk_agg_pts`.
- Its `ref` and `p` aliases are what `upstream_where` names.
- A point no segment holds is dropped by both: by the CROSS JOIN, and before this change by the restriction's NULL compare.
- `ref_*` is still read by `.lnk_aggregate_barrier_pairs()` (:377-383).
- The four pinned internals' signatures are identical at v0.57.0 and v0.58.0 (read with `git grep` at both tags).
- No `R/` code or test still names 0.57.0 as a pin.
- `git diff 5c714fef 59028b91 -- R DESCRIPTION` touches only `R/lnk_aggregate.R`, `R/lnk_preflight_fresh.R` and `DESCRIPTION`, so arms B and C ran the same R code apart from comments and the restriction (C has it removed by hand). They differ only in fresh.

## Mechanism

All four earlier findings, and both above, come from one shared assumption. **The prose states the property the measurement was designed to establish, not the narrower set the check or the data actually covered.** The plan expected a pure double, at every overlap, with a quiet database and the cost isolated to fresh. Sentences written from that plan carry its quantifier ("every one", "twice", "no slowdown", "five consecutive quiet minutes", "would double", "the group with the most"). The evidence covers less: only the total columns, only shared-code overlaps, one uncontrolled run order, instantaneous probes, a tied maximum. Each round fixed the instance it was shown. The fix that ends this is to re-derive every summarising sentence from the CSV or the code line that produced it, as below. Patching one instance at a time does not.

## Enumeration: every sentence this branch wrote or changed

Evidence key: CSVs are in `data-raw/logs/fresh_pin_564/`. "fresh 0.58.0" means `/fresh-564-v0580` source or NEWS.

### NEWS.md

| # | Sentence (abridged) | Verdict | Evidence |
|---|---|---|---|
| N1 | Heading: fresh 0.58.0, and `lnk_aggregate()` leaves each crossing's segment to fresh | holds | DESCRIPTION; R/lnk_aggregate.R `upstream_where` |
| N2 | Pin moves to v0.58.0 (floor and Remotes), so a host needs 0.58.0: `load_all()` and `lnk_preflight_fresh()` refuse anything older | holds | DESCRIPTION; `.lnk_fresh_floor()` reads the floor (rounds 1-2); findings floor proof |
| N3 | `frs_aggregate()` places each point on one segment since fresh 0.57.2, by the rule `lnk_aggregate()` used (highest start, then lowest id) | holds | fresh NEWS 0.57.2; frs_aggregate.R lateral; lnk_aggregate.R:190-204 |
| N4 | So `lnk_aggregate()` no longer holds the walk to its own pick; it still resolves each point, for the barrier totals | holds | `upstream_where`; `.lnk_aggregate_barrier_pairs()` |
| N5 | Where two segments overlap, an older fresh walks upstream from both, counting a crossing's habitat twice where the two share their codes | holds | fresh 0.57.0 joins every holding segment; fresh NEWS 0.57.2; overlap_points.csv BBAR |
| N6 | The floor, not the signature check, refuses one; the overlap test guards fresh's placement | holds (the test runs only with a database; CI skips it) | formals unchanged; findings red/green run (0.100 vs 0.050) |
| N7 | No per-crossing row moves, and nothing persisted moves (measured) | holds for the measured set, which the next sentence scopes | arms.csv `ab_rows_differ` 0; compare.csv 54 `same` |
| N8 | Old code on 0.57.0 and this release on 0.58.0 give identical rows for every crossing and a point at the start of every overlapping segment (426,821 rows) | holds. 80,388 + 111,881 + 176,088 + 58,464 = 426,821. Synthetic counts 3,693 / 5,626 / 10,430 equal a fresh DB count of segments starting inside another, and no two segments share a start in these groups. "Every overlapping segment" means a segment overlapping the one below | arms.csv; DB query |
| N9 | Dropping the restriction on 0.57.0 moves the habitat totals of 33,791, every one at an overlap | holds | arms.csv `c_moved_rows` sum; compare.R stops on `tot_moved & !overlap` |
| N10 | …and the below-barrier totals of 13 more, through a barrier at an overlap | holds | arms.csv `c_below_moved_one_segment` 13. By `.lnk_aggregate_species()`, below = total minus the immediate barriers' totals, and the point's own total did not move, so a barrier total moved |
| N11 | The four builds digest equal in every persisted table but the log tables (54), same tokens | holds | compare.csv 43 + 11 all TRUE; the tokens CSVs diff empty |
| N12 | Owed: 0.58.0 into each shared library; the pre-run gate | holds | — |

### RUNBOOK.md §8d pin paragraph

| # | Sentence | Verdict | Evidence |
|---|---|---|---|
| R1 | The pin is v0.58.0 since the release that closed #564 | holds | DESCRIPTION |
| R2 | `frs_aggregate()` places each point on one segment itself (fresh 0.57.2), so `lnk_aggregate()` no longer restricts the walk | holds | as N3 and N4 |
| R3 | No persisted output moves and no per-crossing row moves (data-raw/logs/fresh_pin_564/) | holds as a summary that points to the scoped evidence. It drops NEWS's "on four builds" scope, the same form as the #511 sentence | compare.csv; arms.csv |
| R4 | That change is invisible to the formals check, so the 0.58.0 floor guards it | holds | `frs_aggregate` formals unchanged |
| R5 | The pre-run gate owes a run once the dispatcher holds 0.58.0 at the tag | holds | — |
| R6 | It was v0.57.0 from #511 (reservoir lines; fresh_pin_511/), and v0.56.0 from 0.90.0 (#507) | holds | moved text, unchanged facts |

### CLAUDE.md: new status block

| # | Sentence | Verdict | Evidence |
|---|---|---|---|
| C1 | Move 31 lands #564; pins v0.58.0 (floor and Remotes) | holds | DESCRIPTION |
| C2 | fresh 0.57.2 places each point by the rule link used; `upstream_where` drops the restriction; `lnk_agg_pts` keeps its resolution for the barrier pairs | holds | as N3 and N4 |
| C3 | The floor is the guard; the overlap test guards placement; with the restriction dropped on 0.57.0 it fails (0.100 against 0.050 km) | holds | findings.md Phase 1 red run. The test's one blue line makes the extra `ref` row double by the same-line measure clause whatever the codes |
| C4 | No output token moves | holds | tokens CSVs |
| C5 | Owed: 0.58.0 on hosts (the proof host held 0.57.1); the pre-run gate; drop the scratch libraries and worktrees | holds | the shared library reads 0.57.1 now |
| C6 | Arms A and B identical on one build each…: 426,821 rows over every crossing plus a synthetic point at every overlap start | holds | as N8 |
| C7 | Timed once each in order A, B, C, arm B was no slower than C (both warm); against A the order may account for the gap | holds | timing.csv. B < C in all four. C ran after B |
| C8 | The pin moves none of 54 digests | holds | compare.csv |
| C9 | Dropping the restriction on an older fresh does not always double; where the lower segment carries another localcode the walk adds what lies above that code instead (SK `syn_700262505` kept its total; 823 rows gained some) | holds (roughly: same-line habitat upstream by measure is still counted from both `ref` rows, so "instead" is about the other-line part) | overlap_points.csv; arms.csv |
| C10 | Where both share codes it doubles exactly (BBAR's 4 real crossings at an overlap) | holds. Spawning and rearing double within the 0.001 rounding of overlap_points.csv. Shared codes are taken from fresh's NEWS, not queried here | overlap_points.csv |
| C11 | `crossings.csv` is read and discarded: `.lnk_crossings_union()` drops and rebuilds (R/lnk_crossings_union.R:120); the `none` row is right in effect; the CSV count is a proxy (BBAR 5 there, 6 in the build) | holds | :120 is the DROP. Nothing between load and the union reads `<schema>.crossings` (prepare and pscis_build grep). Recounted BBAR 5; arms.csv `overlap_real` 6 |
| C12 | The proof host's fwapg holds 121 leftover `working_<wsg>` schemas (ELKR, ALBN, COTR, GUIC, UBTN among them) | holds | `pg_namespace` count 121 now; those five present |

### CLAUDE.md: the two "Superseded" edits

| # | Sentence | Verdict | Evidence |
|---|---|---|---|
| S1 | (#533 Owed) Superseded 2026-12-03 (#564): 0.58.0 owed instead; this Mac held 0.57.1 that day | holds (that the #533 "this Mac" is the same host was not checked) | shared library `packageVersion("fresh")` 0.57.1 |
| S2 | (#478 fact) Superseded: fresh places each point on one segment since 0.57.2, and link no longer restricts it | holds | as N3 |

### data-raw/logs/fresh_pin_564/README.md

| # | Sentence | Verdict | Evidence |
|---|---|---|---|
| D1 | Header: Verified, Issues, Produced by | holds | — |
| D2 | What was asked: fresh 0.57.2 places each point by the rule link applied through its `where`… | holds | as N3 |
| D3 | Nothing moves | holds (scoped below) | — |
| D4 | Every per-point row identical between A (5c714fef, 0.57.0) and B (59028b91, 0.58.0): 426,821 rows; synthetic point at the start of every segment that starts inside the segment below it | holds | arms.csv; timing.csv heads and fresh versions; DB recount |
| D5 | The comparison can see the double count. Arm C moves 33,791 rows, every one inside two segments, never below A | holds. "Never below A" is compare.R's stop, not a column of the cited CSVs | compare.R; arms.csv |
| D6 | Where the two share codes the total doubles: BBAR's 4 real crossings… (BT spawning 10.673 against 21.346) | holds | overlap_points.csv |
| D7 | Where the lower carries another localcode, arm C adds what lies above that code; SK `syn_700262505` keeps its total; 823 zero-total rows gain | holds | overlap_points.csv; arms.csv |
| D8 | Below-barrier totals move with them, and at 13 BBAR rows whose crossing is on one segment, through a barrier at an overlap | holds loosely. BBAR has 4,733 overlap below-moves against 4,744 total-moves, so not one-for-one, and the sentence does not say "every" | arms.csv |
| D9 | Every persisted table's digest identical: 54 (43 + 11), same counts and tokens (the two token strings); log tables not compared | holds | compare.csv; tokens CSVs; digest.R `NOT LIKE 'log%'` |
| D10 | Timing: each arm once, order A, B, C, no cache control; the three sets of seconds | holds | timing.csv |
| D11 | "So fresh's per-point lateral made arm B no slower than arm C" | holds weakly. B and C run the same R code and differ only in fresh. B is faster in all four single runs although C ran later | timing.csv; `git diff 5c714fef 59028b91 -- R` |
| D12 | How: `run.sh` builds…, habitat gate at model time, no recompute; before 5c714fef (0.103.0) on v0.57.0 (cc56d676); after 59028b91 on v0.58.0 (6b13be42) | holds | `git rev-parse` of both tags; DESCRIPTION at 5c714fef; run.sh |
| D13 | Scratch libraries, shared library untouched, `FRESH_GIT_SHA` | holds | run.sh |
| D14 | Five probes in a row, a minute apart (13 and 4 minutes); a statement between probes is not seen; the first passed in the last idle minutes of a test suite run | holds for the mechanism (run.sh:58-66). "13" is not in any committed file: the run.sh stdout with "waited N min" was not kept. "4" is the loop's minimum | run.sh; findings.md |
| D15 | Builds took 2.6 to 9.8 min | holds | builds.csv 2.55 to 9.78 |
| D16 | After each `before` build run.sh copies crossings and barriers into `zz564_in`, adds synthetic points, drops `working_<wsg>`; aggregate.R reads one build | holds | run.sh `snapshot()`; aggregate.R |
| D17 | Groups: ADMS both configs, BULK (#478), **BBAR, the group with the most (5) … under 15 min … no working schema** | **does not hold** (finding 2): COLR and CLAY tie at 5 and are eligible | recount from crossings.csv; `pg_namespace`; `fresh_default.log` |
| D18 | OKAN (13) left out; ELKR, ALBN, COTR, GUIC, UBTN (6 or 7) held working schemas | holds | recount; `pg_namespace` |
| D19 | The count is a proxy; builds hold ADMS 3, BBAR 6, BULK 0; synthetic 3,693 to 10,430 | holds | arms.csv |
| D20 | compare.R stops on…; the plan's every-overlap check reported, not stopped | holds | compare.R |
| D21 | Scratch schemas dropped | holds | `pg_namespace`: no `fresh_pin564%` or `zz564%` |
| D22 | Re-run command | holds (`$OLDPWD` is the repo root inside each subshell after `cd`). A second run appends duplicate rows to `timing.csv` | aggregate.R |
| D23 | Stamps: link and fresh shas; PostgreSQL 17.5; package versions | not checked (no committed log shows the server version) | — |

### Script headers

| # | Sentence | Verdict | Evidence |
|---|---|---|---|
| H1 | run.sh 1: refuses unless the library's fresh is the step's version and no `working_<wsg>` exists; five probes a minute apart; QUIET_MAX_MIN then exit 3 | holds | run.sh:40-71 |
| H2 | run.sh 2: groups, configs, env, copy into `zz564_in`, drop working, `R CMD INSTALL -l` writes no RemoteSha, logs, one retry | holds. A build that fails twice does not stop the loop, and `RUN564_<step>_DONE` still prints, but compare.R's exit-0 check catches it | run.sh |
| H3 | aggregate.R: one arm; same build for every arm; A, B, C definitions; timing appended | holds | aggregate.R; timing.csv |
| H4 | digest.R: every base table but log tables, per group, columns in name order; adapted from 511 without `lake_rearing` | holds. Tables with no `watershed_group_code` or no rows are skipped; none of the first kind exist (round 2), and the second kind are caught by compare's key check | digest.R |
| H5 | compare.R 1 to 4 and outputs | holds. The "never below A" check runs over all rows, which is stronger than "there" | compare.R |

### R/ and test comments

| # | Comment | Verdict | Evidence |
|---|---|---|---|
| K1 | lnk_aggregate.R:186-191: since 0.57.2 `frs_aggregate()` places each point itself by this same rule, so the walk reads the segment this table names; the table feeds the barrier pairs | holds | same table, predicate and order in fresh 0.58.0 |
| K2 | lnk_aggregate.R:207-208: the point's one segment (`ref`, which `frs_aggregate()` resolves) gives its codes | holds | frs_aggregate.R `) ref` |
| K3 | lnk_preflight_fresh.R:170-173: a behaviour change is invisible to the check; `frs_aggregate()` places each point since 0.57.2 with no formal moving; the floor refuses "a fresh that would double a crossing at an overlap" | **does not hold** in its last clause (finding 1) | overlap_points.csv SK row; arms.csv; fresh NEWS 0.57.2 |
| K4 | lnk_preflight_fresh.R:210-211: internals measured identical at v0.55.1 … v0.58.0 | holds | `git grep` of the four signatures at v0.57.0 and v0.58.0 |
| K5 | test-lnk_aggregate.R:169-170: fresh places the point on one of them (0.57.2); this test guards it and fails if counted twice | holds | the red run; the test's single blue line makes the extra row a double |
