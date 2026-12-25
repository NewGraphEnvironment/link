-- verify_extra.sql — the provenance checks study_area_verify.sql does not make,
-- for one dispatch (link#246). Raises (exit 3 under ON_ERROR_STOP) on failure.
--
--   psql -h localhost -p 5432 -U postgres -d fwapg \
--     -v schema=fresh_default -v run_uid=<run_uid> -v expected_n=241 \
--     -f data-raw/logs/provincial_246/verify_extra.sql
--
-- Asserts, for the run_uid:
--   1. exactly expected_n groups logged, one config_hash, none NULL, no config_drift
--   2. every group in <schema>.streams has its newest log row from this run
--   3. every run_id has log_input rows, with row_count set
--   4. log_parameters_fresh, log_dimensions and log_parameters_habitat_thresholds
--      hold rows for the run's config_hash
--   5. loader version ids for bcfishobs.observations and
--      fresh.modelled_stream_crossings agree across hosts; over the run's
--      finished groups, every snapshot-loaded (non-FWA) input table has at most
--      one content identity (version id or md5), on any host; and row_count
--      agrees for every such table some row of which has none (link#671)
-- Reports (does not assert), before the assertions so a failure still prints
-- it: per-host artifact rows and row_count spread for every input table.

\set ON_ERROR_STOP on
SELECT set_config('lnk.schema', :'schema', false),
       set_config('lnk.run_uid', :'run_uid', false),
       set_config('lnk.expected_n', :'expected_n', false);

-- Report: per-host artifact identity and row_count spread for every input
-- table, FWA tables included, whose estimates the assertions below leave
-- alone. It runs first, so a failed run still prints which table moved
-- (link#671).
SELECT l.host, i.table_name, i.artifact_recorded_by, i.artifact_version_id,
       to_jsonb(i) ->> 'artifact_content_md5' AS artifact_content_md5,
       count(*) AS n_rows, min(i.row_count) AS row_count_min, max(i.row_count) AS row_count_max
FROM :"schema".log_input i JOIN :"schema".log l USING (run_id)
WHERE l.run_uid = :'run_uid'
GROUP BY 1, 2, 3, 4, 5 ORDER BY 2, 1;

DO $$
DECLARE
  s   text := current_setting('lnk.schema');
  ru  text := current_setting('lnk.run_uid');
  en  int  := current_setting('lnk.expected_n')::int;
  n   int;
  h   text;
  txt text;
  n2  int;
  txt2 text;
  fails text[] := '{}';
BEGIN
  -- 1
  EXECUTE format('SELECT count(DISTINCT watershed_group_code) FROM %I.log WHERE run_uid = $1', s) INTO n USING ru;
  IF n <> en THEN fails := fails || format('groups logged %s, expected %s', n, en); END IF;
  EXECUTE format('SELECT count(*) FROM %I.log WHERE run_uid = $1 AND (config_hash IS NULL OR config_drift IS DISTINCT FROM false)', s) INTO n USING ru;
  IF n > 0 THEN fails := fails || format('%s rows with NULL config_hash or config_drift not FALSE', n); END IF;
  EXECUTE format('SELECT count(DISTINCT config_hash) FROM %I.log WHERE run_uid = $1', s) INTO n USING ru;
  IF n <> 1 THEN fails := fails || format('%s distinct config_hash values', n); END IF;
  EXECUTE format('SELECT min(config_hash) FROM %I.log WHERE run_uid = $1', s) INTO h USING ru;

  -- 2
  EXECUTE format($q$
    SELECT count(*) FROM (SELECT DISTINCT watershed_group_code FROM %1$I.streams) g
    WHERE NOT EXISTS (
      SELECT 1 FROM %1$I.log l
      WHERE l.watershed_group_code = g.watershed_group_code AND l.run_uid = $1
        AND l.date_start = (SELECT max(date_start) FROM %1$I.log m
                            WHERE m.watershed_group_code = g.watershed_group_code))$q$, s)
    INTO n USING ru;
  IF n > 0 THEN fails := fails || format('%s groups in streams whose newest log row is not this run', n); END IF;

  -- 3
  EXECUTE format($q$
    SELECT count(*) FROM %1$I.log l WHERE l.run_uid = $1
      AND NOT EXISTS (SELECT 1 FROM %1$I.log_input i WHERE i.run_id = l.run_id AND i.row_count IS NOT NULL)$q$, s)
    INTO n USING ru;
  IF n > 0 THEN fails := fails || format('%s run_ids with no log_input row_count', n); END IF;

  -- 4
  EXECUTE format('SELECT count(*) FROM %I.log_parameters_fresh WHERE config_hash = $1', s) INTO n USING h;
  IF n = 0 THEN fails := fails || 'no log_parameters_fresh rows for the config_hash'::text; END IF;
  EXECUTE format('SELECT count(*) FROM %I.log_dimensions WHERE config_hash = $1', s) INTO n USING h;
  IF n = 0 THEN fails := fails || 'no log_dimensions rows for the config_hash'::text; END IF;
  EXECUTE format('SELECT count(*) FROM %I.log_parameters_habitat_thresholds WHERE config_hash = $1', s) INTO n USING h;
  IF n = 0 THEN fails := fails || 'no log_parameters_habitat_thresholds rows for the config_hash'::text; END IF;

  -- 5
  EXECUTE format($q$
    SELECT count(*) FROM (
      SELECT i.table_name FROM %1$I.log_input i JOIN %1$I.log l USING (run_id)
      WHERE l.run_uid = $1
        AND i.table_name IN ('bcfishobs.observations', 'fresh.modelled_stream_crossings')
      GROUP BY i.table_name
      -- one version across hosts, AND every row carries one: all-NULL on
      -- every host would otherwise read as agreement (code-check round 3)
      HAVING count(DISTINCT coalesce(i.artifact_version_id, '<NULL>')) <> 1
          OR count(i.artifact_version_id) <> count(*)) x$q$, s)
    INTO n USING ru;
  IF n > 0 THEN fails := fails || format('%s loader tables read at different versions across hosts', n); END IF;
  -- row_count is the table-wide reltuples estimate, logged per group, and
  -- nothing holds it still between two groups: no loader is bound to ANALYZE
  -- (cabd_load() runs none), and autovacuum revises it mid-run. FWA tables
  -- drift so (2026-09-01: two values on three hosts), and a two-host subset of
  -- 2026-12-24 failed on one of its four snapshot-loaded tables, which table
  -- not recorded, while each agreed across the hosts by its version id or its
  -- md5 (link#671). So the estimate is asserted
  -- only for a table whose content nothing else identifies, i.e. one where some
  -- row carries neither an artifact version id nor a content md5; a table
  -- every row of which carries one has only its spread reported. Identities
  -- are judged on every non-FWA table that logs any: one per table over all of
  -- the run's finished groups, on whichever host, rows without one aside. The
  -- md5 is read through to_jsonb(): a log_input built before link#465 has no
  -- such column.
  -- One population, read once, for both judgements: the rows of the run's
  -- finished groups (date_end set, as study_area_verify.sql section 2c reads
  -- them, so an attempt that never finished cannot fail the run; a group
  -- finished twice under one run_uid is judged on both), outside
  -- whse_basemapping, each with its identity (link#671).
  EXECUTE format($q$
    WITH r AS (
      SELECT i.table_name, l.host, i.row_count,
             coalesce(i.artifact_version_id, to_jsonb(i) ->> 'artifact_content_md5') AS ident
      FROM %1$I.log_input i JOIN %1$I.log l USING (run_id)
      WHERE l.run_uid = $1 AND l.date_end IS NOT NULL
        AND i.table_name NOT LIKE 'whse_basemapping.%%'),
    per AS (
      SELECT table_name,
             count(ident) < count(*) AND count(DISTINCT row_count) > 1 AS est_bad,
             count(DISTINCT ident) > 1 AS ident_bad
      FROM r GROUP BY table_name),
    ve AS (SELECT DISTINCT r.table_name, r.host, r.row_count
             FROM r JOIN per USING (table_name) WHERE per.est_bad),
    vi AS (SELECT DISTINCT r.table_name, r.host, r.ident
             FROM r JOIN per USING (table_name) WHERE per.ident_bad)
    SELECT (SELECT count(*) FROM per WHERE est_bad),
           (SELECT string_agg(table_name || ' ' || host || '=' || coalesce(row_count::text, 'NULL'),
                              ', ' ORDER BY table_name, host, row_count) FROM ve),
           (SELECT count(*) FROM per WHERE ident_bad),
           (SELECT string_agg(table_name || ' ' || host || '=' || ident,
                              ', ' ORDER BY table_name, host, ident) FROM vi)$q$, s)
    INTO n, txt, n2, txt2 USING ru;
  IF n > 0 THEN fails := fails || format('%s snapshot-loaded tables with no content identity and differing row_count in the run (%s)', n, txt); END IF;
  IF n2 > 0 THEN fails := fails || format('%s snapshot-loaded tables read with different content in the run (%s)', n2, txt2); END IF;
  -- count(DISTINCT) skips NULLs, and a cypher's first group can log NULL
  -- (table not yet analyzed: LSKE on job2, 2026-09-01). So a host whose rows
  -- for a table are ALL NULL, or that logged the table not at all, must fail
  -- on its own; a single NULL among values is fine.
  EXECUTE format($q$
    SELECT count(*) FROM (
      SELECT h.host, t.table_name
      FROM (SELECT DISTINCT l.host FROM %1$I.log l WHERE l.run_uid = $1) h
      CROSS JOIN (SELECT DISTINCT i.table_name FROM %1$I.log_input i JOIN %1$I.log l USING (run_id)
                  WHERE l.run_uid = $1 AND i.table_name NOT LIKE 'whse_basemapping.%%') t
      LEFT JOIN (%1$I.log_input i JOIN %1$I.log l USING (run_id))
        ON l.run_uid = $1 AND l.host = h.host AND i.table_name = t.table_name
      GROUP BY h.host, t.table_name HAVING count(i.row_count) = 0) x$q$, s)
    INTO n USING ru;
  IF n > 0 THEN fails := fails || format('%s (host, snapshot-loaded table) pairs with no row_count at all', n); END IF;

  IF array_length(fails, 1) > 0 THEN
    RAISE EXCEPTION 'verify_extra FAILED for % in %: %', ru, s, array_to_string(fails, '; ');
  END IF;
  RAISE NOTICE 'verify_extra PASS: % groups, config_hash %, run_uid %', en, h, ru;
END $$;

