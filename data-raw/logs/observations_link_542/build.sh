#!/usr/bin/env bash
# build.sh — the empty-table proof builds for link#552 (batches 37 and 40).
#
# Builds each group under each config twice, once from a worktree of main
# (link-552-main, frozen at the branch point) and once from a worktree of the
# branch head (link-552-proof), into scratch persist schemas
# zz552_<config>_<side>, by data-raw/wsg_run_one.R. Under default the branch
# side keeps its working crossings (zz552_marks.crossings_<wsg>) so equal.R
# can read which crossings the three barrier rules marked.
#
# Usage: bash build.sh "<WSG> ..." "<config> ..." "<side> ..."
set -euo pipefail
wsgs=${1:?groups}; configs=${2:?configs}; sides=${3:?sides}
root=$(cd "$(dirname "$0")/../../../.." && pwd)
export PGPASSWORD=postgres
psql_l() { psql -h localhost -U postgres -d fwapg -v ON_ERROR_STOP=1 -qAtc "$1"; }
psql_l "CREATE SCHEMA IF NOT EXISTS zz552_marks"
for w in $wsgs; do
  for c in $configs; do
    short=$c; [ "$c" = bcfishpass ] && short=bcfp
    for side in $sides; do
      wt="$root/link-552-$side"; [ "$side" = branch ] && wt="$root/link-552-proof"
      keep=0; [ "$side" = branch ] && [ "$c" = default ] && keep=1
      t0=$(date -u +%s)
      ( cd "$wt" && LNK_LOAD=loadall LNK_SCHEMA="zz552_${short}_${side}" \
          LNK_RUN_LABEL="link552-proof-${side}" LNK_GUARD_DOWNSTREAM=warn \
          LNK_KEEP_WORKING=$keep Rscript data-raw/wsg_run_one.R "$w" "$c" ) \
        > "$root/link-552/data-raw/logs/observations_link_542/build_${w}_${short}_${side}.log" 2>&1
      lw=$(echo "$w" | tr 'A-Z' 'a-z')
      if [ "$keep" = 1 ]; then
        psql_l "DROP TABLE IF EXISTS zz552_marks.crossings_${lw};
                CREATE TABLE zz552_marks.crossings_${lw} AS SELECT * FROM working_${lw}.crossings;
                DROP SCHEMA working_${lw} CASCADE"
      fi
      echo "$w $c $side $(( $(date -u +%s) - t0 ))s"
    done
  done
done
