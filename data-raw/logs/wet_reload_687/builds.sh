#!/usr/bin/env bash
# builds.sh <old|new>: default_mad on five groups, before and after the flow
# reload (link#687), one at a time, into zz502_mad_flow_<side>. Both sides run
# from one commit with no reload of the source data in between, so only the
# flow differs. Run from the repo root with bash >= 5.1; nothing else may use
# the database.
set -uo pipefail
cd "$(dirname "$0")/../../.." || exit 1
side=${1:?old or new}; case "$side" in old|new) ;; *) echo "old or new" >&2; exit 2 ;; esac
D=data-raw/logs/wet_reload_687
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "tracked files changed" >&2; exit 1; }
if [ "$side" = new ]; then
  [ "$(cat "$D/commit_old.txt")" = "$(git rev-parse HEAD)" ] || { echo "not the commit the old side was built at" >&2; exit 1; }
else git rev-parse HEAD > "$D/commit_old.txt"; fi
export R_LIBS="$HOME/Projects/repo/.rlib-502" PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=postgres PGDATABASE=fwapg
export PGOPTIONS='-c statement_timeout=30min' LNK_STATEMENT_TIMEOUT_MIN=30
export LNK_LOAD=loadall LNK_GUARD_DOWNSTREAM=warn LNK_HABITAT_GATE=0
export LNK_SCHEMA="zz502_mad_flow_$side" LNK_RUN_LABEL="mad-flow-$side-687"
fail=0
for w in LNIC ELKR PARS MORR BULK; do
  for try in 1 2; do
    t=$SECONDS
    Rscript data-raw/wsg_run_one.R "$w" default_mad "$try" > "$D/build_${side}_${w}_$try.log" 2>&1; rc=$?
    echo "$(date -u +%FT%TZ) $side $w try $try rc=$rc $((SECONDS - t)) s"
    [ "$rc" = 75 ] || break      # 75: a statement the bound cancelled (link#745)
  done
  [ "$rc" = 0 ] || fail=1
done
exit $fail
