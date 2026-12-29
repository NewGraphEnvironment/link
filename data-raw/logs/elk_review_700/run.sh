#!/usr/bin/env bash
# run.sh — #700: build the habitat review map's five groups under
# default_tuned_review, and for the Elk River group (ELKR) the chain below it,
# on the dispatcher's local fwapg. Adapted from
# data-raw/logs/rearing_limits_690/run.sh and data-raw/logs/tuned_parent_540/run.sh.
#
# Usage: LNK700_REPO=<clean detached build worktree> LNK700_OUT=<dir> \
#   R_LIBS=<lib with the pinned fresh> <bash 5.1+> run.sh <step> [step ...]
# Steps, in order:
#   init     create or bring up to date the four persist schemas, so each run's
#            --pretest-note has somewhere to be recorded
#   tuned    default_tuned: ELKR, the 11 groups its walk reads, and the 3 those
#            read, which the driver adds
#   cuts     cuts.R: ELKR's segments and access against the published `default`
#            parts. The two sides of the map must be cut alike, so a difference
#            stops here, before the other builds
#   minimal  default_minimal_mad, ELKR, exact list. The one run with
#            LNK_GUARD_DOWNSTREAM_NOTE: only its cuts and slopes are read, and
#            neither depends on another group
#   parents  streams_parent for ELKR, then --verify. The other four groups' rows
#            must come out as they went in
#   seed     the barrier rows of the groups the next two runs read and do not
#            build: ELKR's 11 from the tuned build into both schemas, and the 27
#            the other four read copied from fresh_default_tuned_parent, whose
#            published builds were made on them
#   parent   default_tuned_parent, ELKR, exact list: the control
#   review   default_tuned_review, the five, exact list. --keep-working keeps
#            each group's working tables, which alone hold the discharge used
#   keep     copy those five working streams tables to zz700_kept
#   verify   study_area_verify.sql on each run
# One step at a time: two builds of a group share working_<wsg>.
# Stops at the first step that fails.
set -euo pipefail
# The driver needs bash 5.1; it runs under this script's own bash, not the first on PATH.
[ "${BASH_VERSINFO[0]}" -ge 5 ] || { echo "REFUSE: start run.sh with bash 5.1 or later" >&2; exit 1; }
: "${LNK700_REPO:?a clean build worktree}" "${LNK700_OUT:?where step logs go}" "${R_LIBS:?library with the pinned fresh}"
export R_LIBS PGPASSWORD="${PGPASSWORD:-postgres}"
# A reason left in the environment would mark every run's downstream check as overridden.
unset LNK_GUARD_DOWNSTREAM_NOTE LNK_SCHEMA LNK_RUN_UID LNK_KEEP_WORKING LNK_HABITAT_GATE
FOUR=MORR,BULK,PINE,SETN
IN="'MORR','BULK','PINE','SETN'"
READ=BULL,CANO,CLRH,COLR,KHOR,KOTL,KOTR,LARL,REVL,SMAR,UARL
# What the four read, as #540 seeded it.
SEEDED=BBAR,CHWK,COTR,DOGC,FINA,FRCN,HARR,KISP,KLUM,LBTN,LFRA,LKEL,LPCE,LSKE,MFRA,MORK,MSKE,MURR,NARC,PARA,PCEA,TABR,TWAC,UFRA,UPCE,USKE,ZYMO
MIN=fresh_default_minimal_mad FULL=fresh_default_tuned PAR=fresh_default_tuned_parent REV=fresh_default_tuned_review
GATE="target-group build for the review map (link#700), not a provincial run: a group past its statement bound fails alone"
mkdir -p "$LNK700_OUT"
cd "$LNK700_REPO"
[ -z "$(git status --porcelain -- . ':(exclude)data-raw/logs')" ] || { echo "REFUSE: $LNK700_REPO is not clean" >&2; exit 1; }
SHA=$(git rev-parse HEAD)
P=(psql -h localhost -p 5432 -U postgres -d fwapg -XAt -v ON_ERROR_STOP=1)
q() { "${P[@]}" -c "$1"; }
# LNK700_PREFLIGHT_NOTE: only where the vintage check refuses on age or a newer
# source; the builds must read what the published `default` read, so never reload.
drive() {
  local note=()
  [ -z "${LNK700_PREFLIGHT_NOTE:-}" ] || note=(--preflight-note="$LNK700_PREFLIGHT_NOTE")
  "$BASH" data-raw/study_area_run.sh "$@" ${note[@]+"${note[@]}"} --recompute-jobs=8 --pretest-note="$GATE" --run-label=700
}
quoted() { printf "'%s'" "$(printf '%s' "$1" | sed "s/,/','/g")"; }

