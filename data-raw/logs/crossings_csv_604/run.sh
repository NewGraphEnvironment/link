#!/usr/bin/env bash
# run.sh — #604's builds before and after the load stops staging a crossings
# table, on the local fwapg, scratch schemas only (never fresh, fresh_default
# or fresh_default_minimal). Adapted from data-raw/logs/fresh_pin_564/run.sh.
#
# Usage: bash run.sh <before|after> <link worktree> <R library holding fresh alone> <fresh sha>
#
# 1. Refuses unless the library holds the fresh version link pins, and unless
#    no working_<wsg> of a group it builds exists (one this run did not make
#    belongs to someone else): asked at launch and again before each build,
#    because another session can make one meanwhile; a schema found then is
#    left alone and that build fails. A working schema is digested or dropped
#    only while its comment names this step's run uid (lnk_pipeline_run()
#    stamps it): another session's build of the group replaces the schema, and
#    then it is left alone and the group fails. It also refuses while this
#    step's persist schemas exist, whose rows from an earlier run the persist
#    digests would read. This step's digest CSVs from an
#    earlier run are removed at launch, so compare.R cannot read them. It then
#    waits up to QUIET_MAX_MIN minutes
#    (default 20) for three probes a minute apart that find no other client
#    running a statement, and builds either way: nothing here is a timing, and
#    a digest does not depend on load.
# 2. `default` into zz609_<step> and `bcfishpass` into zz609_bcfp_<step>:
#    BULK and USKE.
# Each group from <worktree> by wsg_run_one.R under load_all with
# R_LIBS=<library> (fresh from it, everything else from the shared library),
# the downstream guard off with a note (the same in both steps), the habitat
# gate at model time, no recompute, LNK_KEEP_WORKING=1. After a build its
# working_<wsg> crossing and barrier tables are digested (digest.R working)
# and working_<wsg> is dropped (this run made it); both steps use the same
# working schema name, so there is no later chance. With MUTATE_KEEP=1 the
# `default` BULK working crossings table is also copied to zz609_mut_working
# for mutate.sh. The library is installed with `R CMD INSTALL -l`, which writes
# no RemoteSha, so FRESH_GIT_SHA carries the tag's commit into the stamps. Each
# group logs to <dir>/<step>_<config>_<WSG>.log and a row in
# <dir>/status_<step>.tsv. A failed build is retried once.
set -uo pipefail
STEP="$1"; WT="$2"; LIB="$3"; FSHA="$4"
DIR="$(cd "$(dirname "$0")" && pwd)"
STATUS="$DIR/status_${STEP}.tsv"
export PGPASSWORD=postgres
psqlq() { psql -w -h localhost -U postgres -d fwapg -v ON_ERROR_STOP=1 -Atc "$1"; }
stamp() { date -u +%FT%TZ; }
loadavg() { sysctl -n vm.loadavg | awk '{print $2}'; }
BUILDS="default:BULK default:USKE bcfishpass:BULK bcfishpass:USKE"

case "$STEP" in
  before|after) ;;
  *) echo "step must be before or after" >&2; exit 2 ;;
esac
want=$(sed -n 's/^ *fresh (>= \([0-9.]*\)),*$/\1/p' "$WT/DESCRIPTION")
got=$(R_LIBS="$LIB" Rscript -e 'cat(as.character(packageVersion("fresh")))')
[ -n "$want" ] && [ "$got" = "$want" ] || { echo "[run] fresh under R_LIBS is $got, link pins $want" >&2; exit 2; }
echo "[run] $(stamp) $STEP: link $(git -C "$WT" rev-parse HEAD), fresh $got ($FSHA)"
[ -z "$(git -C "$WT" status --porcelain)" ] || { echo "[run] $WT is not clean" >&2; exit 2; }

free() {  # free <w>: no working_<w> exists, or say why not
  local n
  n=$(psqlq "SELECT count(*) FROM pg_namespace WHERE nspname = 'working_$1'") || return 1
  [ "$n" = "0" ] || { echo "[run] $(stamp) working_$1 exists and this run did not make it; left alone" >&2; return 1; }
}

for b in $BUILDS; do
  free "$(echo "${b#*:}" | tr '[:upper:]' '[:lower:]')" || exit 2
done
for s in "zz609_${STEP}" "zz609_bcfp_${STEP}"; do
  n=$(psqlq "SELECT count(*) FROM pg_namespace WHERE nspname = '$s'") || exit 2
  [ "$n" = "0" ] || { echo "[run] $s exists, and its persist digest would read an earlier run's rows: drop it first" >&2; exit 2; }
done

exists() {  # exists <w>
  [ "$(psqlq "SELECT to_regnamespace('working_$1') IS NOT NULL")" = "t" ]
}
ours() {  # ours <w>: working_<w> carries this step's run uid, or say it does not
  local c
  c=$(psqlq "SELECT coalesce(obj_description(to_regnamespace('working_$1'), 'pg_namespace'), '')") || return 1
  case "$c" in *"; run 609_${STEP}") return 0 ;; esac
  echo "[run] $(stamp) working_$1 is not this step's (comment: '$c'); left alone" >&2
  return 1
}

