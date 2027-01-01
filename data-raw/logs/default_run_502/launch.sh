#!/usr/bin/env bash
# launch.sh <config>: one of link#502's province-wide runs, exactly as launched.
# The host lists are focal_<config>.txt, one line per host in the driver's order
# (the dispatcher, then job1, job2, job3), from study_area_buckets.R --atom=group.
# One line means the dispatcher alone: no cloud machine and no reload of the
# source data (the parent build needs default's exact segments).
#
# Run detached, from a clean tree on the pushed branch, with bash >= 5.1:
#   nohup /opt/homebrew/bin/bash data-raw/logs/default_run_502/launch.sh default_minimal \
#     > data-raw/logs/default_run_502/run_default_minimal.log 2>&1 & disown
# PREFLIGHT=1 runs the gates alone (--preflight-only, no spend).
set -euo pipefail
cd "$(dirname "$0")/../../.."
D=data-raw/logs/default_run_502
config=${1:?name a bundle}
case "$config" in
  default_minimal|default|default_parent|default_mad|default_minimal_mad) ;;
  *) echo "not one of this move's bundles: $config" >&2; exit 2 ;;
esac
schema="fresh_$config"
export R_LIBS="$HOME/Projects/repo/.rlib-502"
[ -d "$R_LIBS/fresh" ] && [ -d "$R_LIBS/crate" ] || { echo "no fresh or crate in the run's library" >&2; exit 2; }
focal=()
while IFS= read -r line || [ -n "$line" ]; do
  [ -n "$line" ] && focal+=("--focal=$line")
done < "$D/focal_$config.txt"
args=()
case "${#focal[@]}" in
  1) ;;
  4) args+=(--cy-workspaces=job1,job2,job3) ;;
  *) echo "focal_$config.txt holds ${#focal[@]} lists, expected 1 or 4" >&2; exit 2 ;;
esac
if [ "${PREFLIGHT:-0}" = 1 ]; then
  args+=(--preflight-only)
else
  [ "${#focal[@]}" = 1 ] || args+=(--refresh-primitives)
  date -u > "$D/run_$config.started"
fi
exec "$BASH" data-raw/study_area_run.sh "${args[@]}" --buckets-exact "${focal[@]}" \
  --config="$config" --schema="$schema" --run-label="$config-provincial-502" \
  --recompute-jobs=8 --statement-timeout=30 --auto-install
