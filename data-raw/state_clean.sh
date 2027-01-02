#!/usr/bin/env bash
# state_clean.sh — drop link-pipeline state, as much of it as the flags name, on
# this machine and on each host they name. With no scope it drops nothing: it
# lists what --all would drop and kill, and stops with a non-zero status.
#
# What --all cleans, on this machine and each named host:
#   1. Kills stray ssh tunnels here, and on a named cypher its tunnels to the
#      database it reads.
#      A run's own processes are never killed: while one is there, this refuses
#   2. Drops all `working_<wsg>` schemas (orphans from killed runs)
#   3. Drops all `fresh_<bundle>` schemas (bundle outputs like `fresh_default`,
#      `fresh_default_extrabreaks`, and any other schema named fresh_*)
#   4. DROP SCHEMA fresh CASCADE — pipeline output + modelled_stream_crossings
#   5. Re-runs `snapshot_bcfp.sh --force` to reload fresh.modelled_stream_crossings
#      (and re-stamps the bcfp baseline ledger)
#
# What it preserves:
#   - whse_basemapping (the expensive fwa dump)
#   - bcfishobs, cabd, whse_fish (today's loaded primitives — refreshed by
#     snapshot_bcfp.sh on its next run anyway)
#   - bcfishpass_ref (reference data; not pipeline output)
#   - provenance (what is loaded here and from which artifact version;
#     link#265. Not pipeline output, and #270 loader rows cannot be re-made)
#
# Usage:
#   bash data-raw/state_clean.sh <scope> [hosts]   (bash >= 5: it uses associative arrays)
#
# Scope, one of (--schemas= and --tables= combine; --all goes with neither):
#   --all                  everything above.
#   --schemas=A,B,C        drop ONLY these exact schemas. Kills nothing. Reloads
#                          the snapshot only when `fresh` is one of them, since
#                          that drops modelled_stream_crossings. Use for
#                          per-bundle pre-cleans like `--schemas=fresh_default`
#                          before subset dispatches.
#   --tables=s.t,s.t       drop ONLY these tables (link#181; DROP TABLE IF
#                          EXISTS ... CASCADE), each as schema.table. Kills
#                          nothing, reloads no snapshot.
#
# Hosts: this machine, plus only those named:
#   --hosts=A,B            ssh targets, each running the database in the
#                          fresh-db container (m1 is --hosts=m1).
#   --cy-workspaces=A,B,C  cypher workspaces; each address comes from tofu state.
#   --skip-m1, --skip-cy   accepted and do nothing: skipping is the default. One
#                          is refused beside a host it skips: --skip-cy beside
#                          --cy-workspaces= or a cypher@ host, --skip-m1 beside
#                          --hosts= naming m1.
#
# Every host, this machine included, is asked for a live run before anything is
# killed or dropped anywhere, and one live run, or one host that cannot be
# asked, stops the whole call. A run is seen whole only on its dispatcher: between
# two tables of a consolidate, or while their rows are swapped in, nothing of it
# runs on the host it copies from. So call this from the dispatcher, or when no run
# is on.
#
# Each host's drop, and each host's reload in step 5, is checked: a failure is
# named by host and ends the run (exit 1). A remote one is judged by the status
# the remote shell prints after the command, never by ssh's own, which some
# servers return as 0 whatever the command did (remote_run,
# data-raw/study_area_remote.sh; link#677). remote_run connects in batch mode,
# so a host that would ask for a password or a new host key fails here.
#
# Logs go to a directory of their own per run, printed at the start.
#
# Expected wall:
#   --all, or --schemas= with fresh:  ~2-3 min (drop + snapshot reload, parallel)
#   other scopes:                     ~10-20 s (drop only)

set -euo pipefail

