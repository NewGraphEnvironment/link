# Code review, round 3 (enumeration): backlog move 52 (#683)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of every H3 under `## Mechanisms`, without table rows and evidence blocks. The other sections were read as index lines only.
- `code-check-shell.md`: 14 sections, a long one cut at its end. "Two bash 3.2 traps", "Quoting", "Parallel writers sharing one output file", "`mktemp` template needs enough X's", "`wait` with no argument", "`if ! cmd; then rc=$?`", "A verification command can be shadowed", "A second `trap … EXIT`", "A failed `cd`", "Over Tailscale SSH to a Mac", "`a && b || c`", "An Actions `run:` step", "`pipefail` fails", "An `ssh` inside a remote command". The other headings were read as index lines only.
- `code-check-r.md`: 15 sections, the last in part. "`on.exit()` at a script's top level", "Tests that silently do not run", "A `skip_if_not()` skips only its own block", "Base name shadowing", "`$` on a list partial-matches", "`paste()` with a zero-length argument", "`strsplit()` drops a trailing empty field", "`identical()` on two reader results", "Under `R CMD check`", "`deparse(body(f))` excludes formal defaults", "`expect_false(identical(x, y))`", "Postgres row order", "An `information_schema` lookup", "Rscript reads a script as it runs", "`system2(stdout = TRUE)`". The other headings were read as index lines only.
- `code-check-spatial.md`: index lines only; nothing in the diff is spatial code.

index, diff and changed files read from file

## The schemas live test code makes, drops or writes to

Two lists, neither made with the test's own code.

- **From the database.** The 57 test files that can open a connection were run from a frozen worktree, one process a file, with `log_statement=mod` for their sessions (rows written show too, not only DDL): 0 failures, 5 skips, 31,339 statements. The database held the same schemas after as before.
- **From the source.** Every call to `Sys.getpid()`, `test_schema_name()` or `local_test_schema()`, found in R's parse data outside `test-schema_names.R`: 101 sites. Each was made a fixed string in the file's text, and `sn_refuse()` was run on the files.

**The set: 80 names (166 schemas in one run), and 3 shared schemas.**

| Names | How many | Verdict |
|---|---|---|
| in the test's population, refused once fixed | 77 | covered |
| `t525_bare`, in the population, on its written list of exceptions | 1 | right: with the helper's call gone nothing makes the schema |
| `zz671_<8 random letters>`, `test-verify_extra.R:26` | 1 | **not in the population** (finding 2); refused when fixed by hand |
| `probe`, in `test-schema_names.R` itself | 1 | left out by the test, made by the helper |
| `provenance` | shared | on the test's shared list; every `INSERT`'s host, `UPDATE` and `DELETE` seen was keyed by a host name holding the process id, or made only where absent |
| `fresh` | shared | not on the list: `lnk_pipeline_setup()` runs `CREATE SCHEMA IF NOT EXISTS fresh`; nothing else was written there and nothing dropped |
| `ogr_system_tables` | shared | not on the list: GDAL's own, written by the `ogr2ogr` loads in `test-snapshot_bcfp_lib.R`, rows keyed by the schema loaded. That file run three at a time, three times: 9 of 9 passed |

No live test wrote to any other schema under a fixed name. Everything else without a schema was a temporary table.

The other source sites are not schemas a test writes to: 7 host names, 3 process ids handed over as such, 1 session name, 4 schemas that must not exist and are refused all the same, 1 that must not exist and is on the exceptions list (`lnk_test_absent_`), and the helper's own two lines.

## `state_clean.sh`: every remote step

| Remote step | A failure | What the run says |
|---|---|---|
| a cloud host's address | `tofu` exits non-zero | named host: ends before any drop; default list: a WARN and it goes on |
| a cloud host's address | the workspace is not up, and `tofu` exits **0** with a warning as its output | **neither of the two above** (finding 1) |
| step 1's remote kills | any | not judged (accepted) |
| each drop: always-included remote, `--hosts=`, cloud | the command fails; nothing printed; `ssh` exits 255 | named by host, exit 1 |
| each reload: always-included remote, cloud | the same three | named by host, exit 1 |
| the last check's counts | any | blank (accepted) |