rm -f "$DIR"/working_"$STEP"_*.csv "$DIR"/persist_*_"$STEP".csv "$DIR"/compare.csv
printf 'step\tconfig\twsg\tstart_utc\tend_utc\texit\tload_start\tload_end\n' > "$STATUS"

quiet=0; waited=0
QUIET_MAX_MIN="${QUIET_MAX_MIN:-20}"
while [ "$quiet" -lt 3 ] && [ "$waited" -lt "$QUIET_MAX_MIN" ]; do
  n=$(psqlq "SELECT count(*) FROM pg_stat_activity WHERE datname = 'fwapg'
             AND state <> 'idle' AND backend_type = 'client backend'
             AND pid <> pg_backend_pid()") || n=1
  if [ "$n" = "0" ]; then quiet=$((quiet + 1)); else quiet=0; fi
  [ "$quiet" -lt 3 ] && { sleep 60; waited=$((waited + 1)); }
done
echo "[run] $(stamp) start (quiet probes $quiet, waited $waited min)"

run() {  # run <config> <wsg>
  local config="$1" wsg="$2" schema log s e rc try l0 w
  w=$(echo "$wsg" | tr '[:upper:]' '[:lower:]')
  if [ "$config" = default ]; then schema="zz609_${STEP}"; else schema="zz609_bcfp_${STEP}"; fi
  log="$DIR/${STEP}_${config}_${wsg}.log"
  for try in 1 2; do
    free "$w" || return 1
    s=$(stamp); l0=$(loadavg)
    ( cd "$WT" || exit 1
      R_LIBS="$LIB" FRESH_GIT_SHA="$FSHA" LNK_LOAD=loadall LNK_KEEP_WORKING=1 \
        LNK_GUARD_DOWNSTREAM=ignore \
        LNK_GUARD_DOWNSTREAM_NOTE="link#609 scratch proof: before and after builds of the same groups" \
        LNK_RUN_UID="609_${STEP}" LNK_RUN_LABEL="609_${STEP}_${config}_${wsg}" \
        LNK_SCHEMA="$schema" PGOPTIONS="-c statement_timeout=30min" \
        Rscript data-raw/wsg_run_one.R "$wsg" "$config" ) > "$log" 2>&1
    rc=$?
    e=$(stamp)
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$STEP" "$config" "$wsg" "$s" "$e" "$rc" "$l0" "$(loadavg)" >> "$STATUS"
    echo "[run] $e $STEP $config $wsg exit=$rc (try $try)"
    if [ "$rc" -eq 0 ]; then
      ours "$w" || return 1
      Rscript "$DIR/digest.R" working "working_$w" "$DIR/working_${STEP}_${config}_${wsg}.csv" || return 1
      if [ "${MUTATE_KEEP:-0}" = 1 ] && [ "$config" = default ] && [ "$wsg" = BULK ]; then
        psqlq "DROP SCHEMA IF EXISTS zz609_mut_working CASCADE; CREATE SCHEMA zz609_mut_working;
               CREATE TABLE zz609_mut_working.crossings AS SELECT * FROM working_${w}.crossings" > /dev/null || return 1
      fi
      # asked again: a build of this group by another session since the digest
      # began would have replaced what was read
      ours "$w" || return 1
      psqlq "DROP SCHEMA working_${w} CASCADE" > /dev/null 2>&1 || return 1
      return 0
    fi
    if exists "$w"; then
      ours "$w" || return 1
      psqlq "DROP SCHEMA working_${w} CASCADE" > /dev/null 2>&1 || return 1
    fi
  done
  return 1
}

failed=0
for b in $BUILDS; do run "${b%%:*}" "${b#*:}" || failed=1; done
[ "$failed" = 0 ] || { echo "[run] $(stamp) RUN609_${STEP}_FAILED" >&2; exit 1; }

Rscript "$DIR/digest.R" persist "zz609_${STEP}" "$DIR/persist_default_${STEP}.csv" || exit 1
Rscript "$DIR/digest.R" persist "zz609_bcfp_${STEP}" "$DIR/persist_bcfishpass_${STEP}.csv" || exit 1
echo "[run] $(stamp) RUN609_${STEP}_DONE"
