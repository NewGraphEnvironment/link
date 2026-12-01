# Code-check round 5: #335 (the enumeration of every tiles message by case)

## Checklist read

- code-check-python.md: in full. No heading applies; the diff holds no Python beyond `data-raw/logs/tiles_335/stats.py` (a log helper).
- code-check.md: the prose of the 14 H3s under `## Mechanisms`, table rows skipped. "A guard's scope, escape hatches, and remedies" was re-read in full; its remedies sentence ("A remedy in the error message is code the caller will run, and nothing checks it") is the rule every finding below applies. Not read: the "Rules that stand alone", Security and Spreadsheets headings. None of them names a tool in this diff.
- code-check-r.md, by heading: "`paste()` with a zero-length argument returns length ONE, not zero", "`$` on a list partial-matches…", "`system2(stdout = TRUE)` warns on a non-zero exit…", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`tryCatch()` nests its handlers". About 185 headings not read.
- code-check-spatial.md, by heading: "FWA `upstream_route_measure` misses the next segment's start". About 100 headings not read.
- code-check-shell.md: no heading read. The shell surface is `system2()` with `shQuote()`, which is on the accepted list.

Index, diff and changed files read from file.

## How this round was run

- I read the code at HEAD `1c5cb7fe`: `R/lnk_tiles_build.R` (all of it), `R/lnk_segment_lines.R`, the tiles hunks of `R/lnk_scenario_export.R`, `R/lnk_publish.R` and `R/lnk_catalog.R`, and `data-raw/habitat_publish.R` (all of it). Line numbers below are at HEAD.
- I ran probes in a detached worktree of HEAD, removed afterwards, with `R_LIBS=.rlib-fresh057` and `NOT_CRAN=true`. No database or aws calls.
  - **p1.** `.lnk_tiles_key_version()` on `tiles/v1/…`, `tiles/v12/…`, `segment/x`, `tiles/v1x/a` and `tiles/v99999999999/a` gives `1 12 NA NA NA`. `.lnk_tiles_key_remedy()` gives:
    - v1: the "build them" text;
    - v0: the "earlier" text;
    - v2: the "later" text;
    - a non-tiles key: the "earlier" text.
  - **p2.** The PUBLISH stop message, built with the driver's own expression, for a lost later-version key. It reads "…(a later contract version's key, built by a newer link: publish from that link). LNK_PUBLISH_REPLACE=1 publishes past all of these." (Finding 3.)
  - **p3.** `.lnk_manifest_tiles_lost()` with nothing lost returns `character(0)`; the early return comes before `mapply`.
  - **p4.** `.lnk_manifest_previous_tiles()` with `LNK_PUBLISH_REPLACE=1` set still refuses on a missing `tiles/v0/` file. `grep Sys.getenv R/lnk_scenario_export.R` finds nothing (Finding 2).
  - **p5.** `.lnk_publish_gate(.lnk_publish_refusals(<a dirty tiles entry>))` ends "Re-model them in a dispatch from a clean tree, or set LNK_PUBLISH_ALLOW…" (Finding 4).
  - **p6.** The Rd:
    - `tools::codoc(dir = ".")`: 0 mismatches;
    - `tools::checkDocFiles(dir = ".")`: 0 entries;
    - `roxygen2::roxygenise(roclets = "rd")`: changes no file.

    `man/lnk_tiles_build.Rd` matches the signature, `link_state` included.

## The round 4 fix itself

