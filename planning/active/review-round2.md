# Code-check round 2: branch 601-backlog-move-37-a-minimal-network-bundle (c53bfc39...HEAD, through ef3f960d)

## Checklist read

- code-check-python.md: in full (no rule applies; the diff holds no Python).
- code-check-r.md: by heading. Read: "A `data-raw/` script must load the source tree, not the installed package"; "A `skip_if_not()` skips only its own `test_that()` block"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; plus the index lines for `on.exit()` (accepted by convention), `$` partial matching and `paste()` zero-length (5 sections read; the rest, roughly 185 headings, not read: none names a tool or shape this diff uses).
- code-check-shell.md: by heading, index lines only for the shapes run.sh uses (`cd … || exit 1` in a subshell, `rc=$?` after a subshell, `$(…) || n=NA`, two `local` statements, `set -uo pipefail` without `-e`); none of their failure shapes is present, so no section read in full (~110 headings not read).
- code-check-spatial.md: no heading names a tool or shape this diff uses; none read.
- code-check.md: the prose of every H3 under `## Mechanisms` read, table rows and evidence blocks skipped; no heading under "Rules that stand alone" read.

## What was checked

- **Round 1's first fix (km_change.csv's producer):** measure.R section 6 was copied to the scratchpad with only its output path changed and run from the repo root (CSVs only, no database). Its output is byte-identical (`cmp`) to the committed `km_change.csv`.
- **Round 1's second fix (wording):** CLAUDE.md, NEWS.md, research/minimal_network.md and the evidence README now name CO rearing and SK as the species that differ by more. Each figure they quote matches km_change.csv: SK rearing −8.9 against −25.5, SK spawning −25.7 against −29.4, CO rearing −21.0 against −24.1, BT PARS rearing +14.2 against +14.0, PK BULK spawning −43.1 against −42.9. The largest printed gap among BT, RB, CM, PK and ST is 0.5 (ST rearing, 0.483 unrounded per round 1). The bundle README and config.yaml say habitat differs "as `default_mad`'s differs from `default`'s". There it describes the mechanism (streams sized by MAD ranges, unvalued lines, MAD maxima), with the minimal network's differences pointed to, and is not a claim about the size of the change.
- **The other evidence claims hold against their CSVs:**
  - segments: 36,371 and 41,977, 0 unmatched, 0 `id_segment` differs;
  - accessible km is identical for every species;
  - the log rows: wet, filled, 440 of 26,099 and 490 of 31,095 lines with no flow, the four tokens, commit `1a8681f6` clean, fresh 0.60.1;
  - tiers: 4 and 6 `fill_upstream` segments, 0.25 and 0.34 km, so "10 segments (0.6 km)"; fwapg leaves BULK's 1,118 segments (436.23 km) with no value;
  - filled_km is equal across the arms, and KO does not move.
- **The bundle (load_all from the scratch library, no database):**
  - `cfg$chain` equals `c(cfg$dir, default_minimal's chain)`, with three directories;
  - its files, other than the method table, are identical to `default_minimal`'s;
  - `.lnk_discharge_read_rules()` is FALSE, and the bundle resolves `cut-min-2 acc-v10 grad-seg q-wet-fill`;
  - `lnk_config_verify()` reports no drift, and `.lnk_config_files()` has no duplicate rel name;
  - the method table's sha256 equals `default_mad`'s and the provenance checksum, and it puts all 246 groups of the presence copy on `mad`; the overlay names no group outside the copy;
  - no other shipped bundle is three deep;
  - READMEs are not in `.lnk_config_files()`, so `default_minimal`'s `config_hash` does not move;
  - the pre-run gate's `--history-config` check reads the whole chain (`data-raw/pretest.R:375`), so borrowing `default_minimal`'s history is accepted;
  - `wsg_run_one.R` connects to localhost explicitly, so run.sh's builds went to the local fwapg.
- **Privacy:** the four build logs and the CSVs hold no host address or home path.

## Clean

No issues found.

Index, diff and changed files read from file.
