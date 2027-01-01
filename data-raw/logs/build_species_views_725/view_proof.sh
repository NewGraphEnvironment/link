# The --bcfp views of build_species_views.R on two groups that share id_segment values:
# the script from main against the branch's, in a scratch schema of its own (#725).
S=zz736_views; export PGPASSWORD=postgres PGHOST=localhost PGPORT=5432 PGUSER=postgres PGDATABASE=fwapg
q() { psql -X -q -v ON_ERROR_STOP=1 "$@"; }
trap 'q -c "DROP SCHEMA IF EXISTS $S CASCADE" 2>/dev/null; rm -f data-raw/zz_old_views.R' EXIT
[ -z "$(q -At -c "SELECT to_regnamespace('$S')")" ] || { echo "$S exists"; trap - EXIT; exit 1; }
q <<SQL
CREATE SCHEMA $S;
CREATE TABLE $S.streams (id_segment int, watershed_group_code varchar(4), geom geometry(LineStringZM, 3005));
INSERT INTO $S.streams SELECT i, w, NULL FROM generate_series(1, 3) i, (VALUES ('AAAA'), ('BBBB')) v(w);
INSERT INTO $S.streams VALUES (4, 'BBBB', NULL);
CREATE TABLE $S.streams_habitat_bt AS SELECT id_segment, watershed_group_code, true AS accessible, true AS spawning,
  true AS rearing, false AS lake_rearing, false AS wetland_rearing FROM $S.streams;
CREATE TABLE $S.streams_mapping_code AS SELECT id_segment, watershed_group_code,
  watershed_group_code || id_segment AS mapping_code_bt FROM $S.streams;
SQL
git show origin/main:data-raw/build_species_views.R > data-raw/zz_old_views.R
for f in zz_old_views build_species_views; do
  echo "== $f.R"; Rscript data-raw/$f.R $S BT --bcfp 2>&1 | tail -4
  q -c "SELECT (SELECT count(*) FROM $S.streams) AS streams, count(*) AS view_rows, count(DISTINCT (watershed_group_code, id_segment)) AS segments, count(*) FILTER (WHERE mapping_code_bcfp = watershed_group_code || id_segment) AS own_code FROM $S.streams_bt_bcfp_vw"
done
