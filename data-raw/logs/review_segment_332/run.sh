#!/usr/bin/env bash
# Build, prove and publish the habitat review set (link#332), from the repo root
# with R_LIBS naming a library that holds link's pinned fresh.
#   run.sh build <dir>     from a clean commit, <dir> outside the checkout
#   run.sh publish <dir>
set -euo pipefail
step="$1"; dir="$2"
ev=data-raw/logs/review_segment_332
# home folders stay out of a committed log, and so does duckdb's start-up notice,
# matched by its own whole lines so an error that names duckdb is kept
tidy() {
  grep -vE '^(duckdb keeps downloaded extensions and secrets in a temporary directory:|This is removed when the R session ends\.|[^ ]+ Extensions are re-downloaded each session\.|[^ ]+ Secrets are lost\.|[^ ]+ /.*/Rtmp[A-Za-z0-9]+/duckdb|[^ ]+ Run duckdb\(shared_home = (TRUE|FALSE)\).*|[^ ]+ See \?duckdb_storage for details and alternatives\.)$' \
    | sed "s#$HOME#~#g"
}
case "$step" in
  build)
    Rscript data-raw/habitat_review_publish.R --dir="$dir" 2>&1 | tidy | tee "$ev/build.log"
    Rscript "$ev/proof.R" "$dir" "$ev" 2>&1 | tidy | tee "$ev/proof.log"
    cp "$dir/receipt.json" "$ev/receipt.json" ;;
  publish)
    LNK_PUBLISH=1 Rscript data-raw/habitat_review_publish.R --dir="$dir" 2>&1 | tidy | tee "$ev/publish.log" ;;
  *) echo "run.sh build|publish <dir>" >&2; exit 2 ;;
esac
