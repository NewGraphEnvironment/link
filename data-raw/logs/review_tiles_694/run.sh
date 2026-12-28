#!/usr/bin/env bash
# Build, prove, publish and open the habitat review tiles (link#694), from the
# repo root with R_LIBS naming a library that holds link's pinned fresh.
#   run.sh build <dir>              from a clean commit, <dir> outside the checkout
#   run.sh prove <dir> <set dir>    <set dir>: a copy of the published review set
#   run.sh publish <dir>
#   run.sh screens <set dir> <png dir>   <png dir> outside the checkout
set -euo pipefail
step="$1"; shift
ev=data-raw/logs/review_tiles_694
# home folders stay out of a committed log, and so do duckdb's start-up notice,
# matched by its own whole lines, and tippecanoe's progress
tidy() {
  LC_ALL=C grep -vE '^(duckdb keeps downloaded extensions and secrets in a temporary directory:|This is removed when the R session ends\.|[^ ]+ Extensions are re-downloaded each session\.|[^ ]+ Secrets are lost\.|[^ ]+ /.*/Rtmp[A-Za-z0-9]+/duckdb|[^ ]+ Run duckdb\(shared_home = (TRUE|FALSE)\).*|[^ ]+ See \?duckdb_storage for details and alternatives\.)$|^$' \
    | LC_ALL=C sed -e 's/^.*Merging index *//' -e "s#$HOME#~#g"
}
case "$step" in
  build)
    Rscript data-raw/habitat_review_tiles_publish.R --dir="$1" 2>&1 | tidy | tee "$ev/build.log"
    cp "$1/receipt.json" "$ev/receipt.json" ;;
  prove)
    Rscript "$ev/proof.R" "$1" "$2" "$ev" 2>&1 | tidy | tee "$ev/proof.log"
    # the same tiles against a set with three values changed: it must fail
    w=$(mktemp -d "${TMPDIR:-/tmp}/review_tiles.XXXXXX")
    trap 'rm -rf "$w"' EXIT
    Rscript "$ev/altered.R" "$2" "$w/set" 2>&1 | tidy | tee "$ev/altered.log"
    if Rscript "$ev/proof.R" "$1" "$w/set" "$w/out" > "$w/log" 2>&1; then
      echo "the altered set passed" >&2; exit 1
    fi
    tidy < "$w/log" | grep -E '^FAIL|checks pass$' | tee -a "$ev/altered.log" ;;
  publish)
    LNK_PUBLISH=1 Rscript data-raw/habitat_review_tiles_publish.R --dir="$1" 2>&1 | tidy | tee "$ev/publish.log" ;;
  screens)
    Rscript "$ev/screens.R" "$1" "$2" "$ev/screens.csv" 2>&1 | tidy ;;
  *) echo "run.sh build|prove|publish|screens ..." >&2; exit 2 ;;
esac
