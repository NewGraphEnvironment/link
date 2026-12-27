# Task: Backlog move 52: Filled-discharge exports, test schemas named per run, and remote drops that report failure (#683)

**If we do it:** a bundle that fills discharge exports in seconds per group on any query plan, two runs of link's test
suite can share a database, and `state_clean.sh` ends in an error when a remote drop fails. **If we never do:** such an
export can sit for hours unless a planner setting is known, a shared database reads as test regressions, and a failed
remote drop prints as `dropped`.

Members: #681 (batch 69), #676 (batch 70), #677 (batch 71). One phase per batch, one PR.

## Decided at the gate

Each is a mechanism choice made while planning (2026-12-26); the issue body says there is nothing for the owner to decide.

- **The new helper lives in `R/lnk_scenario_export.R`, and `R/lnk_discharge.R` is not edited.** The pre-run gate watches
  `R/lnk_discharge.R` (`data-raw/pretest_inputs.csv`, input `segments`) and maps the export file `none`, so this move
  voids no gate record and does not have to be ordered against move 17's gate.
- **Only a filled read is staged.** A build that does not fill keeps today's plain join: it has no per-line lookup to
  repeat, and the scheduled province-wide export of `default` stays on the SQL it runs now. The staged table is told
  apart by source and group; the fill is implied, so an unfilled read of the same group and source can never pick it up.
- **The staged table keeps duplicate lines** (a plain index, no `DISTINCT`), so the export's "a join fanned out" refusal
  still fires.
- **The filled query runs with nested loops off, and puts the caller's setting back** (decided while building, from the
  scratch copy). The temp table alone left ZYMO at 23 to 35 s a species when the statistics lack the group, growing with
  the square of the group; with it, 1.4 to 1.6 s. A build that does not fill is not touched.
- **"Default planner settings" are the database server's own** (`random_page_cost` 1.1 on the proof database), with no
  `PGOPTIONS` and no `SET`.
- **`skip_if_no_db()` checks for write permission without creating anything.** Two runs starting together can meet a
  duplicate-key error on `CREATE SCHEMA IF NOT EXISTS working`, which today reads as "read-only" and skips silently.
- **`state_clean.sh` calls `remote_run()` from `data-raw/study_area_remote.sh`** rather than carrying a second copy of the rule.
- **`state_clean.sh` writes its logs in a directory made per run,** not at fixed `/tmp/clean_*` and `/tmp/snap_*` paths.
  The status is now read from that log, so two runs of its tests at once would read each other's.

## Phase 1: Batch 69, the export reads filled discharge once per group (#681)

- [x] Before building: the backlog's members re-check for batch 69, as /planning-init step 4 gives it
- [x] Record the "before" rows first, from a worktree at the branch point (`c12c3732`): `.lnk_export_rows()` for every
      species of CHWK (9) and BBAR (7) in `fresh_default_tuned`, saved as RDS outside the repo. The old code can stall
      at the server's settings, so this side alone runs under `random_page_cost=4`; the setting changes the plan, not the rows
- [x] Failing tests in `tests/testthat/test-lnk_scenario_export.R`: (a) with the fixture's builds set to
      `discharge_fill = true` and `.lnk_discharge_sql()` mocked to a fixture subquery, an export of two species over one
      group reads the filled discharge once, counted in the database (the subquery calls `nextval()` on a fixture
      sequence) and not by calls to the R function, which an inline join would also pass. The fixture gains CO habitat
      rows and a logged CO for ADMS, which models BT alone today; (b) two configs in one export that differ in source, over one
      group, each get their own values; (c) a duplicate line in a filled source is still refused as "fanned out";
      (d) an unfilled build stages nothing; (e) no staged table is left on the connection after a finished export or a failed one;
      (f) a filled export of two groups that share a species gives each group its own values, since a table told apart
      by source alone would join the wrong group's lines, read NULL and pass the row count
- [x] `.lnk_export_discharge_stage(conn, wsg, source)` in `R/lnk_scenario_export.R`: `CREATE TEMP TABLE` from
      `.lnk_discharge_sql(wsg, fill = TRUE, source)`, an index on `linear_feature_id`, `ANALYZE`; returns `pg_temp.<name>`