# The groups a schema's newest run finished, sorted: a step names what it expects.
ran() { q "SELECT string_agg(watershed_group_code, ',' ORDER BY watershed_group_code) FROM $1.log WHERE date_end IS NOT NULL AND run_uid = (SELECT run_uid FROM $1.log ORDER BY date_start DESC LIMIT 1)"; }
expect() { # <schema> <groups, comma separated>
  local want got
  want=$(printf '%s' "$2" | tr ',' '\n' | LC_ALL=C sort | paste -sd, -); got=$(ran "$1")
  [ "$got" = "$want" ] || { echo "FAILED: $1's newest run finished $got, not $want" >&2; return 1; }
  echo "$1: $got"
}
step_init() {
  Rscript -e '
    suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
    conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L, user = "postgres", password = "postgres")
    for (b in c("default_minimal_mad", "default_tuned", "default_tuned_parent", "default_tuned_review")) {
      cfg <- lnk_config(b)
      DBI::dbExecute(conn, paste("CREATE SCHEMA IF NOT EXISTS", cfg$pipeline$schema))
      lnk_persist_init(conn, cfg, species = cfg$species)
      message("init ", cfg$pipeline$schema)
    }'
}
step_tuned() {
  drive --config=default_tuned --schema=$FULL --focal="ELKR,$READ"
  expect $FULL "ELKR,$READ,DUNC,KETL,SLOC"
}
step_cuts() { Rscript data-raw/logs/elk_review_700/cuts.R --out="$LNK700_OUT"; }
step_minimal() {
  LNK_GUARD_DOWNSTREAM_NOTE="link#700: only this network's cuts and slopes are read, and neither depends on other groups; its access codes miss downstream barriers" \
    drive --config=default_minimal_mad --schema=$MIN --focal=ELKR --buckets-exact
  expect $MIN ELKR
}
four_parents() { q "SELECT count(*) || ' ' || md5(string_agg(md5(p::text), '' ORDER BY watershed_group_code, id_segment)) FROM $FULL.streams_parent p WHERE watershed_group_code IN ($IN)"; }
step_parents() {
  local s="--schema=$FULL --schema-minimal=$MIN --wsgs=ELKR" a b
  a=$(four_parents)
  # shellcheck disable=SC2086
  Rscript data-raw/streams_parent_build.R $s --out="$LNK700_OUT/streams_parent"
  # shellcheck disable=SC2086
  Rscript data-raw/streams_parent_build.R $s --out="$LNK700_OUT/streams_parent_verify" --verify
  b=$(four_parents)
  echo "the four groups' parent rows: $a before, $b after"
  [ "$a" = "$b" ] && [ "${a%% *}" -gt 0 ] || { echo "FAILED: another group's parent rows moved" >&2; return 1; }
}
copy_rows() { # <table>: SEEDED's rows of it, from the parent bundle's schema to the review's
  local c n g l
  c=$(q "SELECT string_agg(format('%I', column_name), ', ' ORDER BY ordinal_position) FROM information_schema.columns WHERE table_schema = '$PAR' AND table_name = '$1'")
  g=$(quoted "$SEEDED")
  q "BEGIN; DELETE FROM $REV.$1 WHERE watershed_group_code IN ($g); INSERT INTO $REV.$1 ($c) SELECT $c FROM $PAR.$1 WHERE watershed_group_code IN ($g); COMMIT; ANALYZE $REV.$1" > /dev/null
  n=$(q "SELECT count(*) || ' ' || count(DISTINCT watershed_group_code) FROM $REV.$1 WHERE watershed_group_code IN ($g)")
  l=$(q "SELECT count(*) FROM ((SELECT $c FROM $PAR.$1 WHERE watershed_group_code IN ($g) EXCEPT ALL SELECT $c FROM $REV.$1 WHERE watershed_group_code IN ($g)) UNION ALL (SELECT $c FROM $REV.$1 WHERE watershed_group_code IN ($g) EXCEPT ALL SELECT $c FROM $PAR.$1 WHERE watershed_group_code IN ($g))) x")
  echo "$1: ${n% *} rows in ${n#* } groups copied, $l differ"
  [ "$l" = 0 ] && [ "${n#* }" = "$2" ] || { echo "FAILED: $1 was not copied whole for $2 groups" >&2; return 1; }
}
step_seed() {
  local b
  # Statistics that hold the groups just built: the export's plan reads them.
  q "SELECT format('ANALYZE %I.%I;', schemaname, tablename) FROM pg_tables WHERE schemaname = '$FULL'" | "${P[@]}" -q -f -
  for b in default_tuned_parent default_tuned_review; do
    PGOPTIONS='-c statement_timeout=10min' Rscript data-raw/barriers_seed.R \
      --from=default_tuned:$FULL --to=$b:fresh_$b --groups="$READ" --targets=ELKR --root="$LNK700_OUT.seed_root"
  done
  # LBTN and LPCE hold no override. Without the load's own record a later load
  # would refuse these groups.
  copy_rows barriers 27
  copy_rows barrier_overrides 25
  copy_rows log_downstream_load 27
}
step_parent() { drive --config=default_tuned_parent --schema=$PAR --focal=ELKR --buckets-exact; expect $PAR ELKR; }
step_review() { drive --config=default_tuned_review --schema=$REV --focal="$FOUR,ELKR" --buckets-exact --keep-working; expect $REV "$FOUR,ELKR"; }
step_keep() {
  local w l n m
  q "CREATE SCHEMA IF NOT EXISTS zz700_kept" > /dev/null
  for w in ${FOUR//,/ } ELKR; do
    l=$(printf '%s' "$w" | tr '[:upper:]' '[:lower:]')
    q "DROP TABLE IF EXISTS zz700_kept.$l; CREATE TABLE zz700_kept.$l AS SELECT * FROM working_$l.streams; CREATE INDEX ON zz700_kept.$l (id_segment); ANALYZE zz700_kept.$l" > /dev/null
    n=$(q "SELECT count(*) FROM zz700_kept.$l")
    m=$(q "SELECT count(*) FROM $REV.streams p JOIN zz700_kept.$l k USING (id_segment, blue_line_key, downstream_route_measure) WHERE p.watershed_group_code = '$w'")
    echo "$w kept $n segments, $m of them the persisted build's"
    [ "$n" -gt 0 ] && [ "$n" = "$m" ] || { echo "FAILED: $w's working streams are not the persisted build's" >&2; return 1; }
  done
}
step_verify() {
  local s n u f
  mkdir -p "$LNK700_OUT/verify"
  for s in $FULL:15 $MIN:1 $PAR:1 $REV:5; do
    n=${s#*:}; s=${s%:*}
    u=$(q "SELECT run_uid FROM $s.log ORDER BY date_start DESC LIMIT 1")
    f="$LNK700_OUT/verify/$s.txt"
    "${P[@]}" -v schema="$s" -v run_uid="$u" -v expected_n="$n" -f data-raw/study_area_verify.sql > "$f" 2>&1 || { tail -5 "$f"; return 1; }
    grep PASS "$f"
    # The minimal run's check is overridden by design; the others must pass theirs.
    [ "$s" = "$MIN" ] || [ "$(q "SELECT count(*) FROM $s.log_recompute WHERE run_uid = '$u' AND date_end IS NOT NULL AND coalesce(notes, '') NOT LIKE '%guard(override)%'")" -ge "$n" ] ||
      { echo "FAILED: a downstream check in $s was overridden" >&2; return 1; }
  done
}

for s in "$@"; do
  case "$s" in init|tuned|cuts|minimal|parents|seed|parent|review|keep|verify) ;; *) echo "unknown step: $s" >&2; exit 2 ;; esac
  # streams_parent_build.R refuses a folder that holds a record, which would stop
  # a second chain only after its long builds.
  if [ "$s" = parents ]; then
    for d in streams_parent streams_parent_verify; do
      [ ! -e "$LNK700_OUT/$d" ] || { echo "REFUSE: $LNK700_OUT/$d is an earlier run's record; give LNK700_OUT a new folder" >&2; exit 1; }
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
  echo "[700] STOPPED; a statement already sent may still run in the database: check pg_stat_activity before starting again"
  exit 130
}
trap halt INT TERM
for s in "$@"; do
  t0=$(date +%s); a=$(date -u +%FT%TZ); rc=0
  echo "[700] $a $s starts at $SHA"
  # In a child shell with errexit on: a function called on the left of || runs with it off.
  ( set -e; "step_$s" ) > "$LNK700_OUT/$s.log" 2>&1 & CHILD=$!
  wait "$CHILD" || rc=$?
  CHILD=""
  printf '%s\t%s\t%s\t%s\t%s\n' "$s" "$a" "$(date -u +%FT%TZ)" "$(( ($(date +%s) - t0 + 30) / 60 ))" "$rc" >> "$LNK700_OUT/steps.tsv"
  echo "[700] $(date -u +%FT%TZ) $s exit=$rc"
  [ "$rc" -eq 0 ] || { tail -25 "$LNK700_OUT/$s.log"; echo "[700] FAILED at $s"; exit 1; }
done
echo "[700] DONE: $*"
