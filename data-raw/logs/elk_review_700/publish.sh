#!/usr/bin/env bash
# publish.sh — #700: add default_tuned_review to the live habitat export.
# Adapted from data-raw/logs/rearing_limits_690/publish.sh.
#
# Usage: LNK700_REPO=<clean build worktree> LNK700_ROOT=<dir outside any checkout> \
#   LNK700_OUT=<dir> LNK700_PROOF=<proof.R's --out> R_LIBS=<lib with the pinned fresh> <bash 5.1+> publish.sh <seed|build|check|publish|readback>
#   seed      copy the live root (every config it holds) to LNK700_ROOT
#   build     export the five groups into it, then check_export.R
#   check     check_export.R alone, on a root already built
#   publish   refuses unless the live manifest is still the seeded one, then
#             LNK_PUBLISH=1. The issue's step 2 covers it
#   readback  the published manifest and parts against the local root
# PUBLISH puts every segment part again, those of the other configs included, with
# the same bytes.
set -euo pipefail
: "${LNK700_REPO:?}" "${LNK700_ROOT:?}" "${LNK700_OUT:?}" "${LNK700_PROOF:?}" "${R_LIBS:?}"
export R_LIBS
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
T=s3://fresh-bc/habitat/fwa/v1
C=default_tuned_review
mkdir -p "$LNK700_ROOT" "$LNK700_OUT"
cd "$LNK700_REPO"
[ -z "$(git status --porcelain -- . ':(exclude)data-raw/logs')" ] || { echo "REFUSE: $LNK700_REPO is not clean" >&2; exit 1; }
live_md5() { aws s3 cp --only-show-errors "$T/manifest.json" "$LNK700_OUT/live_now.json" && md5 -q "$LNK700_OUT/live_now.json"; }

# A verdict is of one root: whatever changes or rechecks the root drops it first.
case "${1:-}" in seed | build | check) rm -f "$LNK700_OUT/export_verdict.txt" ;; esac
case "${1:-}" in
  seed)
    aws s3 sync --only-show-errors --delete "$T" "$LNK700_ROOT"
    cp "$LNK700_ROOT/manifest.json" "$LNK700_OUT/seeded.json"
    [ "$(live_md5)" = "$(md5 -q "$LNK700_OUT/seeded.json")" ] || { echo "REFUSE: the live manifest moved during the copy; seed again" >&2; exit 1; }
    echo "seeded: $(md5 -q "$LNK700_OUT/seeded.json")" ;;
  build)
    Rscript data-raw/habitat_publish.R --root="$LNK700_ROOT" --configs="$C:fresh_$C" \
      --wsgs=BULK,ELKR,MORR,PINE,SETN --report="$LNK700_OUT/report"
    "$BASH" "$HERE/publish.sh" check ;;
  check)
    # The build rewrote the root's dependency map, so the live one is read again.
    K=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["dependencies"]["key"])' "$LNK700_OUT/seeded.json")
    aws s3 cp --only-show-errors "$T/$K" "$LNK700_OUT/live_dependencies.parquet"
    Rscript "$HERE/check_export.R" --root="$LNK700_ROOT" --seeded="$LNK700_OUT/seeded.json" \
      --deps="$LNK700_OUT/live_dependencies.parquet" --proof="$LNK700_PROOF" --out="$LNK700_OUT" ;;
  publish)
    [ "$(cat "$LNK700_OUT/export_verdict.txt")" = "pass $(md5 -q "$LNK700_ROOT/manifest.json")" ] ||
      { echo "REFUSE: check_export.R has not passed on this root" >&2; exit 1; }
    [ "$(live_md5)" = "$(md5 -q "$LNK700_OUT/seeded.json")" ] || { echo "REFUSE: the live manifest is not the seeded one; seed and build again" >&2; exit 1; }
    LNK_PUBLISH=1 Rscript data-raw/habitat_publish.R --root="$LNK700_ROOT" --target="$T" ;;
  readback)
    B="$LNK700_OUT/readback"; mkdir -p "$B"
    aws s3 sync --only-show-errors --delete "$T" "$B" --exclude '*' --include manifest.json --include "*config=$C/*" --include 'dependencies/*'
    cmp "$B/manifest.json" "$LNK700_ROOT/manifest.json" && echo "manifest: the local root's, byte for byte"
    n=0; while IFS= read -r f; do cmp "$B/$f" "$LNK700_ROOT/$f"; n=$((n + 1)); done < <(cd "$B" && find . -type f)
    echo "readback: $n files equal the local root's"
    # the other configs' parts by the store's own listing: a single PUT's ETag is the md5
    aws s3api list-objects-v2 --bucket fresh-bc --prefix habitat/fwa/v1/ --query 'Contents[].[Key,ETag]' --output text > "$B.etags"
    python3 -I - "$LNK700_ROOT/manifest.json" "$B.etags" <<'P'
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
