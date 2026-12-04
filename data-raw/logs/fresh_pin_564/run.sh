#!/usr/bin/env bash
# run.sh — #564's builds before and after the fresh pin moves (0.57.0 to
# 0.58.0), on this Mac's local fwapg, scratch schemas only (never fresh,
# fresh_default or fresh_default_minimal). Adapted from
# data-raw/logs/fresh_pin_511/run.sh.
#
# Usage: bash run.sh <before|after> <link worktree> <R library holding fresh alone> <fresh sha>
#
# 1. Refuses unless the library's fresh is the version the step names, and
#    unless no working_<wsg> of a group it builds exists (one this run did not
#    make belongs to someone else); then waits for five probes in a row, a
#    minute apart, that find no other client running a statement (a statement
#    that starts and ends between probes is not seen); after QUIET_MAX_MIN
#    minutes (default 60) without them it builds nothing and exits 3.
# 2. `default` into fresh_pin564_<step>: ADMS, BBAR, BULK.
#    `bcfishpass` into fresh_pin564_bcfp_<step>: ADMS.
# Each group from <worktree> by wsg_run_one.R under load_all with
# R_LIBS=<library> (fresh from it, everything else from the shared library),
# the downstream guard off with a note (the same in both steps), the habitat
# gate at model time, no recompute, LNK_KEEP_WORKING=1. After a `before`
# build its working_<wsg>.crossings and .barriers_anthropogenic are copied
# into zz564_in (<config>_<wsg>_pts: every crossing, plus a synthetic point
# at the start of every segment in the group that starts inside the segment
# below it on its line; <config>_<wsg>_barriers), which aggregate.R reads,
# and working_<wsg> is then dropped (this run made it). The library is
# installed with `R CMD INSTALL -l`, which writes no RemoteSha, so
# FRESH_GIT_SHA carries the tag's commit into the stamps. Each group logs to
# <dir>/<step>_<config>_<WSG>.log and a row in <dir>/status_<step>.tsv. A
# failed build is retried once.
set -uo pipefail
STEP="$1"; WT="$2"; LIB="$3"; FSHA="$4"
DIR="$(cd "$(dirname "$0")" && pwd)"
STATUS="$DIR/status_${STEP}.tsv"
export PGPASSWORD=postgres
psqlq() { psql -w -h localhost -U postgres -d fwapg -v ON_ERROR_STOP=1 -Atc "$1"; }
stamp() { date -u +%FT%TZ; }
loadavg() { sysctl -n vm.loadavg | awk '{print $2}'; }
BUILDS="default:ADMS default:BBAR default:BULK bcfishpass:ADMS"

case "$STEP" in
  before) want=0.57.0 ;;
  after)  want=0.58.0 ;;
  *) echo "step must be before or after" >&2; exit 2 ;;
esac
got=$(R_LIBS="$LIB" Rscript -e 'cat(as.character(packageVersion("fresh")))')
[ "$got" = "$want" ] || { echo "[run] fresh under R_LIBS is $got, want $want" >&2; exit 2; }
echo "[run] $(stamp) $STEP: link $(git -C "$WT" rev-parse HEAD), fresh $got ($FSHA)"

for b in $BUILDS; do
  w=$(echo "${b#*:}" | tr '[:upper:]' '[:lower:]')
  n=$(psqlq "SELECT count(*) FROM pg_namespace WHERE nspname = 'working_$w'") || exit 2
  [ "$n" = "0" ] || { echo "[run] working_$w exists and this run did not make it; build nothing" >&2; exit 2; }
done

printf 'step\tconfig\twsg\tstart_utc\tend_utc\texit\tload_start\tload_end\n' > "$STATUS"

