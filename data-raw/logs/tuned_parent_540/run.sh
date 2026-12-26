#!/usr/bin/env bash
# run.sh — #540: build default_tuned_parent for MORR, BULK, PINE and SETN, and
# the two networks its parents are joined from, on the dispatcher's local fwapg.
#
# Usage: LNK540_REPO=<clean build worktree> LNK540_OUT=<dir> R_LIBS=<lib with
#   the pinned fresh> <bash 5.1+> run.sh <step> [step ...]
# Steps, in order:
#   init     create the three persist schemas, so each run's --pretest-note
#            has somewhere to be recorded
#   minimal  default_minimal_mad, the four groups, exact list. The one run with
#            LNK_GUARD_DOWNSTREAM_NOTE: only its cuts and slopes are read, and
#            neither depends on another group. --keep-working keeps each
#            group's working tables, which alone hold mad_m3s
#   keep     copy those four working streams tables to zz540_minimal, before
#            the next run overwrites them (proof.R walks near-river pairs on them)
#   tuned    default_tuned, closure of the four plus one level of the line rule
#   parents  streams_parent for the four, then --verify
#   seed     the barriers the four read, from the tuned build
#   parent   default_tuned_parent, the four, exact list, on the seeded schema
# One step at a time: two builds of a group share working_<wsg>.
# Stops at the first step that fails.
set -euo pipefail
# The driver needs bash 5.1; it runs under this script's own bash, not the first on PATH.
[ "${BASH_VERSINFO[0]}" -ge 5 ] || { echo "REFUSE: start run.sh with bash 5.1 or later" >&2; exit 1; }
: "${LNK540_REPO:?a clean build worktree}" "${LNK540_OUT:?where step logs go}" "${R_LIBS:?library with the pinned fresh}"
export R_LIBS PGPASSWORD="${PGPASSWORD:-postgres}"
# A reason left in the environment would mark every run's downstream check as
# overridden, which is what the seed is there to avoid.
unset LNK_GUARD_DOWNSTREAM_NOTE LNK_SCHEMA LNK_RUN_UID LNK_KEEP_WORKING
FOUR=MORR,BULK,PINE,SETN
GATE="target-group build for the review map (link#540), not a provincial run: a group past its statement bound fails alone"
# The groups one level of the line rule names for the four, less the four.
SEED=BBAR,CHWK,COTR,DOGC,FINA,FRCN,HARR,KISP,KLUM,LBTN,LFRA,LKEL,LPCE,LSKE,MFRA,MORK,MSKE,MURR,NARC,PARA,PCEA,TABR,TWAC,UFRA,UPCE,USKE,ZYMO
mkdir -p "$LNK540_OUT"
cd "$LNK540_REPO"
[ -z "$(git status --porcelain -- . ':(exclude)data-raw/logs')" ] || { echo "REFUSE: $LNK540_REPO is not clean" >&2; exit 1; }
SHA=$(git rev-parse HEAD)
q() { psql -h localhost -U postgres -d fwapg -XAt -v ON_ERROR_STOP=1 -c "$1"; }
drive() { "$BASH" data-raw/study_area_run.sh "$@" --recompute-jobs=8 --pretest-note="$GATE" --run-label=540; }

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
  LNK_GUARD_DOWNSTREAM_NOTE="link#540: only this network's cuts and slopes are read, and neither depends on other groups; its access codes miss downstream barriers" \
    drive --config=default_minimal_mad --schema=fresh_default_minimal_mad --focal="$FOUR" --buckets-exact --keep-working
}
step_keep() {
  local w l n m
  q "CREATE SCHEMA IF NOT EXISTS zz540_minimal" > /dev/null
  for w in ${FOUR//,/ }; do
    l=$(printf '%s' "$w" | tr '[:upper:]' '[:lower:]')
    q "DROP TABLE IF EXISTS zz540_minimal.$l; CREATE TABLE zz540_minimal.$l AS SELECT * FROM working_$l.streams" > /dev/null
    # CREATE TABLE AS copies no index, and frs_near_river() looks each segment up
    # by line and measure once per origin and main stem: hours per walk without one.
    q "CREATE INDEX ON zz540_minimal.$l (blue_line_key, downstream_route_measure); CREATE INDEX ON zz540_minimal.$l (id_segment); ANALYZE zz540_minimal.$l" > /dev/null
    n=$(q "SELECT count(*) FROM zz540_minimal.$l")
    m=$(q "SELECT count(*) FROM fresh_default_minimal_mad.streams p JOIN zz540_minimal.$l k USING (id_segment, blue_line_key, downstream_route_measure) WHERE p.watershed_group_code = '$w'")
    echo "$w kept $n segments, $m of them the persisted build's"
    [ "$n" -gt 0 ] && [ "$n" = "$m" ] || { echo "FAILED: $w working streams are not the persisted minimal build's" >&2; return 1; }
  done
}
step_tuned() { drive --config=default_tuned --schema=fresh_default_tuned --focal="$FOUR"; }
step_parents() {
  local s="--schema=fresh_default_tuned --schema-minimal=fresh_default_minimal_mad --wsgs=$FOUR"
  # shellcheck disable=SC2086
  Rscript data-raw/streams_parent_build.R $s --out="$LNK540_OUT/streams_parent" &&
    Rscript data-raw/streams_parent_build.R $s --out="$LNK540_OUT/streams_parent_verify" --verify
}
step_seed() {
  # The export joins the filled discharge inline, and the planner can look it up
  # once per segment, scanning the whole discharge table each time (BBAR ran 31 min).
  # Two things avoid it: statistics that hold every group (autovacuum's missed
  # the last one written), and dearer index lookups. The query then takes
  # about 2 s in all 27 groups (one per species and group). The plan moves, the rows do not. The bound makes a stall fail.
  q "SELECT format('ANALYZE %I.%I;', schemaname, tablename) FROM pg_tables WHERE schemaname = 'fresh_default_tuned'" |
    while IFS= read -r s; do q "$s" > /dev/null; done
  PGOPTIONS='-c random_page_cost=4 -c statement_timeout=10min' \
  Rscript data-raw/barriers_seed.R --from=default_tuned:fresh_default_tuned \
    --to=default_tuned_parent:fresh_default_tuned_parent \
    --groups="$SEED" --targets="$FOUR" --root="$LNK540_OUT.seed_root"
}
step_parent() { drive --config=default_tuned_parent --schema=fresh_default_tuned_parent --focal="$FOUR" --buckets-exact; }

for s in "$@"; do
  case "$s" in init|minimal|keep|tuned|parents|seed|parent) ;; *) echo "unknown step: $s" >&2; exit 2 ;; esac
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
  echo "[540] STOPPED; a statement already sent may still run in the database: check pg_stat_activity before starting again"
  exit 130
}
trap halt INT TERM
for s in "$@"; do
  t0=$(date +%s); a=$(date -u +%FT%TZ); rc=0
  echo "[540] $a $s starts at $SHA"
  # In a child shell with errexit on: a function called on the left of || runs with it off.
  ( set -e; "step_$s" ) > "$LNK540_OUT/$s.log" 2>&1 & CHILD=$!
  wait "$CHILD" || rc=$?
  CHILD=""
  printf '%s\t%s\t%s\t%s\t%s\n' "$s" "$a" "$(date -u +%FT%TZ)" "$(( ($(date +%s) - t0 + 30) / 60 ))" "$rc" >> "$LNK540_OUT/steps.tsv"
  echo "[540] $(date -u +%FT%TZ) $s exit=$rc"
  [ "$rc" -eq 0 ] || { tail -25 "$LNK540_OUT/$s.log"; echo "[540] FAILED at $s"; exit 1; }
done
echo "[540] DONE: $*"
