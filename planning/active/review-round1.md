# Code review, round 1 (link#717, branch diff)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of every H3 under "Mechanisms", table rows skipped; and "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it". 22 other headings not read in full (index line only).
- `code-check-r.md`, 10 headings: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "A database driver's value is not a base R type — and it fails twice", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". Their evidence blocks were skipped. 132 not read.
- `code-check-shell.md`, 1 heading: "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`". The diff holds no shell script. 78 not read.
- `code-check-spatial.md`, 5 headings: "FWA `upstream_route_measure` misses the next segment's start", "FWA main flow is not edge type 1000 alone", "FWA lookup area follows watershed codes, so side channels get the river's", "A relation between FWA watershed codes is not a place", "A name is not a key: `GNIS_NAME` matches features all over BC". 98 not read.
- index, diff and changed files read from file

## Findings

- **[severity: bug]** research/habitat_baselines.md:53 (and :56) — The evidence is headed "electrofishing visits above 40 m³/s, undammed rivers", and the first bullet under it counts 21 of the 28 Elk River visits "in the pond above Elko Dam". The Elk is dammed there, so the heading is false for the one river the argument rests on. The source says *unregulated* (no reservoir and no upstream regulation of 10 % or more recorded), and its Limits section warns that the Elk is only *counted* as unregulated because the dam records hold no reservoir at Elko Dam. Line 56 repeats the swap: "On dammed rivers 693 visits caught none" sets dammed rivers against a set that includes the Elk's dam pond, where cutthroat were caught 5 times. Fix: say "unregulated" and "regulated" as the source does, and carry its caveat about the Elk.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** data-raw/logs/cutthroat_limit_717/README.md:12-13 — "`fresh_default_tuned`, for the 14 cutthroat groups it holds, built 2026-12-25 to 2026-12-29 (link 0.116.0 to 0.120.0)" is wrong about the rows the script read. The schema's `log` table shows all 14 groups were last built on 2026-12-29 at link 0.120.0, in one run (`20261229_051003-66232425`). A rebuild replaces a group's rows, so nothing from an earlier build was measured. Six groups (CLRH, COLR, KHOR, LARL, REVL, UARL) also keep an older log row from 2026-12-25 at 0.116.0, which is where the range comes from. As written, the evidence reads as a mix of versions and configs when it is one build. Fix: "all built 2026-12-29 in one run (link 0.120.0)".
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** research/habitat_baselines.md:61 — "That is the most large river it can add" is not true of the 896.2 km. `above_limit.R` counts only lines with a flow value of their own (its header and the log README say so; this file does not). `default_tuned` sets `discharge_fill: true`, so a main-stem line (edge type 1250) with no value takes one along the network. In the same 14 groups, 6.8 km of accessible edge 1250 line that is not drawn has no value of its own, and the nearest valued line upstream on every one of them is above 40 m³/s (41.7 to 1,085.6). They lie mostly on the Columbia in KHOR (2.2 km) and the Kootenay in SMAR (2.1 km). The old limit left them out and the open one can add them, so the ceiling is about 903 km. The miss is small, but the sentence states a maximum. Fix: say the figure counts lines with a flow of their own, or add the filled lines.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, with nothing found

- `config_check.R` run again on the tree reproduces `config_after.csv` byte for byte. Ten bundles' `config_hash` move and three do not, as `NEWS.md` says. The checksums of the two changed thresholds files match their manifests.
- `above_limit.R` run again reproduces `above_limit.csv` byte for byte. The drawn line above 40 m³/s is 99 % lake and reservoir line, and 0.03 km of lake line is not drawn. SHUL and USHU were last built 2026-11-03 at link 0.78.2, as stated. The 16 groups read are all the groups `default` marks with cutthroat.
- The fill script's `--underpowered` path, read for an open, a finite, a blank and a missing base value: each does what its comments say. The test files were read, not run.
- The two contract files' sentences against the write-up's Elk River and bull trout tables: they agree.
- The rest of the repository outside `planning/`, `data-raw/logs/` and `CLAUDE.md`, searched for the old limit, "not checked", "two cells" and lists of the flow maxima: no stale statement found.
- Private text in the added lines, searched for home paths, network addresses, email addresses, host labels, tunnels and credentials: none added. One host label sits in a research header line this diff edits and was there before.
