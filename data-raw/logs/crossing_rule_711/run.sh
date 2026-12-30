#!/usr/bin/env bash
# run.sh — #711: build the Bulkley and Morice (BULK, MORR) under default and
# default_tuned, each with the province's crossing barriers and with the 0.5 m
# outlet-drop rule, on the dispatcher's local fwapg. Adapted from
# data-raw/logs/elk_review_700/run.sh.
#
# Usage: LNK711_REPO=<clean detached build worktree> LNK711_OUT=<dir> \
#   R_LIBS=<lib with the pinned fresh> <bash 5.1+> run.sh <step> [step ...]
# Steps, in order:
#   init               check that the two working tables these runs replace have
#                      their copies, then create the four scratch schemas, so
#                      each run's --pretest-note has somewhere to be recorded
#   default            default, closure of BULK and MORR: 13 groups
#   seed_tuned         the barrier rows of the 7 groups BULK and MORR read, from
#                      the default build
#   default_tuned      BULK and MORR, exact list
#   default_xing       closure, as default
#   seed_tuned_xing    the same 7, from the default_xing build: its rules are
#                      default_tuned_xing's
#   default_tuned_xing BULK and MORR, exact list
#   verify             study_area_verify.sql on each run; no downstream check
#                      overridden but for the groups the line rule added; one
#                      version across the four of each input that a loader
#                      recorded: observations, dams, modelled crossings, PSCIS
# One step at a time: two builds of a group share working_<wsg>.
# Stops at the first step that fails. Load no input table between the first run
# and the last.
set -euo pipefail
# The driver needs bash 5.1; it runs under this script's own bash, not the first on PATH.
[ "${BASH_VERSINFO[0]}" -ge 5 ] || { echo "REFUSE: start run.sh with bash 5.1 or later" >&2; exit 1; }
: "${LNK711_REPO:?a clean build worktree}" "${LNK711_OUT:?where step logs go}" "${R_LIBS:?library with the pinned fresh}"
export R_LIBS PGPASSWORD="${PGPASSWORD:-postgres}"
# A reason left in the environment would mark every run's downstream check as overridden.
unset LNK_GUARD_DOWNSTREAM_NOTE LNK_SCHEMA LNK_RUN_UID LNK_KEEP_WORKING LNK_HABITAT_GATE
READ=KISP,KLUM,LKEL,LSKE,MSKE,USKE,ZYMO
CLOSURE=BULK,MORR,$READ,LNAR,NASR,UNAR,WORC
GATE="scenario build of two groups and what they read (link#711), not a provincial run: a group past its statement bound fails alone"
mkdir -p "$LNK711_OUT"
cd "$LNK711_REPO"
[ -z "$(git status --porcelain -- . ':(exclude)data-raw/logs')" ] || { echo "REFUSE: $LNK711_REPO is not clean" >&2; exit 1; }
SHA=$(git rev-parse HEAD)
P=(psql -h localhost -p 5432 -U postgres -d fwapg -XAt -v ON_ERROR_STOP=1)
q() { "${P[@]}" -c "$1"; }
# LNK711_PREFLIGHT_NOTE: only where the vintage check refuses on a newer source.
# The four builds must read one load, so never reload.
drive() {
  local note=()
  [ -z "${LNK711_PREFLIGHT_NOTE:-}" ] || note=(--preflight-note="$LNK711_PREFLIGHT_NOTE")
  "$BASH" data-raw/study_area_run.sh "$@" ${note[@]+"${note[@]}"} --recompute-jobs=8 --statement-timeout=90 --pretest-note="$GATE" --run-label=711
}
# The groups a schema's newest run finished, sorted: a step names what it expects.
expect() { # <schema> <groups, comma separated>
  local want got
  want=$(printf '%s' "$2" | tr ',' '\n' | LC_ALL=C sort | paste -sd, -)
  got=$(q "SELECT string_agg(watershed_group_code, ',' ORDER BY watershed_group_code COLLATE \"C\") FROM $1.log WHERE date_end IS NOT NULL AND run_uid = (SELECT run_uid FROM $1.log ORDER BY date_start DESC LIMIT 1)")
  [ "$got" = "$want" ] || { echo "FAILED: $1's newest run finished $got, not $want" >&2; return 1; }
  echo "$1: $got"
}
step_init() {
  local w n
  for w in bulk:42534 morr:28868; do
    n=$(q "SELECT count(*) FROM zz700_kept.${w%:*}")
    [ "$n" = "${w#*:}" ] || { echo "REFUSE: zz700_kept.${w%:*} holds $n segments, not ${w#*:}: working_${w%:*} is the only copy" >&2; return 1; }
    echo "zz700_kept.${w%:*}: $n segments"
  done
  Rscript -e '
    suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
    conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
    for (b in c("default", "default_xing", "default_tuned", "default_tuned_xing")) {
      cfg <- lnk_config(b)
      # never the bundle own schema: default names fresh, which holds other builds
      cfg$pipeline$schema <- paste0("zz711_", b)
      stopifnot(grepl("^zz711_default(_tuned)?(_xing)?$", cfg$pipeline$schema))
      DBI::dbExecute(conn, paste("CREATE SCHEMA IF NOT EXISTS", cfg$pipeline$schema))
      lnk_persist_init(conn, cfg, species = cfg$species)
      message("init ", cfg$pipeline$schema)
    }'
}
seed() { # <from bundle> <to bundle>
  # Statistics that hold the groups just built: the export's plan reads them.
  q "SELECT format('ANALYZE %I.%I;', schemaname, tablename) FROM pg_tables WHERE schemaname = 'zz711_$1'" | "${P[@]}" -q -f -
  PGOPTIONS='-c statement_timeout=10min' Rscript data-raw/barriers_seed.R \
    --from="$1:zz711_$1" --to="$2:zz711_$2" --groups="$READ" --targets=BULK,MORR --root="$LNK711_OUT.seed_$1"
  local n
  n=$(q "SELECT string_agg(DISTINCT watershed_group_code::text, ',') FROM zz711_$2.barriers WHERE watershed_group_code = ANY (string_to_array('$READ', ','))")
  [ "$n" = "$READ" ] || { echo "FAILED: zz711_$2 holds barriers of $n, not $READ" >&2; return 1; }
}
step_default() { drive --config=default --schema=zz711_default --focal=BULK,MORR; expect zz711_default "$CLOSURE"; }
step_seed_tuned() { seed default default_tuned; }
step_default_tuned() { drive --config=default_tuned --schema=zz711_default_tuned --focal=BULK,MORR --buckets-exact; expect zz711_default_tuned BULK,MORR; }
step_default_xing() { drive --config=default_xing --schema=zz711_default_xing --focal=BULK,MORR; expect zz711_default_xing "$CLOSURE"; }
step_seed_tuned_xing() { seed default_xing default_tuned_xing; }
step_default_tuned_xing() { drive --config=default_tuned_xing --schema=zz711_default_tuned_xing --focal=BULK,MORR --buckets-exact; expect zz711_default_tuned_xing BULK,MORR; }
step_verify() {
  local s n u f o i=""
  mkdir -p "$LNK711_OUT/verify"
  for s in default:13 default_xing:13 default_tuned:2 default_tuned_xing:2; do
    n=${s#*:}; s=zz711_${s%:*}
    u=$(q "SELECT run_uid FROM $s.log ORDER BY date_start DESC LIMIT 1")
    f="$LNK711_OUT/verify/$s.txt"
    "${P[@]}" -v schema="$s" -v run_uid="$u" -v expected_n="$n" -f data-raw/study_area_verify.sql > "$f" 2>&1 || { tail -5 "$f"; return 1; }
    grep PASS "$f"
    # A group the line rule added may read groups outside the run, and says so.
    o=$(q "SELECT string_agg(watershed_group_code, ',' ORDER BY watershed_group_code) FROM $s.log_recompute WHERE run_uid = '$u' AND date_end IS NOT NULL AND coalesce(notes, '') LIKE '%guard(override)%'")
    echo "$s: downstream check overridden for: ${o:-none}"
    case ",$o," in *,BULK,*|*,MORR,*|*,KISP,*|*,KLUM,*|*,LSKE,*) echo "FAILED: a downstream check in $s was overridden" >&2; return 1 ;; esac
    [ "$(q "SELECT count(DISTINCT watershed_group_code) FROM $s.log_recompute WHERE run_uid = '$u' AND date_end IS NOT NULL AND watershed_group_code IN ('BULK','MORR')")" = 2 ] || { echo "FAILED: $s was not recomputed" >&2; return 1; }
    i="$i${i:+ UNION ALL }SELECT i.table_name, i.artifact_version_id, i.artifact_content_md5 FROM $s.log_input i JOIN $s.log l USING (run_id) WHERE l.run_uid = '$u' AND i.artifact_recorded_by = 'loader'"
  done
  q "SELECT table_name, string_agg(DISTINCT coalesce(artifact_version_id, artifact_content_md5, 'none'), ' ') , count(*) FROM ($i) x GROUP BY 1 ORDER BY 1" | tee "$LNK711_OUT/verify/inputs.txt"
  [ "$(q "SELECT count(*) || ' ' || count(DISTINCT table_name) FROM (SELECT DISTINCT table_name, artifact_version_id, artifact_content_md5 FROM ($i) x) y")" = "4 4" ] ||
    { echo "FAILED: the four runs did not read one load of each of the four inputs" >&2; return 1; }
}

