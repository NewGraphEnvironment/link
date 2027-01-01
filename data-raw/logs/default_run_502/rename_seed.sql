-- rename_seed.sql: link#502 Phase 1. The November builds are renamed and kept
-- (the owner, 2027-01-01, decision 1), and the new fresh_default and
-- fresh_default_minimal start with the newest finished log row per group, which
-- the pre-run gate and the packer read as history (as link#454 did).
-- One transaction: any count that is wrong rolls all of it back.
\set ON_ERROR_STOP on
SET lock_timeout = '10s';
BEGIN;
ALTER SCHEMA fresh_default         RENAME TO fresh_default_20261103;
ALTER SCHEMA fresh_default_minimal RENAME TO fresh_default_minimal_20261102;
ALTER SCHEMA fresh_default_parent  RENAME TO fresh_default_parent_20261113;
CREATE SCHEMA fresh_default;
CREATE SCHEMA fresh_default_minimal;
CREATE TABLE fresh_default.log         (LIKE fresh_default_20261103.log INCLUDING ALL);
CREATE TABLE fresh_default_minimal.log (LIKE fresh_default_minimal_20261102.log INCLUDING ALL);
INSERT INTO fresh_default.log
  SELECT DISTINCT ON (watershed_group_code) * FROM fresh_default_20261103.log
  WHERE date_end IS NOT NULL ORDER BY watershed_group_code, date_end DESC;
INSERT INTO fresh_default_minimal.log
  SELECT DISTINCT ON (watershed_group_code) * FROM fresh_default_minimal_20261102.log
  WHERE date_end IS NOT NULL ORDER BY watershed_group_code, date_end DESC;
DO $$
DECLARE a int; b int; c int; d int;
BEGIN
  SELECT count(*), count(DISTINCT link_sha) INTO a, c FROM fresh_default.log;
  SELECT count(*), count(DISTINCT link_sha) INTO b, d FROM fresh_default_minimal.log;
  IF a <> 241 OR b <> 241 OR c <> 1 OR d <> 1 THEN
    RAISE EXCEPTION 'seeded % and % groups at % and % commits, expected 241, 241, 1, 1', a, b, c, d;
  END IF;
END $$;
COMMIT;
SELECT nspname FROM pg_namespace WHERE nspname ~ '^fresh_default' ORDER BY 1;
