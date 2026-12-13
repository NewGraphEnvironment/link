#!/usr/bin/env bash
# Phase 6 of link#553: build the proof groups under `default` in two states, each
# from its own git worktree, into scratch schemas on local fwapg, one at a time
# (the states share working_<wsg> schemas).
#   main  origin/main (KO paused, CH absent in KUSR)
#   ship  this branch as it ships (KO modelled in 129 groups, KUSR CH, acc-v10)
# Usage: R_LIBS=<lib with fresh at the floor> bash build.sh <ship sha> <main sha> <scratch dir>
set -euo pipefail
SHIP=$1; MAIN=$2; TMP=$3
WSGS="BRID KUSR KOTL"
mk() {  # name ref
  local d="$TMP/wt_$1"
  [ -d "$d" ] || git worktree add -q --detach "$d" "$2"
  echo "$d"
}
D_MAIN=$(mk main "$MAIN"); D_SHIP=$(mk ship "$SHIP")
for state in main ship; do
  case $state in main) D=$D_MAIN;; ship) D=$D_SHIP;; esac
  for w in $WSGS; do
    echo "=== $state $w $(date -u +%H:%M:%S)"
    ( cd "$D" && LNK_LOAD=loadall LNK_SCHEMA="zz553_$state" \
        LNK_RUN_LABEL="ko553-$state" LNK_GUARD_DOWNSTREAM=warn \
        LNK_GUARD_DOWNSTREAM_NOTE="link#553 two-state scratch build" \
        Rscript data-raw/wsg_run_one.R "$w" default ) 2>&1 | grep -E "done|ERROR|Error|TIMEOUT|tokens|warn" || true
  done
done
echo "=== all done $(date -u +%H:%M:%S)"
