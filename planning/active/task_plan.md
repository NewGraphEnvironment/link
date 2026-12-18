# Task: Backlog move 43: Upper-case codes in `lnk_presence(groups =)` (#637)

**If we do it:** `lnk_presence(groups =)` reads a group of upper-case species codes as `is_present()`
already reads one code, so a hand-built group promotes what it names. **If we never do:** a caller who
writes `groups = list(salmon = c("CH", "CM"))` gets no promotion and no warning, and reads a species
absent that the group was meant to make present.

One batch (57), one member (#626), one PR.

## Decided at the gate

No plan gate in this pane: these are drafted, for the coordinator's plan gate.

- **Fold case, do not refuse** (mechanism, decided while planning, 2026-12-18). It matches
  `is_present()`, which folds since 0.112.1; a refusal would give an outside caller an error where
  there is a silent no-op today.
- **Fold both sides:** the group's members and the presence table's column names. Today an upper-case
  column (`CH`) is missed by the default lower-case groups too, through the same `intersect()`.
- **The result keeps the table's spelling** in `present` and `absent`, as it does now.
- **Not changed:** an unnamed entry of `groups` is skipped silently, and a second entry with a
  repeated name is ignored (`groups[[name]]` returns the first). That is another defect than #626's:
  it is named in the PR body, and an issue is filed only on the owner's word.
- **`.lnk_presence_groups()` is not changed:** it already lower-cases the bundle's members.
- **Release:** no `DESCRIPTION` or `NEWS.md` edit on the branch; the merge writes both from the PR
  body (below).
- **What folding changes beyond the issue** (review): a custom bundle that declares no
  `presence_groups` and spells its presence columns in upper case would now promote whole groups.
  No bundle link ships does either, so the PR body says "no shipped bundle's output moves", not "no
  output moves".

## PR body (the review found none drafted)

- `Bump: patch`
- `Closes #637`
- `Closes #626`
- NEWS line: **`lnk_presence(groups =)` ignores the case of species codes**, so
  `list(salmon = c("CH", "CM"))` promotes as `c("ch", "cm")` does; it promoted nothing and raised
  nothing before ([#626](https://github.com/NewGraphEnvironment/link/issues/626); backlog move 43,
  [#637](https://github.com/NewGraphEnvironment/link/issues/637)). A presence table with an
  upper-case column is promoted too, and `present` and `absent` keep the table's spelling.
- Also say: no shipped bundle's output or token moves; and, as found and not changed, an unnamed
  `groups` entry is skipped, a repeated group name is ignored, and
  `R/lnk_pipeline_prepare.R`'s `!tolower(sp) %in% pres$present` skips every species' break set on a
  presence table with upper-case columns (already so on main).

## Phase 1: Batch 57, upper-case codes in `lnk_presence(groups =)` (#626)

- [ ] Before building: `source ~/Projects/repo/soul/skills/_shared/soul_shared.sh && T=$(soul_published_tree ~/Projects/repo/soul) && bash "$T/skills/_shared/members_check.sh" origin 637 637-backlog-move-43-upper-case-codes-in-lnk --batch 57`.
      On a non-zero exit, or any line but `FREE`, build nothing: write the line under
      `## Open decisions` and stop.
- [ ] R library: `load_all()` refuses a `fresh` below the `DESCRIPTION` floor. Where the installed one
      is below it, install the `Remotes:` pin (v0.60.1) alone into a library of its own and run with
      `R_LIBS`; the shared library is left as it is. Record the `fresh` version the tests ran on, not
      a path.
- [ ] Baselines, while the tracked files still equal `origin/main`, kept outside the repo (never
      stash or check out to get them later): `devtools::test()` run as
      `R_ENVIRON_USER=/dev/null PGHOST=localhost PGPORT=1 PGDATABASE=none PGUSER=none PGPASSWORD=none`,
      and `lintr::lint()` on `R/lnk_presence.R` and `tests/testthat/test-lnk_presence.R` run in the
      repo (it tracks no `.lintr`, so the default linters apply; compare, do not clear). Live tests use a local fwapg on `localhost:5432` where one is up,
      whatever those variables say (`tests/testthat/setup.R` tries it first) and create schemas
      there; the variables only stop the fallback reaching a database the environment names.
- [ ] Add failing tests to `tests/testthat/test-lnk_presence.R`, on the `ADMS` or `TEST_CH` mock rows,
      where promotion changes the answer (not `ELKR`): upper-case and mixed-case members give the same
      `present` and `absent` as lower-case ones; an upper-case table column is promoted by the default
      groups, spelled as the table spells it. Run them on the unchanged function and see both fail.
- [ ] `R/lnk_presence.R`: match members to columns by
      `tolower(species_cols) %in% tolower(groups[[grp_name]])` as a logical index, in place of
      `intersect()` and its `next`.
- [ ] Roxygen `groups` bullet: a group's codes and the table's columns are matched whatever their
      case, so an upper-case group promotes and raises nothing. `devtools::document()`; stage only
      `man/lnk_presence.Rd`, and report any other file it rewrites.
- [ ] `inst/extdata/configs/dictionary_presence_groups.csv`: move its two `consumed_by` line numbers
      (`R/lnk_presence.R:161`, `:162`) to the lines that name `group_code` and `species_code` after
      the edit, if those lines moved. Rebuild `inst/extdata/configs/README.md` with
      `Rscript data-raw/dictionary_readme_build.R`.
- [ ] `devtools::test()` and the two `lintr::lint()` calls again, the same way; read any new failure
      or lint against the baselines.
- [ ] `/code-check`, then commit.

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate runs again before the next provincial run (`R/lnk_presence.R` maps to `any` in
      `data-raw/pretest_inputs.csv`).

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: the two new tests fail on the unchanged function and pass after it; `test-dictionaries.R`
holds the dictionary's line references and the rendered README; the existing promotion tests hold the
lower-case answers, which every shipped bundle's input gives.
