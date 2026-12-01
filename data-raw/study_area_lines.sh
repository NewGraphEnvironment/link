# shellcheck shell=bash
# data-raw/study_area_lines.sh — sourced by study_area_run.sh (link#531).
# Needs REPO_ROOT, SCHEMA and CONFIG from the driver.

# --- the groups the run leaves out that its recompute reads (link#531) ---
# From 0.93.0 the recompute's post-condition refuses a group when a modelled
# group touching a line on its downstream paths holds no barrier rows in the
# schema (link#386, #522). A list that leaves such a group out, into a schema
# that does not hold it, fails those recomputes after the spend (link#527).
# Asked of the whole run before any spend, in either bucket mode;
# LNK_GUARD_DOWNSTREAM_NOTE, the reason the post-condition itself accepts,
# lets a deliberate partial run through with the groups named.
lines_check() {
  # $1 = every group the run models, comma joined
  local out rc=0
  out=$(cd "$REPO_ROOT" && LNK_SCHEMA="$SCHEMA" LNK_LOAD=loadall \
        Rscript data-raw/study_area_lines_check.R "$1" "$CONFIG") || rc=$?
  [ -z "$out" ] || printf '%s\n' "$out"
  if [ "$rc" -eq 0 ]; then return 0; fi
  if [ "$rc" -ne 3 ]; then
    echo "FATAL: the line-rule check failed (exit $rc); nothing dispatched" >&2
    exit 1
  fi
  if [ -n "$(printf '%s' "${LNK_GUARD_DOWNSTREAM_NOTE:-}" | tr -d '[:space:]')" ]; then
    echo "  WARN: going on under LNK_GUARD_DOWNSTREAM_NOTE: ${LNK_GUARD_DOWNSTREAM_NOTE}"
    return 0
  fi
  echo "FATAL: the run leaves out groups its recompute's downstream check reads (above)." >&2
  echo "  Add them to a --focal= list, run into a schema that holds them, or give the" >&2
  echo "  reason with LNK_GUARD_DOWNSTREAM_NOTE=\"...\" (each recompute records it)." >&2
  exit 1
}
