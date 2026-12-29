#!/bin/bash
# data-raw/snapshot_bcfp.sh
#
# Manual snapshot of bcfp dependencies into a local Postgres (fwapg) so
# lnk_pipeline_crossings() (link#138) and parity comparisons can run
# without a tunnel. Pulls only from public sources -- no SSH, no DB
# pg_dump, no AWS auth.
#
# Loads (in order):
#   1. BCDC PSCIS via Python `bcdata bc2pg` -> whse_fish.pscis_*
#   2. CABD dams via ogr2ogr (GeoJSON API) -> cabd.dams
#   3. bchamp modelled crossings (gpkg.zip) -> fresh.modelled_stream_crossings
#   4. bchamp observations (parquet) -> bcfishobs.observations
#      (matches bcfp's jobs/load_observations -- the canonical source)
#   5. (--with-bcfp-views) Simon's bcfp output views from s3://newgraph
#      -> fresh.crossings_bcfp / fresh.streams_bcfp (parity comparison)
#   6. Stamp data-raw/logs/bcfp_baselines.csv with the bcfp build identifier
#      from s3://fresh-bc/bcfishpass/log.json (link#117 ledger).
#
# Source-artifact identity (link#265). Steps 1-4 each write a row into
# provenance.source_artifact (recorded_by = 'loader') via
# data-raw/artifact_record.R. The two object-store fetches (3, 4) HEAD the
# object first and then read THAT version (`?versionId=`), so the recorded
# version id is the one loaded by construction -- the store is versioned but
# cannot be listed, so a version not written down now cannot be named later.
# PSCIS and CABD have no version handle (kind 'api'); their rows carry the URL
# and load time only. The host's loader rows are cleared before the first
# load, so a snapshot that dies half way leaves its tables unstamped (the
# vintage gate fails on that) rather than naming a version no longer loaded.
# A failure to record is a failure of the snapshot.
#
# Prereqs:
#   - Local Postgres with PostGIS. Connection via PG* env vars or ~/.pgpass.
#   - Python `bcdata` CLI (`uv tool install bcdata==0.16.0.post1`).
#   - GDAL `ogr2ogr` and `ogrinfo`, with Parquet driver (macOS: Homebrew GDAL;
#     Ubuntu/cypher: conda-forge GDAL via micromamba).
#   - `curl`, `unzip`.
#   - `aws` CLI (only for --with-bcfp-views).
#   - R with link package installed (for the baseline-stamp step).
#
# Install paths by host:
#   M4/m1: kdot install_geo.sh (Homebrew GDAL + uv + bcdata)
#   cypher: rtj cloud-init (micromamba conda-forge GDAL + uv + bcdata)
#
# Required env (or pgpass):
#   PGUSER, PGPASSWORD, PGHOST, PGPORT, PGDATABASE
#   OR a single DATABASE_URL (postgres://user:pass@host:port/dbname)
#   SNAPSHOT_BCFP_CONN=caller to use the PG* given and no settings file
#
# Usage:
#   bash data-raw/snapshot_bcfp.sh                     # primitives only
#   bash data-raw/snapshot_bcfp.sh --with-bcfp-views   # + comparison views
#
# Runtime: ~5 min for primitives; +2-3 min with --with-bcfp-views.
#
# Exit status:
#   0    loaded, or already current (the skip-if-current guard)
#   110  loaded whole, but the ledger row (step 6) could not be written: a caller
#        that needs the tables warns and goes on
#   111  nothing loaded or dropped: the database could not be reached, or no
#        settings name one. Printed as a warning, since on a Mac whose database is
#        stopped the weekly run has nothing to do; a caller that needs the tables
#        stops on it
#   any other: the load failed, and tables may be missing until the next one
# 110 and 111 are clear of what the tools here exit with under `set -e`.

# Note: `set -x` (xtrace) is intentionally OFF. The script sources
# `~/.config/snapshot-bcfp.env` which may carry DB credentials, and the
# launchd / cron path writes stderr to log files on disk. xtrace would
# echo `+ PGPASSWORD=...` and `+ DATABASE_URL=postgresql://user:pass@...`
# into those logs. Keep -e -u -o pipefail; rely on explicit echos for
# diagnostics.
set -euo pipefail

