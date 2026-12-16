#!/usr/bin/env bash
# run.sh — link#608's two arms on BABL and MORR under `default`: main (no
# habitat_range_mode, so contain) and the branch (contain_round), each from a clean
# worktree, into zz608_main and zz608_branch, one group at a time, then measured and
# compared. Run from anywhere; writes into this directory.
# Usage: run.sh <main_tree> <branch_tree>
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
MAIN=$1 BRANCH=$2
L60=~/Projects/repo/.rlib-584-v0601 F60=6e01676727c30fe822358457bd579c5cc3010aa4
G=MORR,BABL
export PGPASSWORD=postgres LNK_LOAD=loadall
echo "[run] start $(date -u +%FT%TZ); disk: $(df -h / | tail -1)"
for arm in main branch; do
  tree=$MAIN; [ $arm = branch ] && tree=$BRANCH
  (cd "$tree" && R_LIBS=$L60 Rscript "$here/seed.R" default zz608_$arm fresh_default $G) || { echo "[run] seed $arm FAILED"; exit 1; }
  for g in ${G//,/ }; do
    bash "$here/build.sh" "$tree" $L60 $F60 default zz608_$arm "$g" "$arm" \
      || { echo "[run] retry $arm $g (alone)"; bash "$here/build.sh" "$tree" $L60 $F60 default zz608_$arm "$g" "$arm" || { echo "[run] $arm $g FAILED twice"; exit 1; }; }
  done
  (cd "$BRANCH" && R_LIBS=$L60 Rscript "$here/measure.R" zz608_$arm default $arm $G) || echo "[run] measure $arm FAILED"
done
Rscript "$here/compare.R" zz608_main zz608_branch $G "$here/cmp_main_vs_branch.csv"
(cd "$BRANCH" && R_LIBS=$L60 Rscript "$here/moved.R" zz608_main zz608_branch default $G "$here/moved_main_vs_branch.csv") || echo "[run] moved FAILED"
echo "[run] done $(date -u +%FT%TZ)"
