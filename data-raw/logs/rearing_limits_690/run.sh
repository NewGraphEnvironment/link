#!/usr/bin/env bash
# run.sh — #690: rebuild MORR, BULK, PINE and SETN under default_tuned_parent
# with the three rearing discharge maxima open, on the dispatcher's local fwapg.
# Adapted from data-raw/logs/tuned_parent_540/run.sh.
#
# Usage: LNK690_REPO=<clean detached build worktree> LNK690_OUT=<dir> \
#   R_LIBS=<lib with the pinned fresh> <bash 5.1+> run.sh <step> [step ...]
# Steps, in order:
#   before   copy the four groups' rows of both schemas to zz690_before, for
#            proof.R. Refuses if the copy exists or the schemas have moved on
#            from the 2026-12-25 and 2026-12-26 builds
#   init     create the minimal network's schema, so its run's --pretest-note
#            has somewhere to be recorded, and bring the other two up to date
#   minimal  default_minimal_mad, the four groups, exact list. The one run with
#            LNK_GUARD_DOWNSTREAM_NOTE: only its cuts and slopes are read, and
#            neither depends on another group
#   tuned    default_tuned, the four, exact list, into the schema that holds
#            the other 45 groups. No maximum reaches a barrier or an access
#            code, so their barrier rows still stand. --keep-working keeps each
#            group's working tables, which alone hold the discharge used
#   keep     copy those four working streams tables to zz690_kept
#   parents  streams_parent for the four, then --verify
#   parent   default_tuned_parent, the four, exact list, into the schema that
#            holds the barrier rows seeded for #540
#   verify   study_area_verify.sql on each schema's newest run
# One step at a time: two builds of a group share working_<wsg>.
# Stops at the first step that fails.
set -euo pipefail
# The driver needs bash 5.1; it runs under this script's own bash, not the first on PATH.
[ "${BASH_VERSINFO[0]}" -ge 5 ] || { echo "REFUSE: start run.sh with bash 5.1 or later" >&2; exit 1; }
: "${LNK690_REPO:?a clean build worktree}" "${LNK690_OUT:?where step logs go}" "${R_LIBS:?library with the pinned fresh}"
export R_LIBS PGPASSWORD="${PGPASSWORD:-postgres}"
# A reason left in the environment would mark every run's downstream check as overridden.
unset LNK_GUARD_DOWNSTREAM_NOTE LNK_SCHEMA LNK_RUN_UID LNK_KEEP_WORKING
FOUR=MORR,BULK,PINE,SETN
IN="'MORR','BULK','PINE','SETN'"
MIN=fresh_default_minimal_mad FULL=fresh_default_tuned PAR=fresh_default_tuned_parent
OLD_FULL=20261225_200427-72714fce OLD_PAR=20261226_011920-2e8703f0
GATE="target-group rebuild for the review map (link#690), not a provincial run: a group past its statement bound fails alone"
mkdir -p "$LNK690_OUT"
cd "$LNK690_REPO"
[ -z "$(git status --porcelain -- . ':(exclude)data-raw/logs')" ] || { echo "REFUSE: $LNK690_REPO is not clean" >&2; exit 1; }
SHA=$(git rev-parse HEAD)
P=(psql -h localhost -p 5432 -U postgres -d fwapg -XAt -v ON_ERROR_STOP=1)
q() { "${P[@]}" -c "$1"; }
drive() { "$BASH" data-raw/study_area_run.sh "$@" --focal="$FOUR" --buckets-exact --recompute-jobs=8 --pretest-note="$GATE" --run-label=690; }

