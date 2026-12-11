#!/usr/bin/env bash
# build.sh — model groups into a scratch schema for link#584, one tree, one fresh.
# Usage: build.sh <tree> <R_LIBS> <fresh_sha> <config> <schema> <seed_source> <G1,G2,...> <label>
# Groups run in the order given (downstream first); each build's working schema is
# kept until its fresh-key duplicate counts are appended to dupkeys.csv, then dropped.
set -euo pipefail
tree=$1 lib=$2 fsha=$3 config=$4 schema=$5 src=$6 groups=$7 label=$8
here=$(cd "$(dirname "$0")" && pwd)
export R_LIBS=$lib FRESH_GIT_SHA=$fsha FRESH_GIT_DIRTY=FALSE LNK_LOAD=loadall
export LNK_SCHEMA=$schema LNK_KEEP_WORKING=1 LNK_GUARD_DOWNSTREAM=warn LNK_RUN_LABEL="link584-$label"
export PGPASSWORD=postgres
cd "$tree" || exit 1
echo "[build] $label tree=$tree head=$(git rev-parse --short HEAD) fresh=$(grep ^Version "$lib/fresh/DESCRIPTION") start=$(date -u +%FT%TZ)"
# seed_source "-": the schema was seeded beforehand (two streams share it; seed once)
if [ "$src" != "-" ]; then Rscript "$here/seed.R" "$config" "$schema" "$src" "$groups"; fi
for g in ${groups//,/ }; do
  t0=$(date +%s)
  glog=$(mktemp -t lnk584XXXXXX)
  Rscript data-raw/wsg_run_one.R "$g" "$config" > "$glog" 2>&1 || true
  grep -E "^\[wsg_run_one\]|rror|TIMEOUT" "$glog" || true
  if ! grep -qF "[wsg_run_one] $g done" "$glog"; then
    echo "[build] $label $g FAILED"; grep -v -E "NOTICE|^$" "$glog" | tail -15; exit 1
  fi
  w=working_$(echo "$g" | tr A-Z a-z)
  # near-river counts only where the build made the table (bcfishpass walks no near-river pair)
  nr=$(psql -h localhost -U postgres -d fwapg -At -c "SELECT to_regclass('$w.streams_habitat_near_river') IS NOT NULL")
  if [ "$nr" = t ]; then
    nrq="(SELECT count(*) FROM (SELECT 1 FROM $w.streams_habitat_near_river GROUP BY linear_feature_id, id_segment, measure, threshold, distance_max HAVING count(*) > 1) d),
      (SELECT count(*) FROM $w.streams_habitat_near_river WHERE linear_feature_id IS NULL OR id_segment IS NULL OR measure IS NULL OR threshold IS NULL OR distance_max IS NULL)"
  else
    nrq="'no table','no table'"
  fi
  psql -h localhost -U postgres -d fwapg -At -F, -c "
    SELECT '$label','$g',
      (SELECT count(*) FROM (SELECT 1 FROM $w.streams_habitat GROUP BY linear_feature_id, id_segment, species_code HAVING count(*) > 1) d),
      (SELECT count(*) FROM $w.streams_habitat WHERE linear_feature_id IS NULL OR id_segment IS NULL OR species_code IS NULL),
      (SELECT count(*) FROM (SELECT 1 FROM $w.streams_habitat GROUP BY id_segment, watershed_group_code, species_code HAVING count(*) > 1) d),
      $nrq" \
    >> "$here/dupkeys.csv" 2>&1 || echo "$label,$g,dupkey query failed" >> "$here/dupkeys.csv"
  # counted; dropped so the disk holds only the persisted builds (the next bundle's build of g recreates it)
  psql -h localhost -U postgres -d fwapg -q -c "DROP SCHEMA IF EXISTS $w CASCADE"
  echo "[build] $label $g $(( ($(date +%s) - t0) / 60 )) min"
done
echo "[build] $label done $(date -u +%FT%TZ)"
