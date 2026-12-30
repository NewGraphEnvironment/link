# snapshot_bcfp_lib.sh — the loads data-raw/snapshot_bcfp.sh makes that need to
# survive a flaky service or an older GDAL (link#484, link#459). Sourced, not
# run; kept apart so tests/testthat/test-snapshot_bcfp_lib.R can drive each
# function with stubs on PATH. Runs under macOS /bin/bash 3.2 and bash 5: no
# mapfile, no ${var,,}, no arrays.
#
# Reads: PSQL (the psql command line, word-split on use), DATABASE_URL (an address
# with no password in it; PGPASSWORD carries that).
# Tunables (environment):
#   SNAPSHOT_BCFP_BC2PG_ATTEMPTS  bc2pg attempts per table before the WFS fallback (3)
#   SNAPSHOT_BCFP_BC2PG_BACKOFF   seconds x attempt number between attempts (30)
#   SNAPSHOT_BCFP_WFS             the WFS endpoint (DataBC's)
#
# Why a row check and not only bc2pg's exit status (link#484): bcdata reads the
# WFS feature count from any HTTP 200, so a transient count of 0 comes back as a
# valid answer. bcdata 0.16.0 then crashes on it (IndexError), which the exit
# status happens to catch; a bcdata that handled a zero count would load an
# empty table and exit 0. So every load is held to the rows the table holds,
# against the WFS's own numberMatched when that can be read.

SNAPSHOT_BCFP_WFS="${SNAPSHOT_BCFP_WFS:-https://openmaps.gov.bc.ca/geo/pub/wfs}"

# snap_address <address>: split postgresql://user:password@host[:port]/db into
# SNAP_ADDRESS, the same without the password, and SNAP_PASSWORD, decoded and
# empty when it holds none. A command line is there for every user of the machine
# to read, and tools print the address they were given, so the address must be one
# that can be shown. The password runs to the first @, as psql reads it, and may
# hold anything but a / or a space unencoded (a % is read as the start of a code). A
# user name must have / @ # ? or a space encoded. A database name can hold none of
# them, nor a %: bcdata does not decode one there, and would ask for another
# database than psql. An @ among the options goes on encoded, since with the password
# gone bcdata would take what follows it for the host. Returns 1 for any other form, and for
# one with a password among its options: what is left might still hold it.
snap_address() {
  local re='^(postgres(ql)?://[^:@/?#[:space:]]+)(:([^@/[:space:]]*))?(@[^:@/?#[:space:]]+(:[0-9]+)?/[^@/?#%[:space:]]+)([?][^[:space:]]*)?$'
  local p opts
  SNAP_ADDRESS=""; SNAP_PASSWORD=""
  [[ "$1" =~ $re ]] || return 1
  p="${BASH_REMATCH[4]}"
  snap_decode "${BASH_REMATCH[7]}" opts
  case "$opts" in *[?\&]password=*|*[?\&]sslpassword=*) return 1 ;; esac
  SNAP_ADDRESS="${BASH_REMATCH[1]}${BASH_REMATCH[5]}${BASH_REMATCH[7]//@/%40}"
  snap_decode "$p" SNAP_PASSWORD
}

# snap_decode <text> <variable>: the text into the variable, each %XX as the byte
# it stands for.
snap_decode() {
  local t
  [ -n "$1" ] || { eval "$2=''"; return 0; }   # bash 3.2's printf -v unsets it for nothing
  # a backslash of its own first, since %b reads it
  t=$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/%\([0-9A-Fa-f][0-9A-Fa-f]\)/\\x\1/g'; echo x)
  printf -v "$2" '%b' "${t%x}"
}

# artifact_record <its arguments>: the password in a variable of its own, because
# R's startup file may set PGPASSWORD over the one given here.
artifact_record() {
  DATABASE_URL="$DATABASE_URL" ARTIFACT_PGPASSWORD="${PGPASSWORD:-}" \
    Rscript data-raw/artifact_record.R "$@"
}

