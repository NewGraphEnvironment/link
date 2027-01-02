-- Verification for a study-area run, keyed on run_uid (link#262).
--
-- Independent of the driver's exit code: a wrapper's exit 0 is not the work
-- completing. Every check below reads what actually landed.
--
--   psql -h localhost -p 5432 -U postgres -d fwapg \
--        -v ON_ERROR_STOP=1 -v run_uid=20260901T184455-3f9ac1 \
--        -f data-raw/study_area_verify.sql
--
-- `-v run_uid=` is optional; without it the most recent labelled run is used.
-- `-v schema=` defaults to `fresh`.
--
-- WHAT CHANGED FROM THE 2026-08-31 VERSION, and why it had to
-- ------------------------------------------------------------------
-- That version selected on `date_end > now() - interval '6 hours'` and
-- compared against a hardcoded 34-WSG VALUES list. Both were wrong for the
-- provincial run before it was even attempted:
--
--   * a time window is ambiguous the moment two runs overlap, and fragile
--     across three hosts even when they do not;
--   * a literal WSG list is a scope pinned to nothing — it silently describes
--     whatever the last campaign happened to be, and at 217 WSGs it would have
--     verified the wrong 34.
--
-- The per-WSG detail is now DERIVED from the run's own rows, so it cannot
-- drift from the run it claims to check.
--
-- BUT the COUNT is supplied from outside, via `-v expected_n=`. Deriving the
-- expected set entirely from `fresh.log` would be circular: a WSG that never
-- produced a log row simply vanishes from "expected", and "produced no log
-- row" is precisely the failure the check exists to catch. That is the
-- guard-defeated-by-its-own-operation shape, and it is the reason the old
-- hardcoded VALUES list existed at all — the list was the wrong externality,
-- not proof that no externality was needed.
--
-- expected_n IS THE COUNT OF WSGs EXPECTED TO **MODEL**, WHICH IS NOT THE SIZE
-- OF THE RUN'S BUCKET. A WSG with no bundle-species presence is skipped by
-- wsg_run_one.R with exit 0 and writes no log row (link#157), so passing
-- `csv_count "$ALL_WSGS"` would raise on a perfectly healthy run whenever the
-- closure contains one. The driver already distinguishes the two: bucket_done()
-- parses both `done` and `SKIP` lines, so the modelled count is the `done`
-- lines alone:
--
--   sed -nE 's/^\[wsg_run_one\] ([A-Z]{4}) .*done.*/\1/p' <run log> | sort -u | wc -l
--
-- Omitting expected_n is legitimate and is reported as NOT CHECKED rather than
-- silently skipped -- an unasserted count reads exactly like an asserted one.
--
-- ON_ERROR_STOP=1 is not decoration. The final check RAISEs, so this script
-- exits non-zero on a real failure rather than printing a table nobody reads.
-- It is negative-tested by data-raw/study_area_verify_negative.sh.

\set ON_ERROR_STOP on

\if :{?schema}
\else
\set schema fresh
\endif

-- Optional. Unset means "do not assert the count" -- reported below rather
-- than silently skipped, because an unasserted count reads as an asserted one.
\if :{?expected_n}
\else
\set expected_n ''
\endif

-- `-v unpinned_ok='<written reason>'` downgrades a missing bcfp_model_version
-- from a raise to a printed note.
--
-- It exists because the driver and this script disagreed, and the driver was
-- right. preflight_local() treats a missing bcfp baseline as a WARN, saying so
-- inline: "an unpinned run is worse provenance but still correct modelling, and
-- refusing to run over it would make the pin a blocker rather than a record."
-- Raising here unconditionally meant a run the driver deliberately SANCTIONED
-- could not pass its own verifier -- and at 217 WSGs the natural response is an
-- hours-long re-run for a shortfall that costs nothing modelling-wise.
--
-- A written reason, not a bare flag. Same mechanism as
-- study_area_run.sh's --preflight-note= and lnk_wsg_downstream_check(override=):
-- the justification IS the control, so it cannot be waved through by reflex.
\if :{?unpinned_ok}
\else
\set unpinned_ok ''
\endif

-- `-v holder_from=<version>`: the link version from which a group holds each
-- barrier position alone (link#386). The one-holder checks in section 6 judge
-- only the run's groups whose newest finished build is at this version or
-- later, and print how many they judged: a schema part-way through the change
-- still holds earlier builds' copies. A proof build made before the release
-- logs the previous version, so its check passes `-v holder_from=0.0.0`.
\if :{?holder_from}
\else
\set holder_from '0.93.0'
\endif

-- `-v pscis_from=<version>`: the link version from which a group persists where
-- link placed each PSCIS assessment, <schema>.pscis (link#529). Its checks in
-- section 6 judge only the run's groups whose newest finished build is at this
-- version or later, and print how many they judged, as holder_from does. A
-- proof build made before the release passes `-v pscis_from=0.0.0`.
\if :{?pscis_from}
\else
\set pscis_from '0.96.0'
\endif

-- Resolve the run. coalesce + a scalar subquery so exactly one row always
-- comes back: `\gset` against an empty result leaves the variable UNSET, and
-- every later `:'run_uid'` would then break with an error about syntax rather
-- than about the missing run.
\if :{?run_uid}
\else
SELECT coalesce((SELECT run_uid FROM :schema.log
                  WHERE run_uid IS NOT NULL
                  ORDER BY date_start DESC LIMIT 1), '') AS run_uid \gset
\endif

-- Absence of evidence reported as absence. An unlabelled run yields zero rows
-- for every check below, and zero rows printed is indistinguishable from
-- "everything passed" — the exact failure mode this file exists to avoid.
SELECT (:'run_uid' <> '') AS have_run \gset
\if :have_run
\else
\echo ''
\echo 'FATAL: no run_uid supplied and none found in the log.'
\echo '  Every check here is scoped to one run, so without an id they would'
\echo '  each return zero rows -- which prints as though nothing was wrong.'
\echo '  Re-run the campaign with data-raw/study_area_run.sh (which mints and'
\echo '  exports LNK_RUN_UID), or pass -v run_uid=<id> explicitly.'
-- RAISE, not `\quit 1`. psql's \quit takes NO exit-code argument: it warns
-- `extra argument "1" ignored` and exits 0 (measured, psql 18.3). So the
-- natural form prints FATAL in red and then reports success — a
-- fail-toward-pass on the exact branch that exists to stop a silent zero-row
-- pass. ON_ERROR_STOP is set at the top of this file, so a raised exception
-- both stops the script and sets a non-zero status.
DO $$ BEGIN
  RAISE EXCEPTION 'no run_uid supplied and none found in the log';
END $$;
\endif

-- Parameters into session settings, up here rather than beside the DO block,
-- because the verdict in 1b needs the escape too. psql does not interpolate
-- :'var' inside a dollar-quoted string -- the body is a string literal to it --
-- so the natural form fails at run time with `syntax error at or near ":"`
-- while reading perfectly.
SELECT set_config('lnk.run_uid',     :'run_uid',     false) AS run_uid,
       set_config('lnk.schema',      :'schema',      false) AS schema,
       set_config('lnk.expected_n',  :'expected_n',  false) AS expected_n,
       set_config('lnk.unpinned_ok', :'unpinned_ok', false) AS unpinned_ok,
       set_config('lnk.holder_from', :'holder_from', false) AS holder_from,
       set_config('lnk.pscis_from',  :'pscis_from',  false) AS pscis_from
\gset assert_

\echo ''
\echo '=== run under verification ==='
-- n_attempted vs n_completed, deliberately separate. The 2026-08-31 version
-- filtered on `date_end > now() - interval '6 hours'`, which EXCLUDED rows
-- with a NULL date_end -- so its single count silently meant "completed".
-- Filtering on run_uid includes started-and-never-finished rows, so reporting
-- one number here would quietly redefine it as "attempted" while every comment
-- still said completed.
SELECT :'run_uid'                           AS run_uid,
       max(run_label)                       AS run_label,
       count(DISTINCT watershed_group_code) AS n_attempted,
       count(DISTINCT watershed_group_code)
         FILTER (WHERE date_end IS NOT NULL) AS n_completed,
       count(DISTINCT host)                 AS n_hosts,
       max(bcfp_model_version)              AS bcfp_reference,
       max(bcfp_pin_source)                 AS bcfp_pin_source,
       min(date_start)                      AS started,
       max(date_end)                        AS finished
  FROM :schema.log
 WHERE run_uid = :'run_uid';

SELECT CASE WHEN :'expected_n' = ''
            THEN 'NOT CHECKED: no -v expected_n= given, so a WSG that never logged is invisible'
            ELSE 'expected_n = ' || :'expected_n' END AS scope_assertion;

\echo ''
\echo '=== 1. Provenance per host ==='
-- fresh_sha is expected NON-NULL ON EVERY HOST from link#264 (link >= v0.50.0).
--
-- It used to be NULL on the dispatcher, tolerated here, and the stated reason
-- was that m1 installed fresh locally with no RemoteSha. Measured 2026-09-01:
-- false. m1's install carried RemoteType github, RemoteRef v0.33.0 and a
-- RemoteSha byte-identical to the SHA its cyphers recorded. The resolver read
-- an env var, then walked for .git, then gave up -- it never read RemoteSha,
-- and an installed package has no .git. The tolerance was a workaround for an
-- UNREAD field, not an absent one, so it has been removed along with the cause.
--
-- Runs logged BEFORE v0.50.0 still carry NULL fresh_sha on dispatcher rows and
-- will fail this check. That is correct: those rows genuinely cannot say which
-- fresh build produced them, and it is not retroactively fixable.
--
-- bcfishobs_sha is retired (link#451): it was the HEAD of a local bcfishobs
-- checkout no run reads, and is NULL from link 0.82.0. The observations a group
-- read are named by the loaded object's version in its log_input row
-- (has_obs_version), which every row must carry.
--
-- bcfp_model_run_id is likewise expected NULL on a tunnel-free run: the pin
-- comes from the local snapshot ledger, and log.json carries no run id
-- (link#262). bcfp_model_version is the one that must be present.
SELECT host,
       count(*)                                          AS n_wsg,
       count(*) FILTER (WHERE link_sha  IS NOT NULL)     AS has_link_sha,
       count(*) FILTER (WHERE fresh_sha IS NOT NULL)     AS has_fresh_sha,
       count(*) FILTER (WHERE fwapg_sha IS NOT NULL)     AS has_fwapg_sha,
       count(*) FILTER (WHERE EXISTS (
         SELECT 1 FROM :schema.log_input i
          WHERE i.run_id = l.run_id
            AND i.table_name = 'bcfishobs.observations'
            AND i.artifact_version_id IS NOT NULL))    AS has_obs_version,
       count(*) FILTER (WHERE date_end IS NOT NULL)      AS n_finished,
       count(*) FILTER (WHERE bcfp_model_version
                              IS NOT NULL)               AS has_bcfp_version,
       count(*) FILTER (WHERE link_dirty)                AS n_dirty,
       count(*) FILTER (WHERE link_dirty IS NULL)        AS n_dirty_unknown,
       min(date_end)                                     AS first_done,
       max(date_end)                                     AS last_done
  FROM :schema.log l
 WHERE run_uid = :'run_uid'
 GROUP BY host
 ORDER BY host;

\echo ''
\echo '=== 1b. Provenance verdict (per host) ==='
-- ACCUMULATED, not an ordered CASE. This is the third time an arm shadowed a
-- more serious one, and each fix was individually right:
--
--   round 1  added a `link_dirty IS NULL` NOTE above `fresh_sha NULL on a
--            cypher`, hiding it;
--   round 2  moved the NOTEs below the FAILs and wrote the invariant down;
--   round 3  found the `unpinned_ok` escape had put a CONDITIONALLY sanctioned
--            state into a FAIL slot still above `fresh_sha`, hiding it again.
--
-- So the invariant was never "FAILs before NOTEs" but "every arm above the line
-- is UNCONDITIONALLY a failure" -- a rule no comment reliably enforces, because
-- adding an arm is the natural edit and getting its rank right is a judgement.
-- concat_ws skips NULLs, so every condition that holds is reported and none can
-- mask another. Severity ordering stops being load-bearing.
--
-- fresh_sha is no longer host-aware (link#264): the dispatcher's NULL was an
-- unread DESCRIPTION field, not an absent one, so the arm below is
-- unconditional and the DO block asserts the same thing rather than omitting
-- it. The two agreeing is the point -- the previous split had section 1b
-- printing 'FAIL: fresh_sha NULL on a cypher' while the script exited 0.
SELECT host,
       coalesce(nullif(concat_ws('; ',
         CASE WHEN count(*) FILTER (WHERE link_sha IS NULL) > 0
              THEN 'FAIL: link_sha NULL' END,
         CASE WHEN count(*) FILTER (WHERE fwapg_sha IS NULL) > 0
              THEN 'FAIL: fwapg_sha NULL' END,
         CASE WHEN count(*) FILTER (WHERE fresh_sha IS NULL) > 0
              THEN 'FAIL: fresh_sha NULL' END,
         -- Finished rows only: a failed attempt can close before its inputs
         -- are logged, and 1c already judges open rows.
         CASE WHEN count(*) FILTER (WHERE date_end IS NOT NULL AND NOT EXISTS (
                SELECT 1 FROM :schema.log_input i
                 WHERE i.run_id = l.run_id
                   AND i.table_name = 'bcfishobs.observations'
                   AND i.artifact_version_id IS NOT NULL)) > 0
              THEN 'FAIL: observations read at no recorded version (log_input)' END,
         CASE WHEN count(*) FILTER (WHERE link_dirty) > 0
              THEN 'FAIL: link_dirty set -- tracked code differed from origin' END,
         -- By exact symmetry with link_dirty, and it had no arm at all in the
         -- first draft of link#264: the diff made fresh_dirty resolvable and
         -- gave the WEAKER `IS NULL` state a NOTE, while the state that makes
         -- the newly-mandatory fresh_sha a LIE went unreported and the run
         -- closed with PASS. Found by sweeping every single-fault state, which
         -- is the only thing that finds a missing arm -- reading the file
         -- shows you the arms that exist.
         CASE WHEN count(*) FILTER (WHERE fresh_dirty) > 0
              THEN 'FAIL: fresh_dirty set -- log.fresh_sha does not describe what ran' END,
         -- Escape-aware, so the word FAIL never appears on a run this script
         -- then declares OK. A wrapper grepping for FAIL must not hit on a
         -- sanctioned run; that is how the word stops being read.
         CASE WHEN count(*) FILTER (WHERE bcfp_model_version IS NULL) > 0
              THEN CASE
                     WHEN nullif(btrim(coalesce(
                            current_setting('lnk.unpinned_ok', true), '')), '') IS NULL
                       THEN 'FAIL: bcfp_model_version NULL -- unpinned (see -v unpinned_ok=)'
                     ELSE 'NOTE: unpinned, accepted by -v unpinned_ok='
                   END
              END,
         CASE WHEN count(*) FILTER (WHERE link_dirty IS NULL) > 0
              THEN 'NOTE: link_dirty NULL -- provenance unknown, not clean' END,
         CASE WHEN count(*) FILTER (WHERE fresh_dirty IS NULL) > 0
              THEN 'NOTE: fresh_dirty NULL -- provenance unknown, not clean' END
       ), ''), 'OK') AS verdict
  FROM :schema.log l
 WHERE run_uid = :'run_uid'
 GROUP BY host
 ORDER BY host;

\echo ''
\echo '=== 1c. Started but never finished (must be empty, or every row superseded) ==='
-- A failed attempt keeps its row open on purpose (.lnk_log_run_fail(): date_end
-- NULL + notes is "R error or interrupt", NULL + NULL is "nothing ran"). A
-- group built again under the same run_uid after it failed (by the run itself,
-- when the statement bound cancelled its first try, link#745; or by hand,
-- link#348's path, the one the driver prints) carries that open row beside its
-- finished one;
-- `superseded` is TRUE when a finished row of the same group and run_uid
-- started later. Only an open row nothing superseded is a failure.
SELECT o.host, o.watershed_group_code, o.date_start, left(o.notes, 60) AS notes,
       EXISTS (SELECT 1 FROM :schema.log f
                WHERE f.run_uid = o.run_uid
                  AND f.watershed_group_code = o.watershed_group_code
                  AND f.date_end IS NOT NULL
                  AND f.date_start > o.date_start) AS superseded
  FROM :schema.log o
 WHERE o.run_uid = :'run_uid' AND o.date_end IS NULL
 ORDER BY o.host, o.watershed_group_code;

\echo ''
\echo '=== 2. The distinct SHAs -- all hosts must agree ==='
-- fresh_sha joined this list in link#264; bcfishobs_sha left it in link#451
-- (section 2c holds what replaced it). Every arm in 1b
-- tests IS NULL, so two hosts carrying DIFFERENT non-NULL values pass every
-- check above -- present on both, agreeing on neither. lnk_preflight_parity()
-- keys on fresh_sha, but only pre-write: a cypher re-prepped mid-run
-- (--auto-install) lands outside that window, and this is the only place after
-- it where the disagreement is visible.
--
-- More than one row here is the finding. link_sha legitimately differs by host
-- (a real SHA on the load_all dispatcher, NULL on a pak-installed cypher), so
-- read the columns individually rather than the row count.
-- bcfp_date_completed (link#266) is read through to_jsonb(): a log built
-- before 0.82.0 has no such column.
SELECT DISTINCT link_sha, fresh_sha, fwapg_sha, bcfp_model_version,
       to_jsonb(l) ->> 'bcfp_date_completed' AS bcfp_date_completed
  FROM :schema.log l
 WHERE run_uid = :'run_uid';

\echo ''
\echo '=== 2b. Inputs every host must agree on (must be one row) ==='
-- The subset of section 2 that admits no legitimate per-host variation, so
-- "more than one row" is mechanically a defect rather than something to read.
SELECT count(*) AS n_distinct_input_sets,
       CASE WHEN count(*) > 1
            THEN 'FAIL: hosts disagree on fresh_sha / fwapg_sha'
            ELSE 'OK' END AS verdict
  FROM (SELECT DISTINCT fresh_sha, fwapg_sha
          FROM :schema.log WHERE run_uid = :'run_uid') d;

\echo ''
\echo '=== 2c. Loaded inputs every host must agree on (link#451) ==='
-- What each group read, from its log_input rows (copied from
-- provenance.source_artifact at run start): the two object-store primitives by
-- version id, the two API primitives by content md5. One row per table; a
-- verdict other than OK is a run whose hosts modelled on different data.
-- Before link#465 loads carried no content md5, so an API table with none is a
-- NOTE, never a FAIL; two different md5s are a FAIL. The md5 is read through
-- to_jsonb() because a log_input built before link#465 has no such column.
SELECT i.table_name,
       count(DISTINCT i.artifact_version_id)  AS n_versions,
       count(*) FILTER (WHERE i.artifact_version_id IS NULL) AS n_no_version,
       count(DISTINCT (to_jsonb(i) ->> 'artifact_content_md5')) AS n_md5,
       count(*) FILTER (WHERE (to_jsonb(i) ->> 'artifact_content_md5') IS NULL) AS n_no_md5,
       CASE
         WHEN i.table_name IN ('bcfishobs.observations',
                               'fresh.modelled_stream_crossings')
              AND (count(DISTINCT i.artifact_version_id) <> 1
                   OR count(i.artifact_version_id) <> count(*))
           THEN 'FAIL: read at different or unrecorded versions'
         WHEN count(DISTINCT (to_jsonb(i) ->> 'artifact_content_md5')) > 1
           THEN 'FAIL: read with different content'
         WHEN i.table_name IN ('cabd.dams', 'whse_fish.pscis_assessment_svw')
              AND count((to_jsonb(i) ->> 'artifact_content_md5')) < count(*)
           THEN 'NOTE: some rows carry no content md5 (loads before link#465)'
         ELSE 'OK' END AS verdict
  FROM :schema.log_input i
  JOIN :schema.log l USING (run_id)
 WHERE l.run_uid = :'run_uid' AND l.date_end IS NOT NULL
   AND i.table_name IN ('bcfishobs.observations', 'fresh.modelled_stream_crossings',
                        'cabd.dams', 'whse_fish.pscis_assessment_svw')
 GROUP BY i.table_name
 ORDER BY i.table_name;

\echo ''
\echo '=== 3. Coverage: every WSG of this run has streams rows ==='
-- The expected set is the run's own log rows, not a literal list. LEFT JOIN so
-- a WSG with no streams yields a row rather than a short result nobody counts.
SELECT l.watershed_group_code AS wsg,
       coalesce(s.n, 0)       AS n_segments
  FROM (SELECT DISTINCT watershed_group_code
          FROM :schema.log WHERE run_uid = :'run_uid') l
  LEFT JOIN (SELECT watershed_group_code, count(*) n
               FROM :schema.streams GROUP BY 1) s
         ON s.watershed_group_code = l.watershed_group_code
 ORDER BY (coalesce(s.n, 0) = 0) DESC, l.watershed_group_code;

\echo ''
\echo '=== 4. Modelled vs recomputed -- the difference, per WSG ==='
-- The gap link#262 exists to close. `log` records when a WSG was MODELLED;
-- the recompute is what rewrites streams_access and streams_mapping_code, and
-- those are the values that ship. A WSG modelled but not recomputed has
-- cross-WSG access -- hence token1/token2 and ;DAM -- computed against an
-- incomplete barrier set. That is bad output, not missing output: every other
-- check on this page passes for it.
SELECT coalesce(m.wsg, r.wsg)                              AS wsg,
       (m.wsg IS NOT NULL)                                 AS modelled,
       (r.wsg IS NOT NULL)                                 AS recomputed,
       m.done                                              AS model_done,
       r.done                                              AS recompute_done,
       CASE
         WHEN m.wsg IS NULL                THEN 'outside reader of this run (recomputed, link#274)'
         WHEN r.wsg IS NULL                THEN 'MODELLED BUT NOT RECOMPUTED'
         WHEN r.done IS NULL               THEN 'recompute started, never finished'
         WHEN m.done IS NULL               THEN 'model started, never finished'
         WHEN r.done < m.done              THEN 'RECOMPUTE PREDATES THE MODEL'
         ELSE 'ok'
       END                                                 AS state
  FROM (SELECT watershed_group_code AS wsg, max(date_end) AS done
          FROM :schema.log
         WHERE run_uid = :'run_uid' GROUP BY 1) m
  FULL JOIN (SELECT watershed_group_code AS wsg, max(date_end) AS done
               FROM :schema.log_recompute
              WHERE run_uid = :'run_uid' GROUP BY 1) r
         ON r.wsg = m.wsg
 ORDER BY (CASE WHEN m.wsg IS NULL OR r.wsg IS NULL
                  OR r.done IS NULL OR m.done IS NULL THEN 0 ELSE 1 END),
          coalesce(m.wsg, r.wsg);

\echo ''
\echo '=== 5. Whole-schema picture: the mixture this run leaves behind ==='
SELECT count(DISTINCT watershed_group_code) AS wsg_in_streams FROM :schema.streams;
SELECT count(DISTINCT watershed_group_code) AS wsg_with_any_log FROM :schema.log;
SELECT count(DISTINCT run_uid) AS runs_ever_labelled FROM :schema.log;

\echo ''
\echo '=== 6. ASSERTIONS (raise, so this script can actually fail) ==='
-- Everything above prints. This is the part that decides the exit status.
-- Negative-tested by data-raw/study_area_verify_negative.sh, which asserts all
-- three answers: healthy passes, a deleted recompute row fails, a wrong
-- expected_n fails.
--
-- Parameters arrive via set_config, NOT via :'run_uid' inside the block. psql
-- does not interpolate its variables inside a dollar-quoted string -- the body
-- is a string literal to it -- so the natural form fails with
-- `syntax error at or near ":"` at run time while reading perfectly. Found by
-- running it; nothing about the text suggests it.

DO $$
DECLARE
  v_run    text := current_setting('lnk.run_uid');
  v_sch    text := current_setting('lnk.schema');
  n_expect int  := nullif(current_setting('lnk.expected_n'), '')::int;
  -- btrim: a whitespace-only value is not a written justification. The
  -- sibling this mechanism cites, lnk_wsg_downstream_check(override=), rejects
  -- a bare TRUE for the same reason -- the reason IS the control.
  v_unpin  text := nullif(btrim(current_setting('lnk.unpinned_ok')), '');
  v_hfrom  int[] := (string_to_array(current_setting('lnk.holder_from'), '.'))[1:3]::int[];
  v_pfrom  int[] := (string_to_array(current_setting('lnk.pscis_from'), '.'))[1:3]::int[];
  n_judged int;
  v_rulecol text;
  n_dup    int;
  n_model  int;
  n_gap    int;
  n_open   int;
  n_seg    int;
  n_prov   int;
  n_pin    int;
  n_fresh  int;
  n_sp     int;
  n_unset  int  := 0;
  n_stale  int  := 0;
  n_lift   int;
  n_unchk  int;
  n_ev     int;
  n_evthr  int;
  v_sp     text;
  v_tbl    text;
  bad      text;
BEGIN
  EXECUTE format(
    'SELECT count(DISTINCT watershed_group_code) FROM %I.log WHERE run_uid = $1',
    v_sch) INTO n_model USING v_run;

  IF n_model = 0 THEN
    RAISE EXCEPTION 'run % has no rows in %.log', v_run, v_sch;
  END IF;

  -- The externally-supplied count. Without it every check below is scoped to
  -- whatever the run happened to log, so a WSG that never started is invisible
  -- to all of them -- the guard cannot see what its own input omitted.
  IF n_expect IS NOT NULL AND n_model <> n_expect THEN
    RAISE EXCEPTION
      'run %: % WSG(s) in the log, but -v expected_n=% was supplied. A WSG that never produced a log row is invisible to every other check on this page. If the difference is species-skipped WSGs, expected_n should count MODELLED WSGs (the `done` lines), not the run bucket -- see the header.',
      v_run, n_model, n_expect;
  END IF;

  -- Modelled but not recomputed. THE check link#262 exists for: these WSGs'
  -- streams_access and streams_mapping_code still hold pre-consolidate values,
  -- so cross-WSG access -- hence token1/token2 and ;DAM -- is wrong for them,
  -- and their habitat was never settled on access (the model leg runs with
  -- LNK_HABITAT_GATE=0, link#349).
  -- Bad output, not missing output: every other check on this page passes.
  EXECUTE format(
    'SELECT count(*), coalesce(string_agg(wsg, '','' ORDER BY wsg), '''')
       FROM (SELECT DISTINCT watershed_group_code AS wsg FROM %I.log
              WHERE run_uid = $1
             EXCEPT
             SELECT DISTINCT watershed_group_code FROM %I.log_recompute
              WHERE run_uid = $1 AND date_end IS NOT NULL) t',
    v_sch, v_sch) INTO n_gap, bad USING v_run;

  IF n_gap > 0 THEN
    RAISE EXCEPTION
      'run %: % WSG(s) modelled but not recomputed: %. Re-run just those: LNK_SCHEMA=% LNK_RUN_UID=% LNK_LOAD=loadall Rscript data-raw/wsg_recompute_one.R <WSG> <config>',
      v_run, n_gap, bad, v_sch, v_run;
  END IF;

  -- An open row (date_end NULL) is a failed or killed attempt. One that a later
  -- finished row of the same group and run_uid supersedes is a
  -- second try, the run's own (link#745) or a re-model by hand under the
  -- run_uid (link#348), and is noted;
  -- one nothing supersedes is a group the run never finished (see 1c).
  EXECUTE format(
    'SELECT count(*), string_agg(o.watershed_group_code, '','' ORDER BY o.watershed_group_code)
       FROM %I.log o
      WHERE o.run_uid = $1 AND o.date_end IS NULL
        AND NOT EXISTS (SELECT 1 FROM %I.log f
                         WHERE f.run_uid = o.run_uid
                           AND f.watershed_group_code = o.watershed_group_code
                           AND f.date_end IS NOT NULL
                           AND f.date_start > o.date_start)',
    v_sch, v_sch) INTO n_open, bad USING v_run;
  IF n_open > 0 THEN
    RAISE EXCEPTION 'run %: % modelling row(s) started and never finished, and no later row of the run finished the group: %. Re-model each under this run_uid, then --recompute-only (link#348).',
      v_run, n_open, bad;
  END IF;
  EXECUTE format(
    'SELECT count(*), string_agg(o.watershed_group_code, '','' ORDER BY o.watershed_group_code)
       FROM %I.log o
      WHERE o.run_uid = $1 AND o.date_end IS NULL',
    v_sch) INTO n_open, bad USING v_run;
  IF n_open > 0 THEN
    RAISE NOTICE 'NOTE: % failed attempt(s) superseded by a finished row of the same run_uid: %', n_open, bad;
  END IF;

  EXECUTE format(
    'SELECT count(*) FROM (SELECT DISTINCT watershed_group_code w FROM %I.log
       WHERE run_uid = $1) l
       LEFT JOIN (SELECT watershed_group_code w, count(*) n FROM %I.streams
                   GROUP BY 1) s ON s.w = l.w
      WHERE coalesce(s.n, 0) = 0',
    v_sch, v_sch) INTO n_seg USING v_run;
  IF n_seg > 0 THEN
    RAISE EXCEPTION 'run %: % WSG(s) have zero rows in %.streams',
      v_run, n_seg, v_sch;
  END IF;

  -- Provenance that must be present on every row. bcfp_model_run_id is
  -- deliberately NOT here -- it is legitimately NULL on a healthy tunnel-free
  -- run, because the pin comes from the local snapshot ledger and log.json
  -- carries no run id (link#262) -- and asserting it reports a false failure.
  --
  -- fresh_sha IS here from link#264. It was omitted with the reason that NULL
  -- is expected on the dispatcher; that reason was measured false (the SHA sat
  -- unread in the installed DESCRIPTION), and the omission was also the thing
  -- that let section 1b print FAIL while this script exited 0.
  --
  -- Split from the pin check below so the message names the actual problem.
  -- The combined form said "missing link_sha / fwapg_sha / bcfp_model_version,
  -- or flagged link_dirty" for any of four unrelated causes, which is a worse
  -- diagnosis than no message.
  EXECUTE format(
    'SELECT count(*) FROM %I.log
      WHERE run_uid = $1
        AND (link_sha IS NULL OR fwapg_sha IS NULL
             OR link_dirty OR fresh_dirty)',
    v_sch) INTO n_prov USING v_run;
  IF n_prov > 0 THEN
    RAISE EXCEPTION
      'run %: % row(s) missing link_sha or fwapg_sha, or flagged link_dirty or fresh_dirty',
      v_run, n_prov;
  END IF;

  -- The observations each finished group read, by the loaded object's version
  -- (link#451, replacing the retired bcfishobs_sha). Its own assertion, so the
  -- message names the cause.
  EXECUTE format(
    'SELECT count(*) FROM %1$I.log l
      WHERE l.run_uid = $1 AND l.date_end IS NOT NULL
        AND NOT EXISTS (SELECT 1 FROM %1$I.log_input i
                         WHERE i.run_id = l.run_id
                           AND i.table_name = ''bcfishobs.observations''
                           AND i.artifact_version_id IS NOT NULL)',
    v_sch) INTO n_prov USING v_run;
  IF n_prov > 0 THEN
    RAISE EXCEPTION
      'run %: % finished row(s) have no recorded observations version in log_input, so which observations they read cannot be named (link#451). Re-snapshot the host (snapshot_bcfp.sh records it) and re-model those groups.',
      v_run, n_prov;
  END IF;

  -- When the dams and the assessments each group read were loaded. Asked of the
  -- group's finished build of the run that started last, the one a consolidate
  -- keeps and the export reads, so a group modelled again under the run_uid is
  -- judged on that build.
  -- They come from an API and carry no version, so the load time is what names
  -- them. A build has a log_input row per input: with empty fields where its
  -- host had recorded nothing, and none where the row could not be written.
  -- Both fail. The content checksum is not asked for: loads from before link
  -- recorded one (link#465) have none. A group with no modelled species has no
  -- log row and is not asked.
  FOREACH v_tbl IN ARRAY ARRAY['cabd.dams', 'whse_fish.pscis_assessment_svw'] LOOP
    EXECUTE format(
      'SELECT count(*), string_agg(l.watershed_group_code, '','' ORDER BY l.watershed_group_code)
         FROM (SELECT DISTINCT ON (watershed_group_code) watershed_group_code, run_id
                 FROM %1$I.log
                WHERE run_uid = $1 AND date_end IS NOT NULL
                ORDER BY watershed_group_code, date_start DESC) l
        WHERE NOT EXISTS (SELECT 1 FROM %1$I.log_input i
                           WHERE i.run_id = l.run_id
                             AND i.table_name = $2
                             AND i.artifact_loaded_at IS NOT NULL)',
      v_sch) INTO n_prov, bad USING v_run, v_tbl;
    IF n_prov > 0 THEN
      RAISE EXCEPTION
        'run %: % group(s) have no recorded load time for % in log_input, so when the copy they read was loaded is unknown: %. Re-snapshot the host (snapshot_bcfp.sh records it), re-model each under this run_uid, then --recompute-only (link#348).',
        v_run, n_prov, v_tbl, bad;
    END IF;
  END LOOP;

  -- fresh_sha, on EVERY host. This was host-aware until link#264, excusing the
  -- dispatcher on a reason that turned out to be false; it now resolves
  -- everywhere -- from RemoteSha on the dispatcher, from the env var
  -- cypher_prep.sh writes on a cypher -- and both routes name the same commit.
  --
  -- A NULL on a cypher still means what it always meant: that host ran the
  -- image's fresh instead of the DESCRIPTION Remotes pin, which is link#246's
  -- exact failure, where 80 of 119 WSGs were silently skipped. A NULL on the
  -- dispatcher now means the same class of thing -- an install whose identity
  -- cannot be established. Either way the run's WSGs cannot be trusted, so it
  -- is a run-failing condition rather than a note.
  --
  -- Kept as its OWN assertion rather than folded into the block above, so the
  -- message can say what a NULL here implies. Merging it would restore the
  -- four-causes-one-message diagnosis that block's comment exists to warn off.
  EXECUTE format(
    'SELECT count(*) FROM %I.log WHERE run_uid = $1 AND fresh_sha IS NULL',
    v_sch) INTO n_fresh USING v_run;
  IF n_fresh > 0 THEN
    RAISE EXCEPTION
      'run %: % row(s) have no fresh_sha, so which fresh BUILD produced them cannot be established (link#264). On a cypher this is link#246 exactly -- the image''s fresh ran instead of the DESCRIPTION Remotes pin. Rows logged before link v0.50.0 carry this legitimately and are not retroactively fixable.',
      v_run, n_fresh;
  END IF;

  -- Cross-host agreement on the three shared inputs. Section 2b PRINTS this
  -- verdict; without the raise below the script would print the word FAIL and
  -- then exit 0, which is how the word stops being read. Every arm labelled
  -- FAIL has an assertion behind it.
  --
  -- Only the fields with no legitimate per-host variation are here. link_sha
  -- is deliberately excluded: it is a real SHA on the load_all dispatcher and
  -- NULL on a pak-installed cypher, so requiring agreement would fail every
  -- healthy run.
  EXECUTE format(
    'SELECT count(*) FROM (SELECT DISTINCT fresh_sha, fwapg_sha
                             FROM %I.log WHERE run_uid = $1) d',
    v_sch) INTO n_prov USING v_run;
  IF n_prov > 1 THEN
    RAISE EXCEPTION
      'run %: hosts disagree on their inputs -- % distinct (fresh_sha, fwapg_sha) sets where there must be 1. Parity diffs from this run mix version drift with methodology drift and cannot be separated afterwards (link#183, link#264).',
      v_run, n_prov;
  END IF;

  -- The data the hosts loaded must agree too (section 2c; link#451, from
  -- provincial_246's verify_extra.sql check 5): one version per object-store
  -- primitive with none missing, and at most one content md5 per API primitive.
  EXECUTE format($q$
    SELECT count(*) FROM (
      SELECT i.table_name FROM %1$I.log_input i JOIN %1$I.log l USING (run_id)
       WHERE l.run_uid = $1 AND l.date_end IS NOT NULL
         AND i.table_name IN ('bcfishobs.observations', 'fresh.modelled_stream_crossings',
                              'cabd.dams', 'whse_fish.pscis_assessment_svw')
       GROUP BY i.table_name
      HAVING (i.table_name IN ('bcfishobs.observations', 'fresh.modelled_stream_crossings')
              AND (count(DISTINCT i.artifact_version_id) <> 1
                   OR count(i.artifact_version_id) <> count(*)))
          OR count(DISTINCT (to_jsonb(i) ->> 'artifact_content_md5')) > 1) x$q$,
    v_sch) INTO n_prov USING v_run;
  IF n_prov > 0 THEN
    RAISE EXCEPTION
      'run %: % loaded input table(s) read at different or unrecorded versions across hosts (section 2c). The hosts modelled on different data (link#276, link#451).',
      v_run, n_prov;
  END IF;

  -- Every stream of the run's groups has an access row. The settled check below
  -- joins the two tables, so it does not see a stream with none, and the
  -- export writes that stream's access as empty. A schema with no
  -- streams_access has none for any stream.
  IF to_regclass(format('%I.streams_access', v_sch)) IS NULL THEN
    RAISE EXCEPTION 'run %: %.streams_access does not exist, so no stream has an access row. A re-model writes them and a recompute only updates them: re-model every group.',
      v_run, v_sch;
  END IF;
  EXECUTE format(
    'SELECT count(*), string_agg(DISTINCT s.watershed_group_code, '','')
       FROM %1$I.streams s
      WHERE s.watershed_group_code IN
            (SELECT watershed_group_code FROM %1$I.log WHERE run_uid = $1
             UNION
             SELECT watershed_group_code FROM %1$I.log_recompute
              WHERE run_uid = $1 AND date_end IS NOT NULL)
        AND NOT EXISTS (SELECT 1 FROM %1$I.streams_access a
                         WHERE a.id_segment = s.id_segment
                           AND a.watershed_group_code = s.watershed_group_code)',
    v_sch) INTO n_sp, bad USING v_run;
  IF n_sp > 0 THEN
    RAISE EXCEPTION
      'run %: % stream(s) have no access row in %.streams_access: %. A re-model writes them and a recompute only updates them: re-model each group under this run_uid, then --recompute-only (link#348).',
      v_run, n_sp, v_sch, bad;
  END IF;

  -- Habitat settled on access (link#349). Every streams_habitat_<sp> row of
  -- the run's groups with `accessible` TRUE must have access_<sp> <> 0: the
  -- recompute's lnk_habitat_gate() blanks the habitat flags wherever link's
  -- province-wide access blocks the species. A row here is habitat a consumer
  -- reading streams_access would call inaccessible.
  bad := '';
  FOR v_sp IN
    SELECT substr(t.table_name, 17)
      FROM information_schema.tables t
     WHERE t.table_schema = v_sch
       AND t.table_name ~ '^streams_habitat_[a-z]+$'
       AND t.table_type = 'BASE TABLE'
       AND EXISTS (SELECT 1 FROM information_schema.columns c
                    WHERE c.table_schema = v_sch AND c.table_name = 'streams_access'
                      AND c.column_name = 'access_' || substr(t.table_name, 17))
     ORDER BY 1
  LOOP
    EXECUTE format(
      'SELECT count(*) FROM %I.%I h
         JOIN %I.streams_access a USING (id_segment, watershed_group_code)
        WHERE h.accessible AND a.%I = 0
          AND h.watershed_group_code IN
              (SELECT watershed_group_code FROM %I.log WHERE run_uid = $1
               UNION
               SELECT watershed_group_code FROM %I.log_recompute
                WHERE run_uid = $1 AND date_end IS NOT NULL)',
      v_sch, 'streams_habitat_' || v_sp, v_sch, 'access_' || v_sp, v_sch, v_sch)
      INTO n_sp USING v_run;
    IF n_sp > 0 THEN
      n_unset := n_unset + n_sp;
      bad := concat_ws(', ', nullif(bad, ''), upper(v_sp) || ' ' || n_sp);
    END IF;
  END LOOP;
  IF n_unset > 0 THEN
    RAISE EXCEPTION
      'run %: % segment(s) are accessible in streams_habitat_<sp> where streams_access.access_<sp> = 0 (%). The habitat was not settled on access (link#349): re-run the recompute, LNK_SCHEMA=% LNK_RUN_UID=% LNK_LOAD=loadall Rscript data-raw/wsg_recompute_one.R <WSG> <config>',
      v_run, n_unset, bad, v_sch, v_run;
  END IF;

  -- Habitat no build of the run classified (link#432). A group's newest
  -- finished modelling row of the run lists the species it classified
  -- (log.species). A row in streams_habitat_<sp> for a group whose list
  -- leaves <sp> out is an earlier build's, cut to segments that no longer
  -- exist: a species the bundle now pauses, or no longer present. A full
  -- build clears them (lnk_pipeline_run), and a consolidate's per-group
  -- replace reaches every table both sides share, which a pause leaves in
  -- place (lnk_persist_init). Rows logged before log.species existed (NULL)
  -- are not judged.
  bad := '';
  FOR v_sp IN
    SELECT substr(t.table_name, 17)
      FROM information_schema.tables t
     WHERE t.table_schema = v_sch
       AND t.table_name ~ '^streams_habitat_[a-z]+$'
       AND t.table_type = 'BASE TABLE'
     ORDER BY 1
  LOOP
    EXECUTE format(
      'SELECT count(*) FROM %I.%I h
        WHERE h.watershed_group_code IN (
          SELECT l.watershed_group_code
            FROM (SELECT DISTINCT ON (watershed_group_code)
                         watershed_group_code, species
                    FROM %I.log
                   WHERE run_uid = $1 AND date_end IS NOT NULL
                   ORDER BY watershed_group_code, date_end DESC) l
           WHERE l.species IS NOT NULL AND NOT ($2 = ANY (l.species)))',
      v_sch, 'streams_habitat_' || v_sp, v_sch)
      INTO n_sp USING v_run, upper(v_sp);
    IF n_sp > 0 THEN
      n_stale := n_stale + n_sp;
      bad := concat_ws(', ', nullif(bad, ''), upper(v_sp) || ' ' || n_sp);
    END IF;
  END LOOP;
  IF n_stale > 0 THEN
    RAISE EXCEPTION
      'run %: % habitat row(s) in streams_habitat_<sp> belong to a species the group''s newest build of the run did not classify (%). They are an earlier build''s, on segments that no longer exist (link#432): re-model the group under this run_uid, or delete them.',
      v_run, n_stale, bad;
  END IF;

  -- Habitat the settle cannot give back (link#349). The gate is one-way: a
  -- recompute that lifts a segment (access_<sp> 0 -> 1/2) whose habitat an
  -- earlier gate blanked leaves it FALSE, and the invariant above passes on
  -- exactly that state. Each group's NEWEST finished recompute of the run is
  -- read, so a re-model followed by another recompute clears it. Skipped on a
  -- schema whose log_recompute predates the column (nothing there gated).
  IF EXISTS (SELECT 1 FROM information_schema.columns
              WHERE table_schema = v_sch AND table_name = 'log_recompute'
                AND column_name = 'habitat_gate_lifted') THEN
    EXECUTE format(
      $q$SELECT coalesce(sum(habitat_gate_lifted), 0),
                coalesce(string_agg(watershed_group_code || ' ' || habitat_gate_lifted,
                                    ', ' ORDER BY watershed_group_code), '')
           FROM (SELECT DISTINCT ON (watershed_group_code)
                        watershed_group_code, habitat_gate_lifted
                   FROM %I.log_recompute
                  WHERE run_uid = $1 AND date_end IS NOT NULL
                  ORDER BY watershed_group_code, date_start DESC) r
          WHERE habitat_gate_lifted > 0
            AND watershed_group_code IN (SELECT watershed_group_code FROM %I.log
                                          WHERE run_uid = $1)$q$,
      v_sch, v_sch) INTO n_lift, bad USING v_run;
    IF n_lift > 0 THEN
      RAISE EXCEPTION
        'run %: % segment(s) were lifted by the recompute after the habitat gate had blanked them, so their habitat is missing (%). Re-model those groups under this run_uid with LNK_HABITAT_GATE=0, then re-run the recompute (link#349).',
        v_run, n_lift, bad;
    END IF;
    -- The same for a group outside the run that it recomputed because it reads
    -- a run group (link#274): reported, not raised, as the run reports it. The
    -- run was asked about its own groups; the remedy is a re-model of the
    -- reader, which makes it one of the run's.
    EXECUTE format(
      $q$SELECT coalesce(sum(habitat_gate_lifted), 0),
                coalesce(string_agg(watershed_group_code || ' ' || habitat_gate_lifted,
                                    ', ' ORDER BY watershed_group_code), '')
           FROM (SELECT DISTINCT ON (watershed_group_code)
                        watershed_group_code, habitat_gate_lifted
                   FROM %I.log_recompute
                  WHERE run_uid = $1 AND date_end IS NOT NULL
                  ORDER BY watershed_group_code, date_start DESC) r
          WHERE habitat_gate_lifted > 0
            AND watershed_group_code NOT IN (SELECT watershed_group_code FROM %I.log
                                              WHERE run_uid = $1)$q$,
      v_sch, v_sch) INTO n_lift, bad USING v_run;
    IF n_lift > 0 THEN
      RAISE WARNING
        'run %: % segment(s) of groups outside the run, recomputed because they read it, were lifted after the habitat gate had blanked them (%). Their habitat stays missing until each is re-modelled (under this run_uid with LNK_HABITAT_GATE=0, then --recompute-only).',
        v_run, n_lift, bad;
    END IF;
  END IF;

  -- Recomputed unchecked (link#546). A run group whose newest finished
  -- recompute of the run carries `guard(override)` in its notes was
  -- recomputed without its downstream check passing: a group a closure run
  -- added by the line rule whose check refused only on groups outside it, or
  -- any group under an operator's LNK_GUARD_DOWNSTREAM_NOTE. A NOTE, never a
  -- FAIL: the override is the recorded decision, and the reason is in the row.
  EXECUTE format(
    $q$SELECT count(*), coalesce(string_agg(watershed_group_code, ', '
                                              ORDER BY watershed_group_code), '')
         FROM (SELECT DISTINCT ON (watershed_group_code)
                      watershed_group_code, notes
                 FROM %I.log_recompute
                WHERE run_uid = $1 AND date_end IS NOT NULL
                ORDER BY watershed_group_code, date_start DESC) r
        WHERE notes LIKE '%%guard(override)%%'
          AND watershed_group_code IN (SELECT watershed_group_code FROM %I.log
                                        WHERE run_uid = $1)$q$,
    v_sch, v_sch) INTO n_unchk, bad USING v_run;
  IF n_unchk > 0 THEN
    RAISE NOTICE 'NOTE: % group(s) recomputed unchecked, the post-condition overridden (reason in %.log_recompute.notes; link#546): %',
      n_unchk, v_sch, bad;
  END IF;

  -- What each lift rests on (link#434). For each run group whose newest
  -- finished build of the run was made at link 0.84.0 or later (when the
  -- evidence table began), the (barrier, species) set of
  -- barrier_override_evidence must equal barrier_overrides', and each
  -- observation lift must hold at least its threshold of distinct records.
  -- A schema without the table, or a group built earlier, is noted.
  IF to_regclass(format('%I.barrier_override_evidence', v_sch)) IS NULL
     OR to_regclass(format('%I.barrier_overrides', v_sch)) IS NULL THEN
    RAISE NOTICE 'NOTE: no barrier_override_evidence in %; what each lift rests on is not checked (link#434)', v_sch;
  ELSE
    EXECUTE format(
      $q$WITH g AS (
           SELECT watershed_group_code FROM (
             SELECT DISTINCT ON (watershed_group_code)
                    watershed_group_code, link_version
               FROM %1$I.log
              WHERE run_uid = $1 AND date_end IS NOT NULL
              ORDER BY watershed_group_code, date_end DESC) l
            WHERE (string_to_array(link_version, '.'))[1:3]::int[]
                  >= ARRAY[0, 84, 0]),
         o AS (SELECT DISTINCT blue_line_key, downstream_route_measure,
                      species_code, watershed_group_code
                 FROM %1$I.barrier_overrides
                WHERE watershed_group_code IN (SELECT * FROM g)),
         e AS (SELECT DISTINCT blue_line_key, downstream_route_measure,
                      species_code, watershed_group_code
                 FROM %1$I.barrier_override_evidence
                WHERE watershed_group_code IN (SELECT * FROM g)),
         d AS ((SELECT * FROM o EXCEPT SELECT * FROM e)
               UNION ALL
               (SELECT * FROM e EXCEPT SELECT * FROM o))
       SELECT count(*),
              coalesce(string_agg(DISTINCT watershed_group_code || ' ' || species_code,
                                  ', '), '')
         FROM d$q$, v_sch) INTO n_ev, bad USING v_run;
    IF n_ev > 0 THEN
      RAISE EXCEPTION
        'run %: % lifted barrier(s) where barrier_override_evidence and barrier_overrides disagree (%). Every lift must list what it rests on, and every listed lift must be a lift (link#434): re-model those groups under this run_uid.',
        v_run, n_ev, bad;
    END IF;
    -- Per rule where the table names them (link#236, 0.93.0): only a rule
    -- that met its threshold writes rows, so every (lift, rule) present must
    -- reach that rule's threshold of distinct records. An older table has one
    -- rule per species.
    v_rulecol := CASE WHEN EXISTS (
        SELECT 1 FROM information_schema.columns
         WHERE table_schema = v_sch AND table_name = 'barrier_override_evidence'
           AND column_name = 'lift_rule')
      THEN ', lift_rule' ELSE '' END;
    EXECUTE format(
      $q$SELECT count(*),
                coalesce(string_agg(DISTINCT watershed_group_code || ' ' || species_code,
                                    ', '), '')
           FROM (SELECT watershed_group_code, species_code, blue_line_key,
                        downstream_route_measure %2$s,
                        max(observation_threshold) AS thr,
                        count(DISTINCT evidence_key) AS n
                   FROM %1$I.barrier_override_evidence
                  WHERE evidence = 'observation'
                    AND watershed_group_code IN
                        (SELECT watershed_group_code FROM %1$I.log WHERE run_uid = $1)
                  GROUP BY watershed_group_code, species_code, blue_line_key,
                           downstream_route_measure %2$s) t
          WHERE n < thr$q$, v_sch, v_rulecol) INTO n_evthr, bad USING v_run;
    IF n_evthr > 0 THEN
      RAISE EXCEPTION
        'run %: % observation lift rule(s) list fewer records than their threshold (%) (link#434, link#236).',
        v_run, n_evthr, bad;
    END IF;
  END IF;

  -- One holder per barrier position (link#386). From `holder_from` on, a
  -- group persists a gradient barrier only at a position on its own segments,
  -- and an override or evidence row only beside a natural barrier it holds. So
  -- among the judged groups (the run's, newest finished build at holder_from
  -- or later) no two hold a gradient row at one line, measure and subtype, and
  -- none holds an override or evidence row with no GRADIENT, FALLS or
  -- SUBSURFACE_FLOW row of its own within 1 m. That the holder is the owner
  -- needs FWA, which this file does not read: it is proved in the unit tests
  -- and data-raw/logs/barrier_copies_386/.
  IF to_regclass(format('%I.barriers', v_sch)) IS NULL THEN
    RAISE NOTICE 'NOTE: no barriers table in %; one holder per position is not checked (link#386)', v_sch;
  ELSE
    EXECUTE format(
      $q$CREATE TEMP TABLE lnk_verify_holders ON COMMIT DROP AS
         SELECT watershed_group_code FROM (
           SELECT DISTINCT ON (watershed_group_code) watershed_group_code, link_version
             FROM %1$I.log
            WHERE run_uid = $1 AND date_end IS NOT NULL
            ORDER BY watershed_group_code, date_end DESC) l
          WHERE (string_to_array(link_version, '.'))[1:3]::int[] >= $2$q$, v_sch)
      USING v_run, v_hfrom;
    SELECT count(*) INTO n_judged FROM lnk_verify_holders;
    RAISE NOTICE 'one holder per position (link#386): judged % group(s) built at % or later',
      n_judged, array_to_string(v_hfrom, '.');
    EXECUTE format(
      $q$SELECT count(*),
                coalesce(string_agg(blue_line_key || ' ' || downstream_route_measure
                                    || ' ' || holders, ', ' ORDER BY blue_line_key), '')
           FROM (SELECT blue_line_key, downstream_route_measure, barrier_subtype,
                        string_agg(watershed_group_code, '/' ORDER BY watershed_group_code) AS holders
                   FROM %1$I.barriers
                  WHERE barrier_source = 'GRADIENT'
                    AND watershed_group_code IN (SELECT * FROM lnk_verify_holders)
                  GROUP BY 1, 2, 3
                 HAVING count(DISTINCT watershed_group_code) > 1) d$q$, v_sch)
      INTO n_dup, bad;
    IF n_dup > 0 THEN
      RAISE EXCEPTION
        'run %: % gradient position(s) held by more than one judged group (%). From % on, only the group owning a position holds it (link#386): re-model those groups under this run_uid.',
        v_run, n_dup, left(bad, 500), array_to_string(v_hfrom, '.');
    END IF;
    FOREACH v_sp IN ARRAY ARRAY['barrier_overrides', 'barrier_override_evidence'] LOOP
      CONTINUE WHEN to_regclass(format('%I.%I', v_sch, v_sp)) IS NULL;
      EXECUTE format(
        $q$SELECT count(*),
                  coalesce(string_agg(DISTINCT o.watershed_group_code, ', '), '')
             FROM %1$I.%2$I o
            WHERE o.watershed_group_code IN (SELECT * FROM lnk_verify_holders)
              AND NOT EXISTS (
                SELECT 1 FROM %1$I.barriers b
                 WHERE b.watershed_group_code = o.watershed_group_code
                   AND b.blue_line_key = o.blue_line_key
                   AND abs(b.downstream_route_measure - o.downstream_route_measure) < 1
                   AND b.barrier_source IN ('GRADIENT', 'FALLS', 'SUBSURFACE_FLOW'))$q$,
        v_sch, v_sp) INTO n_ev, bad;
      IF n_ev > 0 THEN
        RAISE EXCEPTION
          'run %: % row(s) of % held by a judged group with no natural barrier of its own within 1 m (%). An override or its evidence belongs to the group holding the barrier (link#386): re-model those groups under this run_uid.',
          v_run, n_ev, v_sp, bad;
      END IF;
    END LOOP;
    DROP TABLE lnk_verify_holders;
  END IF;

  -- Where link placed each PSCIS assessment (link#529). From `pscis_from` on,
  -- a group persists its placement in <schema>.pscis, and a PSCIS barrier is
  -- built from that placement, so among the judged groups (the run's, newest
  -- finished build at pscis_from or later): every PSCIS barrier has a placement
  -- row (`id_barrier` is the raw stream_crossing_id), at the barrier's line,
  -- blue line and measure, and no assessment is placed in two groups (the key
  -- forbids a repeat within one). An assessment that is not a barrier is
  -- checked only by the last: no barrier row names it.
  IF to_regclass(format('%I.pscis', v_sch)) IS NULL
     OR to_regclass(format('%I.barriers', v_sch)) IS NULL THEN
    RAISE NOTICE 'NOTE: no pscis or barriers table in %; the PSCIS placement is not checked (link#529)', v_sch;
  ELSE
    EXECUTE format(
      $q$CREATE TEMP TABLE lnk_verify_pscis ON COMMIT DROP AS
         SELECT watershed_group_code FROM (
           SELECT DISTINCT ON (watershed_group_code) watershed_group_code, link_version
             FROM %1$I.log
            WHERE run_uid = $1 AND date_end IS NOT NULL
            ORDER BY watershed_group_code, date_end DESC) l
          WHERE (string_to_array(link_version, '.'))[1:3]::int[] >= $2$q$, v_sch)
      USING v_run, v_pfrom;
    SELECT count(*) INTO n_judged FROM lnk_verify_pscis;
    RAISE NOTICE 'PSCIS placement (link#529): judged % group(s) built at % or later',
      n_judged, array_to_string(v_pfrom, '.');
    EXECUTE format(
      $q$SELECT count(*),
                coalesce(string_agg(b.watershed_group_code || ' ' || b.id_barrier, ', '
                                    ORDER BY b.watershed_group_code, b.id_barrier), '')
           FROM %1$I.barriers b
          WHERE b.barrier_source = 'PSCIS'
            AND b.watershed_group_code IN (SELECT * FROM lnk_verify_pscis)
            AND NOT EXISTS (
              SELECT 1 FROM %1$I.pscis p
               WHERE p.watershed_group_code = b.watershed_group_code
                 AND p.stream_crossing_id::text = b.id_barrier)$q$, v_sch)
      INTO n_ev, bad;
    IF n_ev > 0 THEN
      RAISE EXCEPTION
        'run %: % PSCIS barrier(s) with no placement row in %.pscis (%). A judged group persists where it placed every assessment (link#529): re-model those groups under this run_uid.',
        v_run, n_ev, v_sch, left(bad, 500);
    END IF;
    EXECUTE format(
      $q$SELECT count(*),
                coalesce(string_agg(b.watershed_group_code || ' ' || b.id_barrier, ', '
                                    ORDER BY b.watershed_group_code, b.id_barrier), '')
           FROM %1$I.barriers b
           JOIN %1$I.pscis p
             ON p.watershed_group_code = b.watershed_group_code
            AND p.stream_crossing_id::text = b.id_barrier
          WHERE b.barrier_source = 'PSCIS'
            AND b.watershed_group_code IN (SELECT * FROM lnk_verify_pscis)
            AND (p.linear_feature_id IS DISTINCT FROM b.linear_feature_id
                 OR p.blue_line_key IS DISTINCT FROM b.blue_line_key
                 OR p.downstream_route_measure IS DISTINCT FROM b.downstream_route_measure)$q$,
      v_sch) INTO n_ev, bad;
    IF n_ev > 0 THEN
      RAISE EXCEPTION
        'run %: % PSCIS barrier(s) whose placement row names another line or measure (%). A barrier is built from its placement (link#529): re-model those groups under this run_uid.',
        v_run, n_ev, left(bad, 500);
    END IF;
    EXECUTE format(
      $q$SELECT count(*),
                coalesce(string_agg(stream_crossing_id || ' ' || groups, ', '
                                    ORDER BY stream_crossing_id), '')
           FROM (SELECT stream_crossing_id,
                        string_agg(watershed_group_code, '/' ORDER BY watershed_group_code) AS groups
                   FROM %1$I.pscis
                  WHERE watershed_group_code IN (SELECT * FROM lnk_verify_pscis)
                  GROUP BY 1
                 HAVING count(*) > 1) d$q$, v_sch)
      INTO n_ev, bad;
    IF n_ev > 0 THEN
      RAISE EXCEPTION
        'run %: % PSCIS assessment(s) placed in more than one judged group (%). An assessment is placed once, on one stream (link#529): re-model those groups under this run_uid.',
        v_run, n_ev, left(bad, 500);
    END IF;
    DROP TABLE lnk_verify_pscis;
  END IF;

  -- The bcfp pin, with the sanctioned-unpinned escape.
  EXECUTE format(
    'SELECT count(*) FROM %I.log WHERE run_uid = $1 AND bcfp_model_version IS NULL',
    v_sch) INTO n_pin USING v_run;
  IF n_pin > 0 THEN
    IF v_unpin IS NULL THEN
      RAISE EXCEPTION
        'run %: % row(s) have no bcfp_model_version, so their parity numbers cannot be traced to a reference build. If this run was knowingly made without a pin (preflight_local warns rather than blocks), re-run with -v unpinned_ok=<written reason>.',
        v_run, n_pin;
    END IF;
    RAISE NOTICE 'NOTE: % row(s) unpinned, accepted: %', n_pin, v_unpin;
  END IF;

  IF n_pin > 0 THEN
    RAISE NOTICE 'PASS (UNPINNED): run % -- % WSG(s), all modelled, recomputed and segmented. % row(s) carry NO bcfp reference, accepted by -v unpinned_ok=. Their parity numbers cannot be traced to a reference build.',
      v_run, n_model, n_pin;
  ELSE
    RAISE NOTICE 'PASS: run % -- % WSG(s), all modelled, recomputed, settled, segmented and provenanced',
      v_run, n_model;
  END IF;
END $$;

\echo ''
\echo '=== verify: OK ==='