- **`.lnk_tiles_key_version()`.** The regex is anchored and needs `/` after the digits. A key that does not match returns itself from `sub()`, which the `ifelse()` turns into NA. An overflowing version reads NA, with its warning suppressed. All three of these give NA, and NA falls to the "earlier" branch. Only a hand-edited manifest reaches that branch (every entry's key comes from `.lnk_tiles_key()`), so it is not reachable.
- **`mapply` over a zero-length `lost`.** It is not reached: `return(character(0))` comes first (p3). For `length(lost) >= 1`, `mapply(..., USE.NAMES = FALSE)` simplifies to a character vector of the same length, and `sprintf` pairs the elements.
- **The later-version branch.** The line itself is right. The driver's trailer offers REPLACE anyway (Finding 3).
- **The earlier-version wording against what PUBLISH lets an operator do.** It is wrong in each of its two contexts, in a different half each time. In carry-forward the REPLACE half does nothing (Finding 2). In the lost line the restore half does nothing (Finding 1). Round 4 moved one remedy into a function that both contexts share, but the routes that resolve the case differ by where the message prints. That is the same mechanism one axis over, the axis being {where}.
- **The Rd.** It matches (p6).

## Every tiles message, by case

**Axes.**
- **Key version**, relative to this link's contract version: earlier (E), current (C), later (L), or not a tiles key (N).
- **Config**: named by the export (n) or not named (nn).
- **Where**: BUILD (the tiles build), the export's carry-forward (CF), or PUBLISH (P).

**Cell values.**
- **ok**: the remedy resolves the case.
- **WRONG**: the remedy does not resolve it.
- **—**: the case cannot be reached.

"dev" marks a state only a developer's checkout reaches. The (b)/(c) tables of rounds 3 and 4 stand. This table adds the {where} axis per message.

### Contract and builder (BUILD; a build writes only the current key, so E, L and N are —)

| Message | Line | Cases reaching it | Cell |
|---|---|---|---|
| contract lacks fields / names columns the export lacks / bands order | tiles:17, 23, 32 | dev YAML; a crate column removal (v1 grows only by adding) | ok (dev) |
| contract version N has no released fingerprint | tiles:59 | dev version bump. Reached at BUILD, at CF (contract_stale runs on every re-export) and at P (refusals) | ok (dev, accepted round 4) |
| contract vN is not the one released | tiles:373 | dev edit of YAML, SQL or arguments; C only | ok (dev) |
| link's checkout moved between the caller's read and this build | tiles:382 | a commit during the export; C | ok: BUILD again; fails toward refusal |
| `<table>` exists | tiles:393 | a leftover scratch table of the same pid | ok |
| catalog has no parts for config X | tiles:260 | the export wrote no parts for X; it refuses that earlier | — |
| species codes must be upper-case | tiles:136 | species come from the Hive key the catalog parses | — |
| N segments carry different segment columns | tiles:239 | parts not built together | ok (re-export X) |
| no line from their FWA feature | lines:70 | this database's FWA lacks a feature | ok (diagnostic: the database's FWA) |
| no segments to tile | tiles:244 | every row refused or empty | ok |
| tippecanoe missing, unreadable or too old | tiles:273, 280, 284 | the host | ok |
| tippecanoe failed | tiles:417 | the host | ok |
| checkout or contract changed during the build; build them again | tiles:422 | a commit or edit mid-build | ok |
| could not write | tiles:428 | IO | ok |
| tiles_set: K is missing or not the file its entry describes | tiles:559 | the file was tampered with between build and set | — |
| tiles_set: stale | tiles:574 | sources come from the catalog of the manifest just written | — |
| could not move the manifest into place | tiles:580 | IO | ok |

### Carry-forward (`.lnk_manifest_previous_tiles`, CF; only configs the export does not name)