# snap_down <psql's words>: 0 when a failed connection says the server is stopped
# or starting. psql tries each address a name has, `localhost` two of them, and
# gives each a line of its own. A server that listens on one address refuses the
# other's connection whatever it answers on its own, so each of those lines must say
# so. What else psql prints is not an address's answer: its own hints, indented; the
# labelled lines a server adds below its message; and a warning about the password
# file.
snap_down() {
  local down='starting up|shutting down|recovery mode|not yet accepting connections'
  down="$down|Connection refused|timeout expired|timed out|No route to host|Host is down"
  down="$down|Network is unreachable|No such file or directory|Connection reset"
  down="$down|server closed the connection"
  printf '%s\n' "$1" | LC_ALL=C awk -v down="$down" '
    /^[[:space:]]/ || /^$/ || /^(DETAIL|HINT|QUERY|CONTEXT|LOCATION|WARNING):/ { next }
    { n++; if ($0 !~ down) other = 1 }
    END { exit !(n && !other) }'
}

# Rows in a table, or -1 when it does not exist. Asked in two queries, because a
# count over a table a crashed load never created would fail the whole statement.
snap_rows() {   # $1 = schema.table
  local present
  present=$($PSQL -At -c "SELECT to_regclass('$1') IS NOT NULL") || return 1
  if [ "$present" != "t" ]; then
    echo -1
    return 0
  fi
  $PSQL -At -c "SELECT count(*) FROM $1"
}

# Refuse a load that left no rows: a source that arrives empty loads with exit 0.
# Prints a FATAL line and returns 1 for a table with no rows, or none at all.
snap_nonempty() {   # $1 = schema.table
  local n
  n=$(snap_rows "$1") || { echo "FATAL: $1: could not count its rows" >&2; return 1; }
  case "$n" in
    -1) echo "FATAL: $1 was not created by its load" >&2; return 1 ;;
    ""|0) echo "FATAL: $1 loaded with 0 rows" >&2; return 1 ;;
  esac
}

# The WFS's own feature count for a layer (numberMatched), or nothing when it
# cannot be read. A 0 is a reading the service has been seen to give
# transiently (link#484), so it is returned as nothing too.
snap_wfs_count() {   # $1 = layer, e.g. WHSE_FISH.PSCIS_ASSESSMENT_SVW
  local n
  n=$(curl -s --max-time 60 \
        "${SNAPSHOT_BCFP_WFS}?service=WFS&version=2.0.0&request=GetFeature&typeNames=$1&resultType=hits" \
      | grep -o 'numberMatched="[0-9]*"' | head -1 | grep -o '[0-9][0-9]*') || n=""
  case "$n" in ""|0) return 0 ;; esac
  printf '%s' "$n"
}

# Is a loaded table whole? Sets SNAP_N (its rows) and, when not, SNAP_WHY.
# Zero rows is never whole. Where the WFS gives a count, the rows must equal it;
# a mismatch is asked once more, since PSCIS can be edited between the count and
# the load.
snap_check() {   # $1 = schema.table, $2 = layer
  local expect
  SNAP_WHY=""
  SNAP_N=$(snap_rows "$1") || { SNAP_WHY="could not count rows"; return 1; }
  if [ "$SNAP_N" = "-1" ]; then SNAP_WHY="table not created"; return 1; fi
  if [ "$SNAP_N" = "0" ]; then SNAP_WHY="0 rows"; return 1; fi
  expect=$(snap_wfs_count "$2")
  [ -n "$expect" ] || return 0
  [ "$SNAP_N" = "$expect" ] && return 0
  # The first count disagreed, so an unreadable re-count is a failure too: the
  # same flaky service that left a short table can blank the second answer.
  local first="$expect"
  expect=$(snap_wfs_count "$2")
  if [ -n "$expect" ] && [ "$SNAP_N" = "$expect" ]; then return 0; fi
  SNAP_WHY="$SNAP_N rows, the WFS reports ${expect:-$first (re-count unreadable)}"
  return 1
}

