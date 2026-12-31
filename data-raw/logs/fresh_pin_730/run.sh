#!/usr/bin/env bash
# run.sh — #730's builds before and after the fresh pin moves (0.62.0 to
# 0.68.1), on the local fwapg, scratch schemas only. Adapted from
# data-raw/logs/fresh_pin_564/run.sh, with both arms in one call.
#
# Usage: bash run.sh <before tree> <before library> <after tree> <after library>
#   a tree is a clean worktree of link; a library holds fresh and crate alone.
#
# 1. Refuses unless each library's fresh is the version its arm names, each
#    tree is clean, and no working_<wsg> of a group it builds exists (one this
#    run did not make belongs to someone else). That last is asked again before
#    each build, which is then not run and the schema left alone.
# 2. Waits ONCE for five probes in a row, a minute apart, that find no other
#    client running a statement; after QUIET_MAX_MIN minutes (default 60)
#    without them it builds nothing and exits 3.
# 3. One lane per group, LANES at a time (default 3), longest group first. In a
#    lane each config's before and after builds run one after the other: a
#    group's working schema is shared, so a group is never built twice at once.
# 4. A failed build's working schema is dropped where its comment names that
#    build, and the build runs once more, alone, after the lanes end.
# Each build goes into a schema of its own, fresh_pin730_<step>_<config>_<wsg>,
# logs to <step>_<config>_<WSG>.log and adds a row to status.tsv.
set -uo pipefail
if [ "${BASH_VERSINFO[0]}" -lt 5 ]; then echo "[run] needs bash 5" >&2; exit 2; fi
[ $# -eq 4 ] || { echo "usage: run.sh <before tree> <before lib> <after tree> <after lib>" >&2; exit 2; }
declare -A TREE=([before]="$1" [after]="$3") LIB=([before]="$2" [after]="$4")
declare -A WANT=([before]=0.62.0 [after]=0.68.1)
DIR="$(cd "$(dirname "$0")" && pwd)"
STATUS="$DIR/status.tsv"
LANES="${LANES:-3}"
BOUND_MIN=15
# wsg:config,config — longest first
GROUPS_=("MORR:default_tuned,bcfishpass" "BULK:default_mad" "BABL:default" "ADMS:default,default_minimal" "KOTL:default")
export PGPASSWORD=postgres
psqlq() { psql -w -h localhost -U postgres -d fwapg -v ON_ERROR_STOP=1 -Atc "$1"; }
stamp() { date -u +%FT%TZ; }
loadavg() { sysctl -n vm.loadavg | awk '{print $2}'; }

for s in before after; do
  got=$(R_LIBS="${LIB[$s]}" Rscript -e 'cat(as.character(packageVersion("fresh")))')
  [ "$got" = "${WANT[$s]}" ] || { echo "[run] $s: fresh is $got, want ${WANT[$s]}" >&2; exit 2; }
  dirty=$(git -C "${TREE[$s]}" status --porcelain) || exit 2
  [ -z "$dirty" ] || { echo "[run] $s: its tree has changes" >&2; exit 2; }
  echo "[run] $(stamp) $s: link $(git -C "${TREE[$s]}" rev-parse HEAD), fresh $got"
done
# yes only when the database says no such schema: a failed query is not a yes
working_absent() { psqlq "SELECT CASE WHEN count(*) = 0 THEN 'yes' ELSE 'no' END FROM pg_namespace WHERE nspname = 'working_${1,,}'"; }
# yes only when that schema's comment ends "; run <uid>"
working_mine() { psqlq "SELECT CASE WHEN right(c, length('; run $2')) = '; run $2' THEN 'yes' END FROM (SELECT obj_description(oid, 'pg_namespace') AS c FROM pg_namespace WHERE nspname = 'working_${1,,}') s"; }
for g in "${GROUPS_[@]}"; do
  [ "$(working_absent "${g%%:*}")" = yes ] || { echo "[run] working_${g%%:*} exists and this run did not make it, or could not be asked; build nothing" >&2; exit 2; }
done

echo "[run] $(stamp) waiting for a quiet database"
quiet=0; waited=0; QUIET_MAX_MIN="${QUIET_MAX_MIN:-60}"
while [ "$quiet" -lt 5 ] && [ "$waited" -lt "$QUIET_MAX_MIN" ]; do
  n=$(psqlq "SELECT count(*) FROM pg_stat_activity WHERE datname = 'fwapg'
             AND state <> 'idle' AND backend_type = 'client backend'
             AND pid <> pg_backend_pid()") || n=1
  if [ "$n" = 0 ]; then quiet=$((quiet + 1)); else quiet=0; fi
  [ "$quiet" -lt 5 ] && { sleep 60; waited=$((waited + 1)); }
done
[ "$quiet" -ge 5 ] || { echo "[run] $(stamp) no five quiet checks in a row in $waited min; nothing built" >&2; exit 3; }
echo "[run] $(stamp) gate passed (waited $waited min)"

printf 'step\tconfig\twsg\tstart_utc\tend_utc\texit\tload_start\tload_end\n' > "$STATUS"

build() {  # build <step> <config> <WSG>
  local step="$1" config="$2" wsg="$3" log s e rc l0
  log="$DIR/${step}_${config}_${wsg}.log"
  if [ "$(working_absent "$wsg")" != yes ]; then
    echo "[run] $(stamp) $step $config $wsg not built: working_${wsg,,} exists, or could not be asked"
    echo "$step $config $wsg" >> "$DIR/failed.txt"
    return 0
  fi
  s=$(stamp); l0=$(loadavg)
  ( cd "${TREE[$step]}" || exit 1
    R_LIBS="${LIB[$step]}" LNK_LOAD=loadall \
      PGOPTIONS="-c statement_timeout=${BOUND_MIN}min" LNK_STATEMENT_TIMEOUT_MIN="$BOUND_MIN" \
      LNK_GUARD_DOWNSTREAM=ignore \
      LNK_GUARD_DOWNSTREAM_NOTE="link#730 scratch proof: before and after builds of the same group" \
      LNK_RUN_UID="730_${step}_${config}_${wsg}" LNK_RUN_LABEL="730_${step}_${config}_${wsg}" \
      LNK_SCHEMA="fresh_pin730_${step}_${config}_${wsg,,}" \
      Rscript data-raw/wsg_run_one.R "$wsg" "$config" ) > "$log" 2>&1
  rc=$?; e=$(stamp)
  # one short write, so lanes do not split each other's rows
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$step" "$config" "$wsg" "$s" "$e" "$rc" "$l0" "$(loadavg)" >> "$STATUS"
  echo "[run] $e $step $config $wsg exit=$rc"
  if [ "$rc" -ne 0 ]; then
    # its stall samples are in it: no later attempt may write over them
    mv "$log" "${log%.log}_failed_$(date -u +%H%M%S).log"
    # Drop its working schema only where the comment ends in this build's run
    # uid, as lnk_pipeline_run() writes it. Any other is left, and the next
    # build of the group is then not run.
    if [ "$(working_mine "$wsg" "730_${step}_${config}_${wsg}")" = yes ]; then
      psqlq "DROP SCHEMA working_${wsg,,} CASCADE" > /dev/null 2>&1
    fi
    echo "$step $config $wsg" >> "$DIR/failed.txt"
  fi
}

lane() {  # lane <WSG:config,...>
  local wsg="${1%%:*}" config
  for config in $(echo "${1#*:}" | tr ',' ' '); do
    build before "$config" "$wsg"
    build after "$config" "$wsg"
  done
}

rm -f "$DIR/failed.txt"
for g in "${GROUPS_[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge "$LANES" ]; do wait -n; done
  lane "$g" &
done
wait
if [ -f "$DIR/failed.txt" ]; then
  mapfile -t again < "$DIR/failed.txt"
  rm -f "$DIR/failed.txt"
  for b in "${again[@]}"; do
    echo "[run] $(stamp) again, alone: $b"
    # shellcheck disable=SC2086
    build $b
  done
fi
if [ -f "$DIR/failed.txt" ]; then echo "[run] $(stamp) RUN730_FAILED: $(tr '\n' ';' < "$DIR/failed.txt")"; exit 1; fi
echo "[run] $(stamp) RUN730_DONE"
