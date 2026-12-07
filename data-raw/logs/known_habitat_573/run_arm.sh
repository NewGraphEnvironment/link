#!/usr/bin/env bash
# run_arm.sh — link#584: the bcfishpass bundle's trigger on exact containment, for BULK and
# ELKR only (the groups with segments that match a known spawning range under rounding alone,
# round_only_matches.txt), to tell the trigger from the range rule. As run 2026-12-07 after
# run_serial.sh; its build log is build_bcfp_arm.log.
set -euo pipefail
D=$(cd "$(dirname "$0")" && pwd)
AFTER=~/Projects/repo/link-584-after L60=~/Projects/repo/.rlib-584-v0601 F60=6e01676727c30fe822358457bd579c5cc3010aa4
export PGPASSWORD=postgres LNK_LOAD=loadall
(cd "$AFTER" && R_LIBS=$L60 Rscript "$D/seed.R" bcfishpass zz584_bcfp_arm fresh BULK,ELKR)
bash "$D/build.sh" "$AFTER" $L60 $F60 "$D/bundles/bcfp_trigger_contain" zz584_bcfp_arm - BULK,ELKR bcfp_trigger_contain > "$D/build_bcfp_arm.log" 2>&1
cd "$D"
Rscript compare.R zz584_bcfp_before zz584_bcfp_arm BULK,ELKR cmp_bcfp_before_vs_trigger_contain.csv
Rscript compare.R zz584_bcfp_arm zz584_bcfp_after BULK,ELKR cmp_bcfp_trigger_contain_vs_after.csv