STAMP_FAILED=110
NOT_LOADED=111

# Anchor cwd at the repo root so the default ledger path
# `data-raw/logs/bcfp_baselines.csv` resolves correctly regardless of
# how the script was invoked. cron jobs default to $HOME; without this
# the skip-guard returns FALSE and the stamp-write lands at
# $HOME/data-raw/logs/... -- silently bypassing the real ledger.
cd "$(dirname "$0")/.."

# Ensure standard tool locations are on PATH. Non-interactive ssh on
# macOS strips PATH to /usr/bin:/bin; without this prefix bcdata (uv
# tool) and ogr2ogr (Homebrew) aren't found. Idempotent on hosts where
# these are already on PATH. `libpq/bin` covers Homebrew's keg-only
# psql (not in /opt/homebrew/bin by default).
export PATH="/opt/homebrew/bin:/opt/homebrew/opt/libpq/bin:/usr/local/bin:$HOME/.local/bin:$PATH"

WITH_BCFP_VIEWS=0
FORCE=0
for arg in "$@"; do
  case "$arg" in
    --with-bcfp-views) WITH_BCFP_VIEWS=1 ;;
    --force) FORCE=1 ;;
    *) echo "Unknown arg: $arg" >&2; exit 1 ;;
  esac
done

# -----------------------------------------
# Fail-fast prereq checks
# -----------------------------------------
MISSING=""
for cmd in bcdata ogr2ogr ogrinfo psql curl unzip; do
  command -v "$cmd" >/dev/null 2>&1 || MISSING="$MISSING $cmd"
done
if [ "$WITH_BCFP_VIEWS" = "1" ]; then
  command -v aws >/dev/null 2>&1 || MISSING="$MISSING aws"
fi
if [ -n "$MISSING" ]; then
  echo "FATAL: missing required tools:$MISSING" >&2
  echo "See data-raw/README.md for install instructions per host." >&2
  exit 1
fi
# The loads that retry, fall back and check their rows (link#484, link#459).
# shellcheck source=data-raw/snapshot_bcfp_lib.sh
. data-raw/snapshot_bcfp_lib.sh

# A GDAL without the Parquet driver (Ubuntu's 3.8) reads the observations through
# pyarrow instead (obs_parquet_fallback), which needs uv. SNAPSHOT_BCFP_NO_PARQUET=1
# takes that path on a GDAL that has the driver, to prove it.
if snap_has_parquet && [ "${SNAPSHOT_BCFP_NO_PARQUET:-0}" != "1" ]; then
  OBS_READER=gdal
else
  OBS_READER=pyarrow
  command -v uv >/dev/null 2>&1 || {
    echo "FATAL: ogr2ogr lacks the Parquet driver and uv is not installed to read the" >&2
    echo "  observations with pyarrow. Install uv, or a GDAL with Parquet (conda-forge, Homebrew)." >&2
    exit 1
  }
  echo "snapshot_bcfp: no Parquet driver in use; the observations go through pyarrow (uv)."
fi

# Which database. SNAPSHOT_BCFP_CONN=caller: the one the caller's PG* variables
# name, whatever this host's settings file or an inherited DATABASE_URL says. A
# script that goes on to use the tables sets it, so that they are loaded where it
# will look. Otherwise the per-host settings file decides, where there is one, over
# an inherited DATABASE_URL and over the PG* it sets
# (data-raw/scheduler/README.md documents it: DATABASE_URL or PG* vars), which
# keeps secrets out of the launchd plist / cron template that ships in the repo.
SETTINGS="${HOME}/.config/snapshot-bcfp.env"
case "${SNAPSHOT_BCFP_CONN:-}" in
  "")
    # shellcheck disable=SC1090
    if [ -f "$SETTINGS" ]; then DATABASE_URL=""; source "$SETTINGS"; fi ;;
  caller) DATABASE_URL="" ;;
  *) echo "FATAL: SNAPSHOT_BCFP_CONN is 'caller' or not set" >&2; exit 1 ;;
