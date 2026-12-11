#!/usr/bin/env bash
# run_serial.sh — the builds run_streams.sh had left when two near-river walks stalled at
# once (stall_near_river_20261207.txt): one build at a time, each statement bounded at
# 30 min in a default build, which walks near-river pairs (PGOPTIONS and
# LNK_STATEMENT_TIMEOUT_MIN, which wsg_run_one.R checks agree; bcfishpass builds walk none,
# and their BABL build runs 71 min in all, so they get no bound),
# and a build that fails retried once. The seeds from run_streams.sh's setup stand.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
R=~/Projects/repo
KA=$R/link-584-keysabsent AFTER=$R/link-584-after
L60=$R/.rlib-584-v0601 F60=6e01676727c30fe822358457bd579c5cc3010aa4
B=$here/bundles
export PGPASSWORD=postgres LNK_LOAD=loadall
b() { # tree config schema groups label — one group at a time, one retry each
  local t=$1 c=$2 s=$3 gs=$4 l=$5 g
  if [ "$c" = bcfishpass ]; then unset PGOPTIONS LNK_STATEMENT_TIMEOUT_MIN
  else export PGOPTIONS='-c statement_timeout=30min' LNK_STATEMENT_TIMEOUT_MIN=30; fi
  for g in ${gs//,/ }; do
    bash "$here/build.sh" "$t" $L60 $F60 "$c" "$s" - "$g" "$l" \
      || { echo "[serial] retry $l $g"; psql -h localhost -U postgres -d fwapg -q -c "DROP SCHEMA IF EXISTS working_$(echo $g | tr A-Z a-z) CASCADE" 2>/dev/null
           bash "$here/build.sh" "$t" $L60 $F60 "$c" "$s" - "$g" "$l" || { echo "[serial] $l $g FAILED twice"; exit 1; }; }
  done
}
measure() { (cd "$AFTER" && R_LIBS=$L60 Rscript "$here/measure.R" "$@") || echo "[measure] $3 FAILED"; }
echo "[serial] start $(date -u +%FT%TZ)"
b "$KA"    default    zz584_default_branch MORR,BABL                default_branch
b "$AFTER" bcfishpass zz584_bcfp_after     BULK,ADMS,ELKR,MORR,BABL bcfp_after
for arm in contain_round overlap trigger; do
  for g in MORR BABL; do
    b "$AFTER" "$B/default_$arm" zz584_default_arm "$g" "default_$arm"
    measure zz584_default_arm default "default_${arm}_$g" "$g"
    Rscript "$here/compare.R" zz584_default_branch zz584_default_arm "$g" "$here/cmp_default_branch_vs_${arm}_$g.csv"
  done
done
echo "[serial] done $(date -u +%FT%TZ)"
