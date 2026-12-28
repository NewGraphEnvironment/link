-- grade_views.sql — #690: one run of fresh_default_tuned_parent, as views.
--
--   psql ... -v ON_ERROR_STOP=1 -v run_uid=<the new run> -f grade_views.sql
--
-- The knowledge repository's grading script refuses a schema whose logs hold a
-- group twice or two runs, and a persist schema keeps every run's log rows. So
-- it is pointed at zz690_grade: `log` and `log_recompute` hold the named run's
-- rows alone, and the other tables are the persisted ones. No log row is
-- deleted. Refuses a run that is not the newest build and recompute of exactly
-- the four groups, because the habitat rows are the newest build's whatever
-- run_uid says.
\set ON_ERROR_STOP on
\if :{?run_uid}
\else
DO $$ BEGIN RAISE EXCEPTION 'give -v run_uid='; END $$;
\endif
BEGIN;
SELECT set_config('zz690.run_uid', :'run_uid', true) AS run \gset
DO $$
DECLARE
  u text := current_setting('zz690.run_uid');
  t text;
  got text[];
BEGIN
  FOREACH t IN ARRAY ARRAY['log', 'log_recompute'] LOOP
    EXECUTE format(
      'SELECT array_agg(w ORDER BY w) FROM (
         SELECT DISTINCT ON (watershed_group_code) watershed_group_code::text AS w, run_uid, date_end
           FROM fresh_default_tuned_parent.%I ORDER BY watershed_group_code, date_start DESC) x
        WHERE run_uid = $1 AND date_end IS NOT NULL', t) INTO got USING u;
    IF got IS DISTINCT FROM ARRAY['BULK', 'MORR', 'PINE', 'SETN'] THEN
      RAISE EXCEPTION '%: run % is the newest finished one of % only', t, u, got;
    END IF;
  END LOOP;
END $$;
DROP SCHEMA IF EXISTS zz690_grade CASCADE;
CREATE SCHEMA zz690_grade;
CREATE VIEW zz690_grade.log AS
  SELECT * FROM fresh_default_tuned_parent.log WHERE run_uid = :'run_uid';
CREATE VIEW zz690_grade.log_recompute AS
  SELECT * FROM fresh_default_tuned_parent.log_recompute WHERE run_uid = :'run_uid';
SELECT format('CREATE VIEW zz690_grade.%1$I AS SELECT * FROM fresh_default_tuned_parent.%1$I', table_name)
  FROM information_schema.tables
 WHERE table_schema = 'fresh_default_tuned_parent' AND table_type = 'BASE TABLE'
   AND (table_name IN ('streams', 'streams_access', 'log_parameters_habitat_thresholds', 'log_dimensions')
        OR table_name ~ '^streams_habitat_[a-z]+$')
 ORDER BY table_name \gexec
COMMIT;
SELECT count(*) AS views FROM information_schema.views WHERE table_schema = 'zz690_grade';
