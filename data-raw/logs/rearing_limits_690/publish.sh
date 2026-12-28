#!/usr/bin/env bash
# publish.sh — #690: replace default_tuned_parent in the live habitat export.
#
# Usage: LNK690_REPO=<clean build worktree> LNK690_ROOT=<dir outside any checkout> \
#   LNK690_OUT=<dir> LNK690_PROOF=<proof.R's two folders> R_LIBS=<lib with the pinned fresh> <bash 5.1+> publish.sh <seed|build|check|publish|readback>
#   seed      copy the live root (every config it holds) to LNK690_ROOT
#   build     export the four groups into it, then check_export.R
#   check     check_export.R alone, on a root already built
#   publish   refuses unless the live manifest is still the seeded one, then
#             LNK_PUBLISH=1. Outward-facing: run it on the owner's word only
#   readback  the published manifest and parts against the local root
# PUBLISH puts every segment part again, default's included, with the same bytes.
set -euo pipefail
: "${LNK690_REPO:?}" "${LNK690_ROOT:?}" "${LNK690_OUT:?}" "${LNK690_PROOF:?}" "${R_LIBS:?}"
export R_LIBS
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
T=s3://fresh-bc/habitat/fwa/v1
C=default_tuned_parent
mkdir -p "$LNK690_ROOT" "$LNK690_OUT"
cd "$LNK690_REPO"
[ -z "$(git status --porcelain -- . ':(exclude)data-raw/logs')" ] || { echo "REFUSE: $LNK690_REPO is not clean" >&2; exit 1; }
live_md5() { aws s3 cp --only-show-errors "$T/manifest.json" "$LNK690_OUT/live_now.json" && md5 -q "$LNK690_OUT/live_now.json"; }

# A verdict is of one root: whatever changes or rechecks the root drops it first.
case "${1:-}" in seed | build | check) rm -f "$LNK690_OUT/export_verdict.txt" ;; esac
case "${1:-}" in
  seed)
    aws s3 sync --only-show-errors --delete "$T" "$LNK690_ROOT"
    cp "$LNK690_ROOT/manifest.json" "$LNK690_OUT/seeded.json"
    [ "$(live_md5)" = "$(md5 -q "$LNK690_OUT/seeded.json")" ] || { echo "REFUSE: the live manifest moved during the copy; seed again" >&2; exit 1; }
    echo "seeded: $(md5 -q "$LNK690_OUT/seeded.json")" ;;
  build)
    Rscript data-raw/habitat_publish.R --root="$LNK690_ROOT" --configs="$C:fresh_$C" \
      --wsgs=BULK,MORR,PINE,SETN --report="$LNK690_OUT/report"
    "$BASH" "$HERE/publish.sh" check ;;
  check)
    # The build rewrote the root's dependency map, so the live one is read again.
    K=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["dependencies"]["key"])' "$LNK690_OUT/seeded.json")
    aws s3 cp --only-show-errors "$T/$K" "$LNK690_OUT/live_dependencies.parquet"
    Rscript "$HERE/check_export.R" --root="$LNK690_ROOT" --seeded="$LNK690_OUT/seeded.json" \
      --deps="$LNK690_OUT/live_dependencies.parquet" --proof="$LNK690_PROOF" --out="$LNK690_OUT" ;;
  publish)
    [ "$(cat "$LNK690_OUT/export_verdict.txt")" = "pass $(md5 -q "$LNK690_ROOT/manifest.json")" ] ||
      { echo "REFUSE: check_export.R has not passed on this root" >&2; exit 1; }
    [ "$(live_md5)" = "$(md5 -q "$LNK690_OUT/seeded.json")" ] || { echo "REFUSE: the live manifest is not the seeded one; seed and build again" >&2; exit 1; }
    LNK_PUBLISH=1 Rscript data-raw/habitat_publish.R --root="$LNK690_ROOT" --target="$T" ;;
  readback)
    B="$LNK690_OUT/readback"; mkdir -p "$B"
    aws s3 sync --only-show-errors --delete "$T" "$B" --exclude '*' --include manifest.json --include "*config=$C/*" --include 'dependencies/*'
    cmp "$B/manifest.json" "$LNK690_ROOT/manifest.json" && echo "manifest: the local root's, byte for byte"
    n=0; while IFS= read -r f; do cmp "$B/$f" "$LNK690_ROOT/$f"; n=$((n + 1)); done < <(cd "$B" && find . -type f)
    echo "readback: $n files equal the local root's"
    # default's parts by the store's own listing: a single PUT's ETag is the md5
    aws s3api list-objects-v2 --bucket fresh-bc --prefix habitat/fwa/v1/ --query 'Contents[].[Key,ETag]' --output text > "$B.etags"
    python3 -I - "$LNK690_ROOT/manifest.json" "$B.etags" <<'P'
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