# A layer read straight from the WFS by GDAL, paged, then put in bc2pg's shape
# (link#459). Measured on m1, 2026-11-12, against bc2pg's PSCIS tables:
#   - DataBC's GeoServer pages only with a sort ("Cannot do natural order without
#     a primary key"), so the read is ORDER BY the key, which GDAL sends as SORTBY;
#   - GDAL adds gml_id and ogc_fid, keeps SE_ANNO_CAD_DATA (bc2pg leaves it out),
#     reads every decimal as double precision, the key too, and leaves the
#     geometry untyped.
# After the load the extra columns go, doubles become numeric, the key becomes an
# integer primary key, and the geometry is typed. The four PSCIS views then match
# bc2pg's columns in name, type and order, and on 2026-11-13 the assessment view
# loaded minutes after bc2pg held the same 19,905 rows by value (EXCEPT both
# ways empty, objectid included; objectid is renumbered when DataBC republishes).
# Its content md5 still differs: bc2pg keeps each decimal as GeoServer's JSON
# spells it (an id 55483833, a measurement 488073.0), and every field is
# xsd:decimal, so GDAL's doubles cannot recover which. A host that fell back
# therefore reads as holding different content, and the pre-flight's
# compare_inputs refuses the run until it reloads: the safe direction.
wfs_load() {   # $1 = layer, $2 = schema.table, $3 = key column (stream_crossing_id), $4 = geometry type (MULTIPOINT)
  local layer="$1" tbl="$2" key="${3:-stream_crossing_id}" gtype="${4:-MULTIPOINT}" ukey
  ukey=$(printf '%s' "$key" | tr '[:lower:]' '[:upper:]')
  ogr2ogr -f PostgreSQL "PG:$DATABASE_URL" -overwrite \
    --config OGR_WFS_PAGING_ALLOWED ON \
    --config OGR_WFS_PAGE_SIZE 5000 \
    --config PG_USE_COPY YES \
    -nln "$tbl" -lco GEOMETRY_NAME=geom -nlt "$gtype" -t_srs EPSG:3005 \
    -sql "SELECT * FROM \"pub:$layer\" ORDER BY $ukey" \
    "WFS:${SNAPSHOT_BCFP_WFS}?version=2.0.0" || return 1
  $PSQL -q <<SQL || return 1
DO \$\$
DECLARE c record;
BEGIN
  EXECUTE 'ALTER TABLE $tbl DROP COLUMN IF EXISTS gml_id, DROP COLUMN IF EXISTS ogc_fid,
           DROP COLUMN IF EXISTS se_anno_cad_data';
  FOR c IN SELECT column_name FROM information_schema.columns
            WHERE table_schema = split_part('$tbl', '.', 1) AND table_name = split_part('$tbl', '.', 2)
              AND data_type = 'double precision' AND column_name <> '$key' LOOP
    EXECUTE format('ALTER TABLE $tbl ALTER COLUMN %I TYPE numeric', c.column_name);
  END LOOP;
  EXECUTE 'ALTER TABLE $tbl ALTER COLUMN $key TYPE integer, ADD PRIMARY KEY ($key)';
END
\$\$;
SQL
}

