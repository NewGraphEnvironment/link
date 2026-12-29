"""Check what the weekly sync's `compare` job hands over, then write it into this checkout.

Run by the `commit` job of .github/workflows/sync-bcfishpass-csvs.yml, which holds the
write token and installs nothing: standard library only, run as `python3 -I`.

    sync_bcfishpass_csvs_verify.py --handed DIR --kind KIND --summary-out FILE
                                   [--tree DIR] [--fetch-root DIR]

--handed      the downloaded artifact: flat files, each named for its path in the
              repo with "/" written as "__", plus `drift_kind` and `summary.md`
--kind        the kind the `compare` job reported; the artifact's must equal it
--tree        this checkout (default "."), still as the base branch has it
--fetch-root  a folder read in place of the bucket (tests only)

It fetches the copies and log.json again itself, and answers one of two ways:

- Refuses (exit 1, nothing written) when what it was handed contradicts itself: a path
  that is not a copy, a bundle's config.yaml or the run ledger; a copy whose checksum is
  not the one its config.yaml records; a config.yaml that differs from this checkout's in
  anything but the four provenance fields of a handed copy; a new ledger row that is not
  this sync's own, or more than one.
- Otherwise writes the handed files, prints the kind to act on (byte, review or shape)
  and writes the pull request's text to --summary-out. The kind is the worst of the one
  handed over and what it finds: a handed copy that differs from its own fetch, or one
  with no rows or more than 5 fewer, is `review`; a first line that moved is `shape`.

Which files are copies is read from this checkout's config.yaml, never the handed one.
"""
import argparse
import csv
import datetime
import hashlib
import http.client
import io
import json
import os
import re
import sys
import time
import urllib.request

PREFIX = "https://fresh-bc.s3.us-west-2.amazonaws.com/bcfishpass"
SOURCE = "https://github.com/smnorris/bcfishpass"
BUNDLES = ("inst/extdata/configs/bcfishpass", "inst/extdata/configs/default")
LEDGER = "data-raw/logs/bcfp_baselines.csv"
KINDS = ("byte", "review", "shape")  # mildest first
FIELDS = ("upstream_sha", "synced", "checksum", "shape_checksum")
ROWS_MAX_LOST = 5  # .lnk_sync_rows_max_lost in R/lnk_csv_sync.R


def refuse(why):
    sys.exit("REFUSED: " + why)


def sha256(data):
    return "sha256:" + hashlib.sha256(data).hexdigest()


def shape(data):
    """The first line's fingerprint, as shape_fingerprint() in sync_bcfishpass_csvs.R."""
    if data.startswith(b"\xef\xbb\xbf"):
        data = data[3:]
    first = data.split(b"\n", 1)[0].replace(b"\0", b"")
    return sha256(first.rstrip(b" \t\r\v\f")) if first else "NA"


def rows(data):
    """Data rows as CSV records, as .lnk_sync_rows() in R/lnk_csv_sync.R."""
    csv.field_size_limit(sys.maxsize)
    # Python before 3.11 refuses a NUL in a CSV.
    text = data.decode("utf-8-sig", errors="replace").replace("\0", "")
    records = [r for r in csv.reader(io.StringIO(text, newline="")) if r]
    return max(len(records) - 1, 0)


def provenance(lines, name):
    """{file: {field: (line number, value)}} of a config.yaml's `provenance:` block.

    Reads the one layout these files use and refuses anything else.
    """
    if lines.count("provenance:") != 1:
        refuse(name + ": not exactly one provenance block")
    out, entry = {}, None
    for i in range(lines.index("provenance:") + 1, len(lines)):
        line = lines[i]
        if line == "" and i == len(lines) - 1:
            break
        key = re.fullmatch(r"  ([A-Za-z0-9_./-]+):", line)
        field = re.fullmatch(r"    ([a-z_]+): (\S(?:.*\S)?)", line)
        if key and key[1] not in out:
            entry = out[key[1]] = {}
        elif field and entry is not None and field[1] not in entry:
            value = field[2]
            if re.fullmatch(r"'[^']*'", value):
                value = value[1:-1]
            elif value[0] in "'\"&*!|>%@`{[#?-" or ": " in value:
                refuse("%s line %d: a value this reader does not know" % (name, i + 1))
            else:
                value = re.split(r"\s+#", value)[0]  # YAML starts a comment there
            entry[field[1]] = (i, value)
        else:
            refuse("%s line %d: a line this reader does not know" % (name, i + 1))
    return out