ALL=0
CY_WORKSPACES=""
SCOPED_SCHEMAS=""
SAW_SCHEMAS=0
SCOPED_TABLES=""
SAW_TABLES=0
EXTRA_HOSTS=""
SAW_HOSTS=0
CY_SAW=0
SKIP_M1=0
SKIP_CY=0
# An option that takes a list: the whole value is matched before anything splits
# it, and it is given once. Whatever a split or a second copy would drop (an
# empty value, a line after the first, an earlier list) would otherwise be left
# out with exit 0, or fall through to the wipe of every schema.
list_arg() {  # <option> <value> <times seen before> <pattern of one item> <what an item is>
  [ "$3" = "0" ] || { echo "FATAL: $1 is given twice; name everything in one list." >&2; exit 1; }
  [[ "$2" =~ ^$4(,$4)*$ ]] || {
    echo "FATAL: $1 '$2' is not a comma-separated list, on one line, where each item is $5." >&2
    exit 1
  }
}
for arg in "$@"; do
  case "$arg" in
    --cy-workspaces=*)
      CY_WORKSPACES="${arg#*=}"
      list_arg --cy-workspaces= "$CY_WORKSPACES" "$CY_SAW" '[A-Za-z0-9_-]+' "a workspace"
      CY_SAW=1 ;;
    --tables=*)
      # lower-case identifiers only, so nothing can close the quote the SQL is built in
      SCOPED_TABLES="${arg#*=}"
      list_arg --tables= "$SCOPED_TABLES" "$SAW_TABLES" '[a-z_][a-z0-9_]*\.[a-z_][a-z0-9_]*' \
        "schema.table (lower-case letters, digits, underscore)"
      SAW_TABLES=1 ;;
    --hosts=*)
      EXTRA_HOSTS="${arg#*=}"
      list_arg --hosts= "$EXTRA_HOSTS" "$SAW_HOSTS" '[A-Za-z0-9_.@][A-Za-z0-9_.@-]*' "an ssh target"
      SAW_HOSTS=1 ;;
    --schemas=*)
      SCOPED_SCHEMAS="${arg#*=}"
      list_arg --schemas= "$SCOPED_SCHEMAS" "$SAW_SCHEMAS" '[a-z_][a-z0-9_]*' \
        "a schema (lower-case letters, digits, underscore)"
      SAW_SCHEMAS=1 ;;
    --all)             ALL=1 ;;
    --skip-m1|--skip-cy)
      if [ "$arg" = "--skip-m1" ]; then SKIP_M1=1; else SKIP_CY=1; fi
      echo "NOTE: $arg does nothing: a host is reached only when --hosts= or --cy-workspaces= names it." ;;
    *) echo "FATAL: unknown arg: $arg" >&2; exit 1 ;;
  esac
done

if [ "$ALL" = "1" ] && { [ "$SAW_TABLES" = "1" ] || [ "$SAW_SCHEMAS" = "1" ]; }; then
  echo "FATAL: --all drops every schema this script knows; give it without --schemas= or --tables=." >&2
  exit 1
fi

if { [ "$SKIP_CY" = "1" ] && { [ "$CY_SAW" = "1" ] || [[ ",$EXTRA_HOSTS" =~ ,cypher(@|,|$) ]]; }; } \
   || { [ "$SKIP_M1" = "1" ] && [[ ",$EXTRA_HOSTS," =~ [,@]m1, ]]; }; then
  echo "FATAL: a host is both named and skipped; drop one of the two flags. Nothing was dropped." >&2
  exit 1
fi

TBL_ARR=(); XH_ARR=(); WS_ARR=()
[ "$SAW_TABLES" = "0" ] || IFS=',' read -ra TBL_ARR <<< "$SCOPED_TABLES"
[ "$SAW_HOSTS" = "0" ] || IFS=',' read -ra XH_ARR <<< "$EXTRA_HOSTS"
[ "$CY_SAW" = "0" ] || IFS=',' read -ra WS_ARR <<< "$CY_WORKSPACES"