# One BC Data Catalogue table by `bcdata bc2pg`, retried, then from the WFS.
# Each attempt drops the table, loads it, and is held to snap_check(). Sets
# SNAP_PATH ("bcdata bc2pg" or "WFS fallback") on success. Returns 1, after a
# FATAL line, when every attempt and the fallback failed.
bc2pg_load() {   # $1 = schema.table (the catalogue's dataset name, lower case)
  local tbl="$1" layer attempts backoff i=1 last="" rc
  attempts="${SNAPSHOT_BCFP_BC2PG_ATTEMPTS:-3}"
  backoff="${SNAPSHOT_BCFP_BC2PG_BACKOFF:-30}"
  case "$attempts" in ""|*[!0-9]*) echo "FATAL: SNAPSHOT_BCFP_BC2PG_ATTEMPTS must be a whole number" >&2; return 1 ;; esac
  case "$backoff" in ""|*[!0-9]*) echo "FATAL: SNAPSHOT_BCFP_BC2PG_BACKOFF must be a whole number of seconds" >&2; return 1 ;; esac
  [ "$attempts" -ge 1 ] || { echo "FATAL: SNAPSHOT_BCFP_BC2PG_ATTEMPTS must be at least 1" >&2; return 1; }
  layer=$(printf '%s' "$tbl" | tr '[:lower:]' '[:upper:]')
  SNAP_PATH=""
  while [ "$i" -le "$attempts" ]; do
    $PSQL -q -c "DROP TABLE IF EXISTS $tbl;" >/dev/null || return 1
    # Inside an `if`, so a failing load is an attempt, not the end of the script.
    if bcdata bc2pg "$tbl" --db_url "$DATABASE_URL"; then
      if snap_check "$tbl" "$layer"; then
        echo "bc2pg $tbl: $SNAP_N rows on attempt $i of $attempts"
        SNAP_PATH="bcdata bc2pg"
        return 0
      fi
      last="$SNAP_WHY"
    else
      rc=$?
      last="exit $rc"
    fi
    echo "bc2pg $tbl: attempt $i of $attempts failed ($last)" >&2
    if [ "$i" -lt "$attempts" ]; then sleep $((backoff * i)); fi
    i=$((i + 1))
  done
  echo "bc2pg $tbl: $attempts attempts spent (last: $last); loading from the WFS directly" >&2
  $PSQL -q -c "DROP TABLE IF EXISTS $tbl;" >/dev/null || return 1
  if wfs_load "$layer" "$tbl" && snap_check "$tbl" "$layer"; then
    echo "WFS $tbl: $SNAP_N rows (fallback after $attempts bc2pg attempts)"
    SNAP_PATH="WFS fallback"
    return 0
  fi
  echo "FATAL: bc2pg $tbl: $attempts attempts, last: $last; WFS fallback: ${SNAP_WHY:-load failed}" >&2
  return 1
}

# What a comparison view's table carries once it is loaded whole.
SNAP_VIEW_WHOLE="snapshot_bcfp.sh: loaded whole"

# One comparison view, marked whole only when it holds the rows its file says it
# has. ogr2ogr's exit status does not say so: it commits rows as it goes, and has
# exited 0 on a download that broke off (RUNBOOK section 6). A short table is a
# warning and stays unmarked, so the next run given --with-bcfp-views loads it
# again: nothing is modelled on it. One with no rows is the caller's to refuse
# (snap_nonempty()). The load drops the table and with it any earlier mark.
view_load() {   # $1 = source, $2 = layer, $3 = schema.table
  local want got
  ogr2ogr -f PostgreSQL "PG:$DATABASE_URL" -overwrite \
    --config PG_USE_COPY YES \
    -nln "$3" "$1" "$2" || return 1
  want=$(ogrinfo -ro -so "$1" "$2" 2>/dev/null | sed -n 's/^Feature Count: \([0-9][0-9]*\)$/\1/p') || want=""
  got=$(snap_rows "$3") || return 1
  if [ -n "$want" ] && [ "$got" -gt 0 ] && [ "$got" = "$want" ]; then
    $PSQL -q -c "COMMENT ON TABLE $3 IS '$SNAP_VIEW_WHOLE'"
  else
    echo "WARNING: $3 is not whole: $got rows, and its file has ${want:-an unreadable count}; the next run with --with-bcfp-views loads it again" >&2
  fi
}

# The tables a snapshot loads that provenance.source_artifact never records, one
# line each where one is not here whole; nothing when all are. artifact_record.R
# --check answers for the others. PSCIS loads before anything is recorded, so an
# interrupted load of it shows there, and what is left to ask is whether the table
# is there with rows.
snap_absent() {   # $1 = 1 when the comparison views are loaded too
  local t n
  for t in whse_fish.pscis_design_proposal_svw whse_fish.pscis_habitat_confirmation_svw \
           whse_fish.pscis_remediation_svw; do
    n=$(snap_rows "$t") || return 1
    [ "$n" -gt 0 ] || printf '\n%s: not loaded' "$t"
  done
  [ "$1" = "1" ] || return 0
  for t in fresh.crossings_vw_bcfp fresh.streams_vw_bcfp; do
    n=$($PSQL -At -c "SELECT obj_description(to_regclass('$t'), 'pg_class')") || return 1
    [ "$n" = "$SNAP_VIEW_WHOLE" ] || printf '\n%s: not loaded whole' "$t"
  done
}

