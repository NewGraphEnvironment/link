#!/usr/bin/env bash
# readback.sh — read the published trial back (link#711).
#
#   readback.sh list <prefix> <out file>
#       every object under a prefix: key, ETag, last modified. Taken of the
#       2026-12-19 trial before and after the publish, which must be the same.
#   readback.sh check <export prefix> <layer prefix> <out dir>
#       download every object; hold each the manifest lists to its md5, and each
#       the layer's receipt lists to its sha256; refuse one listed and absent or
#       present and unlisted; and require 403 for an unsigned request for the
#       manifest and each tiles, table and layer file.
# Prefixes are s3://<bucket>/<path>. Exits 1 on any difference.
set -euo pipefail
split() { local r=${1#s3://}; B=${r%%/*}; K=${r#*/}; [ -n "$B" ] && [ -n "$K" ] && [ "$K" != "$r" ] || { echo "not s3://<bucket>/<path>: $1" >&2; exit 2; }; }
case "${1:-}" in
list)
  split "$2"
  aws s3api list-objects-v2 --bucket "$B" --prefix "$K/" --query 'Contents[].[Key,ETag,LastModified]' --output text | LC_ALL=C sort > "$3"
  [ -s "$3" ] && ! grep -qx None "$3" || { echo "no object under $2" >&2; exit 1; }
  echo "$(wc -l < "$3" | tr -d ' ') objects under $2" ;;
check)
  D=$(mktemp -d "${TMPDIR:-/tmp}/readback.XXXXXX"); trap 'rm -rf "${D:?}"' EXIT
  aws s3 cp --recursive --only-show-errors "$2/" "$D/export/"
  aws s3 cp --recursive --only-show-errors "$3/" "$D/layer/"
  python3 -I - "$D" "$2" "$3" <<'PY' | tee "$4/readback.txt"
import hashlib, json, os, sys, urllib.error, urllib.request
d, export, layer = sys.argv[1:4]
bad = []
def digest(p, a):
    h = hashlib.new(a)
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()
def listed(x, out):
    # every object a manifest names is a dict with a key and an md5; `sources`
    # repeats parts named elsewhere
    if isinstance(x, dict):
        if isinstance(x.get('key'), str) and isinstance(x.get('md5'), str):
            out.setdefault(x['key'], set()).add(x['md5'])
        for v in x.values():
            listed(v, out)
    elif isinstance(x, list):
        for v in x:
            listed(v, out)
    return out
def present(root):
    return {os.path.relpath(os.path.join(p, f), root) for p, _, fs in os.walk(root) for f in fs}
root = os.path.join(d, 'export')
m = json.load(open(os.path.join(root, 'manifest.json')))
want = listed(m, {})
have = present(root) - {'manifest.json'}
bad += [f'listed, not there: {k}' for k in sorted(set(want) - have)]
bad += [f'there, not listed: {k}' for k in sorted(have - set(want))]
n = 0
for k in sorted(have & set(want)):
    if want[k] == {digest(os.path.join(root, k), 'md5')}:
        n += 1
    else:
        bad.append(f'md5 differs: {k}')
print(f'{export}: {n} of {len(want)} listed objects downloaded with the md5 the manifest gives, and manifest.json')
root = os.path.join(d, 'layer')
r = json.load(open(os.path.join(root, 'receipt.json')))
parts = r['result']['parts']
if present(root) != set(parts) | {'receipt.json'}:
    bad.append('the layer holds other files than its receipt lists')
for k, v in parts.items():
    ok = digest(os.path.join(root, k), 'sha256') == v['sha256']
    print(f'{layer}/{k}: sha256 {"equal" if ok else "DIFFERS"}')
    if not ok:
        bad.append(f'sha256 differs: {k}')
def unsigned(url):
    b, k = url[len('s3://'):].split('/', 1)
    try:
        return urllib.request.urlopen(f'https://{b}.s3.amazonaws.com/{k}', timeout=30).status
    except urllib.error.HTTPError as e:
        return e.code
keys = [f'{export}/manifest.json'] + [f'{export}/{k}' for k in sorted(want) if k.startswith(('tiles/', 'rollup/'))]
keys += [f'{layer}/{k}' for k in sorted(parts)] + [f'{layer}/receipt.json']
st = {u: unsigned(u) for u in keys}
bad += [f'unsigned request answered {c}: {u}' for u, c in st.items() if c != 403]
print(f'unsigned requests refused with 403: {sum(c == 403 for c in st.values())} of {len(st)}')
print('\n'.join(['FAIL'] + bad) if bad else 'OK')
sys.exit(1 if bad else 0)
PY
  ;;
*) echo "usage: readback.sh list|check ..." >&2; exit 2 ;;
esac
