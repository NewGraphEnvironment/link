## Checklist read
- code-check-python.md: in full (nothing in the diff is Python).
- code-check.md: the Mechanisms prose read for "A guard that fails toward pass", "A guard's scope, escape hatches, and remedies", "A fixture that cannot reach the failure mode", "A proxy is not the property", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things" (6 of 14 mechanism sections; the other 8 not read, nothing in the diff uses their shape).
- code-check-r.md: headings read: "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "testthat counts an uncaught error under `error`, not `failed`", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`strsplit()` drops a trailing empty field...", "`match()` treats NA as a matchable VALUE", "`paste()` with a zero-length argument returns length ONE" (7 headings; the rest not read).
- code-check-shell.md: headings read: "An Actions `run:` step with no `shell:` has no `pipefail`", "`a && b || c` runs `c` when any step before the `||` fails" (2 headings; the rest not read).
- code-check-spatial.md: none (nothing spatial in the diff).
- index, diff and changed files read from file.

## Findings (round 3 angle: the allowlist against every skip reason the suite can emit)

Method: parsed every `tests/testthat/*.R` with R and extracted all 483 non-`skip_if_no_db` skip calls (`skip`, `skip_if`, `skip_if_not`, `skip_on_*`, `skip_if_not_installed`, `skip_if_offline`, `local_fwapg`, and the `skip_if_no_*_lib` / `skip_unless_*` helpers; the helpers' bodies read), read the context of each unmatched one for what runs before it, and checked the allowlist regex and the step's R against the reasons. I also read the runner log of run 50585060358 (the `source-tests` job at 4ad78f36): 1784 tests, 278 skipped, and the reason table is the seven in the brief, every one matched by `known`.

No issues found. The detail behind that:

**Unmatched skips that would fire on a Linux runner with no database, no tippecanoe, bash 5.2, R 4.6: none.**

- Skips behind `skip_if_no_db()` (the 258 "No database connection" rows) never reach their later reasons, so every `needs the local docker fwapg`, `psql not on PATH`, `pg_dump not on PATH`, `checkout dirty`, `psql absent`, `... not persisted here` and `no FWA streams` skip is unreachable with no database. The `psql` skips in test-schema_consolidate.R, test-study_area_finish.R, test-study_area_hosts.R and test-pretest.R all come after the database skip.
- Skips behind `skip_on_ci()` (`local_fwapg()` and the live test in test-lnk_preflight_vintage.R, which also holds `skip_if_offline` and "the bucket did not answer a HEAD"; test-lnk_presence_measures.R's live test) skip as "On CI" first, which is on the list.
- The `data-raw/... absent`, `R/ source not available`, `source tree not available`, `not a git checkout`, `data-raw not in this tree`, `no git checkout, or the default branch has no table`, `bundled taxonomy YAML not present...` and `default rules.yaml not installed` skips are exactly the ones the job exists to turn red; every one resolves in a full checkout (none appears in the runner's table), and none of their texts contains an allowlist substring. The append-only one is separately asserted by the `app` check.
- `skip_if_no_*_lib` helpers: a missing lib is a skip (unlisted, so red, correct); a missing bash 5.1 is `testthat::fail`, so it counts under `failed`. Bash 5.2 on the runner passes, as the run shows.
- `tippecanoe-decode not installed` (test-lnk_tiles_diff.R) is not matched by `tippecanoe not installed`, but it sits after the `tippecanoe` skip in the same test, so it cannot fire on a runner without tippecanoe. It would fire (red) on a runner that has tippecanoe and not its decoder, which is a real mismatch of the tool list and correct to surface.
- Environment-sensitive skips that are unlisted and do not fire today, so they matter only if the runner image or install method changes (each turns the advisory job red, which is the intended direction for a lost test): `no version-shaped RemoteSha installed` and `installed fresh is not a git-backed install` (test-lnk_pkg_git_state.R, depend on pak recording `Remote*` fields), `link is not loaded from a git checkout here`, `link loaded without srcrefs (not load_all)` (test-pretest.R; the job sets `R_KEEP_PKG_SOURCE`), `en_US.UTF-8 collation not available on this host` (test-lnk_log.R), `this platform's cs_CZ collation does not reorder CH` (test-lnk_vocabulary.R, only if cs_CZ is installed), `no port to hold` / `no free port in the range to test with` (test-lnk_publish.R), `fresh checkout lacks <pin>` (only with a sibling fresh checkout, which the runner lacks). A testthat "empty test" skip (a `test_that` body that reaches no expectation) would also be unlisted. None fired in the measured run.

**Allowlist alternatives too wide: none that matters.**

- Tested against a set of reasons by `grepl(known, ...)`: all seven measured reasons match; `On CRAN`, `tippecanoe-decode not installed`, `en_US.UTF-8 collation not available`, `Database is read-only (no write permission)` and `empty test` do not match. `On CI$` anchors only its own alternative, so it matches a reason that ends in "On CI" and nothing naming a file. `No database connection`, `no local fwapg`, `collation not installed` and `no fresh checkout beside link` are each one literal phrase and none appears inside a missing-source reason in the suite.

**The R in the step.**

- `skips` is `NULL` when nothing skipped, so the `else` branch sets `unknown <- FALSE`; `tab` is not read there, and the final `if (any(unknown))` only reads `tab` when `unknown` has a TRUE, so the two branches are consistent. A non-NULL `skips` always has at least one row, so `tab` has at least one row after `Freq > 0`, never zero.
- `table(file, reason)` with a multi-line reason (newlines kept by `trimws`) or an empty reason gives its own row (checked in R 4.x); an empty reason is not matched by `known`, so it reds, which is the intended direction.
- `conditionMessage()` carries the "Reason: " prefix, and none of the alternatives is anchored at the start, so the prefix does not matter.
- `stop()` order: the append-only test check, then failed or errored, then unknown skips, so a failure is named before a skip; each stop gives a distinct message.

**CLAUDE.md and NEWS.md against the code.** The subsection and the NEWS bullet describe the allowlist (no database, a tool or sibling checkout the runner lacks, a locale), a failed test, and the vocabulary test needing to have run; the list also holds the CI-only skip and the `LNK_FWAPG_CURRENT` unset skip, which neither sentence names, a gap in the prose and not a defect. "A new test that reads the source tree needs no workflow change" holds: a source-tree test's skip reasons are unlisted, so they red on their own.

## Clean
No issues found.