# The schemas --all drops. One copy: the list below and the drop both read it.
ALL_WHERE="(schema_name LIKE 'working%' OR schema_name LIKE 'fresh_%' OR schema_name = 'fresh') AND schema_name NOT IN ('bcfishpass_ref')"
LOCAL_PSQL=(psql -h localhost -p 5432 -U postgres -d fwapg -X -v ON_ERROR_STOP=1)
# What a run's processes are called, on whichever host. An ERE.
# its host's prep, the snapshot it loads, its groups, and a consolidate, both where
# it runs and as the copy it reads from its source.
LIVE_RE="study_area_run|cypher_run|wsg_run_one|wsg_run_bucket|run_provincial|schema_consolidate"
LIVE_RE="$LIVE_RE|cypher_prep|CYPHER_PREP_|WORKER_PREP_|snapshot_bcfp|COPY .SELECT .* TO STDOUT"
# A cypher is there for a run and nothing else, so any R on it is a run's.
# (Rscript becomes `.../bin/exec/R --no-echo ... --file=`, which does not say so.)
LIVE_RE_CY="$LIVE_RE|Rscript|/exec/R( |$)"
# Stray tunnels. Nothing of a run's own: step 0 refuses while one of those is there.
KILL_RE="ssh.*cypher@|ssh.*-R.*m1"

# --- No scope: say what --all would do, and stop ---
# Reads this machine's database and process table; reaches no other host.
if [ "$ALL" = "0" ] && [ "$SAW_TABLES" = "0" ] && [ "$SAW_SCHEMAS" = "0" ]; then
  echo "No scope given, so nothing was dropped or killed. With --all this would:"
  echo "  on this machine:"
  if found=$(PGPASSWORD=postgres "${LOCAL_PSQL[@]}" -At \
       -c "SELECT schema_name FROM information_schema.schemata WHERE $ALL_WHERE ORDER BY 1" 2>/dev/null); then
    echo "    drop $(printf '%s\n' "$found" | sed '/^$/d' | wc -l | tr -d ' ') schemas, then make fresh again, empty:"
    printf '%s\n' "$found" | sed '/^$/d; s/^/      /'
  else
    echo "    drop fresh, every fresh_* and every working* schema (the database could not be read to name them)"
  fi
  pids=$(ps -ef | grep -E "$LIVE_RE" | grep -v grep | awk '{print $2}' | paste -sd' ' -) || pids=""
  echo "    refuse, and do none of this, while a run is live: a process matching $LIVE_RE (now: ${pids:-none})"
  pids=$(ps -ef | grep -E "$KILL_RE" | grep -v grep | awk '{print $2}' | paste -sd' ' -) || pids=""
  echo "    kill the processes matching $KILL_RE (now: ${pids:-none})"
  echo "    reload the snapshot (snapshot_bcfp.sh --force)"
  for h in ${XH_ARR[@]+"${XH_ARR[@]}"}; do
    echo "  on $h (named; not asked what it holds): the same refusal, the same schemas, the reload"
  done
  for WS in ${WS_ARR[@]+"${WS_ARR[@]}"}; do
    echo "  on the cypher in workspace $WS (named; not asked what it holds): the same refusal and for any R process, the same schemas, a kill of its database tunnels, the reload"
  done
  echo "  No other host is reached unless named: --hosts=m1, --cy-workspaces=job1,job2."
  echo "FATAL: give a scope: --all, --schemas=<schema>,... or --tables=<schema.table>,..." >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=study_area_remote.sh
source "$REPO_ROOT/data-raw/study_area_remote.sh"

# --- Resolve cypher IPs ---
declare -A CY_IPS=()
for WS in ${WS_ARR[@]+"${WS_ARR[@]}"}; do
  # A workspace with nothing up exits 0 and prints a warning where the address
  # would be, so the answer is read, not the status.
  IP=$(cd ~/Projects/repo/rtj/env/do/dev/cypher && TF_WORKSPACE="$WS" tofu output -raw droplet_ip 2>/dev/null) || IP=""
  # Asked for by name, it is a host whose drop would not happen.
  [[ "$IP" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]] || {
    echo "FATAL: no address for the cypher in workspace '$WS' (--cy-workspaces=); nothing was dropped" >&2
    exit 1
  }
  CY_IPS[$WS]="$IP"
