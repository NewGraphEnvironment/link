#!/usr/bin/env bash
# run.sh — link#529's proof builds: ATNA, ADMS and BULK under `default`, once
# at origin/main and once at the branch, on the local docker fwapg, scratch
# schemas only (zz529_main, zz529_branch).
#
# Usage: bash run.sh <main|branch> <link worktree> <R library holding fresh alone> <fresh sha>
#
# Each group from <worktree> (a detached worktree, so this checkout can be
# edited meanwhile) by wsg_run_one.R under load_all with R_LIBS=<library>
# (fresh from it, everything else from the shared library), the downstream
# guard off with a note (the same in both steps; both lack the same downstream
# groups), the drivers' 30 min statement bound, then wsg_recompute_one.R per
# group, so study_area_verify.sql finds the run and its recompute. The two
# steps run one after the other, never at once: both use working_<wsg>.
# On the branch step, right after each group's build and before the next
# overwrites it, the persisted pscis is compared with the working pscis.
# Logs to <dir>/<step>_<WSG>.log, <dir>/<step>_recompute_<WSG>.log, a row per
# job in <dir>/status_<step>.tsv, and <dir>/pscis_vs_working.tsv.
set -uo pipefail
STEP="$1"; WT="$2"; LIB="$3"; FSHA="$4"
DIR="$(cd "$(dirname "$0")" && pwd)"
WSGS="${WSGS:-ATNA ADMS BULK}"
SCHEMA="zz529_${STEP}"
STATUS="$DIR/status_${STEP}.tsv"
export PGPASSWORD=postgres
psqlq() { psql -w -h localhost -U postgres -d fwapg -v ON_ERROR_STOP=1 -Atc "$1"; }
stamp() { date -u +%FT%TZ; }
loadavg() { sysctl -n vm.loadavg | awk '{print $2}'; }
case "$STEP" in main|branch) ;; *) echo "step must be main or branch" >&2; exit 2 ;; esac

got=$(R_LIBS="$LIB" Rscript -e 'cat(as.character(packageVersion("fresh")))')
[ "$got" = "0.56.0" ] || { echo "[run] fresh under R_LIBS is $got, want 0.56.0" >&2; exit 2; }
dirty=$(git -C "$WT" status --porcelain --untracked-files=no | wc -l | tr -d ' ')
[ "$dirty" = "0" ] || { echo "[run] $WT has uncommitted changes" >&2; exit 2; }
echo "[run] $(stamp) $STEP: link $(git -C "$WT" rev-parse HEAD), fresh $got ($FSHA), schema $SCHEMA"
printf 'step\tjob\twsg\tstart_utc\tend_utc\texit\tload_start\tload_end\n' > "$STATUS"

job() {  # job <model|recompute> <wsg>
  local kind="$1" wsg="$2" script log s rc l0
  if [ "$kind" = model ]; then script=wsg_run_one.R; log="$DIR/${STEP}_${wsg}.log"
  else script=wsg_recompute_one.R; log="$DIR/${STEP}_recompute_${wsg}.log"; fi
  s=$(stamp); l0=$(loadavg)
  ( cd "$WT" || exit 1
    R_LIBS="$LIB" FRESH_GIT_SHA="$FSHA" LNK_LOAD=loadall \
      PGOPTIONS='-c statement_timeout=30min' LNK_STATEMENT_TIMEOUT_MIN=30 \
      LNK_GUARD_DOWNSTREAM=ignore \
      LNK_GUARD_DOWNSTREAM_NOTE="link#529 scratch proof: main and branch builds of the same groups" \
      LNK_RUN_UID="529_${STEP}" LNK_RUN_LABEL="529_${STEP}_${kind}_${wsg}" \
      LNK_SCHEMA="$SCHEMA" \
      Rscript "data-raw/$script" "$wsg" default ) > "$log" 2>&1
  rc=$?
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$STEP" "$kind" "$wsg" "$s" "$(stamp)" "$rc" "$l0" "$(loadavg)" >> "$STATUS"
  echo "[run] $(stamp) $STEP $kind $wsg exit=$rc"
  return "$rc"
}

pscis_cols="stream_crossing_id, watershed_group_code, linear_feature_id, blue_line_key,
  downstream_route_measure, distance_to_stream, modelled_crossing_id, name_score,
  width_order_score, match_source"
[ "$STEP" = branch ] && printf 'wsg\tn_persisted\tn_working\tpersisted_only\tworking_only\n' > "$DIR/pscis_vs_working.tsv"

fail=0
for wsg in $WSGS; do
  job model "$wsg" || { fail=1; continue; }
  if [ "$STEP" = branch ]; then
    w="working_$(echo "$wsg" | tr 'A-Z' 'a-z')"
    row=$(psqlq "SELECT
        (SELECT count(*) FROM ${SCHEMA}.pscis WHERE watershed_group_code = '$wsg'),
        (SELECT count(*) FROM ${w}.pscis),
        (SELECT count(*) FROM (SELECT $pscis_cols FROM ${SCHEMA}.pscis WHERE watershed_group_code = '$wsg'
                               EXCEPT SELECT $pscis_cols FROM ${w}.pscis) d),
        (SELECT count(*) FROM (SELECT $pscis_cols FROM ${w}.pscis
                               EXCEPT SELECT $pscis_cols FROM ${SCHEMA}.pscis WHERE watershed_group_code = '$wsg') d)" | tr '|' '\t')
    printf '%s\t%s\n' "$wsg" "$row" >> "$DIR/pscis_vs_working.tsv"
    echo "[run] $(stamp) $wsg persisted vs working pscis: $row"
  fi
done
for wsg in $WSGS; do job recompute "$wsg" || fail=1; done
echo "[run] $(stamp) RUN529_${STEP}_DONE fail=$fail"
exit "$fail"
