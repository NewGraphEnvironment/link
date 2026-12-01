"""Phase 2 spike stats (link#335): per zoom, the segments expected (minzoom at
or below it, from the GeoJSONSeq), the distinct segment keys found in the
tiles (read back with GDAL's PMTiles driver), and the tiles' count, largest
size and largest line count (tippecanoe-decode --stats).

Usage: python3 stats.py <label.geojsonseq> <label.pmtiles>
"""
import collections
import hashlib
import json
import math
import subprocess
import sys

seq, pm = sys.argv[1], sys.argv[2]

def units(coords, z):
    """A line's length in tile units (extent 4096) at zoom z, web mercator."""
    k = 4096 * 2 ** z
    pts = [((lon + 180) / 360 * k,
            (1 - math.log(math.tan(math.radians(lat)) +
                          1 / math.cos(math.radians(lat))) / math.pi) / 2 * k)
           for lon, lat in coords]
    return sum(math.dist(a, b) for a, b in zip(pts, pts[1:]))


minzoom = collections.Counter()
short = collections.Counter()  # zoom -> lines in it, under one tile unit there
with open(seq) as f:
    for line in f:
        ft = json.loads(line)
        mz = ft["tippecanoe"]["minzoom"]
        minzoom[mz] += 1
        c = ft["geometry"]["coordinates"]
        for z in range(mz, 15):
            if units(c, z) >= 1:
                break  # longer at every higher zoom
            short[z] += 1

stats = json.loads(subprocess.run(
    ["tippecanoe-decode", "--stats", pm], check=True, capture_output=True,
    text=True).stdout)
tiles = collections.defaultdict(list)
for t in stats:
    tiles[t["zoom"]].append(t)

md5 = hashlib.md5(open(pm, "rb").read()).hexdigest()
print(f"pmtiles md5 {md5}")
print("zoom expected found missing under_1_unit tiles max_kb max_lines")
for z in sorted(tiles):
    expected = sum(n for mz, n in minzoom.items() if mz <= z)
    out = subprocess.run(
        ["ogr2ogr", "-f", "CSV", "/vsistdout/", pm, "-oo", f"ZOOM_LEVEL={z}",
         "-sql", "SELECT blue_line_key, downstream_route_measure FROM habitat"],
        check=True, capture_output=True, text=True).stdout.splitlines()[1:]
    found = len(set(out))
    del out
    sub = short[z]
    ts = tiles[z]
    print(z, expected, found, expected - found, sub, len(ts),
          round(max(t["bytes"] for t in ts) / 1024),
          max(t["layers"]["habitat"]["lines"] for t in ts))