done

# Every named host once, by label and ssh target: a target given twice, or a
# workspace that is also a host, would be dropped and reloaded twice at once.
RH_LABELS=(); RH_SSH=()
host_add() {   # label, ssh target
  local t
  for t in ${RH_SSH[@]+"${RH_SSH[@]}"}; do
    [ "$t" != "$2" ] || { echo "FATAL: $1 is named twice; nothing was dropped" >&2; exit 1; }
  done
  RH_LABELS+=("$1"); RH_SSH+=("$2")
}
for h in ${XH_ARR[@]+"${XH_ARR[@]}"}; do host_add "$h" "$h"; done
for WS in ${WS_ARR[@]+"${WS_ARR[@]}"}; do host_add "cy[$WS]" "cypher@${CY_IPS[$WS]}"; done

LOG_DIR=$(mktemp -d "${TMPDIR:-/tmp}/state_clean.XXXXXX") || exit 1
echo "=== state_clean.sh starting $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
echo "  logs: $LOG_DIR"
echo "  hosts: local${RH_LABELS[*]+ ${RH_LABELS[*]}}"

# --- Step 0: no host may have a live run ---
# A drop under a live run pulls tables out from under its legs, and killing it
# (kill -9) skips its EXIT trap, which burns the cloud hosts it spun. So every
# scope refuses; stop the run with its own trap (Ctrl-C) first. Asked of every
# host before the first kill or drop on any. The process list is taken before it
# is searched, so a host whose `ps` fails reads as unknown, never as clear.
live_cmd() {   # an ERE
  echo "p=\$(ps -ef) || exit 3; printf '%s\\n' \"\$p\" | grep -E '$1' | grep -v grep > /dev/null && exit 4; exit 0"
}
live_judge() {   # label, status of live_cmd's command there
  case "$2" in
    0) return 0 ;;
    4) echo "FATAL: a run is live on $1 (a process matching $LIVE_RE, or on a cypher any R); state_clean.sh will not drop or kill under it. Nothing was dropped. Stop the run with Ctrl-C; where it has died and left the process, kill that process there by its id." >&2 ;;
    *) echo "FATAL: could not ask $1 whether a run is live (status $2); nothing was dropped" >&2 ;;
  esac
  exit 1
}
rc=0; bash -c "$(live_cmd "$LIVE_RE")" || rc=$?
live_judge "this machine" "$rc"
for i in ${RH_SSH[@]+"${!RH_SSH[@]}"}; do
  rc=0; re="$LIVE_RE"
  [[ "${RH_SSH[$i]}" != cypher@* ]] || re="$LIVE_RE_CY"
  remote_run "${RH_SSH[$i]}" "$(live_cmd "$re")" "$LOG_DIR/live_$i.log" < /dev/null || rc=$?
  live_judge "${RH_LABELS[$i]}" "$rc"
done

# --- Step 1: kill stray tunnels ---
echo "--- step 1: kill stray tunnels ---"
if [ "$ALL" = "0" ]; then
  echo "  SKIPPED ($([ "$SAW_TABLES" = "1" ] && echo "--tables=" || echo "--schemas=") kills nothing)"
else
  ps -ef | grep -E "$KILL_RE" \
    | grep -v grep | awk '{print $2}' | xargs -r kill -9 2>/dev/null || true
  sleep 2
  for WS in ${WS_ARR[@]+"${WS_ARR[@]}"}; do
    ssh "cypher@${CY_IPS[$WS]}" 'pkill -9 -f "ssh.*db_newgraph" 2>/dev/null' < /dev/null 2>&1 || true
  done
  echo "  ✓ killed"
fi