| Message | Line | E nn | C nn | L nn | N nn | any n |
|---|---|---|---|---|---|---|
| lists K, which is missing or changed (`remedy(K)`) | export:1521 | **WRONG in part** (Finding 2): "restore … at the manifest's version_id" is ok when the root came from the bucket, and there is no version_id when the earlier key was built locally and never published; "drop it with LNK_PUBLISH_REPLACE=1" is WRONG, because the export never reads it (p4) | ok: naming X drops X's entry and rebuilds it. This needs X's persist schema in this database; restoring from the bucket also resolves it | ok: the newer link's BUILD resolves it (its remedy then reads C); so does a restore | — (hand edit) | — (named configs are filtered out first) |
| the manifest in root: …built from other parts… | export:1528 via tiles:471 | — | — (CF reads the same manifest's parts) | — | — | — |
| the manifest in root: …built under another tiles contract (export X again with BUILD --tiles) | export:1528 via tiles:538 | — (skipped) | ok: naming X rebuilds under the pin | — (skipped) | — | — |

### PUBLISH

| Message | Line | E | C | L | N |
|---|---|---|---|---|---|
| the local tree no longer matches its manifest | publish:136 | ok (BUILD again or restore) | ok | ok | — |
| refusal "X: tiles built from a dirty link tree", then the gate's trailer "Re-model them in a dispatch from a clean tree" | lnk_publish:59, 101-107 | **WRONG** (Finding 4) | **WRONG** (Finding 4) | **WRONG** (Finding 4) | — |
| refusal "…built from other parts…" | lnk_publish:63 via tiles:471 | — (hand edit; accepted) | — | — | — |
| refusal "…built under another tiles contract (export X again with BUILD --tiles)" | lnk_publish:64 via tiles:538 | — (skipped) | ok | — (skipped) | — |
| lost, X named by this root's last export: "drops its tiles K (`remedy(K)`)" | tiles:494 in publish:198 | **WRONG in part** (Finding 1): "restore the file" cannot resolve it; REPLACE does. This is the cell every first BUILD of X after a contract bump reaches | ok: build them | ok as a line ("publish from that link"); the trailer offers REPLACE (Finding 3) | — |
| lost, X not in the root (root not seeded) | tiles:494 in publish:198 | ok only through the parts line's "Seed the root"; "restore the file" alone does not | ok | ok (seed or newer link); trailer as in Finding 3 | — |
| redefined: "K would be filled under another tiles contract" | tiles:517 | — (a carried entry is unchanged) | ok (dev, or published under ALLOW; accepted) | — | — |
| the stop's trailer "LNK_PUBLISH_REPLACE=1 publishes past all of these." | publish:208 | ok | ok | **WRONG** (Finding 3) | — |
| K has no VersionId | publish:295 | ok (an unchanged key from the `tiles/` listing) | ok | ok | — |
| the published manifest does not list the local tiles | publish:365 | ok (diagnostic) | ok | ok | — |
| BUILD: the tree does not match its own manifest | publish:424 | ok | ok | ok | — |

`R/lnk_catalog.R` adds no tiles message: only `attr(out, "tiles")`.

## Findings

- **[severity: fragile]** R/lnk_tiles_build.R:107-111 (reached from R/lnk_tiles_build.R:494-495, printed at data-raw/habitat_publish.R:198-208): at PUBLISH, a lost earlier-version key now says "restore the file from the bucket at the manifest's version_id, or drop it with LNK_PUBLISH_REPLACE=1 if no map reads it". The restore half cannot resolve this cell.
  - **How the cell is reached.** After a contract bump to v2, the first `BUILD --configs X --tiles` does three things: it drops X's entries, unlinks `tiles/v*/config=X.pmtiles` (export:1181) and builds v2. PUBLISH then names `tiles/v1/config=X.pmtiles` lost.
  - **Why the restore fails.** `.lnk_manifest_tiles_lost()` compares the live and local *manifests*. Restoring the file into the root adds no manifest entry: `verify_tree` ignores unlisted files, and the next PUBLISH prints the same line. Putting the entry back by hand gives the stale refusal, because X's parts were re-exported.
  - **The only route.** REPLACE. Round 3's wording ("dropping it is LNK_PUBLISH_REPLACE=1's call") was right for this cell. Round 4 moved the carry-forward's route into the shared remedy.
  - **Status.** Latent until a v2 contract exists, and then reached on the first publish after every bump.
  - **Remedy.** Give `.lnk_tiles_key_remedy()` a `where` argument, or keep a remedy per call site. In the lost line, an earlier key is REPLACE's call: X's re-export replaced the parts those tiles describe.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_scenario_export.R:1520-1523 (text from R/lnk_tiles_build.R:107-111): the export's carry-forward refusal for a missing or changed earlier-version key offers "drop it with LNK_PUBLISH_REPLACE=1 if no map reads it". The export never reads that variable, and nothing else in the export does either (`grep Sys.getenv` is empty). Run with it set, the export refuses again with the same text (p4).
  - **The routes that resolve this cell.** Restore the file from the bucket; or name X in the export, which drops X's entry, and then take REPLACE at PUBLISH for the lost line.
  - **A second gap.** The restore half assumes the entry carries a `version_id`. An earlier-version entry built locally by an older link and never published has none.
  - **Status.** Latent until v2.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/habitat_publish.R:206-208: the PUBLISH stop always ends "LNK_PUBLISH_REPLACE=1 publishes past all of these.", including when the only tiles line is a later-version key.
  - **What round 4 intended.** Its fix withholds REPLACE for that case ("not this link's to drop"). Its test (`expect_no_match(got, "LNK_PUBLISH_REPLACE")`) checks the line, not the driver's message.
  - **What an operator sees.** An older link that re-exported X gets "…publish from that link. LNK_PUBLISH_REPLACE=1 publishes past all of these." (p2).
  - **What following it does.** Step 6's stale delete removes `tiles/v<later>/config=X.pmtiles`, a key a newer map reads.
  - **Status.** Latent until v2.
  - **Remedy.** When any lost line names a later-version key, leave the trailer out, or have it say that REPLACE would delete the newer link's tiles.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/lnk_publish.R:57-61, with the trailer at R/lnk_publish.R:101-107: the tiles refusal "X: tiles built from a dirty link tree" carries no remedy of its own. The only remedy the operator is given is the gate's trailer: "Re-model them in a dispatch from a clean tree, or set LNK_PUBLISH_ALLOW…" (p5).
  - **Why that remedy is wrong.** A tiles entry's `link_dirty` is the BUILD checkout's state (`link_state`, habitat_publish.R:399). A dispatch re-models persist schemas, which neither rebuilds nor re-flags the tiles in the root. The remedy that resolves it is to run `BUILD --configs X:<schema> --tiles` from a clean checkout. That is a minutes-long rebuild against a provincial re-model of hours.
  - **Pre-existing shape.** The parts' "exported from a dirty link tree" line has the same trailer and was accepted as pre-existing. This line is new, and it is reachable today at every key version.
  - **Remedy.** Put the remedy in the line itself (as contract_stale does): "(build them again from a clean checkout: BUILD --configs naming 'X', with --tiles)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Verdict

Not clean.

- **Still covered or accepted.** Every row of rounds 3 and 4's (a) and (b) tables. Every BUILD-side message, the contract_stale and redef cells, and the current-version cells of carry-forward and lost.
- **The Rd.** It matches the signature (codoc 0, checkDocFiles 0, roxygen changes nothing).
- **The four findings.** All are remedy cells, and all follow from one mechanism: a remedy chosen by key version, but not by where it prints.
  - Findings 1 to 3 are latent until a v2 contract exists.
  - Finding 4 is reachable now.
