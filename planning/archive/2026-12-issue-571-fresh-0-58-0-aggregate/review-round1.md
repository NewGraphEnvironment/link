# Code-check round 1: branch 571-backlog-move-31-fresh-0-58-0-and-lnk-agg (base 5c714fef)

## Checklist read

- code-check-python.md: index lines read; no Python in the diff, so its 9 sections were not applied.
- code-check-r.md: read "`stats::aggregate()` has three separate silent behaviours…", "Postgres row order is never fixed unless the query fixes it…", "`load_all()` refuses an installed dependency below the `Imports:` floor…", "Under `R CMD check`, tests run from a temp dir…" by index; about 130 of 136 headings not read (no matching shape in the diff).
- code-check-shell.md: read "psql does not interpolate `:'var'`…", plus the index lines on `set -u`, `cd` failure, `a && b || c`, `grep -c`; about 72 of 77 not read.
- code-check-spatial.md: read "FWA `upstream_route_measure` misses the next segment's start" and "A relation between FWA watershed codes is not a place" by index; about 99 of 101 not read.
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows skipped; the standalone rules by index only.

Index, diff and changed files read from file.

## Verification done

- `R/lnk_aggregate.R`: fresh v0.58.0's `frs_aggregate()` resolves `ref` by `CROSS JOIN LATERAL … [ds, us) ORDER BY s.downstream_route_measure DESC, s.linear_feature_id LIMIT 1`, the same predicate and order as `lnk_agg_pts` (linear_feature_id is the FWA key, so the order is total). A point no segment holds gives no row under both. `ref_lfid` is still read by `.lnk_aggregate_barrier_pairs()` (:377). No other link caller passes a `where` reading `p.ref_lfid`. No `R/`, test or DESCRIPTION change between `59028b91` (arm B) and HEAD.
- `.lnk_fresh_floor()` reads the DESCRIPTION floor, so `lnk_preflight_fresh()` refuses below 0.58.0 as NEWS says.
- Numbers checked against the CSVs: 426,821 rows (80,388 + 111,881 + 176,088 + 58,464); 33,791 `c_moved_rows`; 823 `c_moved_zero_total`; 23,442 synthetic points; overlap crossings ADMS 3, BBAR 6, BULK 0; 54 digests (43 + 11, none moved); tokens; timings (A 17.5/21.6/47.6/18.6, B 12.6/19.3/42.8/7.4); builds 2.55 to 9.78 min; BBAR BT spawning 10.673 to 21.346; `syn_700262505` SK unmoved; 13 one-segment below-barrier rows; 121 `working_%` schemas on the local fwapg.
- `digest.R` skips empty tables (GR, KO, WCT habitat tables in these groups); `compare.R`'s key check would catch a table present on one side only, so "every persisted table" holds.

## Findings

- **[severity: fragile]** NEWS.md:74 (diff line 74; also data-raw/logs/fresh_pin_564/README.md:181) — "dropping the restriction on fresh 0.57.0 moves 33,791 of them, every one at an overlap" is contradicted by `arms.csv`. 33,791 is `c_moved_rows`, which counts only the habitat-total columns (`tot_moved`). Arm C also moves below-barrier columns at 13 BBAR rows at points inside one segment (`c_below_moved_one_segment` 13; `c_below_moved_rows` 4,746 against `c_moved_rows` 4,744 there), and `compare.R` stops on `tot_moved & !overlap`, so those 13 are not among the 33,791. So arm C moves at least 33,804 rows, and not every one is at an overlap. The README states the 13 rows two sentences later, so it contradicts its own first sentence; NEWS has no such caveat. Fix: say "moves the habitat totals of 33,791 of them, every one at an overlap (and, through a barrier at an overlap, the below-barrier totals of 13 more)" or similar.
  - **Rule:** none

- **[severity: fragile]** NEWS.md:73 (diff line 73) — "Where two Freshwater Atlas segments overlap, an older fresh counts a crossing's upstream habitat twice" overstates what the evidence shows. `overlap_summary.csv` and `overlap_points.csv` show it doubles only where the two segments share codes: ADMS SK `syn_700262505` keeps its total, and 823 rows with no habitat above them under arm A gain some (`arms.csv` `c_moved_zero_total` 61 + 39 + 694 + 29). The branch's own CLAUDE.md status block says "Dropping the restriction on an older fresh does not always double". Fix: "counts a crossing's upstream habitat once per segment holding it (twice where the two share codes)".
  - **Rule:** none
