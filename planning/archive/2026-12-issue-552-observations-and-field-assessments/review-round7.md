## Checklist read

Index at `scratchpad/ck1/index`; full sections read in `code-check.md`: "A proxy is not the property", "Restore the bug and prove the guard fires", "Documentation Staleness". `code-check-r.md` scanned for integer casts, `nchar(NA)`, `expect_error` regexp (nothing applies beyond what is noted).

Scope: commit `2b280605` (round 6 fixes). Read only; no tests, queries or git writes run.

## Verdict table

### Code

| # | Item | Verdict | Evidence |
|---|---|---|---|
| C1 | `short()` with NA | holds | `is.na(x) \| ...` short-circuits to TRUE, so `nchar(NA)` never decides (`R/lnk_barrier_rules.R:395`) |
| C2 | `short()` with leading zeros | holds | `sub("^0+", "", x)` measures the value: `"0000000001"` passes and casts to 1; `"0"` becomes `""`, nchar 0, passes. The refusal is "value ≥ 1,000,000,000", as the message says |
| C3 | id of exactly 9 digits | holds | 999,999,999 < 2^31 − 1, so the cast at `:425-427` never gives NA for an accepted id. The 9-digit boundary has no test (a `<= 8L` mutant would pass the suite); the xref copy holds one 9-digit modelled id (`overrides/pscis_modelledcrossings_streams_xref.csv`, ELKR row). Noted, not a finding |
| C4 | order against the whole-number check | holds | `whole()` runs first (`:390`) and `bad()` stops, so `short()` sees only digit strings or NA |
| C5 | 10-digit ids are never real ids | holds on the data | in the bundle's xref CSV modelled ids are 6 to 9 digits except one 10-digit value (ATNA row, an aggregated id copied: 400002 + 1e9), and PSCIS ids are 4 to 8 digits; link offsets modelled ids by 1e9 (`R/lnk_crossings_union.R:199`, `R/lnk_barrier_rules.R:482`) |
| C6 | test: `modelled_crossing_id = "1001800041"` | fails without the fix, passes with it | without: whole, casts to 1001800041 (< 2^31), no error. With: message ends "...crossing's own id: modelled_crossing_id 1001800041" (`bad()` appends `": " id`), matching the regexp |
| C7 | test: `stream_crossing_id = "3000000000"` | fails without, passes with | without: `as.integer` gives NA with a coercion warning and no error, so `expect_error` fails |
| C8 | test: `expect_no_error(... "24764263")` | holds | 8 digits passes both checks |
| C9 | `unknown` query, PSCIS branch | holds | builds read PSCIS from `whse_fish.pscis_assessment_svw` (`R/lnk_pipeline_crossings.R:80,105`, `R/lnk_pipeline_pscis_build.R:68`), and a stream-keyed row joins only `crossings` PSCIS ids built from it |
| C10 | `unknown` query, modelled branch | **does not hold in one case** | see finding 1 |
| C11 | `unmatched` narrowed with `EXISTS fresh.modelled_stream_crossings` | holds | the table builds read (`R/lnk_crossings_union.R:56`, `R/lnk_pipeline_crossings.R:81`); the two queries partition modelled-keyed rows not in `<schema>.pscis` |

### Prose changed or added by 2b280605

| # | Location | Sentence (gist) | Verdict | Evidence |
|---|---|---|---|---|
| P1 | `CLAUDE.md` Owed | drop worktrees incl. `link-552-rerun` | holds | `data-raw/logs/observations_link_542/README.md` names the rerun worktree |
| P2 | `NEWS.md` | check script lists rows the province has since assessed, and rows naming a crossing the database does not hold | holds (omits the unmatched list, as before) | script `:55-75`, `:76-90` |
| P3 | `RUNBOOK.md:166-168` | lists ... rows naming a crossing the database does not hold "(they rule nothing)" ... and rows on unmatched modelled crossings | first and third parts hold; "(they rule nothing)" does not hold in one case | finding 1 |
| P4 | `RUNBOOK.md:168-169` | a crossing id of ten digits or more is refused before a run opens; no crossing's own id | holds (for an id written without leading zeros; the code measures the value) | `:393-399`; called from `.lnk_barrier_rules()` (`:100`), reached by `lnk_vocabulary_resolve()` (`R/lnk_vocabulary.R:305`) |
| P5 | dictionary CSV and rendered `inst/extdata/configs/README.md` | an id of ten digits or more is refused | holds; the two rows agree | both files, `modelled_crossing_id` row |
| P6 | script header item 3 | rows naming an id the database holds "neither as a PSCIS assessment nor as a modelled crossing" | does not hold as worded | finding 2 |
| P7 | script header item 3 | "such a row rules nothing" | does not hold in one case | finding 1 |
| P8 | script header item 4 | rows keyed by a modelled crossing in the database, matched to no PSCIS crossing | holds | script `:91-100` |
| P9 | script message `:87` | "such a row rules nothing" | as P7 | finding 1 |
| P10 | `R/lnk_barrier_rules.R:392-394` comment | aggregated id adds 1e9; past 2^31 the cast gives NA | holds | `:482`; R `as.integer` range |
| P11 | refusal message `:397-399` | an id ≥ 1,000,000,000 is not a crossing's own id | holds | C5 |
| P12 | `observations_link_542/README.md` | rerun code differs from head in roxygen and in the 10-digit refusal, which a header-only table never reaches | holds | `git diff cb619924 2b280605 -- R/` has only roxygen plus `:392-399`; `inst/` changes are the dictionary text; zero rows make `bad(logical(0))` a no-op |