# --- Step 2-4: drop stale schemas, parallel across hosts ---
# --all: drops working_*, fresh_<bundle>*, AND fresh itself; recreates empty
# `fresh`.
#
# --schemas=A,B,C: drops ONLY the listed exact schemas, and leaves making
# `fresh` again, when it is one of them, to the reload.
if [ "$SAW_TABLES" = "1" ] && [ -z "$SCOPED_SCHEMAS" ]; then
  DROP_SQL=""
  for t in "${TBL_ARR[@]}"; do
    DROP_SQL+="DROP TABLE IF EXISTS ${t%%.*}.${t#*.} CASCADE;"$'\n'
  done
  echo "--- step 2-4 (tables): drop [$SCOPED_TABLES], parallel ---"
elif [ -n "$SCOPED_SCHEMAS" ]; then
  # Build a literal IN-list of schema names, double-quoted for safety.
  SCOPED_IN=$(echo "$SCOPED_SCHEMAS" | awk -F',' '{
    for(i=1;i<=NF;i++) {
      gsub(/^[ \t]+|[ \t]+$/, "", $i)
      printf("%s\047%s\047", (i==1?"":","), $i)
    }
  }')
  DROP_SQL="SELECT 'DROP SCHEMA \"' || schema_name || '\" CASCADE' FROM information_schema.schemata WHERE schema_name IN ($SCOPED_IN) \\gexec"
  echo "--- step 2-4 (scoped): drop schemas [$SCOPED_SCHEMAS], parallel ---"
  if [ "$SAW_TABLES" = "1" ]; then
    for t in "${TBL_ARR[@]}"; do
      DROP_SQL+=$'\n'"DROP TABLE IF EXISTS ${t%%.*}.${t#*.} CASCADE;"
    done
  fi
else
  DROP_SQL="SELECT 'DROP SCHEMA \"' || schema_name || '\" CASCADE' FROM information_schema.schemata WHERE $ALL_WHERE \\gexec
CREATE SCHEMA fresh;"
  echo "--- step 2-4: drop stale schemas + recreate fresh, parallel ---"
fi

# One entry per host: its pid, label and log, so each host's status is read and
# named. Used for the drops here and the reloads in step 5.
JOB_PIDS=(); JOB_LABELS=(); JOB_LOGS=()
job_log() { printf '%s/%s_%02d_%s.log' "$LOG_DIR" "$1" "${#JOB_PIDS[@]}" "${2//[^A-Za-z0-9]/_}"; }
job_add() { JOB_PIDS+=("$1"); JOB_LABELS+=("$2"); JOB_LOGS+=("$3"); }
# jobs_wait <what> <done word>: wait for each, name each, and return 1 when any
# failed. 110 is the loader's alone (snapshot_bcfp.sh, "Exit status"): loaded
# whole, its ledger row not written.
jobs_wait() {
  local i rc fail=0
  for i in "${!JOB_PIDS[@]}"; do
    rc=0; wait "${JOB_PIDS[$i]}" || rc=$?
    if [ "$rc" = "0" ]; then
      echo "  ✓ ${JOB_LABELS[$i]}: $2"
    elif [ "$1" = "reload" ] && [ "$rc" = "110" ]; then
      echo "  ✓ ${JOB_LABELS[$i]}: $2 (WARN: its ledger row could not be written)"
    else
      echo "  ✗ ${JOB_LABELS[$i]}: $1 FAILED — see ${JOB_LOGS[$i]}" >&2
      fail=1
    fi
  done
  JOB_PIDS=(); JOB_LABELS=(); JOB_LOGS=()
  return "$fail"
}

# A remote drop is judged by the status the remote shell prints (remote_run),
# which writes the log itself: a redirect here to the same file would write
# over that status.
drop_remote() {   # label, ssh target
  local log; log=$(job_log drop "$1")
  ( printf '%s\n' "$DROP_SQL" | remote_run "$2" \
      'docker exec -i fresh-db psql -U postgres -d fwapg -X -v ON_ERROR_STOP=1' "$log" ) &
  job_add "$!" "$1" "$log"
}

