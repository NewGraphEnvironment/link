# Findings — Backlog move 43: Upper-case codes in `lnk_presence(groups =)` (#637)

## Issue context

**If we do it:** `lnk_presence(groups =)` reads a group of upper-case species codes as `is_present()` already reads one code, so a hand-built group promotes what it names. **If we never do:** a caller who writes `groups = list(salmon = c("CH", "CM"))` gets no promotion and no warning, and reads a species absent that the group was meant to make present.

This is move 43 of `planning/backlog.md` (#633's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 43, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 57: Upper-case codes in `lnk_presence(groups =)`

**Why here:** #626 (`lnk_presence()` matches each `groups` member to the presence table's species columns with `intersect(groups[[grp_name]], species_cols)`, case-sensitive, so a hand-built group of upper-case codes promotes nothing and raises nothing). Found while planning move 41, which folded case in `is_present()` (PR #629); the bundle path (`.lnk_presence_groups()`) lower-cases first and is not affected. The issue's two options are to fold case or to refuse a member that is not lower case. A mechanism, so the plan decides it and names it; folding matches `is_present()`. Should the plan choose to refuse, an outside caller passing upper-case groups gets an error where it got a silent no-op, so the plan puts that choice to the owner and the build is no longer one to run headless. The package's own runs pass lower case, so no persisted output and no token moves. Done when: a hand-built upper-case group promotes or errors, a test pins it, and the roxygen `groups` bullet says which. No open move touches these files.

**Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `inst/extdata/configs/dictionary_presence_groups.csv`, `inst/extdata/configs/README.md`

**Decided at the gate:** nothing; the batch has no gate.

| issue | title |
|---|---|
| #626 | `lnk_presence(groups =)` ignores upper-case species codes silently |

## Comments

One, the in-flight claim from the dispatch. #626 has none.

## Measured while planning (2026-12-18, main at 3c1f97f5, fresh 0.60.1)

A one-row table, `ch` and `ct` marked, `cm` and `dv` empty:

| call | present |
|---|---|
| `groups = list(salmon = c("ch", "cm"))` | ch cm ct |
| `groups = list(salmon = c("CH", "CM"))` | ch ct (no promotion) |
| default groups, column spelled `CH` | CH ct dv (`CM` not promoted) |
| `groups = list(c("ch", "cm"))`, unnamed | ch ct (skipped silently) |
| two entries both named `a` | ch cm ct (second ignored) |

- `.lnk_presence_groups()` refuses a bundle whose presence table spells a column in upper case
  (`presence_groups names species the presence table lacks`), so that case is loud on the bundle path,
  but only where the bundle declares `presence_groups`: with none (`default_extrabreaks`,
  `default_rearbreaks`) the default groups are returned before the column check.
- `test-lnk_presence.R` (157 passed) and `test-dictionaries.R` (464 passed) pass on main.
- Every bundled presence table has lower-case columns.

## Who calls it

- `R/lnk_pipeline_prepare.R`, `R/lnk_pipeline_run.R`, `R/lnk_presence_check.R`,
  `data-raw/wsg_recompute_one.R` and `data-raw/habitat_variants_build.R` all pass
  `.lnk_presence_groups(loaded)`, lower-cased, over a bundle's presence table. So folding moves no
  persisted output and no token (`R/lnk_vocabulary.R` reads `.lnk_presence_groups()`, not
  `lnk_presence()`'s loop).

## Files that follow the edit

- `dictionary_presence_groups.csv` cites `R/lnk_presence.R:161` and `:162`; `test-dictionaries.R`
  checks each cited line names its column, so lines added above them fail it until moved.
- `configs/README.md` is rendered from the dictionaries and tested for staleness.
- `data-raw/pretest_inputs.csv`: `R/lnk_presence.R` is `any`; the dictionaries and README are `none`.
- `RUNBOOK.md` and `research/` mention presence groups and say nothing about case: no edit.

## Running the tests

- The shared library's `fresh` can be below the floor; the runs above used 0.60.1 from a library of
  its own.
- `R_ENVIRON_USER=/dev/null PGHOST=localhost PGPORT=1 PGDATABASE=none PGUSER=none PGPASSWORD=none`
  runs: the `lnk_presence`, `dictionaries` and `db_conn` test files gave 639 passes. The `db_conn`
  file still reached a local database on `localhost:5432` (`schema "working" already exists`),
  because `tests/testthat/setup.R` tries that first.
