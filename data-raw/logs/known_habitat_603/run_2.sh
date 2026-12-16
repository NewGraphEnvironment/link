#!/usr/bin/env bash
# run_2.sh — the rest of run.sh after its first attempt (run_1.log): main's BABL took
# fresh's kokanee spawning step (frs_qual_spawn_ko) past the 30 min statement bound,
# alone on the database, so BABL is built under a 180 min bound in both arms; MORR keeps
# 30 (main's MORR from run.sh stands). Its own working_babl, left by the failure, was
# dropped first (its comment named run link608-main).
# Usage: run_2.sh <main_tree> <branch_tree>
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
MAIN=$1 BRANCH=$2
L60=~/Projects/repo/.rlib-584-v0601 F60=6e01676727c30fe822358457bd579c5cc3010aa4
G=MORR,BABL
export PGPASSWORD=postgres LNK_LOAD=loadall
echo "[run2] start $(date -u +%FT%TZ); disk: $(df -h / | tail -1)"
LNK608_STMT_MIN=180 bash "$here/build.sh" "$MAIN" $L60 $F60 default zz608_main BABL main || { echo "[run2] main BABL FAILED"; exit 1; }
(cd "$BRANCH" && R_LIBS=$L60 Rscript "$here/measure.R" zz608_main default main $G) || echo "[run2] measure main FAILED"
(cd "$BRANCH" && R_LIBS=$L60 Rscript "$here/seed.R" default zz608_branch fresh_default $G) || { echo "[run2] seed branch FAILED"; exit 1; }
bash "$here/build.sh" "$BRANCH" $L60 $F60 default zz608_branch MORR branch || { echo "[run2] branch MORR FAILED"; exit 1; }
LNK608_STMT_MIN=180 bash "$here/build.sh" "$BRANCH" $L60 $F60 default zz608_branch BABL branch || { echo "[run2] branch BABL FAILED"; exit 1; }
(cd "$BRANCH" && R_LIBS=$L60 Rscript "$here/measure.R" zz608_branch default branch $G) || echo "[run2] measure branch FAILED"
Rscript "$here/compare.R" zz608_main zz608_branch $G "$here/cmp_main_vs_branch.csv"
(cd "$BRANCH" && R_LIBS=$L60 Rscript "$here/moved.R" zz608_main zz608_branch default $G "$here/moved_main_vs_branch.csv") || echo "[run2] moved FAILED"
echo "[run2] done $(date -u +%FT%TZ)"
