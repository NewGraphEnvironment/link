# Code-check round 3 (#583)

## Checklist read

- `code-check-python.md`: in full (no Python in the diff).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (14), table rows skipped; read closely: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "A guard's scope, escape hatches, and remedies", "Written data outlives the fix", "One fact derived twice". Rules-that-stand-alone and Security headings not read (none applies to a thresholds/docs diff).
- `code-check-r.md`: read by heading: none of its headings names a pattern this diff's R (two `data-raw/logs` scripts, two test blocks) uses beyond `testthat` basics; headings read: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "`load_all()` refuses an installed dependency below the `Imports:` floor…". About 170 not read.
- `code-check-shell.md`: none read (no shell in the diff); all headings not read.
- `code-check-spatial.md`: "A Freshwater Atlas main stem's downstream end…", "FWA `upstream_route_measure` misses the next segment's start" (for `ch_other_waterbody.sql`'s placement by line and measure); the rest not read.

## Mechanism

The move found the statements to update by grepping for the old literals (`0.0349`, `4 m → 0.20`, `0.28`) one line at a time, then classing each hit as current or history by its line. Two kinds of statement escape that:

1. **A literal wrapped across a line break** (`GR` at the end of one line, `4 m` at the start of the next). `data-raw/query_width_mad_equivalent.R:6-7` is one; the round-2 default_mad description was another (the old wording wrapped "converted from / its width minima").
2. **A statement of a property derived from the old values, with no literal in it**: "`default`'s MAD minima are its own width minima converted", "`cw` and `mad` test one stream size two ways", "the two models agree within about 5 %". These were true only while GR's spawning width equalled the width its MAD minimum was converted from (4 m). Round 2's default_mad description finding and both findings below are this case. The exploration grep also classed `RUNBOOK.md` (then line 2251, now 2263) as "#307 history" because its line holds the `#307:` parenthetical, but the paragraph around it states current mechanics in the present tense.

Where the mechanism reaches: every present-tense description of `default`'s MAD minima for BT, GR, KO and RB (bundle READMEs, config descriptions, RUNBOOK §7 "Channel width or discharge", research/habitat_discharge*.md, the producer script's header, the #307 test), and every statement of `default_tuned` against `default` for GR rearing. Enumerated below by a multi-line search (`perl -0777` over every tracked .md/.R/.Rmd/.yaml/.Rd outside planning/ and data-raw/logs/) for `converted to|from`, `width-converted`, `agree within`, `stream size two ways`, and GR…4 m / 0.0349 / CH…0.28 across a line break, plus single-line greps for each changed fact.

## Enumeration

Fact: GR rearing gradient 0.0349 / 3.49 %
- `CLAUDE.md:22,24`, `NEWS.md:4`: the new status/entry, stated as was → now. OK.
- `inst/extdata/configs/{bcfishpass,default_extrabreaks,default_rearbreaks}/parameters_habitat_thresholds.csv`, the two `config.yaml` gradient_classes: frozen copies / break classes. Not current for `default`. OK.
- `research/habitat_baselines.md:11` (Was column), `research/habitat_thresholds.md:28` ("until #583"), `:41` ("Built before #583"): history-labelled. OK.
- `research/habitat_thresholds.md:55` (trace band (0.0349, 0.0549]): inside the "Built before #583" section. OK.
- `planning/backlog.md:69`: a dated Verified line (2026-12-04). History. OK.
- `vignettes/pars-habitat-connectivity.Rmd:99`: the cached panel, knowingly owed. OK.

Fact: GR spawning width 4 m
- `README.md:41`: updated to 3. OK.
- `inst/extdata/configs/default/README.md:14,31`, `default_mad/README.md:14`, `default_tuned/README.md:26`, `default/config.yaml:244`, `default_tuned/config.yaml:17`: say 3 m now, 4 m as history. OK.
- `RUNBOOK.md:2263` "GR 4 m → 0.20" inside a present-tense description of `default`'s width-converted minima. **Finding 1.**
- `data-raw/query_width_mad_equivalent.R:6-7` "a channel-width floor (spawning 2 m, GR / 4 m; …)" (wrapped). **Finding 2.**
- `planning/backlog.md:818,825`: the move's own batch text. History. OK.

Fact: GR spawning MAD "converted from 4 m / width-converted"
- `default/README.md:14,31`, `default/config.yaml:244`, `default_mad/README.md:14`, `default_mad/config.yaml:5-8` (round-2 fix), `research/habitat_discharge.md:3,11,15,27`, `research/habitat_baselines.md:15`, `tests/testthat/test-lnk_config.R:480,483`: each now says GR spawning's 0.20 was converted from the earlier 4 m width and kept. OK.
- `research/README.md:44` ("`default`'s width-converted minima"): a file description, still mostly true. OK.
- `research/habitat_discharge.md:38` ("agree to about 5 %"): inside the dated #307 before-and-after results. OK.
- `RUNBOOK.md:2273-2274` "At `default`'s values the two models agree within about 5 % for these species". **Finding 1.**
- `data-raw/query_width_mad_equivalent.R:8-10` "so `cw` and `mad` inside `default` test one biological stream size two ways". **Finding 2.**
- `research/habitat_discharge_models.md:128` ("because #307 converted their MAD minima from their own width minima"): in the section `**Verified:** 2026-12-05`, a dated record of the #389/#480 build. OK (dated), though unlike `habitat_thresholds.md:41` it carries no "built before #583" line.
- `CLAUDE.md:1082-1094`, `NEWS.md:803-809`: history of #307. OK.

Fact: CH rearing MAD 0.28 and its provenance (bcfishpass, Agrawal, "untraceable", "not converted")
- `research/habitat_discharge.md:21`: rewritten; Woll 2015 row 412 and the Agrawal/Sheer rows 118/120 checked against knowledge@cd0208c4 `data/literature_evidence.csv`. OK.
- `research/habitat_thresholds.md:21` ("0.5 (0.28 until #583)"). OK.
- `default_mad/README.md:14`, `default_mad/config.yaml:7`: CH rearing's from the register. OK.
- `research/habitat_discharge.md:41` ("`default`'s CH, CO, SK and ST minima are not converted"): still true (0.5 is not width-converted). OK.
- `RUNBOOK.md:2275` ("salmon, whose MAD minima were never converted"): still true. OK.
- `research/habitat_discharge_models.md:129` ("CH … MAD minima predate #307"): dated 2026-12-05 section. OK (dated).
- `CLAUDE.md:40`: the 2026-12-05 status block. History. OK.
- `planning/backlog.md:836+`: batch text. OK.

Fact: `default_tuned`'s GR rearing gradient differs from `default`'s
- `tests/testthat/test-lnk_config.R:458-473`: GR row removed from the diff list; passes. OK.
- `tests/testthat/test-thresholds_knowledge_fill.R:166-170`: GR cell left the changed list; passes. OK.
- `research/habitat_thresholds.md:28` (tuned 0.0549, no longer bold): OK.
- `default_tuned/config.yaml:12`, `default_tuned/README.md:25`: say GR rearing gradient 0.0549 is filled; true (the fill writes it, equal now). OK.
- `research/habitat_discharge_models.md:130` ("`default_tuned` differs from `default_mad` only where knowledge's table fills a cell: … GR … rearing"): dated 2026-12-05 section. OK (dated).

Fact: the knowledge commit cited
- `cd0208c4` everywhere it is cited as the source (CLAUDE.md, NEWS, logs README, `default/README.md:15`, `default/config.yaml:244`, research files, the test). Resolved with `gh api`: the merge of knowledge PR #367, 2026-12-06 05:19 UTC; its GR and CH rows of `inst/method/baselines.csv` equal `default`'s file and the test's `want`. OK.

Round-2 fix itself
- `default_mad/config.yaml:2-12`: correct (BT, GR, KO, RB converted but GR spawning; CH rearing from the register; the rest bcfishpass's). `config_check.R` re-run on HEAD gives `config_after.csv` byte for byte (the description is not hashed).
- The #307 test title and comment: correct; `test-lnk_config.R` 256 expectations, `test-thresholds_knowledge_fill.R` 41, 0 failed, 0 errors (`NOT_CRAN=true`, fresh 0.58.0 library).

Numbers rechecked against the artifacts: GR `cw` rearing +934.5 km and spawning +276.3 km, GR `mad` rearing +712.6, CH `mad` rearing −217.1 (losses 217.78, gains 0.69, 214.96 in band) from `km.csv`/`trace.csv`; 940 km / 3 found / 21.8 expected / 0.14 and 276 km / 1 / 22.6 / 0.04 from `model_verdict.csv`; 224 → 227 of 244 and 206 → 207 from `totals.csv`; the 14 CH "other" segments in wetlands below 0.28 m³/s from `trace_other.csv` and `ch_other_waterbody.csv`; PARS against #480's table. `research/habitat_thresholds.md` is 2,999 prose words (`research_check.sh`).

## Findings

- **[severity: fragile]** `RUNBOOK.md:2261-2263` and `:2273-2274` — RUNBOOK §7 ("Channel width or discharge, per watershed group"), the mechanics CLAUDE.md says to read first, states in the present tense that `default`'s MAD ranges are "its own channel-width minima converted to discharge (#307: spawning 2 m → 0.041, GR 4 m → 0.20, …)" and that "At `default`'s values the two models agree within about 5 % for these species". Since this branch GR's spawning width is 3 m and its 0.20 is no longer its own width converted, and the second sentence is now false for GR spawning by this move's own build: over the six focal groups `cw` 2,790.95 km against `mad` 2,468.98 km (−11.5 %; −1.8 % before, 2,514.65), PARS 1,095.23 against 1,017.14 (−7.1 %; −1.2 % before) (`km.csv`, `totals.csv`). The exploration classed this line as #307 history; the round-2 default_mad description finding was the same sentence in another file. Fix: say GR spawning's 0.20 was converted from the earlier 4 m width and kept, and scope the agreement to the species whose minima are still their own widths converted (BT, GR rearing, KO, RB), as `research/habitat_discharge.md:27` now does.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** `data-raw/query_width_mad_equivalent.R:6-10` — the producer the `default` README names for these minima says "`default` gives BT, GR, KO and RB a channel-width floor (spawning 2 m, GR 4 m; rearing 1.5 m)" and that the conversion makes `cw` and `mad` "test one biological stream size two ways", both now false for GR spawning (the literal is wrapped across lines 6-7, which is why a one-line grep missed it). The script reads the width minima from `default`'s current file (`th[...]`, about line 97), so a re-run now converts GR spawning at 3 m, not 4 m, and by default (`--out`, line 60) writes into `data-raw/logs/habitat_thresholds_307/`, replacing #307's committed `width_mad_conversion.csv` with a GR row that no longer matches the 0.2 pinned in the CSV and the #307 test. Fix: correct the header, and either have it say GR spawning is kept and not reproduced, or note that a re-run gives a 3 m conversion.
  - **Rule:** code-check.md "One fact derived twice"

index, diff and changed files read from file
