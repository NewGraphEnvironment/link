#!/usr/bin/env bash
# driver_proof.sh <NBNK:1|NBNK> <out file>: a whole run of two small groups into
# a scratch schema with one of them stalled by the test hook (link#745). Refuses
# beside another build here, by its process name or a statement it is running: a
# build would be measured, and could stick, with it.
set -euo pipefail
cd "$(dirname "$0")/../../.."
hook="$1"; out="$2"
# Captured, then tested: under pipefail a `| grep -q` can turn a match into none.
found=$(ps -axo command= | grep -E 'study_area_run|wsg_run_(one|bucket)|wsg_recompute_one|schema_consolidate|habitat_variants_build' | grep -v -e grep -e '^claude ' || true)
[ -z "$found" ] || { echo "REFUSE: another build is running here" >&2; exit 1; }
n=$(PGPASSWORD=postgres psql -h localhost -U postgres -d fwapg -XAtc \
  "SELECT count(*) FROM pg_stat_activity WHERE datname = 'fwapg' AND state <> 'idle' AND pid <> pg_backend_pid() AND backend_type = 'client backend'")
[ "$n" = "0" ] || { echo "REFUSE: $n other session(s) at work on the database" >&2; exit 1; }
# --pretest-note is recorded in the schema, so it has to be there.
PGPASSWORD=postgres psql -h localhost -U postgres -d fwapg -Xqc "SET client_min_messages TO warning; CREATE SCHEMA IF NOT EXISTS fresh_745"
rc=0
LNK_TEST_STALL_WSG="$hook" LNK_STALL_EVERY_S=15 \
LNK_GUARD_DOWNSTREAM_NOTE="driver test of the second try (#745), scratch schema" \
  /opt/homebrew/bin/bash data-raw/study_area_run.sh --config=default --schema=fresh_745 \
  --buckets-exact --focal=NBNK,EUCH --statement-timeout=2 --stall-sample-after=1 \
  --run-label=745-driver --pretest-note="driver test of the second try (#745), scratch schema; not a product run" \
  > "$out" 2>&1 || rc=$?
echo "exit $rc" | tee -a "$out"