### Other copies of the changed facts

| Location | Verdict |
|---|---|
| `CLAUDE.md` Status (2026-12-03) | no copy of the check script's lists or the id refusal; not stale |
| `research/barrier_rules.md` | no copy; not stale |
| `inst/extdata/configs/default/overrides/README.md` | no copy; not stale |
| `data-raw/logs/field_assessments_557/README.md` | no copy; not stale |
| `R/lnk_barrier_rules.R:350-355` roxygen of `.lnk_crossing_assessments_link()` | stale: its list of the reader's checks omits the new one (finding 3) |

## Findings

- **[severity: fragile]** `data-raw/crossing_assessments_link_check.R:76-84` (and its claims at `:14-17`, `:87`, `RUNBOOK.md:167`) — the `unknown` query treats a modelled-keyed row as unheld when its id is absent from `fresh.modelled_stream_crossings`, but such a row can still rule a crossing. `.lnk_crossing_assessments_link_join()` joins it to `<schema>.pscis` on `modelled_crossing_id` (`R/lnk_barrier_rules.R:488`), and `.lnk_pipeline_pscis_build()`'s xref Branch B writes the xref CSV's `modelled_crossing_id` into `pscis` even when that modelled crossing is not in the local table (`R/lnk_pipeline_pscis_build.R:497-501`; its comment at `:457` names a row whose modelled crossing is absent). The row is then printed as "such a row rules nothing" while it rules that PSCIS crossing, and may appear in the `later` list at the same time. Latent today: of the two xref rows that set both ids, the one with an absent modelled crossing carries a 10-digit id the new refusal blocks; the other (KITR) triggers this on any host whose modelled crossings lack its id. Fix: in the ELSE arm also require `NOT EXISTS (SELECT 1 FROM <schema>.pscis p WHERE p.modelled_crossing_id = c.modelled_crossing_id)` (the query would then need `sprintf` with `schema`).
  - **Rule:** code-check.md, "A proxy is not the property" (presence in the modelled table stands in for "can rule a crossing")
- **[severity: fragile]** `data-raw/crossing_assessments_link_check.R:14-16` — header item 3 says it lists rows naming an id the database holds "neither as a PSCIS assessment ... nor as a modelled crossing", but the query (`:79-83`) checks only the table the row's key names: a stream-keyed row whose id is absent from the PSCIS view is listed even when that number is a modelled crossing id the database holds (the case a reader most needs, an id put in the wrong column). The code is right; the header misdescribes it. Reword to "a PSCIS id the database's PSCIS assessments lack, or (for a row keyed by a modelled crossing) a modelled id it lacks".
  - **Rule:** none
- **[severity: fragile]** `R/lnk_barrier_rules.R:350-355` — the roxygen enumerating the reader's database-free checks ("an id (a whole number) on each row, unique per key; ...") was not updated with the new refusal of an id of 1,000,000,000 or more, so the function's own description of which ids it refuses is now incomplete.
  - **Rule:** code-check.md, "Documentation Staleness"

## Fixed (2b280605's follow-up), and the delta's enumeration (by the session)

- Finding 1: the `unknown` query's modelled arm also requires no `<schema>.pscis` row matched to the id, so a row the join can still rule is not called "rules nothing". Probe on a scratch bundle (`zz552_default_branch`): modelled id 999 listed as unknown, 1800041 listed as ruling its modelled crossing, PSCIS 57793 in neither.
- Finding 2: header item 3 now names the test per key kind, as the query applies it.
- Finding 3: the reader's roxygen lists the under-1,000,000,000 id check.

Every sentence the follow-up changed, against the code: header item 3 = the `unknown` query (both arms); the roxygen = `short()` in `.lnk_crossing_assessments_link()`; the message "such a row rules nothing" = the join (`.lnk_crossing_assessments_link_join()`: a PSCIS key absent from the assessments is in no `crossings` row, a modelled key absent from the modelled crossings and from `pscis` joins neither branch); RUNBOOK §2a's copy ("rows naming a crossing the database does not hold (they rule nothing)") holds for the same reason. No other copy changed.