- [x] `.lnk_export_rows()` takes the relation to join (`discharge = NULL`: for a filled build it stages its own and drops
      it, so a direct call is safe on any plan too); `lnk_scenario_export()` keeps one per source and group across its
      species loop and drops them all on exit
- [x] Proof script and output in `data-raw/logs/export_discharge_681/` (its README, `rows.csv`, `timing.csv`): at the
      server's settings, every species of CHWK and BBAR `identical()` to the before rows; seconds per species, each under
      60, timed one at a time (only the before rows may be read side by side)
- [x] The missing-statistics proof, on a scratch schema made per run and dropped after: make the tables the
      export reads (`streams`, `streams_habitat_<sp>`, `streams_access`, `streams_mapping_code`, and the log tables) with
      `LIKE ... INCLUDING ALL`, so the copy has the source's keys and indexes, autovacuum off; insert one group,
      `ANALYZE`, then insert ZYMO. Record that `pg_stats` does not hold ZYMO and that `EXPLAIN` expects about one segment
- [x] On that copy, the control: a plain `EXPLAIN` of the old inline SQL shows the fill's lookup under a nested loop, so
      the copy does reproduce the defect. Then `.lnk_export_rows()` for every species of ZYMO, under 60 s each and
      identical to its rows read from `fresh_default_tuned`. `lnk_scenario_export()` is not the call here: it refuses a
      copy whose log names another schema
- [x] One whole `lnk_scenario_export()` of CHWK and BBAR to a scratch root at the server's settings: its parts hold the
      same rows, and the server log, with `log_statement=ddl` set for that session (no planner setting), shows one staged
      table per group
- [x] `CLAUDE.md`: replace the `random_page_cost` fact and the owed "inline discharge join" line in the #540 status;
      `RUNBOOK.md` §6d: how the export reads a filled discharge; `NEWS.md` bullet

## Phase 2: Batch 70, live tests name their schemas per run (#676)

- [x] Before building: the backlog's members re-check for batch 70, as /planning-init step 4 gives it
- [x] Commit first: the pre-run gate's live test skips most of itself on an uncommitted tree, and a baseline would record
      that as normal. Then the baseline: the live suite once on this branch, files split over three workers, failures and skips recorded, so a
      failure that was there before is not read as this phase's
