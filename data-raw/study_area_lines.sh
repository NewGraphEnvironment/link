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
#
# A closure run adds the groups one level of the line rule names for its
# closure groups (link#546, line_added below). Those are in the run, so the
# other groups' checks may read them, and are not checked themselves: their
# own recomputes can read groups outside the run, and take a narrow check
# (recorded unchecked when it refuses on those). So a closure run into an
# empty schema passes here on a database holding every modelled group's FWA.
lines_check() {
  # $1 = every group the run models, comma joined (added groups included)
  # $2 = the groups of $1 the line rule added (link#546), comma joined; may be empty
  local out rc=0
  out=$(cd "$REPO_ROOT" && LNK_SCHEMA="$SCHEMA" LNK_LOAD=loadall \
        Rscript data-raw/study_area_lines_check.R "$1" "$CONFIG" "${2:-}") || rc=$?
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

# --- the groups one level of the line rule adds to a closure run (link#546) ---
# Each closure group's recompute is checked, and its check refuses where a
# modelled group its line rule names holds no barrier rows in the schema. The
# outlet closure leaves those groups out, so a closure run adds them, each to
# one host: the one with the fewest groups among the hosts whose closures name
# it (study_area_wsgs.R --line-added, .lnk_wsg_line_added()). Prints the
# helper's TSV rows (wsg, added_by, host_index; host_index 0 is the
# dispatcher, then the --focal= lists in order) and nothing for none. Exits
# the driver when the lookup fails: a run that cannot say what it adds cannot
# say its recompute will pass.
line_added() {
  # $@ = each host's closure, comma joined, in --focal= order
  local out rc=0
  out=$(cd "$REPO_ROOT" && LNK_SCHEMA="$SCHEMA" LNK_LOAD=loadall \
        Rscript data-raw/study_area_wsgs.R --line-added "$@" "$CONFIG") || rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "FATAL: the line-rule groups a closure run adds could not be read (exit $rc); nothing dispatched" >&2
    exit 1
  fi
  printf '%s\n' "$out" | sed '/^[[:space:]]*$/d'
}

# line_added_write <path> <rows>: the added groups (link#546) as
# run_uid, wsg, added_by, host, written before any spend, so --recompute-only
# knows which groups it recomputes unchecked. Rows are line_added's TSV with
# host_index mapped to a host key by line_added_host. Temp file and move, as
# run_wsgs_write does.
line_added_write() {
  local path="$1" rows="${2:-}" w by hi
  {
    printf 'run_uid\twsg\tadded_by\thost\n'
    [ -z "$rows" ] || printf '%s\n' "$rows" | while IFS=$'\t' read -r w by hi; do
      printf '%s\t%s\t%s\t%s\n' "$RUN_UID" "$w" "$by" "$(line_added_host "$hi")"
    done
  } > "$path.tmp" && mv "$path.tmp" "$path"
}

# line_added_host <host_index>: dispatcher for 0, else the HOST_ARR key.
line_added_host() {
  if [ "$1" = "0" ]; then echo dispatcher; else echo "${HOST_ARR[$(( $1 - 1 ))]}"; fi
}

# line_added_from_file <path>: the added groups a line_added.tsv names, as CSV
# on stdout. Returns 2 when the file does not exist (a run before link#546, or
# an exact run, which writes none), and 1, saying why on stderr, when its
# header is not line_added_write's, a row names another run_uid, or a group
# is not a four-letter code.
line_added_from_file() {
  local path="$1" hdr
  [ -f "$path" ] || return 2
  IFS= read -r hdr < "$path" || hdr=""
  [ "$hdr" = "$(printf 'run_uid\twsg\tadded_by\thost')" ] \
    || { echo "  ✗ $path: not a line_added.tsv (header '$hdr')" >&2; return 1; }
  awk -F'\t' -v u="$RUN_UID" '
    NR == 1 { next }
    $1 != u { print "  ✗ " FILENAME ": row " NR " names another run_uid (" $1 ")" > "/dev/stderr"; bad = 1 }
    $2 !~ /^[A-Z][A-Z][A-Z][A-Z]$/ { print "  ✗ " FILENAME ": row " NR " is not a group code (" $2 ")" > "/dev/stderr"; bad = 1 }
    { w[NR] = $2 }
    END { if (bad) exit 1; for (i = 2; i <= NR; i++) print w[i] }' "$path" \
    | sort -u | paste -sd, -
  return "${PIPESTATUS[0]}"
}
