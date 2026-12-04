# Task: Backlog move 32: The first link-owned observation, the Duncan cutthroat (#572)

Batch 42 (#542): the owner's snorkel sighting becomes the first reviewed row of `default`'s
`overrides/observations_link.csv`, which a run reads beside `bcfishobs.observations`. The sighting
(owner, at the plan gate of the last backlog sweep, 2026-12-03): February 2009 (an estimate); Little
Glacier Creek, downstream of the falls, beside the Duncan Reservoir floodplain; a night assessment
by snorkel, told as westslope cutthroat by the red slashes under the jaw; observer Allan Irvine.
Touches: the CSV, `default`'s `config.yaml`, `wsg_species_presence_review.csv`,
`research/species_presence.md`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/presence_check_542/`.

## Decided at the gate

- The row lands before the provincial runs: it moves the `default` family's `config_hash`, so move 17
  waits on this move (owner, 2026-12-03). Waits on move 31 (merged; `RUNBOOK.md`, `CLAUDE.md`).
- Mechanism (decided in the plan, not asked): the checksum and shape checksum of the CSV are written
  into `default`'s `config.yaml` directly, as #472's release did, never through
  `data-raw/regen_provenance.R` (it re-dates both bundles' `rules.yaml` and rewrites three bundles'
  checksums, which would move `bcfishpass`'s `config_hash` too).
- Mechanism: the estimated date is written `2009-02-01` (the column is a `date`), and `notes` says
  "February 2009, an estimate". WCT has no date floor in `default` and no WCT lift rule, so the date moves
  no lift. The row does move WCT access code 2 downstream of it (the segments below it, on its line
  and the lines it joins) and may cut a segment at its measure (WCT's observation parameters: threshold 1,
  buffer 20 m); Phase 3 measures that against a main build. No output token moves.
- The drafted plan had no plan gate in this pane (parked for the coordinator's plan gate); the two
  forks below wait under `## Open decisions`.

## Open decisions

1. The row's species code. The owner identified the fish as westslope cutthroat (WCT). `default`
   marks both WCT and CT present in DUNC and folds no WCT record into CT, so a `WCT` row leaves the
   tracker's DUNC CT row (`present_unsupported`, kept by #515) with no counting record, and a `CT`
   row departs from the identification. Recommended: `WCT`, and the CT row's story says its cell
   rests on the copy and the literature, with the sighting entered as WCT.
2. The place. Which point of Little Glacier Creek below the falls, to the metre, is the owner's to
   confirm if Phase 1 finds more than one candidate position (the Freshwater Atlas line, the falls
   and the floodplain are measured in Phase 1; the row takes the lower reach if the owner leaves it).

## Phase 1: Place the sighting
- [ ] Find Little Glacier Creek's `blue_line_key` in local fwapg (gazetted name, Freshwater Atlas), its
  falls (`falls` and `cabd` in the database) and the reach below them beside the Duncan Reservoir
  floodplain; record the candidates and the chosen `blue_line_key` / `downstream_route_measure`
  in `findings.md`
- [ ] Confirm the line and measure fall in DUNC (`watershed_group_code`), and note the measure's
  distance below the falls

## Phase 2: The reviewed row
- [ ] Add one row to `inst/extdata/configs/default/overrides/observations_link.csv`: key `lnk_000001`,
  species per decision 1, date `2009-02-01`, position from Phase 1, `activity` `snorkel sighting`
  (night), `life_stage` empty, `source` `link survey:` plus a short identifier, `source_ref` the
  reference a reader can check (the owner's account, or the report if there is one), observer
  `Allan Irvine`, `notes` carrying the estimate, the place in words and the identification by
  the jaw slashes, reviewer and review date
- [ ] After the final CSV edit (quote `notes` and `source_ref`, keep the trailing newline), rewrite only
  the entry's `checksum` in `default`'s `config.yaml` by a line replace (byte sha256 of the whole
  file). `shape_checksum` is the hash of the header line and stays `sha256:e10b1147...`; leave
  `synced` as it is or bump it, nothing tests it
- [ ] Tests: the `.lnk_observations_link()` checks pass on the row, `lnk_config_verify` is clean for `default`, and a WCT row moves no token; a test pins the row's key,
  species, date and group; the existing `test-lnk_csv_sync.R` and dictionary tests pass

## Phase 3: Run the checks
- [ ] `data-raw/observations_link_check.R` on local fwapg (the row places, no provincial key to name)
- [ ] Confirm `hist_zones.csv` is in the evidence directory, then `data-raw/wsg_species_presence_check.R --out=data-raw/logs/presence_check_542 --evidence=data-raw/logs/presence_check_402/evidence`
- [ ] Build DUNC under `default` on main and on this branch (two worktrees, scratch schemas; adapt
  `data-raw/logs/observations_link_542/build.sh`, which hard-codes its own worktree paths) and
  diff them as `equal.R` does, in a new `data-raw/logs/observations_link_572/`: list the WCT code 2
  rows and cuts the row moves, no lift, no token; the old CT stand-in trace is no baseline (CT has
  no observation parameters)
- [ ] Run the database-tagged tests once (a `default` load now stages and places the row)

## Phase 4: Tracker, research, docs
- [ ] Edit the DUNC CT story in `wsg_species_presence_review.csv` by hand (the check leaves decided rows
  alone): the sighting is a record, not a note, and states what counts after decision 1
- [ ] `research/species_presence.md`: the Duncan paragraph says the row is entered, with its date and
  place; revise the `**Verified:**` line
- [ ] `RUNBOOK.md` §7 ("Link's own records") and `CLAUDE.md`: a status block with the row, its date,
  and that move 17 reads it; `NEWS.md` bullet; the PR body says `Bump: minor`
- [ ] `/code-check branch`, `/planning-archive`, `/gh-pr-push` (PR body `Closes #572` and `Closes #542`,
  outside any code span)

## Owed at the end (reported, done after merge)

- [ ] The pre-run gate before the next provincial run (`inst/extdata/` changed); `config_hash` moves for
  the `default` family, so earlier builds read as another bundle until re-modelled
- [ ] Tick move 32 in `planning/backlog.md` (`/gh-pr-merge` does it); move 29 and move 17 read the lifted wait

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] The row is read by a build (DUNC), and the presence check reads it