def copies(prov, name):
    """{file: bucket key} of the entries the sync keeps as copies."""
    out = {}
    for rel, entry in prov.items():
        if entry.get("source", (0, ""))[1] != SOURCE:
            continue
        upstream = entry.get("path", (0, ""))[1].rsplit("/", 1)[-1]
        if not re.fullmatch(r"overrides/[A-Za-z0-9_]+\.csv", rel) or \
                not re.fullmatch(r"[A-Za-z0-9_]+\.csv", upstream):
            refuse("%s: %s is not a copy this script can place" % (name, rel))
        if any(f not in entry for f in FIELDS):
            refuse("%s: %s lacks a provenance field" % (name, rel))
        out[rel] = "csvs/" + upstream
    return out


def fetch(key, root):
    if root:
        with open(os.path.join(root, key), "rb") as f:
            return f.read()
    for attempt in (1, 2, 3):
        try:
            with urllib.request.urlopen(PREFIX + "/" + key, timeout=60) as r:
                return r.read()
        except (OSError, http.client.HTTPException) as e:
            if attempt == 3:
                refuse("fetch of %s failed (%s)" % (key, e))
            time.sleep(5 * attempt)


def read(path):
    with open(path, "rb") as f:
        return f.read()


def read_handed(folder, allowed):
    """{path in the repo: bytes}. A name is looked up in `allowed`, never made a path."""
    out = {}
    for item in os.scandir(folder):
        if item.is_symlink() or not item.is_file(follow_symlinks=False):
            refuse("handed %r is not a regular file" % item.name)
        if item.name not in allowed:
            refuse("handed %r is not a file the sync writes" % item.name)
        out[allowed[item.name]] = read(item.path)
    return out


def run_days():
    """Today and yesterday in UTC: `compare` may have started before midnight."""
    now = datetime.datetime.now(datetime.timezone.utc).date()
    return [(now - datetime.timedelta(days=d)).isoformat() for d in (0, 1)]


def config_check(name, base, handed, prov, handed_copies):
    """Refuse a handed config.yaml unless only the handed copies' four fields moved, and
    each says what its copy is. Returns the upstream_sha values it writes."""
    old, new = base.split(b"\n"), handed.split(b"\n")
    if len(old) != len(new):
        refuse(name + ": the handed file has another number of lines")
    expect = {}
    for rel, data in handed_copies.items():
        entry = prov[rel]
        expect[entry["checksum"][0]] = re.escape("    checksum: " + sha256(data))
        expect[entry["shape_checksum"][0]] = re.escape("    shape_checksum: " + shape(data))
        expect[entry["upstream_sha"][0]] = "    upstream_sha: [0-9a-f]{7}"
        expect[entry["synced"][0]] = "    synced: (%s)" % "|".join(run_days())
    for i, line in enumerate(new):
        if i in expect:
            if not re.fullmatch(expect[i].encode(), line):
                refuse("%s line %d does not describe the handed copy" % (name, i + 1))
        elif line != old[i]:
            refuse("%s line %d changed, and no handed copy explains it" % (name, i + 1))
    return {new[prov[rel]["upstream_sha"][0]].decode().split(": ")[1] for rel in handed_copies}