copy_schema() { # <schema> <prefix> <run_uid its four groups must be at>
  local s=$1 p=$2 n t a b
  n=$(q "SELECT count(*) FROM (SELECT DISTINCT ON (watershed_group_code) run_uid FROM $s.log WHERE watershed_group_code IN ($IN) ORDER BY watershed_group_code, date_start DESC) x WHERE run_uid = '$3'")
  [ "$n" = 4 ] || { echo "REFUSE: $s's four groups are not all at $3 ($n are)" >&2; return 1; }
  for t in $(q "SELECT table_name FROM information_schema.tables WHERE table_schema = '$s' AND table_type = 'BASE TABLE' AND (table_name IN ('streams','streams_access','streams_mapping_code','streams_parent','barriers','barrier_overrides','log','log_input') OR table_name ~ '^streams_habitat_[a-z]+\$') ORDER BY 1"); do
    q "CREATE TABLE zz690_before.${p}_$t AS SELECT * FROM $s.$t WHERE watershed_group_code IN ($IN)" > /dev/null
    a=$(q "SELECT count(*) FROM $s.$t WHERE watershed_group_code IN ($IN)"); b=$(q "SELECT count(*) FROM zz690_before.${p}_$t")
    echo "$s.$t $a rows, $b copied"
    [ "$a" = "$b" ] || { echo "FAILED: $s.$t" >&2; return 1; }
  done
  q "CREATE TABLE zz690_before.${p}_log_parameters_habitat_thresholds AS SELECT * FROM $s.log_parameters_habitat_thresholds" > /dev/null
}
step_before() {
  q "CREATE SCHEMA zz690_before" > /dev/null
  copy_schema $FULL tuned $OLD_FULL
  copy_schema $PAR parent $OLD_PAR
  q "SELECT format('ANALYZE %I.%I;', schemaname, tablename) FROM pg_tables WHERE schemaname = 'zz690_before'" | "${P[@]}" -q -f -
}
step_init() {
  Rscript -e '
    suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
    conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
    for (b in c("default_minimal_mad", "default_tuned", "default_tuned_parent")) {
      cfg <- lnk_config(b)
      DBI::dbExecute(conn, paste("CREATE SCHEMA IF NOT EXISTS", cfg$pipeline$schema))
      lnk_persist_init(conn, cfg, species = cfg$species)
      message("init ", cfg$pipeline$schema)
    }'
}
step_minimal() {
  LNK_GUARD_DOWNSTREAM_NOTE="link#690: only this network's cuts and slopes are read, and neither depends on other groups; its access codes miss downstream barriers" \
    drive --config=default_minimal_mad --schema=$MIN
}
step_tuned() { drive --config=default_tuned --schema=$FULL --keep-working; }
step_keep() {
  local w l n m
  q "CREATE SCHEMA IF NOT EXISTS zz690_kept" > /dev/null
  for w in ${FOUR//,/ }; do
    l=$(printf '%s' "$w" | tr '[:upper:]' '[:lower:]')
    q "DROP TABLE IF EXISTS zz690_kept.$l; CREATE TABLE zz690_kept.$l AS SELECT * FROM working_$l.streams; CREATE INDEX ON zz690_kept.$l (id_segment); ANALYZE zz690_kept.$l" > /dev/null
    n=$(q "SELECT count(*) FROM zz690_kept.$l")
    m=$(q "SELECT count(*) FROM $FULL.streams p JOIN zz690_kept.$l k USING (id_segment, blue_line_key, downstream_route_measure) WHERE p.watershed_group_code = '$w'")
    echo "$w kept $n segments, $m of them the persisted build's"
    [ "$n" -gt 0 ] && [ "$n" = "$m" ] || { echo "FAILED: $w's working streams are not the persisted build's" >&2; return 1; }
  done
}
step_parents() {
  local s="--schema=$FULL --schema-minimal=$MIN --wsgs=$FOUR"
  # shellcheck disable=SC2086
  Rscript data-raw/streams_parent_build.R $s --out="$LNK690_OUT/streams_parent"
  # shellcheck disable=SC2086
  Rscript data-raw/streams_parent_build.R $s --out="$LNK690_OUT/streams_parent_verify" --verify
}
step_parent() { drive --config=default_tuned_parent --schema=$PAR; }
step_verify() {
  local s u f
  mkdir -p "$LNK690_OUT/verify"
  for s in $MIN $FULL $PAR; do
    u=$(q "SELECT run_uid FROM $s.log ORDER BY date_start DESC LIMIT 1")
    f="$LNK690_OUT/verify/$s.txt"
    "${P[@]}" -v schema="$s" -v run_uid="$u" -v expected_n=4 -f data-raw/study_area_verify.sql > "$f" 2>&1 || { tail -5 "$f"; return 1; }
    grep PASS "$f"
  done
  # The minimal run's check is overridden by design; the other two must pass theirs.
  for s in $FULL $PAR; do
    u=$(q "SELECT run_uid FROM $s.log ORDER BY date_start DESC LIMIT 1")
    [ "$(q "SELECT count(*) FROM $s.log_recompute WHERE run_uid = '$u' AND date_end IS NOT NULL AND coalesce(notes, '') NOT LIKE '%guard(override)%'")" = 4 ] ||
      { echo "FAILED: a downstream check in $s was overridden" >&2; return 1; }
  done
}

for s in "$@"; do
  case "$s" in before|init|minimal|tuned|keep|parents|parent|verify) ;; *) echo "unknown step: $s" >&2; exit 2 ;; esac
  # streams_parent_build.R refuses a folder that holds a record, which would stop
  # a second chain only after its two long builds.
  if [ "$s" = parents ]; then
    for d in streams_parent streams_parent_verify; do
      [ ! -e "$LNK690_OUT/$d" ] || { echo "REFUSE: $LNK690_OUT/$d is an earlier run's record; give LNK690_OUT a new folder" >&2; exit 1; }
    done
  fi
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
  echo "[690] STOPPED; a statement already sent may still run in the database: check pg_stat_activity before starting again"
  exit 130
}
trap halt INT TERM
for s in "$@"; do
  t0=$(date +%s); a=$(date -u +%FT%TZ); rc=0
  echo "[690] $a $s starts at $SHA"
  # In a child shell with errexit on: a function called on the left of || runs with it off.
  ( set -e; "step_$s" ) > "$LNK690_OUT/$s.log" 2>&1 & CHILD=$!
  wait "$CHILD" || rc=$?
  CHILD=""
  printf '%s\t%s\t%s\t%s\t%s\n' "$s" "$a" "$(date -u +%FT%TZ)" "$(( ($(date +%s) - t0 + 30) / 60 ))" "$rc" >> "$LNK690_OUT/steps.tsv"
  echo "[690] $(date -u +%FT%TZ) $s exit=$rc"
  [ "$rc" -eq 0 ] || { tail -25 "$LNK690_OUT/$s.log"; echo "[690] FAILED at $s"; exit 1; }
done
echo "[690] DONE: $*"
