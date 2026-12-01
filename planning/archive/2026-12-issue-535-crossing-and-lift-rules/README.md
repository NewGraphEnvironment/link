## Outcome

Backlog move 23 (#535) settled what `default` adopts from the crossing-rule and lift-rule mechanisms 0.93.0 built. For #520, prepare's first steps were run per group over all 241 `default` groups at 0.99.0 to count a second bull trout lift rule (two salmon or steelhead records since 1990); the owner then adopted it counting salmon only, because a juvenile steelhead is not told from a rainbow trout in hand. `default` now declares `parameters_barrier_lifts.csv` and resolves to `acc-v9`. For #341 the province's PSCIS result turned out to be its own fish passage protocol, so `default` keeps it as its one crossing rule and no crossing file changed; field assessments as a rule source were split out as #557. What was learned: a lift row is not a change in access (most added lifts sit at 15 % and 20 % positions that never block BT); the province applies its 2011 score table with each middle-class upper bound in the higher class and full embedment needing both 30 cm and 20 %; and a summer- or winter-run code names a run, not a life stage. The six review rounds each found a figure computed over one population and written about another (per-lift record pairs summed as records, a check over identical segments written as covering all, the raw PSCIS result written as `default`'s set); the steelhead split was cut, not reworded a fourth time. Write-up: `research/barrier_rules.md`, "Several lift rules per species" and "Which crossings are human-made barriers".

## Measurement

- The candidate (with steelhead) adds 963 BT lifts province-wide; 334 sit at a BT-blocking position; 123 open 1,626 km of BT-present FWA stream line in 20 groups. Salmon only: lifts at 253 BT-blocking positions, 102 opening 1,402 km. The estimator, checked on an ADMS build, was within 0.09 % (1,225.52 against 1,226.64 km).
- Proof on six groups (ADMS, JERV, LNIC, COWN, PARK, SQAM): 73 BT lifts and 1,073.10 km of BT accessible km, against the estimate's 1,073.19; no other species' access, habitat or mapping code moves on unchanged segments.
- PSCIS: the original result is the final score's class on 12,948 of 12,949 scored assessments; the stored scores match a recomputation on all but 2 of 11,963 complete assessments read as the province applies the table (1,792 read by its text). Outlet drop and slope times length in place of the result would take 9,429 of 11,997 assessed crossings out of the set.
- Each group's count took 69 to 125 s (median 85) at four jobs; 241 groups in 88 min.

## Evidence

- `data-raw/logs/lift_rules_520/` (its README; `run/`, `proof/`)
- `data-raw/logs/barrier_rules_535/` (its README; `*.sql`, `*.out`)

## Owed

- After the merge: drop `zz535`, `fresh_535_before`, `fresh_535_after`, every `w535*` schema and the two worktrees; a catalog query shows none remain. Never a `working_<wsg>` schema.
- Every `default`-family group re-models at the next provincial run (to the new token if the rule is adopted), after the pre-run gate runs again (`inst/extdata/` changed under 4a, or under decision 2 (b) to (d)); then `streams_parent` is rebuilt (`streams_parent_build.R --verify`).
- Under 4a: the merging session runs `data-raw/vocabulary_version_fill.R <version>` at the release and stages `vocabulary.csv` with the release commit.
- Under 4a: BT accessible km the rule opens province-wide, read from that provincial run against the estimate here.
- (Not owed: decision 2 was (a).) Under decision 2 (b) to (d): the province-wide table of built crossings by class, from that run.

Closed by: the pull request for branch 535-backlog-move-23-which-crossing-and-lift