esac

# One address with no password in it, and the password in PGPASSWORD, where psql,
# ogr2ogr and bcdata each read it.
if [ -z "${DATABASE_URL:-}" ]; then
  if [ -z "${PGUSER:-}" ] || [ -z "${PGPASSWORD:-}" ] || [ -z "${PGDATABASE:-}" ]; then
    if [ "${SNAPSHOT_BCFP_CONN:-}" = "caller" ]; then
      echo "FATAL: SNAPSHOT_BCFP_CONN=caller needs PGUSER, PGPASSWORD and PGDATABASE" >&2
      exit 1
    fi
    if [ -f "$SETTINGS" ]; then
      echo "FATAL: $SETTINGS gives neither DATABASE_URL nor all of PGUSER, PGPASSWORD and PGDATABASE" >&2
      exit 1
    fi
    echo "WARNING: nothing loaded: $SETTINGS is missing, and the environment gives neither DATABASE_URL nor all of PGUSER, PGPASSWORD and PGDATABASE." >&2
    exit "$NOT_LOADED"
  fi
  DATABASE_URL="postgresql://${PGUSER}@${PGHOST:-localhost}:${PGPORT:-5432}/${PGDATABASE}"
fi
# The address is not printed: one of another form may hold a password.
snap_address "$DATABASE_URL" || {
  echo "FATAL: the database's address is not postgresql://user:password@host[:port]/db (percent-encode a / @ or space in the password, and give it there, not as an option)" >&2
  exit 1
}
DATABASE_URL="$SNAP_ADDRESS"
[ -z "$SNAP_PASSWORD" ] || PGPASSWORD="$SNAP_PASSWORD"
unset SNAP_PASSWORD
[ -z "${PGPASSWORD:-}" ] || export PGPASSWORD
echo "snapshot_bcfp: the database is $DATABASE_URL"
PSQL="psql $DATABASE_URL -v ON_ERROR_STOP=1"

# Is the database there? Down is a state a Mac is left in on purpose, so it is
# said as a warning. Only what a stopped or starting server looks like from here is
# read as down; a server that answers and refuses, and anything else, is a fault.
if ! DB_SAYS=$(LC_ALL=C PGCONNECT_TIMEOUT="${PGCONNECT_TIMEOUT:-10}" $PSQL -At -c "SELECT 1" 2>&1 >/dev/null); then
  DOWN=0
  case "$DB_SAYS" in
    *"starting up"*|*"shutting down"*|*"recovery mode"*|*"not yet accepting connections"*) DOWN=1 ;;
    # an answer from either of localhost's two addresses, whatever the other said
    *FATAL:*|*"no password supplied"*) ;;
    *"Connection refused"*|*"timeout expired"*|*"timed out"*|*"No route to host"*|*"Host is down"*|\
    *"Network is unreachable"*|*"No such file or directory"*|*"Connection reset"*|\
    *"server closed the connection"*) DOWN=1 ;;
  esac
  if [ "$DOWN" = "1" ]; then
    echo "WARNING: nothing loaded: the database could not be reached: $DB_SAYS" >&2
    exit "$NOT_LOADED"
  fi
  echo "FATAL: the database refused the connection, or the address is wrong: $DB_SAYS" >&2
  exit 1
fi

