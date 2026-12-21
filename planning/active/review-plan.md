# Plan review for #650 (Plan agent, 2026-12-21, read-only)

Blockers raised: 0
Owner forks: 0

- Gap, covered: every fwapg statement about the tuning flow is in the plan (`config.yaml` lines 20-21 and 52-55, `README.md` line 31, `habitat_thresholds.md` line 35). Verdict: folded; confirmed by grep.
- Gap, 0 m3/s: knowledge's `knw_link_flow()` has no zero filter (probed: `link_flow.R` has none); link reads 0 as none (`R/lnk_discharge.R:236`); `compare_rules.R:609` nulls zero elsewhere. Verdict: folded; the sentence names `knw_link_flow()` only.
- Gap, load vintage: no readable source (`research/tuning/chinook_rearing.md` is absent locally). Verdict: folded; left out of the shipped text.
- Gap, `Verified:` line: underspecified. Verdict: folded; new date first, sub-dates kept only within the word budget.
- Assumption: no test pins the description or the `config_hash`; `provenance:` checksums the CSVs and `rules.yaml`, not `config.yaml`. Verdict: folded into the validation line.
- Acceptance: the final grep must allow `config.yaml`'s "not fwapg's" and the "0 read as no value" lines. Verdict: folded.
- Scope: leaving `default_minimal_mad/README.md:14`, `research/minimal_network.md:96`, `RUNBOOK.md:2379` and `:2456` alone is right: they describe the scored link build.
- Ordering: move 44 merged (NEWS 0.114.0), nothing blocks.
- Decisions a builder faces: wording, which differences to keep, which `Verified:` sub-dates to keep, the NEWS note: all mechanism. The hash move and the re-model after merge were decided in the issue's gate and stay owed.

## Files the plan names

inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_tuned/README.md
research/habitat_thresholds.md
R/lnk_discharge.R
NEWS.md
