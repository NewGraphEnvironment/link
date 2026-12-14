#!/usr/bin/env bash
# Phase 6 of link#553: build the proof groups under `default` in two states, each
# from its own git worktree, into scratch schemas on local fwapg, one at a time
# (the states share working_<wsg> schemas).
#   main  origin/main (KO paused, CH absent in KUSR)
#   ship  this branch as it ships (KO modelled in 129 groups, KUSR CH, acc-v10)
# Usage: R_LIBS=<lib with fresh at the floor> bash build.sh <ship sha> <main sha> <scratch dir>
set -euo pipefail
LOG=$(mktemp -d "${TMPDIR:-/tmp}/ko553.XXXXXX")/build   # one full log per build, kept on failure
SHIP=$1; MAIN=$2; TMP=$3
WSGS="BRID KUSR KOTL"
mk() {  # name ref
  local d="$TMP/wt_$1"
  if [ -d "$d" ]; then   # reuse only a tree at this ref, or the README credits a sha it did not build
    [ "$(git -C "$d" rev-parse HEAD)" = "$(git rev-parse "$2^{commit}")" ] || { echo "REFUSE: $d is not at $2" >&2; exit 1; }
    [ -z "$(git -C "$d" status --porcelain)" ] || { echo "REFUSE: $d has uncommitted changes" >&2; exit 1; }
  else git worktree add -q --detach "$d" "$2"; fi
  echo "$d"
}
D_MAIN=$(mk main "$MAIN"); D_SHIP=$(mk ship "$SHIP")
for state in main ship; do
  case $state in main) D=$D_MAIN;; ship) D=$D_SHIP;; esac
  for w in $WSGS; do
    echo "=== $state $w $(date -u +%H:%M:%S)"
    if ( cd "$D" && LNK_LOAD=loadall LNK_SCHEMA="zz553_$state" \
        LNK_RUN_LABEL="ko553-$state" LNK_GUARD_DOWNSTREAM=warn \
        LNK_GUARD_DOWNSTREAM_NOTE="link#553 two-state scratch build" \
        Rscript data-raw/wsg_run_one.R "$w" default ) > "$LOG.$state.$w" 2>&1; then rc=0; else rc=$?; fi
    grep -E "done|ERROR|Error|TIMEOUT|tokens|warn" "$LOG.$state.$w" || true
    [ "$rc" -eq 0 ] || { echo "FAILED: $state $w (rc $rc); full log $LOG.$state.$w"; exit 1; }
  done
done
echo "=== all done $(date -u +%H:%M:%S)"
