#!/usr/bin/env bash
# build.sh — DUNC under default, once from a worktree of main (link-572-main)
# and once from the branch head (link-572-branch), into scratch persist
# schemas zz572_default_{main,branch} (link#572). The branch side keeps its
# working schema's copies so the row's cuts and code 2 can be read.
#
# Usage: bash build.sh "<side> ..."   (main and/or branch; sides run in turn:
# both models share working_dunc)
set -euo pipefail
sides=${1:?sides}
root=$(cd "$(dirname "$0")/../../../.." && pwd)
here=$(cd "$(dirname "$0")" && pwd)
export PGPASSWORD=postgres
for side in $sides; do
  t0=$(date -u +%s)
  ( cd "$root/link-572-$side" && LNK_LOAD=loadall LNK_SCHEMA="zz572_default_${side}" \
      LNK_RUN_LABEL="link572-${side}" LNK_GUARD_DOWNSTREAM=warn \
      LNK_KEEP_WORKING=1 Rscript data-raw/wsg_run_one.R DUNC default ) \
    > "$here/build_DUNC_default_${side}.log" 2>&1
  psql -h localhost -U postgres -d fwapg -qAtc "DROP SCHEMA IF EXISTS zz572_work_${side} CASCADE; ALTER SCHEMA working_dunc RENAME TO zz572_work_${side}"
  echo "DUNC default $side $(( $(date -u +%s) - t0 ))s"
done
