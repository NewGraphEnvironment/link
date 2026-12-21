-- Minutes per build from the two scratch schemas' log tables (#644).
-- psql -XA -F, -f log_minutes.sql > log_minutes.csv, with PG* naming the local fwapg.
\pset footer off
SELECT persist AS schema, watershed_group_code AS wsg, run_label, link_sha, link_dirty,
       fresh_version, fresh_sha, token_acc, date_start, date_end,
       round(extract(epoch FROM date_end - date_start) / 60.0, 2) AS minutes
FROM (SELECT 'zz644_before' AS persist, * FROM zz644_before.log
      UNION ALL SELECT 'zz644_after', * FROM zz644_after.log) AS s
ORDER BY date_start;
