#!/usr/bin/env bash
# run.sh: #598, `default_minimal` and `default_minimal_mad` built from one
# commit into two scratch schemas on the local fwapg (dev state only).
# Adapted from data-raw/logs/minimal_breaks_415/run.sh.
#
# Usage: bash run.sh <WSG> [WSG ...]
#   LNK598_OUT=<dir>   where logs and status.tsv go (default: this directory)
#   R_LIBS             a library holding fresh at link's floor (the caller's)
#
# Serial, because both bundles share working_<wsg>. No quiet-database gate:
# nothing here is timed, and the comparison is of outputs. No recompute: the
# two groups (BULK, Skeena; PARS, Peace) are compared arm against arm, and
# each arm's model-time habitat gate settles its own group.
# The tree must be clean, or the builds are not of one commit.
set -uo pipefail
[ "$#" -ge 1 ] || { echo "usage: run.sh <WSG> [WSG ...]" >&2; exit 2; }
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(git -C "$HERE" rev-parse --show-toplevel)" || exit 1
DIR="${LNK598_OUT:-$HERE}"
MINIMAL=zz598_minimal
MAD=zz598_minimal_mad
mkdir -p "$DIR" || exit 1
STATUS="$DIR/status.tsv"
export PGPASSWORD="${PGPASSWORD:-postgres}"
psqlq() { psql -h localhost -U postgres -d fwapg -Atc "$1"; }
stamp() { date -u +%FT%TZ; }

if [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no)" ]; then
  echo "[run] tracked changes in $REPO: builds would not be of one commit" >&2
  exit 1
fi
SHA="$(git -C "$REPO" rev-parse HEAD)" || exit 1
echo "[run] $(stamp) link $SHA, groups: $*"
psqlq "SELECT 1" > /dev/null || { echo "[run] database probe failed" >&2; exit 1; }

printf 'step\twsg\tschema\tstart_utc\tend_utc\tminutes\texit\tn_segments\n' > "$STATUS"

# run <step> <wsg> <config> <schema>
run() {
  local step="$1" wsg="$2" config="$3" schema="$4"
  local log="$DIR/${step}_${wsg}.log" s e t0 t1 rc n
  s=$(stamp); t0=$(date +%s)
  ( cd "$REPO" || exit 1
    env PGOPTIONS='-c statement_timeout=30min' LNK_STATEMENT_TIMEOUT_MIN=30 \
      LNK_LOAD=loadall LNK_GUARD_DOWNSTREAM=warn \
      LNK_RUN_UID="598_${step}" LNK_RUN_LABEL="598_${step}_${wsg}" \
      LNK_SCHEMA="$schema" \
      Rscript data-raw/wsg_run_one.R "$wsg" "$config" ) > "$log" 2>&1
  rc=$?
  e=$(stamp); t1=$(date +%s)
  n=$(psqlq "SELECT count(*) FROM ${schema}.streams
             WHERE watershed_group_code = '${wsg}'") || n=NA
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$step" "$wsg" "$schema" "$s" "$e" \
    "$(awk -v a="$t0" -v b="$t1" 'BEGIN { printf "%.2f", (b - a) / 60 }')" \
    "$rc" "$n" >> "$STATUS"
  echo "[run] $e $step $wsg exit=$rc segments=$n"
  [ "$rc" -eq 0 ]
}

fail=0
for w in "$@"; do
  run minimal "$w" default_minimal "$MINIMAL" || fail=1
  run minimal_mad "$w" default_minimal_mad "$MAD" || fail=1
done
if [ "$fail" -ne 0 ]; then
  echo "[run] $(stamp) RUN598_FAILED; see status.tsv"
  exit 1
fi
echo "[run] $(stamp) RUN598_DONE at $SHA"