def ledger_check(base, handed, kind):
    """Refuse a ledger that is not this checkout's rows plus the one row the sync appends in
    a week of this kind. Returns that row's build: (version, completion date, commit id).

    Each column has a pattern, and none lets a quote through, so a row is its fields split at
    commas to any CSV reader."""
    added = handed[len(base):]
    if not handed.startswith(base) or added.count(b"\n") != 1 or not added.endswith(b"\n"):
        refuse(LEDGER + ": not this checkout's rows plus one")
    # The sync notes the kind it found; a week held later, for its tests, carries none.
    noted = {"byte": "", "review": "(?:; REVIEW)?", "shape": "; SHAPE"}[kind]
    columns = {
        "run_started_pdt": "[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}",
        "host": "[A-Za-z0-9_.-]+",
        "run_label": "csv-sync-(?:%s)" % "|".join(d.replace("-", "") for d in run_days()),
        "link_schema": "n/a",
        "bcfp_model_run_id": "[0-9]*",
        "bcfp_model_version": "[A-Za-z0-9_.-]+",
        "bcfp_date_completed": "[0-9A-Za-z:.+ -]+",
        "notes": "auto-append by csv-sync; head_sha=[0-9a-f]{7}" + noted,
    }
    if base.split(b"\n", 1)[0].decode("utf-8") != ",".join(columns):
        refuse(LEDGER + ": this checkout's columns are not the ones this script knows")
    row = added.decode("utf-8", errors="replace")[:-1].split(",")
    if len(row) != len(columns):
        refuse(LEDGER + ": the new row has another number of columns")
    row = dict(zip(columns, row))
    for column, pattern in columns.items():
        if not re.fullmatch(pattern, row[column]):
            refuse("%s: the new row's %s is not one the sync writes" % (LEDGER, column))
    sha = re.search("head_sha=([0-9a-f]{7})", row["notes"])[1]
    return row["bcfp_model_version"], row["bcfp_date_completed"], sha


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--handed", required=True)
    ap.add_argument("--kind", required=True)
    ap.add_argument("--summary-out", required=True)
    ap.add_argument("--tree", default=".")
    ap.add_argument("--fetch-root")
    args = ap.parse_args()

    # What this checkout says, before anything handed over is read.
    configs, provs, targets, allowed = {}, {}, {}, {}
    for bundle in BUNDLES:
        name = bundle + "/config.yaml"
        configs[bundle] = read(os.path.join(args.tree, name))
        provs[bundle] = provenance(configs[bundle].decode("utf-8").split("\n"), name)
        targets[bundle] = copies(provs[bundle], name)
        for path in [name] + [bundle + "/" + rel for rel in targets[bundle]]:
            allowed[path.replace("/", "__")] = path
    allowed[LEDGER.replace("/", "__")] = LEDGER
    ledger = read(os.path.join(args.tree, LEDGER))

    handed = read_handed(args.handed, dict(allowed, **{"drift_kind": "drift_kind",
                                                       "summary.md": "summary.md"}))
    needed = ["drift_kind", "summary.md", LEDGER] + [b + "/config.yaml" for b in BUNDLES]
    for path in needed:
        if path not in handed:
            refuse("nothing handed over for " + path)
    kind = handed.pop("drift_kind").decode("ascii", errors="replace").strip()
    summary = handed.pop("summary.md").decode("utf-8", errors="replace")
    if kind != args.kind or kind not in KINDS:
        refuse("the handed kind %r is not the reported %r" % (kind, args.kind))

    # Does what was handed over agree with itself?
    version, completed, sha = ledger_check(ledger, handed[LEDGER], kind)
    shas, got = {sha}, {}
    for bundle in BUNDLES:
        got[bundle] = {rel: handed[bundle + "/" + rel] for rel in targets[bundle]
                       if bundle + "/" + rel in handed}
        shas |= config_check(bundle + "/config.yaml", configs[bundle],
                             handed[bundle + "/config.yaml"], provs[bundle], got[bundle])
    if len(shas) != 1:
        refuse("the handed files name %d upstream commits, not one" % len(shas))
    if kind == "byte" and not any(got.values()):
        refuse("a byte week with no changed copy")

    # Does it agree with the bucket, read again here?
    held = {"review": [], "shape": []}
    log = json.loads(fetch("log.json", args.fetch_root))
    head = log.get("head_sha")
    if not isinstance(head, str) or not re.fullmatch(r"[0-9a-f]{7,40}", head):
        refuse("head_sha in log.json is not a commit id")
    if (version, completed, sha) != (log.get("model_version"), log.get("date_completed"), head[:7]):
        held["review"].append("the week is recorded as upstream `%s`, and the bucket's build is "
                              "now another one, `%s`; run the sync again" % (sha, head[:7]))
    fetched = {key: fetch(key, args.fetch_root)
               for key in sorted({k for t in targets.values() for k in t.values()})}
    for bundle in BUNDLES:
        for rel, key in targets[bundle].items():
            label = "`%s` %s" % (os.path.basename(bundle), rel)
            entry, own = provs[bundle][rel], fetched[key]
            copy = got[bundle].get(rel)
            if copy is None and sha256(own) == entry["checksum"][1]:
                continue
            if copy is None:
                held["review"].append("%s changed in the bucket (`%s`) and was not handed "
                                      "over; run the sync again" % (label, sha256(own)))
            elif copy != own:
                held["review"].append("%s was handed over as `%s`, and the bucket now holds "
                                      "`%s`; run the sync again" % (label, sha256(copy), sha256(own)))
            seen = [own] if copy is None else [copy, own]
            if any(shape(d) != entry["shape_checksum"][1] for d in seen):
                held["shape"].append(label + ": the first line moved")
            old = rows(read(os.path.join(args.tree, bundle, rel)))
            new = min(rows(d) for d in seen)
            if new == 0 or old - new > ROWS_MAX_LOST:
                held["review"].append("%s: %d rows, where the copy on main has %d"
                                      % (label, new, old))
    for k in ("review", "shape"):
        if held[k]:
            kind = max(kind, k, key=KINDS.index)

    for path, data in handed.items():
        with open(os.path.join(args.tree, path), "wb") as f:
            f.write(data)
    reasons = held["shape"] + held["review"]
    if reasons:
        title, _, rest = summary.partition("\n")
        summary = "\n".join([title, "", "## Held by the commit job", ""]
                            + ["- " + r for r in reasons] + [rest])
    with open(args.summary_out, "w", encoding="utf-8") as f:
        f.write(summary)
    for r in reasons:
        print("held: " + r, file=sys.stderr)
    print(kind)


if __name__ == "__main__":
    main()
