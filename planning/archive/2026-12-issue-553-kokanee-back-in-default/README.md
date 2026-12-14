## Outcome

Kokanee is modelled in `default` again (#516), and eleven salmon and steelhead presence cells are settled from the literature (#590). The knowledge repository's kokanee rule, adopted at the plan gate, is applied by a committed script (`kokanee_rule.R`) that first reproduces every count knowledge published, then calls each group: 126 groups added, KOTL, NATR and PARS kept, CARP removed, eleven with records kept absent. KO is present in 129 groups, and `default` now pauses no species. Of the eleven #590 cells, McPhail and Carveth's *Field Key* names chinook spawning in Bennett Lake's tributaries, so KUSR CH is added; the other ten stay absent. On the owner's word the lower Liard chum cells stay absent too, since a sporadic run is not a population a group can be marked for. `acc-v10` replaces `acc-v9` for the five `default`-family bundles. Learned: KO moves other species' rearing only where its own cuts split a line (KOTL BT 5.0 km, WCT 1.4 km). The branch review took five rounds. Each of rounds 2 to 4 found a written claim checked against memory rather than against its committed source, so the loop ended on an enumeration of all 72 such claims (`review-round3.md`). Write-up: `research/kokanee_presence.md`.

## Measurement

- The 2026-12-12 measures are byte-identical to 2026-12-04's (md5 `554af23a…`). Knowledge's rule on them gives 126 present and 11 undecided, the same calls knowledge published from the older measures.
- After the decisions, the presence check flags 95 cells, every one decided `keep`, and none pending.
- Two-state proof builds of BRID, KUSR and KOTL (main against the branch): on identical segments only KO and KUSR's CH move, except KOTL BT rearing (5.0 km over 13 segments) and WCT (1.4 km over 4), each on or joining a line KO's cuts split. KOTL took 24.7 min on the branch against 4.8 on main, one build each; the cause was not measured.
- Exactly 128 loaded presence cells move (126 KO added, CARP KO removed, KUSR CH added), so the pinned digest was re-pinned.

## Evidence

`data-raw/logs/presence_check_516/`, `data-raw/logs/presence_literature_590/`, `data-raw/logs/kokanee_return_516/`

## Owed

- The pre-run gate before the next provincial run (`inst/extdata/` changed), whose re-model moves every `default`-family group to `acc-v10`: `default_minimal` before `default_parent` (`lnk_gradient_parent` refuses a minimal build at another `acc`), then `streams_parent` rebuilt
- Tell the knowledge repository its kokanee rule is in `default` (drafted in the PR body, on the owner's word)
- McPhail (2007), if decision 6 left it owed

Closed by: the pull request for branch 553-backlog-move-29-kokanee-back-in-default
