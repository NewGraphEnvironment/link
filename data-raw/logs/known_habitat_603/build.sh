#!/usr/bin/env bash
# build.sh — model groups into a scratch schema for link#608, one tree, one fresh,
# one group at a time (adapted from ../known_habitat_573/build.sh, link#584).
# Usage: build.sh <tree> <R_LIBS> <fresh_sha> <config> <schema> <G1,G2,...> <label>
# Refuses a group whose working_<wsg> already exists (another session's build, or a
# build of this one that did not finish: read its comment, lnk_working_schemas()).
# The working schema is dropped by wsg_run_one.R after the run (LNK_KEEP_WORKING unset).
# Every statement is bounded at LNK608_STMT_MIN minutes (30 unset): a walk past that is a stall (#584),
# which this script reports as a failure for the caller to re-run alone.
set -euo pipefail
tree=$1 lib=$2 fsha=$3 config=$4 schema=$5 groups=$6 label=$7
export R_LIBS=$lib FRESH_GIT_SHA=$fsha FRESH_GIT_DIRTY=FALSE LNK_LOAD=loadall
export LNK_SCHEMA=$schema LNK_GUARD_DOWNSTREAM=warn LNK_RUN_LABEL="link608-$label"
b=${LNK608_STMT_MIN:-30}
export PGOPTIONS="-c statement_timeout=${b}min" LNK_STATEMENT_TIMEOUT_MIN=$b
export PGPASSWORD=postgres
cd "$tree" || exit 1
if [ -n "$(git status --porcelain)" ]; then echo "[build] $tree is not clean"; exit 1; fi
echo "[build] $label tree=$tree head=$(git rev-parse --short HEAD) fresh=$(grep ^Version "$lib/fresh/DESCRIPTION") start=$(date -u +%FT%TZ)"
for g in ${groups//,/ }; do
  w=working_$(echo "$g" | tr A-Z a-z)
  held=$(psql -h localhost -U postgres -d fwapg -At -c "SELECT coalesce(obj_description(oid, 'pg_namespace'), '(no comment)') FROM pg_namespace WHERE nspname = '$w'")
  if [ -n "$held" ]; then echo "[build] $label $g: $w exists ($held); not touching it"; exit 1; fi
  t0=$(date +%s)
  glog=$(mktemp -t lnk608XXXXXX)
  Rscript data-raw/wsg_run_one.R "$g" "$config" > "$glog" 2>&1 || true
  grep -E "^\[wsg_run_one\]|rror|TIMEOUT|arn" "$glog" | grep -v NOTICE || true
  if ! grep -qF "[wsg_run_one] $g done" "$glog"; then
    echo "[build] $label $g FAILED"; grep -v -E "NOTICE|^$" "$glog" | tail -15; exit 1
  fi
  echo "[build] $label $g $(( ($(date +%s) - t0) / 60 )) min"
done
echo "[build] $label done $(date -u +%FT%TZ)"