echo "[run] $(stamp) waiting for a quiet database"
quiet=0; waited=0
QUIET_MAX_MIN="${QUIET_MAX_MIN:-60}"
while [ "$quiet" -lt 5 ] && [ "$waited" -lt "$QUIET_MAX_MIN" ]; do
  n=$(psqlq "SELECT count(*) FROM pg_stat_activity WHERE datname = 'fwapg'
             AND state <> 'idle' AND backend_type = 'client backend'
             AND pid <> pg_backend_pid()") || n=1
  if [ "$n" = "0" ]; then quiet=$((quiet + 1)); else quiet=0; fi
  [ "$quiet" -lt 5 ] && { sleep 60; waited=$((waited + 1)); }
done
if [ "$quiet" -lt 5 ]; then
  echo "[run] $(stamp) TIMED OUT: no five quiet minutes in $waited min; nothing built (record the measurement as owed)" >&2
  exit 3
fi
echo "[run] $(stamp) gate passed (quiet minutes $quiet, waited $waited min)"

snapshot() {  # snapshot <config> <wsg>
  local config="$1" wsg="$2" w t
  w=$(echo "$wsg" | tr '[:upper:]' '[:lower:]')
  t="zz564_in.${config}_${w}"
  psqlq "CREATE SCHEMA IF NOT EXISTS zz564_in;
    DROP TABLE IF EXISTS ${t}_pts, ${t}_barriers;
    CREATE TABLE ${t}_barriers AS SELECT * FROM working_${w}.barriers_anthropogenic;
    CREATE TABLE ${t}_pts AS
      SELECT aggregated_crossings_id::text AS pt_id, blue_line_key::integer,
             downstream_route_measure::double precision, true AS real
        FROM working_${w}.crossings
      UNION ALL
      SELECT DISTINCT 'syn_' || a.linear_feature_id, a.blue_line_key::integer,
             a.downstream_route_measure::double precision, false
        FROM whse_basemapping.fwa_stream_networks_sp a
        JOIN whse_basemapping.fwa_stream_networks_sp b
          ON b.blue_line_key = a.blue_line_key
         AND a.downstream_route_measure > b.downstream_route_measure
         AND a.downstream_route_measure < b.upstream_route_measure
       WHERE a.watershed_group_code = '${wsg}';" > /dev/null || return 1
  psqlq "DROP SCHEMA working_${w} CASCADE" > /dev/null 2>&1 || return 1
  echo "[run] $(stamp) $config $wsg: $(psqlq "SELECT count(*) FILTER (WHERE real) || ' crossings, ' || count(*) FILTER (WHERE NOT real) || ' synthetic' FROM ${t}_pts") into ${t}_pts; working_${w} dropped"
}

run() {  # run <config> <wsg>
  local config="$1" wsg="$2" schema log s e rc try l0
  if [ "$config" = default ]; then schema="fresh_pin564_${STEP}"; else schema="fresh_pin564_bcfp_${STEP}"; fi
  log="$DIR/${STEP}_${config}_${wsg}.log"
  for try in 1 2; do
    s=$(stamp); l0=$(loadavg)
    ( cd "$WT" || exit 1
      R_LIBS="$LIB" FRESH_GIT_SHA="$FSHA" LNK_LOAD=loadall LNK_KEEP_WORKING=1 \
        LNK_GUARD_DOWNSTREAM=ignore \
        LNK_GUARD_DOWNSTREAM_NOTE="link#564 scratch proof: before and after builds of the same groups" \
        LNK_RUN_UID="564_${STEP}" LNK_RUN_LABEL="564_${STEP}_${config}_${wsg}" \
        LNK_SCHEMA="$schema" \
        Rscript data-raw/wsg_run_one.R "$wsg" "$config" ) > "$log" 2>&1
    rc=$?
    e=$(stamp)
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$STEP" "$config" "$wsg" "$s" "$e" "$rc" "$l0" "$(loadavg)" >> "$STATUS"
    echo "[run] $e $STEP $config $wsg exit=$rc (try $try)"
    if [ "$rc" -eq 0 ]; then
      if [ "$STEP" = before ]; then snapshot "$config" "$wsg" || return 1
      else psqlq "DROP SCHEMA IF EXISTS working_$(echo "$wsg" | tr '[:upper:]' '[:lower:]') CASCADE" > /dev/null 2>&1
      fi
      return 0
    fi
  done
  return 1
}

for b in $BUILDS; do run "${b%%:*}" "${b#*:}"; done

echo "[run] $(stamp) RUN564_${STEP}_DONE"