- [x] `tests/testthat/helper-schema.R`: `test_schema_name(tag)` gives `zz_lnk_t_<tag>_<pid>_<random>` (lower case, at most
      63 bytes, the random part not drawn from R's seed, since two hosts or containers can share a pid), and
      `local_test_schema(conn, tag, env)` creates it and drops it when the test ends
- [x] `skip_if_no_db()` asks for the CREATE privilege and a writable session instead of creating `working`
- [x] Move every fixed name to the helper, in the files batch 70 lists: access, aggregate (three schemas and `_out`),
      barrier overrides, discharge (two), habitat gate (two), habitat validate, validate band (four, two of them inside
      expected messages), load (tables in `working`), persist init (`zz_lnk_wide_probe`), pipeline break, pipeline
      prepare (`working_golden_dams`, `working_usa_dams`, `zz_lnk_obs_scope_probe`), PSCIS build (three), points snap
      (two), tiles build and tiles diff, working schemas (three, and the pattern that lists them), downstream check
      (two, and the absent schema it names). A name already made per run may stay
- [x] The tiles tests that call a builder with no `table` pass one in a per-run schema, since the builder's own default
      schema `zz_lnk_tiles` is fixed; the package's default does not change
- [x] `tests/testthat/test-schema_names.R`, the refusing test: parse each test file, the helper files and
      `setup.R`. Live is every block that opens a database connection, and every file-level function a live block calls,
      directly or through others, since the band and validate fixtures are handed their connection and hold the fixed
      names. In live code refuse a fixed name that is created, dropped or written to, `working` included, also when it
      reaches the statement through a variable or `sprintf()`, and a tiles builder called with no `table`. A read of a
      real schema (`fresh_default`), a temporary table, a stubbed connection and a name built with the process id pass. It names the file, the line and the helper to use
- [x] Prove the refusing test on planted cases kept in the test: one per shape it refuses (a fixture handed its
      connection among them) and one per shape it lets through (a read of `fresh_default` among them); then put the band
      fixture's fixed name back in a copy and watch it fail
- [ ] Prove it misses nothing: run the live suite once with `log_statement=ddl` set for its sessions only (`PGOPTIONS`),
      and list every schema and non-temporary table created or dropped. Each is named per run, or is on a short written
      list of shared objects with its reason (`provenance.source_artifact`: made only where absent, never dropped, rows
      keyed by host and process id). Rows written to a shared table do not show there, so those are checked by reading
- [x] Two whole live suites started together on one database, three workers each: both pass, and no test skips that the
      baseline ran. The box stays open until both pass; a collision too large to fix here goes under an open-decisions
      heading for the owner, since relaxing the issue's acceptance is not the builder's to decide

## Phase 3: Batch 71, `state_clean.sh` reads a remote drop from what it prints (#677)

- [x] Before building: the backlog's members re-check for batch 71, as /planning-init step 4 gives it
- [x] Failing tests first, in `tests/testthat/test-state_clean.R`. The `ssh` stub drops its options, runs its command with
      `sh -c` and always exits 0; `docker` is stubbed too, so no test reaches a real container. A failed remote drop ends
      the script non-zero and names the host; so does an `ssh` that prints no status; a good drop still passes, and its
      SQL arrives on standard input
- [x] Remote drops go through `remote_run()` (the named hosts, the always-included remote and the cloud hosts); the
      local drop keeps its own exit status. For a remote host `remote_run()` owns the log file, with no outer redirect to the
      same path: two writers opening one file overwrote the status marker when tried
- [x] `remote_run()` connects in batch mode with a 15 s limit, where these calls were plain `ssh`: a host that would prompt
      now fails. Say so in the header comment and `NEWS.md`, and name `state_clean.sh` in the header of
      `data-raw/study_area_remote.sh` as one of the scripts that source it
- [x] Step 5: one process id, label and log per reload, the local one included; each remote reload through `remote_run()`;
      a failed reload is named by host and ends the script non-zero, and `snapshot reloaded` prints only when all passed
- [x] Logs go to a directory made per run, named in the output and in each failure line
- [x] Reload tests run a copy of `state_clean.sh` and `study_area_remote.sh` in a temporary tree, with a stub
      `snapshot_bcfp.sh` and `HOME` pointed at a second tree holding the path the remote leg changes into, so each side's
      reload can fail alone: local fails, remote fails with `ssh` exiting 0, both pass
- [x] These tests run the full wipe, so they fail closed: before the script starts, the harness asserts that `psql`,
      `docker`, `ssh`, `ps`, `kill`, `pkill`, `xargs` and `tofu` all resolve inside the stub directory. They also assert
      the real checkout's snapshot script was not called. The existing `^ssh somehost docker exec` assertion changes,
      since options now come before the host
- [x] Restore each defect in a copy (the exit status read from `ssh`, the bare `wait`) and watch the matching test fail
- [x] The script's header comment says how each host is judged; `NEWS.md` bullet

## Owed at the end (reported, done after merge)

- [ ] `fresh_default_tuned` is no longer needed by this proof; dropping it stays on the owner's word
- [ ] Report to the owner, with a drafted issue: the last step of `state_clean.sh` prints blank counts for a remote host,
      because `ssh` joins the query's words and the remote shell refuses its parentheses. No member issue names it

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: Phase 1 by identical rows and seconds per species at the server's own settings, on a held
schema and on one whose statistics lack the group; Phase 2 by two suites at once, the logged DDL and a planted fixed
name; Phase 3 by a stub `ssh` that always exits 0. Lints compared per file against `origin/main`. The live suite and
the before rows are split into independent parts and run side by side, at most six database workers in all, since the
server allows 40 connections. Anything timed runs alone.

`Bump: patch` in the PR body: no exported function changes its arguments or its output.
