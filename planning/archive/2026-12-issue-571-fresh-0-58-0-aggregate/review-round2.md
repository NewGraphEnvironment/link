# Code-check round 2: branch 571-backlog-move-31-fresh-0-58-0-and-lnk-agg (base 5c714fef)

## Checklist read

- code-check-python.md: index lines read; the diff holds no Python, so its 9 sections were not applied (not read in full).
- code-check-r.md: read "Postgres row order is never fixed unless the query fixes it…" in full; "`load_all()` refuses an installed dependency below the `Imports:` floor…", "Under `R CMD check`, tests run from a temp dir…" and "`stats::aggregate()` has three separate silent behaviours…" by index line; about 132 of 136 headings not read (no matching shape in the diff).
- code-check-shell.md: by index line only: "Two bash 3.2 traps under `set -u`", "A failed `cd` lets every later command run…", "`a && b || c` runs `c`…", "`grep -c` prints the count AND exits 1…"; about 73 of 77 not read.
- code-check-spatial.md: read "FWA `upstream_route_measure` misses the next segment's start" in full; "A relation between FWA watershed codes is not a place" by index; about 99 of 101 not read.
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped; the standalone rules by index only.

## Verification done

- `R/lnk_aggregate.R`: fresh v0.58.0's `frs_aggregate()` (fresh-564-v0580 `R/frs_aggregate.R:175-202`) resolves `ref` by `CROSS JOIN LATERAL … [ds, us) ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1`, the same predicate and total order as `lnk_agg_pts`; fresh v0.57.0 joined every holding segment (`R/frs_aggregate.R:162-165`). A point (crossing or barrier) no segment holds is dropped by both, as it was by the restriction's NULL compare. `ref_*` is still read by `.lnk_aggregate_barrier_pairs()`; no other `R/` code reads `p.ref_lfid`. Below-barrier totals subtract each immediate barrier's own `frs_aggregate()` total (`lnk_agg_imm` join), so a one-segment crossing's below-barrier total moves in arm C only through a barrier at an overlap, as NEWS and the README say.
- fresh 0.58.0's other changes: link calls `frs_point_snap()`, `frs_break_find()` and `frs_barriers_minimal()` with `to`, and no `frs_habitat()`; the four pinned internals' formals are identical at v0.57.0 and v0.58.0, so `R/lnk_preflight_fresh.R`'s "measured identical at … v0.58.0" holds. No other file in `R/`, tests or scripts pins 0.57.0.
- Every persisted table in `fresh` and `fresh_default` has `watershed_group_code`, so `digest.R`'s skip of tables without it skips none, and "every persisted table but the log tables" holds.
- Round 1's fixes: NEWS now says "moves the habitat totals of 33,791 of them, every one at an overlap (and the below-barrier totals of 13 more, through a barrier at an overlap)": `arms.csv` `c_moved_rows` 4,584 + 4,744 + 22,032 + 2,431 = 33,791, all `tot_moved` rows at overlaps (`compare.R` stops otherwise), and `c_below_moved_one_segment` 13 (BBAR), which cannot be among the 33,791; all synthetic points are overlap points by construction, so the 13 are real crossings, as the README's "whose crossing" says. NEWS "counting a crossing's habitat twice where the two share their codes" matches `overlap_points.csv` (BBAR's 4 moved real crossings exactly double within rounding) and the ADMS SK `syn_700262505` row (0.067 kept).
- Numbers checked against the CSVs: 426,821 rows; 23,442 synthetic points; 823 `c_moved_zero_total` (61 + 39 + 694 + 29); overlap crossings ADMS 3, BBAR 6, BULK 0; 54 digests (43 + 11, all `same`); tokens; builds 2.55 to 9.78 min; BBAR BT spawning 10.673 to 21.346; arm timings.

## Findings

- **[severity: fragile]** data-raw/logs/fresh_pin_564/README.md:183 (and CLAUDE.md:16, "arm B is no slower") — "No slowdown from fresh's per-point lateral: arm B took 12.6, 19.3, 42.8 and 7.4 s against arm A's 17.5, 21.6, 47.6 and 18.6 s" attributes the difference to fresh, but the arms ran once each in the order A, B, C on the same schemas with nothing controlling the cache. `timing.csv` shows the order effect is as large as B's lead: arm C runs arm A's code and fresh with more rows joined, yet took 9.6 s on `bcfishpass` ADMS against arm A's 18.6 s, and 17.0 against 17.5 on `default` ADMS. So A's times are cold and B's warm, and the A-against-B numbers cannot say B is no slower; at most B ran no slower than arm C (both warm), which is a weaker claim the text does not make. Reword to what was measured (one run each, B after A on a warm cache; B against C) or re-time with the order alternated.
  - **Rule:** code-check.md, "The probe is broken before the world is"

- **[severity: fragile]** data-raw/logs/fresh_pin_564/README.md:187 (and run.sh:539-541, the header) — "Each step waited for five consecutive quiet minutes on the database (13 and 4 minutes…)" is not what `run.sh` does. The loop (run.sh:589-595) takes five probes one minute apart and stops on the fifth without sleeping, so five consecutive quiet probes span four minutes, and the after step's "4 minutes" is that minimum: the README's own number contradicts its "five". Each probe also counts only client backends whose state is not `idle` at that instant, so a query that runs between probes is never seen; the header's "no other client has run a query on the database for five consecutive minutes" claims continuous coverage the sampling cannot give. Say "five quiet probes a minute apart (four minutes)".
  - **Rule:** code-check.md, "A proxy is not the property"

No defect in `R/`, `DESCRIPTION` or the test change.

Index, diff and changed files read from file.
