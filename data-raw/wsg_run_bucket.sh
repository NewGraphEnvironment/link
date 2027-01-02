#!/usr/bin/env bash
# wsg_run_bucket.sh — build one host's groups, one after another, and a group
# once more when its first try was cancelled at the statement bound (link#745).
#
# The one loop for every leg of a run (data-raw/study_area_run.sh). The
# dispatcher's leg sources this file and calls the function in its own
# subshell, so the loop keeps the driver's command line and a
# `pkill -f study_area_run` stops it between two groups; as a process of its
# own it would build the rest of the bucket after the driver was killed. A
# remote leg runs the file (remote_leg_cmd, study_area_remote.sh).
#
# Usage: bash data-raw/wsg_run_bucket.sh [--head=<sha>] <host label> <config> [<WSG>...]
#   from the link checkout to build from, with the environment wsg_run_one.R
#   reads (LNK_SCHEMA, PGOPTIONS, LNK_RUN_UID, ...) already exported.
#   --head=<sha>  build a group only while this checkout's HEAD is <sha>, asked
#                 again before a second try: a worker runs link by load_all, so
#                 a clone that moved would build later groups with other code
#                 (link#376). Given and empty, nothing is built.
#   <host label>  names the host in the [WARN] lines.
#
# Each group fails soft: a [WARN] line, and the loop goes on. One bad group
# must not cost the host its others (link#246). So the exit status is 0 once
# the loop has reached its end, whatever the groups did, and non-zero only when
# the script did not (killed, or called wrongly).
#
# The second try comes at once, before the next group. wsg_run_one.R exits 75
# only when the group failed on a statement the bound cancelled
# (data-raw/wsg_run_try.R).
# A stuck statement is the session's and not the group's, so a new process and
# a new session plan it again. There are never more than two tries, under the
# same bound. A group that was tried twice gets one line per try, which the
# run's report reads (run_retries, study_area_finish.sh):
#
#   [wsg_run_bucket] <WSG> try <1 or 2>: <how it ended>
#
# No such line may read as wsg_run_one.R's `[wsg_run_one] <WSG> done` or
# `SKIP`, which the accounting takes from the same log.
#
# Runs on bash 3.2, which a worker may have: no associative array, no empty
# array under `set -u`. It exports nothing: what it is told comes as arguments,
# which no line in a worker's ~/.Renviron can beat.

wsg_run_bucket() {
  local guarded=0 head="" label config w try rc t0 secs min
  case "${1:-}" in
    --head=*) guarded=1; head="${1#--head=}"; shift ;;
  esac
  if [ "$#" -lt 2 ]; then
    echo "usage: wsg_run_bucket.sh [--head=<sha>] <host label> <config> [<WSG>...]" >&2
    return 2
  fi
  label="$1"; config="$2"; shift 2
  for w in "$@"; do
    try=1
    while :; do
      if [ "$guarded" = "1" ] \
         && { [ -z "$head" ] || [ "$(git rev-parse HEAD 2>/dev/null)" != "$head" ]; }; then
        [ "$try" = "1" ] || echo "[wsg_run_bucket] $w try 2: not run, HEAD moved off $head"
        echo "[WARN] $label WSG $w not run: HEAD moved off ${head:-<no commit given>}"
        break
      fi
      t0=$(date +%s); rc=0
      Rscript data-raw/wsg_run_one.R "$w" "$config" "$try" || rc=$?
      secs=$(( $(date +%s) - t0 )); min="$((secs / 60)).$((secs % 60 / 6))"
      if [ "$rc" = "75" ] && [ "$try" = "1" ]; then
        echo "[wsg_run_bucket] $w try 1: cancelled at the statement bound after $min min"
        try=2
        continue
      fi
      if [ "$try" = "2" ]; then
        case "$rc" in
          0)  echo "[wsg_run_bucket] $w try 2: finished in $min min" ;;
          75) echo "[wsg_run_bucket] $w try 2: cancelled at the statement bound again after $min min" ;;
          *)  echo "[wsg_run_bucket] $w try 2: failed (exit $rc) after $min min" ;;
        esac
      fi
      [ "$rc" = "0" ] || echo "[WARN] $label WSG $w failed (continuing)"
      break
    done
  done
  return 0
}

# One line, and the last: bash reads a script from disk as it runs, this one
# runs for hours, and a line it has read whole cannot change under it.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then wsg_run_bucket "$@"; exit $?; fi