for s in "$@"; do
  case "$s" in init|default|seed_tuned|default_tuned|default_xing|seed_tuned_xing|default_tuned_xing|verify) ;; *) echo "unknown step: $s" >&2; exit 2 ;; esac
done
# Stopping run.sh stops the build: the step runs in the background, where Ctrl-C
# does not reach it, so its whole tree is held, ended and released. Held first,
# or a loop whose current group is killed would start the next one.
tree() { local c; echo "$1"; for c in $(pgrep -P "$1"); do tree "$c"; done; }
CHILD=""
halt() {
  trap - INT TERM
  if [ -n "$CHILD" ] && kill -0 "$CHILD" 2>/dev/null; then
    local pids; pids=$(tree "$CHILD")
    # shellcheck disable=SC2086
    { kill -STOP $pids; pids=$(tree "$CHILD"); kill -TERM $pids; kill -CONT $pids; } 2>/dev/null || true
    wait "$CHILD" 2>/dev/null || true
  fi
  echo "[711] STOPPED; a statement already sent may still run in the database: check pg_stat_activity before starting again"
  exit 130
}
trap halt INT TERM
for s in "$@"; do
  t0=$(date +%s); a=$(date -u +%FT%TZ); rc=0
  echo "[711] $a $s starts at $SHA"
  # In a child shell with errexit on: a function called on the left of || runs with it off.
  ( set -e; "step_$s" ) > "$LNK711_OUT/$s.log" 2>&1 & CHILD=$!
  wait "$CHILD" || rc=$?
  CHILD=""
  printf '%s\t%s\t%s\t%s\t%s\n' "$s" "$a" "$(date -u +%FT%TZ)" "$(( ($(date +%s) - t0 + 30) / 60 ))" "$rc" >> "$LNK711_OUT/steps.tsv"
  echo "[711] $(date -u +%FT%TZ) $s exit=$rc"
  [ "$rc" -eq 0 ] || { tail -25 "$LNK711_OUT/$s.log"; echo "[711] FAILED at $s"; exit 1; }
done
echo "[711] DONE: $*"
