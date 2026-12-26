#!/usr/bin/env bash
# publish.sh — #540: add default_tuned_parent to the live habitat export.
#
# Usage: LNK540_REPO=<clean build worktree> LNK540_ROOT=<dir outside any checkout> \
#   LNK540_OUT=<dir> R_LIBS=<lib with the pinned fresh> <bash 5.1+> publish.sh <seed|build|check|publish|readback>
#   seed      copy the live root (every config it holds) to LNK540_ROOT
#   build     export the four groups into it, then check_export.R
#   check     check_export.R alone, on a root already built
#   publish   refuses unless the live manifest is still the seeded one, then
#             LNK_PUBLISH=1. Outward-facing: run it on the owner's word only
#   readback  the published manifest and parts against the local root
# PUBLISH puts every segment part again, default's included, with the same bytes.
set -euo pipefail
: "${LNK540_REPO:?}" "${LNK540_ROOT:?}" "${LNK540_OUT:?}" "${R_LIBS:?}"
export R_LIBS
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
T=s3://fresh-bc/habitat/fwa/v1
C=default_tuned_parent
mkdir -p "$LNK540_ROOT" "$LNK540_OUT"
cd "$LNK540_REPO"
[ -z "$(git status --porcelain -- . ':(exclude)data-raw/logs')" ] || { echo "REFUSE: $LNK540_REPO is not clean" >&2; exit 1; }
live_md5() { aws s3 cp --only-show-errors "$T/manifest.json" "$LNK540_OUT/live_now.json" && md5 -q "$LNK540_OUT/live_now.json"; }

# A verdict is of one root: whatever changes or rechecks the root drops it first.
case "${1:-}" in seed | build | check) rm -f "$LNK540_OUT/export_verdict.txt" ;; esac
case "${1:-}" in
  seed)
    aws s3 sync --only-show-errors --delete "$T" "$LNK540_ROOT"
    cp "$LNK540_ROOT/manifest.json" "$LNK540_OUT/seeded.json"
    [ "$(live_md5)" = "$(md5 -q "$LNK540_OUT/seeded.json")" ] || { echo "REFUSE: the live manifest moved during the copy; seed again" >&2; exit 1; }
    echo "seeded: $(md5 -q "$LNK540_OUT/seeded.json")" ;;
  build)
    # What run.sh's seed step needs, for the same export query (see there).
    export PGPASSWORD="${PGPASSWORD:-postgres}"
    P=(psql -h localhost -p 5432 -U postgres -d fwapg -X -At -v ON_ERROR_STOP=1)
    "${P[@]}" -c "SELECT format('ANALYZE %I.%I;', schemaname, tablename) FROM pg_tables WHERE schemaname = 'fresh_$C'" | "${P[@]}" -q -f -
    PGOPTIONS='-c random_page_cost=4 -c statement_timeout=10min' \
    Rscript data-raw/habitat_publish.R --root="$LNK540_ROOT" --configs="$C:fresh_$C" \
      --wsgs=BULK,MORR,PINE,SETN --report="$LNK540_OUT/report"
    "$BASH" "$HERE/publish.sh" check ;;
  check)
    # The build rewrote the root's dependency map, so the live one is read again.
    K=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["dependencies"]["key"])' "$LNK540_OUT/seeded.json")
    aws s3 cp --only-show-errors "$T/$K" "$LNK540_OUT/live_dependencies.parquet"
    Rscript "$HERE/check_export.R" --root="$LNK540_ROOT" --seeded="$LNK540_OUT/seeded.json" \
      --deps="$LNK540_OUT/live_dependencies.parquet" --out="$LNK540_OUT" ;;
  publish)
    grep -q '^pass$' "$LNK540_OUT/export_verdict.txt" || { echo "REFUSE: check_export.R has not passed" >&2; exit 1; }
    [ "$(live_md5)" = "$(md5 -q "$LNK540_OUT/seeded.json")" ] || { echo "REFUSE: the live manifest is not the seeded one; seed and build again" >&2; exit 1; }
    LNK_PUBLISH=1 Rscript data-raw/habitat_publish.R --root="$LNK540_ROOT" --target="$T" ;;
  readback)
    B="$LNK540_OUT/readback"; mkdir -p "$B"
    aws s3 sync --only-show-errors --delete "$T" "$B" --exclude '*' --include manifest.json --include "*config=$C/*" --include 'dependencies/*'
    cmp "$B/manifest.json" "$LNK540_ROOT/manifest.json" && echo "manifest: the local root's, byte for byte"
    n=0; while IFS= read -r f; do cmp "$B/$f" "$LNK540_ROOT/$f"; n=$((n + 1)); done < <(cd "$B" && find . -type f)
    echo "readback: $n files equal the local root's"
    # default's parts by the store's own listing: a single PUT's ETag is the md5
    aws s3api list-objects-v2 --bucket fresh-bc --prefix habitat/fwa/v1/ --query 'Contents[].[Key,ETag]' --output text > "$B.etags"
    python3 -I - "$LNK540_ROOT/manifest.json" "$B.etags" <<'P'
import json, sys
m = json.load(open(sys.argv[1])); e = {}
for l in open(sys.argv[2]):
    k, t = l.rstrip("\n").split("\t"); e[k[len("habitat/fwa/v1/"):]] = t.strip('"')
ent = m["parts"] + m["group_parts"] + m["files"] + [m["dependencies"]]
bad = [x["key"] for x in ent if e.get(x["key"]) != x["md5"]]
print(f"store: {len(ent) - len(bad)} of {len(ent)} manifest entries hold their md5")
sys.exit(1 if bad or not ent else 0)
P
    ;;
  *) echo "usage: publish.sh <seed|build|check|publish|readback>" >&2; exit 2 ;;
esac
