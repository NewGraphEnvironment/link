# Review round 3 (#700, branch diff at 6f0240c1)

Tokens the scripts judge by: nothing differs from rounds 1 and 2.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 headings under Mechanisms; the other headings by title only.
- `code-check-r.md`: 9 headings read, the rest by index line. Read: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "A database driver's value is not a base R type — and it fails twice", "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`identical()` on two reader results tests the reader, not the file", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A CTE used once can re-run for every outer row".
- `code-check-shell.md`: 9 headings read, the rest by index line. Read: "Two bash 3.2 traps under `set -u`", "A destructive setup and its undo must not share one timeout-able command", "An S3 multipart ETag depends on the uploader's part size, so try every size that gives its part count", "`grep -c` prints the count AND exits 1 when it is zero", "A failed `cd` lets every later command run in the directory you were already in", "Put cleanup on the EXIT trap, not RETURN: a shell killed by a signal never runs RETURN", "`for x in $(cmd | grep … || true)` hides a failing `cmd`", "`a && b || c` runs `c` when any step before the `||` fails", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE".
- `code-check-spatial.md`: 4 headings read, the rest by index line. Read: "A name is not a key: `GNIS_NAME` matches features all over BC", "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "A relation between FWA watershed codes is not a place".
- index, diff and changed files read from file

## Findings

- **[severity: bug]** `inst/extdata/review_tiles_v1.yaml:113-119` (the sixth `limits` entry, published in `keys.json`) and `inst/extdata/review_segment_v1.yaml:46-49` — this sentence was changed by rounds 1 and 2, and it is still wrong. The tuned side will not leave out "the largest 11 km of the Elk River". Both sides also draw the known-habitat list (`overrides/user_habitat_classification.csv`), whatever the thresholds say, and one row of it (stream 356570562, 5,665 to 16,492 m, spawning and rearing both 1) covers that stretch.
  - Measured with `default_tuned_review`'s own override table and range rule (`contain_round`), on the 2026-11-03 cuts: 10.8 km of accessible stream is above 59.15 m³/s, and all 10.8 km is known spawning.
  - A real tuned build of ELKR agrees (`zz480_default_tuned`, 2026-12-05): it draws spawning on 10.6 of the 10.8 km. `proof.R`'s own `wct_spawning.csv`, run on that build against the published `default`, gives "flow over the maximum" one segment, 0.26 km, and "flow under the minimum" 263 km.
  - "About 290 km" of small streams is high for the same reason. Of the 287 km `default` draws under 0.164 m³/s, 22 km is known habitat and stays, leaving about 265.
  - The published map would tell a reader that a reach is missing which both sides draw. Drop the 11 km clause, and take the small-stream figure from `wct_spawning.csv` after the build. `test-lnk_review_tiles.R` pins only the sentence's opening words, so it will not notice. No build reads these two files, so this does not hold up the builds.
  - The same omission reaches `review_segment_v1.yaml:36-37`, "open since link#700 on the 85 km of the Elk River above 40 m3/s": 10.8 of the 85 km were already drawn as rearing from the list, so the change opens about 74.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A proxy is not the property"

## The mechanism, and where it reaches

**The mechanism.** A result is re-derived from part of what makes it, and the part left out agrees by accident, so the derivation looks confirmed. Round 1's check took nearness for connection. The limits sentence took the threshold rule for the drawn flag. Rounds 1 and 2 both re-measured that sentence by applying the rule and so confirmed each other; neither read a flag from a tuned build. The README sentence took the filled cells for the whole row.

### Checks: was each one seen to fail

`proof.R` was run from a copy, on standing builds. For `parent` only the schemas and groups were changed. For `review`, one December tuned build stood in for both sides, with the new rule's gains written into the copy's own flags and the discharge read again.

| check | verdict |
|---|---|
| `proof.R --compare=parent`, all 13 checks | pass on SETN's published pair, in 20 s |
| spawning on an unchanged gradient | seen to fail: `--alter=spawn` gives 1 on an unchanged gradient, exit 1. The premise holds on real data: 545 spawning differences outside sockeye and kokanee, none on an unchanged gradient; kokanee has 2, so its exemption is needed |
| one commit and fresh; tokens; inputs; limits; segments (parent) | seen to fail, on BULK's 2026-12-07 build against the published one |
| gradient; access; barriers; `no accessible flag differs` (parent) | not seen to fail. Access and barriers use the same two-way comparison as segments, which was |
| builds finished under the right config; limits (review) | seen to fail on builds that do not fit |
| `gained: every gain passes the tuned limits` | seen to fail: `--alter=gain`, 1 of 1,964 |
| `gained: every other gain touches`, `lost`, `mapping`, `discharge was kept` | not seen to fail. Each reads a count that a wrong flag moves; round 1 shows the first two can |
| `--alter=elkr` and `--alter=pine` | seen to fail, each on its own check: one bull trout rearing segment in ELKR, one in the group standing in for PINE |
| `check_export.R`, the four groups against the live parts | query run on the cached live parts: 0 differences on 29 columns, and 1 each way with one flag flipped |
| `cuts.R`, the other checks of `check_export.R` | not run. They need the builds, or are #690's unchanged |
| a proof that stops on an error | leaves no `verdict.csv`, so `check_export.R` refuses |

### Sentences that state a cause, a quantity or a consequence

| sentence | verdict |
|---|---|
| the 11 km and 290 km of cutthroat spawning (both contracts) | wrong, above |
| 85 km open since #700 (`review_segment_v1.yaml`) | imprecise, above |
| 1,276 of 78,273 km have no segment | right: 1,276.2 of 78,273.2 |
| little cutthroat rearing drawn above 20 % | right, known habitat included: 5.7 km of accessible stream at 20 to 25 % passes the minimum, and at most 1.7 km of known rearing is above 20 % |
| no grayling drawn in ELKR | right: access is 0 on every segment, and the known-habitat list has no grayling row there |
| no grade because the curve predicts no better than no rule; six groups; steelhead above 60 m³/s | not measured again; round 2 read the sources |
| the four groups' flags do not change; every other species equal (`config.yaml`, README) | right by the config: two WCT cells differ. `proof.R` tests it |
| README: the script refuses a key no longer underpowered; the 40 m³/s limit comes back unless `open_cells` names WCT | right by the code |
| `thresholds_knowledge_fill.R`'s header: fills one key and opens its maximum; without the option nothing moves | right: both files come out byte for byte the committed ones |
| `proof.R`'s header and comments on what an unchanged gradient fixes | right, above. The known-habitat list is the same in both builds, so it makes no difference between them |
| `run.sh`'s header: what each step reads and seeds | agrees with the schemas: 27 seeded groups with 2 load records each, and the four groups' newest builds in all three schemas at one commit |

## Checked, and nothing found

- **`run.sh` against #690's.** Every driver option it passes exists. The step order gives each build what it reads, and `barriers_seed.R` takes one export folder for both targets.
- **The known-habitat list and the proof.** Its flags are in both builds, so it can make neither a gain nor a loss.
- **Private text:** looked for hosts, addresses, home paths, credentials and client names while reading the diff; nothing beyond what round 1 reports.
