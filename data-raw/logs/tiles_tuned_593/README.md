# Habitat tiles, `default` against `default_tuned`, on BULK and MORR (link#593)

**Verified:** 2026-12-14 · **Issue:** #593 (after #566's trial) · **Produced by:**
`data-raw/habitat_publish.R` BUILD and PUBLISH, `check.R` (this directory); `readback.txt`
by hand (`aws s3 cp`, `md5`, `aws s3 presign`, `curl` range reads), the commands not kept.

The owner (2026-12-06) asked to see what the tuned thresholds change on the trial's two
groups: both configs as tiles, and a layer of the differences. At the plan gate they chose
`default_tuned`, a rebuild of `default` at the same commit (so every difference is the
config), and the differences as a third PMTiles file with its own contract.

## What is published

At `s3://fresh-bc/habitat-trial/fwa/v1` (private; a browser reads it through a presigned
URL), beside the root's parquet parts and `manifest.json`:

| key | layer | what it is |
|---|---|---|
| `tiles/v1/config=default.pmtiles` | `habitat` | `default`, rebuilt at link 0.107.1; replaces #566's 0.78.2 tiles |
| `tiles/v1/config=default_tuned.pmtiles` | `habitat` | `default_tuned`: knowledge's tuned thresholds, every group on mean annual discharge (wet's, main stems filled) |
| `tiles/diff/v1/default_tuned~default.pmtiles` | `habitat_change` | per segment and species, `<sp>_spawning` and `<sp>_rearing` as +1 (`default_tuned` has it, `default` does not), -1 (the reverse) or 0; `n_gained` and `n_lost` count the cells; segment columns as `habitat` |

The two `habitat` layers follow `inst/extdata/tiles_habitat_v1.yaml`; the change layer
`inst/extdata/tiles_habitat_diff_v1.yaml`. Every segment of both groups is a feature of the
change layer, unchanged ones with zeros, so a map shows what changed by filtering on
`n_gained + n_lost > 0`. Access is not in it: the two configs share the `acc` token, and the
builder refuses if access differs anywhere.

**Grayling.** The `default_tuned` build read GR spawning gradient ≤ 0.0249, width ≥ 3 m,
MAD ≥ 0.2 m³/s, and rearing gradient ≤ 0.0549, width ≥ 1.5 m, MAD ≥ 0.021 m³/s
(`log_parameters_habitat_thresholds`), the same values as `default` at 0.107.1. Neither
BULK nor MORR models grayling, so none of the three files carries a GR column.

## Measurement

| | |
|---|---:|
| segments in each config, BULK + MORR | 71,399 (42,531 + 28,868), none differing in line, measures, order or edge type |
| segments with any change | 13,715 |
| `default` / `default_tuned` / change PMTiles | 20.5 / 20.5 / 19.1 MB |
| BUILD (export of both configs, 2 tiles, change tiles) | 3.0 min (change tiles 0.5 min) |
| read back at z14, cells differing from the database | 0 in each config; 0 in the change layer |
| PUBLISH | 0.4 min |
| downloaded md5 against the manifest | equal for all three |

Kilometres gained and lost under `default_tuned`, both groups (`change_km.csv` by group):
rearing goes down for each of the six species that rear here (CM and PK have none; BT −2,537 km net, ST −1,954, CH −1,180,
CO −947, RB −115, SK −35), spawning goes down for CH, CO, PK, RB, SK and ST and up for BT
(+183) and CM (+157). The model moves with the thresholds (`mad` over wet's discharge for
every group), so a change is the config as a whole, not one threshold.

## The builds

Both from a clean detached worktree of main at `a3e0b879` (0.107.1), fresh 0.58.0, on one
host's local fwapg, into scratch schemas:

- `default` into `zz593_default`, run `20261207_002646-6bd601b4`: the closure of BULK and
  MORR (BULK, MORR, KISP, KLUM, LSKE) plus 8 groups the line rule added. KISP, KLUM and
  LSKE hit the 30 min statement bound in fresh's near-river walk (#487's stall shape), LSKE
  and KLUM while another session's build loaded the database (stall samples in `stall/`); re-modelled under the run with a 90 min
  bound they took 5.5 (KISP), 4.8 (KLUM) and 7.2 min (LSKE), then the run was recomputed over all 13 groups.
- `default_tuned` into `zz593_default_tuned`, run `20261207_033150-174f65e1`: the 8
  line-rule groups seeded from `zz593_default` (`barriers_seed.R`, same `cut-full-top-5
  acc-v9` tokens), then the five closure groups modelled, 43 min.

**The `default` build reads `link_dirty`,** because its run logs were written into the
build worktree's root, which `lnk_stamp()` counts (anything but `data-raw/logs`); the code
was `a3e0b879` unchanged. PUBLISH refused it; the owner published past the refusal with
`LNK_PUBLISH_ALLOW`, whose reason the manifest records (`publish_allowed`).

## Files

- `build.log`: `habitat_publish.R --root=<root> --configs=default:zz593_default,default_tuned:zz593_default_tuned --wsgs=BULK,MORR --tiles --tiles-diff=default_tuned~default --report=data-raw/logs/tiles_tuned_593/report`, into a root seeded from the trial prefix.
- `report/parts.csv`, `report/runs.csv`: the driver's report of the export.
- `check.R`, `check.txt`, `change_km.csv`: each tiles file read at z14 with GDAL's PMTiles
  driver against the schemas, segment by segment, and the change layer against the change
  computed from the two schemas.
- `publish.log`: `LNK_PUBLISH=1 habitat_publish.R --root=<root> --target=s3://fresh-bc/habitat-trial/fwa/v1`.
- `stall/`: the driver's stall samples for KISP, KLUM and LSKE, taken about once a minute
  once each statement had run 10 minutes (columns as RUNBOOK §8d, "A stalled statement leaves
  samples", describes them).
- `readback.txt`: the published manifest's md5s and version ids against the downloaded
  files, a presigned range read (206) and an unsigned one (403) per key.

## Owed

- Tell the Wedzin Kwa webmap (the infrastructure repository) the three keys and layers.
- Drop `zz593_default`, `zz593_default_tuned`, the build and export worktrees and the
  scratch roots, on the owner's word.
- When the trial ends, delete every object version under `habitat-trial/` (no
  noncurrent-expiry rule covers it).
