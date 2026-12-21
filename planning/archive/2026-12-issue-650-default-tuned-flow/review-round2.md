# Review round 2 for #650

## Checklist read

Index read; full text read only where the diff touches it: code-check.md, Mechanisms ("A proxy is not the property", "One fact derived twice", "A guard's scope, escape hatches, and remedies" on quantifiers and scope claims) and "Documentation Staleness"; code-check-r.md "Moving prose into a code chunk" and `.Rbuildignore` entries do not apply (no R code changed). Nothing else matched.

Sentence-by-sentence check (verdict, source):

1. config.yaml `description:` "tuned on the minimal network's segments with wet's mean annual discharge" — OK. knowledge's `knw_link_flow()` reads month 0, scenario `historical`, `pick` rows of `discharge.fwa_v1_segment_monthly`; knowledge#348's body says the evidence build already reads wet's table.
2. "this bundle runs them on the full network, on wet's annual pick with main stems filled" — OK. `.lnk_discharge_sources()` wet entry is the same table, `month = 0 AND pick`; `discharge_source: wet`, `discharge_fill: true` in default_tuned.
3. config.yaml comment "knowledge's floors were tuned on wet's annual pick too, on the minimal network's segments" — OK (same sources).
4. "knowledge's flow read (knw_link_flow()) gives a segment with no flow of its own its parent line's" — OK. `.knw_link_flow_sql()` LATERAL `par`: nearest primary-flow segment on `watershed_key` or own `blue_line_key`; `flow_from` own/parent.
5. "where this bundle fills edge 1250 lines along the network" — OK per the fill rule in CLAUDE.md/RUNBOOK (edge 1250 only).
6. "keeps a 0 m3/s as a value" — OK. No zero filter in `link_flow.R`; `own <- !is.na(seg$own_mad)` keeps 0.
7. "where this bundle reads it as none" — OK. `R/lnk_discharge.R:236` `nullif(q_m3s, 0)`.
8. "wet covers groups fwapg does not (link#331, link#480)" — OK, pre-existing; knowledge#348 body says nine Skeena groups.
9. README line 31 "knowledge tuned on the minimal network's segments; this bundle classifies the full network" — OK.
10. README "Both read wet's mean annual discharge (its annual pick), but ..." — OK, same as 1, 4, 6.
11. README "this bundle fills main stems along the network and reads 0 as none" — OK, 5 and 7.
12. README "wet covers groups fwapg does not" — OK.
13. research line 35 "`default`'s minimal network (`cut-min`, run `20261102_203300-60ab009d`)" — OK, matches knowledge#348's statement of the tuned run and CLAUDE.md.
14. "with wet's annual discharge as `knw_link_flow()` reads it (a segment with none takes its parent's; a 0 stays)" — OK, 4 and 6.
15. "`default_tuned` runs on the full network with main stems filled" — OK.
16. "knowledge#348 retunes on the filled flow, #349 on the full network" — OK. #348's title and Proposed section: wet's filled discharge on the minimal network; #349: "Tune the published rules on link's full network". Both open.
17. `**Verified:**` line: new date first (research_check reads `verified=2026-12-21`), `words=2998 ... OK` (rerun in this review). Dropped parentheticals ("retune on wet's discharge" etc.) carried no claim now lost. Sub-dates and md5 kept.
18. YAML: `yaml::read_yaml()` loads config.yaml; description reads correctly.
19. No test pins the changed text (grep of tests for description/fwapg on default_tuned: none).

Planning notes (task_plan.md, findings.md, review-plan.md, progress.md): checked every factual sentence. Claims about `link_flow.R`, `lnk_discharge.R:236`, the 2,999-word figure, the 0 handling and the hash effect all hold. Issue numbers named are link's own (#641, #648, #650, #331, #480) plus knowledge#348/#349 (already used in research/). `knowledge/R/compare_rules.R:609` is a path in the public knowledge repo; not quoted by me from a private source. The `~/Projects/repo/link` paths in progress.md's resume block are the standard park template, present in earlier archived progress.md files; no host, credential or client appears. Nothing false.

## Clean