## Findings

- **[severity: bug]** `data-raw/state_clean.sh:141-146` — a cloud workspace that is not up is not recognised, so round 1's refusal does not fire and the default full wipe ends half done. `tofu output -raw` exits 0 and prints "Warning: No outputs found …" on standard output when the state holds no outputs. Measured on OpenTofu 1.11.7 with a scratch configuration: exit 0 and that text for a workspace never applied, one destroyed, and one that does not exist. So the `||` branch is skipped and the warning text becomes the host's address. Run through the test's own stubs, with `tofu` answering that way and `ssh` refusing such a host as the real one does ("hostname contains invalid characters", 255):
  - With no flags for cloud hosts and none up: "3 cyphers", the local drop runs, all three cloud drops fail, and the run stops with exit 1 **before the reload**. The local `fresh` is left empty, without `modelled_stream_crossings`. The lookup is older than this branch, but the comment on line 143 and the test's "the default list is whichever are up" say it works.
  - With `--tables=fresh.t --cy-workspaces=job1` and job1 down: the local table is dropped, then `cy[job1]: drop FAILED`. `NEWS.md:4` says such a run ends "before anything is dropped".

  The tests pass because their `tofu` stub exits 1 for a missing workspace, which the real one does not. Refuse an answer that is not an address (for example `[[ "$IP" =~ ^[0-9]+(\.[0-9]+){3}$ ]]`) in the same branch, and give the stub the real answer. This hits lines changed in round 1.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"
- **[severity: fragile]** `tests/testthat/test-schema_names.R:424-428` and `:321` (claim at `:24-25`) — what counts as "a name built for the run" is a list of two spellings, the process id and the helper, while `is_fixed()` accepts anything it cannot prove constant. The two disagree in both places that use the list:
  - The enumeration test does not see `paste0("zz671_", paste(sample(letters, 8, …)))` in `test-verify_extra.R:26`, the one live schema named another way, so "each name they build for the run is made fixed in turn" is not so. It is refused today when made fixed by hand; if the check stopped seeing that file's shape, the test would stay green.
  - The rule against a per-run table in a fixed schema fires for `paste0('fresh.t_', Sys.getpid())` and gives 0 flags for the same table named with `sample(letters, 8)`, `sample.int()` or `basename(tempfile('t'))`. Planted blocks, run through `sn_refuse()`.

  Add `sample`, `sample.int` and `tempfile` to one shared list used by both, which brings the real site into the population. This file was rebuilt in rounds 1 and 2.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The mechanism

Both findings are the shared one again: the check and its proof were written from the same belief about what the answer looks like. The enumeration walks the names its author's pattern finds, and the `tofu` stub fails the way the script expects. A list taken from outside the code closes each: the server's log for the schemas, the real tool's output for the stub. With those two lists in hand, the places it reaches are the two above; no third was found among the 80 names or the remote steps.

## Checked and sound

- Round 2's fix: an output table in a variable or by position, SQL joined inside `sprintf()`, `vapply()` names and `LNK_SCHEMA` are each refused, on the real sites as well as the planted ones.
- `R/lnk_scenario_export.R`: the staged table is keyed by source and group, dropped on success and on error, and the caller's `enable_nestloop` comes back after an error.
- Numbers matched to their files: 36 of 36 rows identical (7, 9, 8, 9 and 3 species); 1.31 to 4.81 s after; CHWK and BBAR 1.31 to 2.97 s; ZYMO 1.43 to 1.64 s; 36.4 and 35.3 s with nested loops left on; 0 to 3 filled rows a group; 23,859 segments.
- Not re-measured: the whole suite's expectation counts, and two whole suites at once.
- Private text: the added lines were searched for home paths and network addresses; none found.