LOCAL_LOG=$(job_log drop local)
( printf '%s\n' "$DROP_SQL" | PGPASSWORD=postgres "${LOCAL_PSQL[@]}" ) > "$LOCAL_LOG" 2>&1 &
job_add "$!" local "$LOCAL_LOG"

for i in ${RH_SSH[@]+"${!RH_SSH[@]}"}; do drop_remote "${RH_LABELS[$i]}" "${RH_SSH[$i]}"; done

if ! jobs_wait drop dropped; then
  echo "FATAL: a host's drop failed; state is not as asked." >&2
  exit 1
fi

# --tables= alone ends here: no schema was dropped, so nothing to reload.
if [ "$SAW_TABLES" = "1" ] && [ -z "$SCOPED_SCHEMAS" ]; then
  echo "=== state_clean.sh complete (tables: [$SCOPED_TABLES]) $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  exit 0
fi

# --- Step 5: reload modelled_stream_crossings via snapshot_bcfp.sh --force ---
# Only where `fresh` was dropped: --all, or --schemas= naming it.
if [ -n "$SCOPED_SCHEMAS" ] && [[ ",$SCOPED_SCHEMAS," != *",fresh,"* ]]; then
  echo "--- step 5: SKIPPED (fresh was not dropped, so no reload is needed) ---"
  echo
  echo "=== state_clean.sh complete (scoped: [$SCOPED_SCHEMAS]) $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  exit 0
fi

echo "--- step 5: snapshot_bcfp.sh --force on each host ---"

# caller: reload the database the drop above was in, whatever a settings file names
PG_LOCAL='SNAPSHOT_BCFP_CONN=caller PGUSER=postgres PGPASSWORD=postgres PGHOST=localhost PGPORT=5432 PGDATABASE=fwapg'
reload_remote() {   # label, ssh target
  local log; log=$(job_log snap "$1")
  remote_run "$2" "export $PG_LOCAL && cd ~/Projects/repo/link && bash data-raw/snapshot_bcfp.sh --force" "$log" &
  job_add "$!" "$1" "$log"
}

LOCAL_LOG=$(job_log snap local)
( cd "$REPO_ROOT" && env $PG_LOCAL bash data-raw/snapshot_bcfp.sh --force ) > "$LOCAL_LOG" 2>&1 &
job_add "$!" local "$LOCAL_LOG"

for i in ${RH_SSH[@]+"${!RH_SSH[@]}"}; do reload_remote "${RH_LABELS[$i]}" "${RH_SSH[$i]}"; done

if ! jobs_wait reload reloaded; then
  echo "FATAL: a host's snapshot reload failed; its fresh.modelled_stream_crossings is missing or old." >&2
  exit 1
fi
echo "  ✓ snapshot reloaded"

if [ -n "$SCOPED_SCHEMAS" ]; then
  echo "=== state_clean.sh complete (scoped: [$SCOPED_SCHEMAS], snapshot reloaded) $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  exit 0
fi

# --- Verify ---
echo "--- verify: fresh.modelled_stream_crossings + zero stale schemas ---"

verify_host() {
  local label="$1" cmd="$2"
  local n_msc=$(eval "$cmd -At -c \"SELECT count(*) FROM fresh.modelled_stream_crossings\"" 2>/dev/null)
  local n_stale=$(eval "$cmd -At -c \"SELECT count(*) FROM information_schema.schemata WHERE schema_name LIKE 'working%' OR schema_name LIKE 'fresh_%' AND schema_name NOT IN ('fresh','bcfishpass_ref')\"" 2>/dev/null)
  printf "  %-12s msc=%-8s stale_schemas=%s\n" "$label" "$n_msc" "$n_stale"
}

verify_host "M4" "PGPASSWORD=postgres psql -h localhost -p 5432 -U postgres -d fwapg"
for i in ${RH_SSH[@]+"${!RH_SSH[@]}"}; do
  verify_host "${RH_LABELS[$i]}" "ssh ${RH_SSH[$i]} docker exec fresh-db psql -U postgres -d fwapg"
done

echo "=== state_clean.sh complete $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