# Skip-if-current guard. Two questions, and both must say yes: does this host's
# newest ledger row (`data-raw/logs/bcfp_baselines.csv`) name the upstream build
# in the s3 log.json, and are the tables that row speaks for here, whole? The
# ledger alone is not enough: a forced reload that dies half way leaves the row
# of the load before it. Per-host scoped via lnk_baseline_current; each host
# populates its own local fwapg. On an R failure (e.g. R not on PATH) it proceeds
# with the snapshot.
# The guard and the stamp read link from this checkout when it is one (as
# artifact_record.R does), so they apply the rule the branch carries rather
# than whatever link is installed (link#276). The guard asks for a row that
# loaded the views when this snapshot will load them, and for the upstream
# build by its completion time as well as its version.
LINK_LOAD_R='desc <- "DESCRIPTION"
if (file.exists(desc) && identical(unname(read.dcf(desc, fields = "Package")[1, 1]), "link") &&
    requireNamespace("pkgload", quietly = TRUE)) {
  suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
} else {
  suppressPackageStartupMessages(library(link))
}'
VIEWS_R=FALSE
[ "$WITH_BCFP_VIEWS" = "1" ] && VIEWS_R=TRUE
CURRENT=$(Rscript -e "$LINK_LOAD_R
cat(lnk_baseline_current(lnk_bucket_log(), views = $VIEWS_R))" 2>/dev/null || echo "FALSE")
if [ "$CURRENT" = "TRUE" ] && [ "$FORCE" = "0" ]; then
  # Any other answer than "all there" loads: also a check that could not be made.
  ABSENT=$(artifact_record --check) \
    || ABSENT="${ABSENT:-the load records could not be read}"
  ABSENT="$ABSENT$(snap_absent "$WITH_BCFP_VIEWS")" || ABSENT="$ABSENT the other tables could not be read"
  if [ -z "$ABSENT" ]; then
    echo "snapshot_bcfp: this host's newest snapshot row already holds this upstream build (version and date), and its tables are here; skipping."
    echo "  (--force to re-pull anyway — useful when upstream parquet drift differs from bcfp git SHA)"
    exit 0
  fi
  echo "snapshot_bcfp: the newest snapshot row holds this upstream build, but its tables do not; loading:"
  printf '%s\n' "$ABSENT" | sed '/^$/d; s/^/  /'
fi
if [ "$FORCE" = "1" ]; then
  echo "snapshot_bcfp: --force given; bypassing ledger skip-if-current guard."
fi

# One scratch dir and ONE EXIT trap for the whole script (a second `trap ...
# EXIT` would replace the first).
WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

BCHAMP="https://nrs.objectstore.gov.bc.ca/bchamp"
MANIFEST="$WORKDIR/artifacts.tsv"
printf 'table_name\turl\tversion_id\tetag\tlast_modified\tloaded_at\tnotes\n' > "$MANIFEST"

# artifact_head URL -> sets A_VERSION, A_ETAG, A_LASTMOD, A_NOTE.
# Never fails the script: an unreachable store records an honest NULL.
artifact_head() {
  local hdr status
  A_VERSION=""; A_ETAG=""; A_LASTMOD=""; A_NOTE=""
  if ! hdr=$(curl -sI --max-time 30 "$1" | tr -d '\r'); then
    A_NOTE="HEAD failed; load unpinned"
    return 0
  fi
  status=$(printf '%s\n' "$hdr" | awk 'NR == 1 { print $2 }')
  if [ "$status" != "200" ]; then
    A_NOTE="HEAD returned HTTP ${status:-none}; load unpinned"
    return 0
  fi
  A_VERSION=$(printf '%s\n' "$hdr" | awk -F': ' 'tolower($1) == "x-amz-version-id" { print $2; exit }')
  A_ETAG=$(printf '%s\n' "$hdr" | awk -F': ' 'tolower($1) == "etag" { gsub(/"/, "", $2); print $2; exit }')
  A_LASTMOD=$(printf '%s\n' "$hdr" | awk -F': ' 'tolower($1) == "last-modified" { print $2; exit }')
  [ -n "$A_VERSION" ] || A_NOTE="HEAD gave no version id; load unpinned"
  return 0
}

# artifact_row TABLE URL VERSION ETAG LASTMOD NOTE -> one manifest line,
# stamped with the time the load finished.
artifact_row() {
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5" \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$6" >> "$MANIFEST"
}

# Clear this host's loader rows before loading anything.
artifact_record --clear

# Ensure required schemas exist.
$PSQL -c "CREATE SCHEMA IF NOT EXISTS whse_fish;"
$PSQL -c "CREATE SCHEMA IF NOT EXISTS cabd;"
$PSQL -c "CREATE SCHEMA IF NOT EXISTS fresh;"
$PSQL -c "CREATE SCHEMA IF NOT EXISTS bcfishobs;"

# -----------------------------------------
# 1. BCDC PSCIS
# -----------------------------------------
# Each view by bc2pg_load() (snapshot_bcfp_lib.sh): the table dropped and
# loaded fresh, retried on a failed load or a short table (a transient WFS count
# of 0 failed two hosts' prep on 2026-11-13, link#484), then read from the WFS
# directly when bc2pg's attempts are spent (link#459). Each load is held to the
# WFS's own feature count.
ASSESS_PATH=""
for tbl in pscis_assessment_svw \
          pscis_design_proposal_svw \
          pscis_habitat_confirmation_svw \
          pscis_remediation_svw; do
  bc2pg_load "whse_fish.${tbl}" || exit 1
  [ "$tbl" != pscis_assessment_svw ] || ASSESS_PATH="$SNAP_PATH"
done
# Only the assessment view is a model primitive (.lnk_input_primitives()). The
# notes name the path it took, because a WFS-fallback table's content differs
# from a bc2pg one's (snapshot_bcfp_lib.sh, wfs_load()).
artifact_row whse_fish.pscis_assessment_svw \
  "https://openmaps.gov.bc.ca/geo/pub/wfs?typeName=WHSE_FISH.PSCIS_ASSESSMENT_SVW" \
  "" "" "" "${ASSESS_PATH}; no version handle"

# -----------------------------------------
# 2. CABD dams (public API; same URL as bcfp's jobs/load_weekly)
# -----------------------------------------
# One column layout on every host, whether the table existed or not
# (cabd_load(), snapshot_bcfp_lib.sh; link#494).
CABD_URL="https://cabd-web.azurewebsites.net/cabd-api/features/dams?filter=province_territory_code:eq:bc&filter=use_analysis:eq:true"
cabd_load "$CABD_URL" OGRGeoJSON cabd.dams cabd.dams_load || exit 1
artifact_row cabd.dams "$CABD_URL" "" "" "" "CABD API; no version handle"

# -----------------------------------------
# 3. bchamp modelled_stream_crossings (gpkg.zip)
# -----------------------------------------
TMPDIR_MSC="$WORKDIR/msc"
mkdir -p "$TMPDIR_MSC"

MSC_URL="$BCHAMP/modelled_stream_crossings.gpkg.zip"
artifact_head "$MSC_URL"
MSC_FETCH="$MSC_URL"
[ -z "$A_VERSION" ] || MSC_FETCH="$MSC_URL?versionId=$A_VERSION"
curl -fsSL \
  -o "$TMPDIR_MSC/modelled_stream_crossings.gpkg.zip" \
  "$MSC_FETCH"

unzip -qun "$TMPDIR_MSC/modelled_stream_crossings.gpkg.zip" -d "$TMPDIR_MSC"

ogr2ogr -f PostgreSQL \
  "PG:$DATABASE_URL" \
  -overwrite \
  --config PG_USE_COPY YES \
  -nln fresh.modelled_stream_crossings \
  "$TMPDIR_MSC/modelled_stream_crossings.gpkg" \
  modelled_stream_crossings
artifact_row fresh.modelled_stream_crossings "$MSC_URL" \
  "$A_VERSION" "$A_ETAG" "$A_LASTMOD" "$A_NOTE"

# -----------------------------------------
# 4. bchamp observations (parquet) -- matches bcfp's jobs/load_observations
# -----------------------------------------
# observation_key is a string FID in the parquet; ogr2ogr -overwrite rejects
# string FIDs on table creation. bcfp's load_observations uses -append into a
# pre-existing table. We mirror that: DROP + CREATE (text PK) + -append.
$PSQL -c "DROP TABLE IF EXISTS bcfishobs.observations;"
$PSQL -c "CREATE TABLE bcfishobs.observations (
  observation_key text NOT NULL PRIMARY KEY,
  fish_observation_point_id numeric,
  wbody_id numeric,
  species_code varchar(6),
  agency_id numeric,
  point_type_code varchar(20),
  observation_date date,
  agency_name varchar(60),
  source varchar(1000),
  source_ref varchar(4000),
  utm_zone integer,
  utm_easting integer,
  utm_northing integer,
  activity_code varchar(100),
  activity varchar(300),
  life_stage_code varchar(100),
  life_stage varchar(300),
  species_name varchar(60),
  waterbody_identifier varchar(9),
  waterbody_type varchar(20),
  gazetted_name varchar(30),
  new_watershed_code varchar(56),
  trimmed_watershed_code varchar(56),
  acat_report_url varchar(254),
  feature_code varchar(10),
  linear_feature_id bigint,
  wscode ltree,
  localcode ltree,
  blue_line_key integer,
  watershed_group_code varchar(4),
  downstream_route_measure double precision,
  match_type text,
  distance_to_stream double precision,
  geom geometry(PointZ, 3005)
);"
OBS_URL="$BCHAMP/bcfishobs/observations.parquet"
artifact_head "$OBS_URL"
OBS_FETCH="$OBS_URL"
[ -z "$A_VERSION" ] || OBS_FETCH="$OBS_URL?versionId=$A_VERSION"
if [ "$OBS_READER" = gdal ]; then
  ogr2ogr -f PostgreSQL \
    "PG:$DATABASE_URL" \
    -append \
    --config OGR_TRUNCATE YES \
    --config PG_USE_COPY YES \
    -nln bcfishobs.observations \
    "/vsicurl/$OBS_FETCH" \
    observations
