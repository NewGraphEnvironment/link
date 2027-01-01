#!/usr/bin/env bash
# gate.sh <config> [pretest_run.sh flags]: the pre-run gate for one of link#502's runs,
# under the run's own library.
set -euo pipefail
cd "$(dirname "$0")/../../.."
config=${1:?name a bundle}; shift
export R_LIBS="$HOME/Projects/repo/.rlib-502"
exec "$BASH" data-raw/pretest_run.sh --config="$config" --schema="fresh_$config" "$@"
