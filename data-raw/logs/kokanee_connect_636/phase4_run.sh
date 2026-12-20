#!/usr/bin/env bash
# Phase 4 of link#644: whole builds under `default`, one at a time, each with
# the trace loaded so the spawning statement is timed in place.
#   after:  fresh at the fix (FRESH_LIB_AFTER, FRESH_SHA_AFTER) into zz644_after
#   before: fresh v0.60.1 (FRESH_LIB_BEFORE) into zz644_before, BABL only
#           (KOTL's before is Phase 1's in-place build)
# Usage: bash data-raw/logs/kokanee_connect_636/phase4_run.sh <log dir>
# Run from the repo root. Writes phase4_builds.csv and phase4_trace.csv here.
set -uo pipefail
LOGDIR=${1:?log dir}
HERE=data-raw/logs/kokanee_connect_636
: "${FRESH_LIB_AFTER:?}" "${FRESH_SHA_AFTER:?}" "${FRESH_LIB_BEFORE:?}" "${FRESH_SHA_BEFORE:?}"
NOTE="link#644 scratch schema: a timing build of one group; downstream groups are not held here and nothing is published from it"
CSV=$HERE/phase4_builds.csv
[ -f "$CSV" ] || echo '"wsg","arm","schema","bound_min","rc","started_utc","ended_utc","active_other_at_start","load1_at_start"' > "$CSV"

active() {
  PGPASSWORD=postgres psql -h localhost -U postgres -d fwapg -Atc \
    "select count(*) from pg_stat_activity where state <> 'idle' and backend_type = 'client backend' and pid <> pg_backend_pid()"
}

build() {  # <wsg> <arm> <bound minutes>
  local wsg=$1 arm=$2 bound=$3 lib sha schema driver rc t0 t1 a l
  if [ "$arm" = after ]; then lib=$FRESH_LIB_AFTER; sha=$FRESH_SHA_AFTER; schema=zz644_after
  else lib=$FRESH_LIB_BEFORE; sha=$FRESH_SHA_BEFORE; schema=zz644_before; fi
  driver=data-raw/wsg_run_one.R
  [ "$wsg" = TAKL ] && driver=$HERE/build_whole.R   # working_takl here is not ours
  a=$(active); l=$(sysctl -n vm.loadavg | awk '{print $2}')
  t0=$(date -u +%FT%TZ)
  echo "[phase4] $wsg $arm start $t0 active=$a load1=$l" | tee -a "$LOGDIR/phase4.log"
  R_ENVIRON_USER=/dev/null PGHOST=localhost PGPORT=5432 PGUSER=postgres \
    PGPASSWORD=postgres PGDATABASE=fwapg R_LIBS=$lib FRESH_GIT_SHA=$sha \
    LNK_LOAD=loadall LNK_SCHEMA=$schema LNK_RUN_LABEL="link644-$(echo "$wsg" | tr 'A-Z' 'a-z')-$arm" \
    LNK_GUARD_DOWNSTREAM=warn LNK_GUARD_DOWNSTREAM_NOTE="$NOTE" \
    PGOPTIONS="-c statement_timeout=${bound}min" LNK_STATEMENT_TIMEOUT_MIN=$bound \
    R_PROFILE_USER=$HERE/trace_profile.R KC_TRACE_OUT=$HERE/phase4_trace.csv \
    KC_WSG=$wsg KC_BUNDLE=default \
    Rscript "$driver" "$wsg" default > "$LOGDIR/phase4_${wsg}_${arm}.log" 2>&1
  rc=$?
  t1=$(date -u +%FT%TZ)
  echo "[phase4] $wsg $arm exit $rc $t1" | tee -a "$LOGDIR/phase4.log"
  echo "\"$wsg\",\"$arm\",\"$schema\",$bound,$rc,\"$t0\",\"$t1\",$a,$l" >> "$CSV"
}

for w in KOTL BABL; do build "$w" after 60; done
for w in UNRS CLRH STUL FRAN FINA OKAN PCEA REVL PARA TAKL BULL; do build "$w" after 60; done
build BABL before 180
echo "[phase4] all done $(date -u +%FT%TZ)" | tee -a "$LOGDIR/phase4.log"