# Does this GDAL read Parquet? grep without -q reads all of ogr2ogr's output:
# with -q under pipefail, ogr2ogr took SIGPIPE and the check misread a present
# driver as absent (link#160).
snap_has_parquet() {
  ogr2ogr --formats 2>/dev/null | grep -i parquet > /dev/null
}

# The observations parquet into an existing bcfishobs.observations-shaped table
# when GDAL has no Parquet driver (link#459). pyarrow, run by uv in a
# throwaway environment (never a shared Python), writes a CSV in the table's
# column order: of the file's two `observation_key` columns it keeps the
# string one (the key; the int64 one is GDAL's row index, measured on version
# 1790057230537), and the WKB `geom` goes as hex. psql copies it into a
# staging copy of the table with `geom` as text, then inserts with the WKB
# decoded in BC Albers.
obs_parquet_fallback() {   # $1 = local parquet file, $2 = schema.table (already created)
  local f="$1" tbl="$2" csv py
  command -v uv >/dev/null 2>&1 || {
    echo "FATAL: this GDAL has no Parquet driver and uv is not installed to read it with pyarrow" >&2
    return 1
  }
  csv="$f.csv"
  py="$f.py"
  cat > "$py" <<'PY'
import sys
import pyarrow as pa
import pyarrow.csv as pc
import pyarrow.parquet as pq

src, dst, cols = sys.argv[1], sys.argv[2], sys.argv[3].split(",")
t = pq.ParquetFile(src).read()
names = t.column_names
keep = {}
for i, n in enumerate(names):
    c = t.column(i)
    if n == "observation_key" and not pa.types.is_string(c.type):
        continue  # GDAL's int64 row index, not the key
    if n == "geom":
        c = pa.array([None if v is None else v.hex() for v in c.to_pylist()], pa.string())
    elif pa.types.is_floating(c.type):
        # GDAL writes a double to Postgres at 15 significant digits; pyarrow's CSV
        # would write all 17, and the two readers' tables would then differ in
        # distance_to_stream's last digits (352,766 rows, measured).
        c = pa.array([None if v is None else format(v, ".15g") for v in c.to_pylist()], pa.string())
    keep[n] = c
missing = [n for n in cols if n not in keep]
if missing:
    sys.exit("the parquet lacks " + ",".join(missing))
pc.write_csv(pa.table([keep[n] for n in cols], names=cols), dst)
PY
  local cols sel
  cols=$($PSQL -At -c "SELECT string_agg(attname, ',' ORDER BY attnum) FROM pg_attribute
                        WHERE attrelid = '$tbl'::regclass AND attnum > 0 AND NOT attisdropped") || return 1
  # The select list, the WKB decoded where the column is geom; built by Postgres
  # from the same catalog rows, so it names exactly the columns copied.
  sel=$($PSQL -At -c "SELECT string_agg(CASE WHEN attname = 'geom'
                            THEN 'ST_SetSRID(ST_GeomFromWKB(decode(geom, ''hex'')), 3005)'
                            ELSE quote_ident(attname) END, ', ' ORDER BY attnum)
                        FROM pg_attribute
                       WHERE attrelid = '$tbl'::regclass AND attnum > 0 AND NOT attisdropped") || return 1
  (cd "$(dirname "$f")" && uv run --no-project --quiet --with pyarrow python -I "$py" "$f" "$csv" "$cols") || {
    echo "FATAL: reading $f with pyarrow failed" >&2
    return 1
  }
  $PSQL -q <<SQL || return 1
CREATE TEMP TABLE obs_stage AS SELECT * FROM $tbl WITH NO DATA;
ALTER TABLE obs_stage ALTER COLUMN geom TYPE text;
\\copy obs_stage FROM '$csv' WITH (FORMAT csv, HEADER true)
INSERT INTO $tbl SELECT $sel FROM obs_stage;
SQL
  rm -f "$csv" "$py"
}

# The CABD dams in one column layout on every host (link#494): ogc_fid, geom,
# then CABD's fields in the order GDAL created them. The content md5
# (.lnk_table_content_md5()) hashes each row's text, so the column order is part
# of it, and two hosts holding the same dams in different orders read as holding
# different data.
#
# Measured 2026-11-22 (GDAL 3.13.0, one saved API response, 2,593 dams;
# data-raw/logs/cabd_shape_494/): the first ogr2ogr load into a database, the one
# that creates GDAL's ogr_system_tables schema, puts geom last, and every later
# load puts it second, with or without OGR_TRUNCATE. On a newly built host CABD
# is the first ogr2ogr load (PSCIS goes through bcdata), so its cabd.dams came
# out geom-last and its md5 differed from every other host's. The layout is
# therefore set here, not left to GDAL: the API is loaded into a staging table,
# and the table is rebuilt from it with ogc_fid and geom first.
#
# ogc_fid is numbered here too, by cabd_id (link#661). GDAL numbers rows as they
# arrive, and the API does not always send the dams in one order (measured
# 2026-12-22: three requests at one moment, the same 2,593 dams, two orders), so
# GDAL's number made one set of dams hash two ways. Every md5 recorded before
# this rule is over GDAL's numbers and matches none recorded after it. COLLATE
# "C" keeps the order free of the database's locale.
#
# The target is dropped without CASCADE, so a view over it fails the load
# rather than vanishing (ogr2ogr's own drop under -overwrite takes a dependent
# view with it, silently; measured). Nothing in link creates one. The drop, the
# rebuild and its key and index are one transaction, so a failure leaves the
# table as it was. A staging table with no rows fails before that transaction.
cabd_load() {   # $1 = source (URL or file), $2 = layer, $3 = schema.table, $4 = staging schema.table
  local src="$1" layer="$2" tbl="$3" stg="$4" got
  $PSQL -q -c "DROP TABLE IF EXISTS $stg;" >/dev/null || return 1
  ogr2ogr -f PostgreSQL "PG:$DATABASE_URL" -overwrite \
    --config PG_USE_COPY YES \
    -nln "$stg" -lco GEOMETRY_NAME=geom \
    "$src" "$layer" || return 1
  snap_nonempty "$stg" || return 1
  $PSQL -q <<SQL || return 1
BEGIN;
DROP TABLE IF EXISTS $tbl;
DO \$\$
DECLARE cols text;
BEGIN
  SELECT string_agg(quote_ident(attname), ', ' ORDER BY attnum) INTO cols
    FROM pg_attribute
   WHERE attrelid = '$stg'::regclass AND attnum > 0 AND NOT attisdropped
     AND attname NOT IN ('ogc_fid', 'geom');
  EXECUTE format('CREATE TABLE $tbl AS
                    SELECT (row_number() OVER (ORDER BY cabd_id COLLATE "C"))::int AS ogc_fid, geom, %s
                      FROM $stg ORDER BY 1', cols);
  EXECUTE 'ALTER TABLE $tbl ADD PRIMARY KEY (ogc_fid)';
  EXECUTE format('CREATE INDEX %I ON $tbl USING gist (geom)',
                 split_part('$tbl', '.', 2) || '_geom_geom_idx');
END
\$\$;
DROP TABLE $stg;
COMMIT;
SQL
  got=$($PSQL -At -c "SELECT string_agg(attname, ',' ORDER BY attnum) FROM pg_attribute
                       WHERE attrelid = '$tbl'::regclass AND attnum IN (1, 2)") || return 1
  if [ "$got" != "ogc_fid,geom" ]; then
    echo "FATAL: $tbl loaded with columns starting '$got', not 'ogc_fid,geom' (link#494)" >&2
    return 1
  fi
}
