#!/usr/bin/env bash
# run_streams.sh — the builds of link#584 after the bcfishpass before-build (stopped at the
# near-river stall; run_serial.sh ran the rest, run_arm.sh the BULK and ELKR arm), in two
# streams that never build the same group at once (each run recreates working_<wsg>):
# stream B builds BABL, stream M the other groups. Each scratch schema is seeded once
# up front (seed.R), so the streams never seed one schema concurrently.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
R=~/Projects/repo
MAIN=$R/link-584-main KA=$R/link-584-keysabsent AFTER=$R/link-584-after
L58=$R/.rlib-564-v0580 F58=6b13be42bf7850cdafc7be2c54db7ac6724a4047
L60=$R/.rlib-584-v0601 F60=6e01676727c30fe822358457bd579c5cc3010aa4
B=$here/bundles
export PGPASSWORD=postgres LNK_LOAD=loadall
seed() { # tree lib config schema src groups
  (cd "$1" && R_LIBS=$2 Rscript "$here/seed.R" "$3" "$4" "$5" "$6") || { echo "[seed] $4 FAILED"; exit 1; }
}
measure() { # schema config label groups (from the branch tree: measure.R reads .lnk_range_pred)
  (cd "$AFTER" && R_LIBS=$L60 Rscript "$here/measure.R" "$1" "$2" "$3" "$4") || echo "[measure] $3 FAILED"
}
b() { bash "$here/build.sh" "$@" || { echo "[stream] build $8 $7 FAILED"; return 1; }; }
echo "[setup] start $(date -u +%FT%TZ)"
seed "$MAIN"  $L58 default    zz584_default_before  fresh_default MORR,BABL
seed "$KA"    $L60 bcfishpass zz584_bcfp_keysabsent fresh         MORR,BABL
seed "$KA"    $L60 default    zz584_default_branch  fresh_default MORR,BABL
seed "$AFTER" $L60 bcfishpass zz584_bcfp_after      fresh         BULK,MORR,ADMS,BABL,ELKR
seed "$AFTER" $L60 default    zz584_default_arm     fresh_default MORR,BABL
echo "[setup] done $(date -u +%FT%TZ)"
stream() { # name groups_for_after
  local g=$1 ga=$2
  b "$MAIN" $L58 $F58 default    zz584_default_before  - "$g" default_before        || return 1
  b "$KA"   $L60 $F60 bcfishpass zz584_bcfp_keysabsent - "$g" bcfp_keysabsent       || return 1
  b "$KA"   $L60 $F60 default    zz584_default_branch  - "$g" default_branch        || return 1
  b "$AFTER" $L60 $F60 bcfishpass zz584_bcfp_after     - "$ga" bcfp_after           || return 1
  for arm in contain_round overlap trigger; do
    b "$AFTER" $L60 $F60 "$B/default_$arm" zz584_default_arm - "$g" "default_$arm" || return 1
    measure zz584_default_arm default "default_${arm}_$g" "$g"
    Rscript "$here/compare.R" zz584_default_branch zz584_default_arm "$g" "$here/cmp_default_branch_vs_${arm}_$g.csv"
  done
  echo "[stream] $g done $(date -u +%FT%TZ)"
}
stream BABL BABL > "$here/stream_babl.log" 2>&1 &
pb=$!
stream MORR BULK,ADMS,ELKR,MORR > "$here/stream_morr.log" 2>&1 &
pm=$!
wait "$pb"; rb=$?; wait "$pm"; rm_=$?
echo "[streams] exit babl=$rb morr=$rm_ $(date -u +%FT%TZ)"