else
  # The same version-pinned object, downloaded, then read by pyarrow (link#459).
  curl -fsSL -o "$WORKDIR/observations.parquet" "$OBS_FETCH"
  obs_parquet_fallback "$WORKDIR/observations.parquet" bcfishobs.observations || exit 1
  A_NOTE="${A_NOTE:+$A_NOTE; }read with pyarrow (no GDAL Parquet driver)"
fi
artifact_row bcfishobs.observations "$OBS_URL" \
  "$A_VERSION" "$A_ETAG" "$A_LASTMOD" "$A_NOTE"

# -----------------------------------------
# Record what steps 1-4 loaded (link#265). Fatal on failure.
# -----------------------------------------
if ! artifact_record "$MANIFEST"; then
  echo "FATAL: source-artifact record failed; primitives loaded but unrecorded" >&2
  exit 1
fi
# The FWA primitives come from fwapg's load.sh, which records nothing; a probe
# records which versions are current now (recorded_by = 'probe'). Soft: the
# snapshot did not load these tables, so a failure here is not its failure.
artifact_record --probe \
  || echo "WARNING: FWA artifact probe failed; FWA identity left as it was" >&2

# -----------------------------------------
# 5. (optional) Simon's bcfp output views for parity comparison
# -----------------------------------------
if [ "$WITH_BCFP_VIEWS" = "1" ]; then
  for view in bcfishpass.crossings_vw bcfishpass.streams_vw; do
    view_load "/vsizip//vsicurl/https://newgraph.s3.us-west-2.amazonaws.com/${view}.fgb.zip" \
      "$view" "fresh.${view#bcfishpass.}_bcfp" || exit 1
  done
fi

# -----------------------------------------
# 6. Stamp the baseline ledger with the bcfp build identifier
# -----------------------------------------
RUN_LABEL="snapshot-$(date -u +%Y%m%d)"
NOTES="manual snapshot via data-raw/snapshot_bcfp.sh"
if [ "$WITH_BCFP_VIEWS" = "1" ]; then
  NOTES="$NOTES; --with-bcfp-views"
fi

Rscript -e "$LINK_LOAD_R
log <- lnk_bucket_log()
lnk_baseline_append(log,
  run_label = '$RUN_LABEL',
  notes     = paste0('$NOTES; head_sha=', substr(log\$head_sha, 1, 7))
)
cat(sprintf('Stamped %s with bcfp build %s (head_sha=%s)\\n',
            'data-raw/logs/bcfp_baselines.csv',
            log\$model_version,
            substr(log\$head_sha, 1, 7)))
" || {
  echo "WARNING: the tables are loaded, but the baseline stamp failed (link package may not be installed)." >&2
  exit "$STAMP_FAILED"
}

echo "snapshot_bcfp.sh: complete."
