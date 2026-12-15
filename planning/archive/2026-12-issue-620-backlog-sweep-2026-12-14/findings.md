# Findings — Backlog sweep 2026-12-14 (#620)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue>`.

Comments: one, the coordinator's in-flight note (`dispatch:` claim), now replaced by this branch's claim.

## Frozen set

#83
#201
#203
#224
#270
#332
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#537
#540
#577
#593
#598
#601
#603
#608
#611
#615
#616
#617
#620

## What the read measured (2026-12-14, `origin/main` c53bfc39, link 0.109.0)

- **Open issues:** 31. Unplaced by the current file: #615, #616 and #620 (this pass). Neither #615 nor #616 carries a comment.
- **#615:** `R/lnk_presence.R:126`, `is_present = function(sp) sp %in% present`; `present` is the presence table's species column names as written (`.lnk_presence_species_cols()`, `R/utils.R`), lower case in every bundled table, so a fold of `sp` alone stays case-sensitive on the table side. Readers: `R/lnk_pipeline_access.R:175`, `:218`, `:239` (species lower-cased upstream, `R/lnk_pipeline_run.R`, `R/lnk_access.R`), and mapping code through `.lnk_presence_fn()` (`R/lnk_pipeline_mapping_code.R:269-279`), whose named-logical branch already folds case (#351) and which `tests/testthat/test-lnk_pipeline_mapping_code.R:77` holds equal to `lnk_presence()`. No doc outside the roxygen repeats the example (`git grep is_present` over NEWS.md, RUNBOOK.md, CLAUDE.md, vignettes/).
- **#616:** `data-raw/logs/kokanee_return_516/README.md:52`, "KOTL took 24.7 min on the branch against 4.8 on main (one build each, as `build.log` prints them)". No step timing recorded.
- **Outside waits re-read, all open:** crate's self-describing table snapshot contract (move 15); fwapg's decision on the default downstream walk (#366); fresh's open move giving `id_segment` its identity at assignment (#203).
- **Peer searches, none on these subjects:** `repo:NewGraphEnvironment/<fresh|knowledge> is:<issue|pr> is:open` with `is_present`, `lnk_presence`, `kokanee build`, `near_river slow`.
- **Research check:** `research/upstream_input_provenance.md` FLAG age (verified 2026-10-13; 1,027 prose words, 1 section); `research/provincial_parity_2026_05_11.md` FLAG sections (the historical record every pass since move 24 has left as it is). The provenance file's pins table (line 149) still names `bcfishobs_sha`, which 0.82.0 retired (NEWS.md, #451, under #474), and line 159 says `bcfishobs` unpinned. Duplicate search: `repo:NewGraphEnvironment/link is:issue upstream_input_provenance` finds no issue, open or closed.
- **Tracks:** the speed track's umbrella lives in the skills repository (`umbrella.sh list` names it `track:speed`); its link members carry `track:speed` (#410, #411, #418, #487). `umbrella.sh attach <umbrella> <member> <track>` labels a member and adds its row.
- **Lanes on the draft:** move 41 `FREE` against 15, 17, 25, 37, 38, 40 (re-run after the review's Touches fix, still free); no `LANES-NEW` line. Coverage on the draft: only #620 unplaced (exempt).

## The draft, as step 5 writes it

The build writes these into `planning/backlog.md` at the places named, with the stand-in umbrella `#99041` replaced by the filed number at step 7.

After the last `**Verified:**` paragraph (the one ending "#616, filed by move 29's build after the go, are left for the next pass"):

```markdown
**Verified:** 2026-12-14 against 31 open issues · **Produced by:** a read of the two open issues the file
did not place (#615, #616) and their comments (none carried any); each premise against `origin/main` (c53bfc39,
link 0.109.0): `lnk_presence()` builds `is_present` as `function(sp) sp %in% present`, `present` holding the
presence table's species column names (lower case in every bundled table), so `"BT"` reads `FALSE` with no
warning, while its readers (three calls in `R/lnk_pipeline_access.R`, and mapping code through
`.lnk_presence_fn()` in `R/lnk_pipeline_mapping_code.R`) pass lower-case codes; `data-raw/logs/kokanee_return_516/README.md` records
KOTL at 24.7 min on move 29's branch against 4.8 on main, one build each, with no step timed; the outside waits
re-read: crate's snapshot contract (move 15), fwapg's decision on the default downstream walk (#366) and fresh's
move giving `id_segment` its identity at assignment (#203), all still open; no open work in fresh or the
knowledge repository on `lnk_presence()`'s species codes or on kokanee build time (`repo:NewGraphEnvironment/fresh
is:open is_present`, `... lnk_presence`, `... kokanee build`, `... near_river slow`, and the same in the
knowledge repository); the research check (2 files flagged: `upstream_input_provenance.md` on age, verified
2026-10-13, for which one research issue is filed after a search found none on it, and the 2026-05-11 parity record on sections, a historical
file move 24 left as it is) · the pass's own issue, #620 · one umbrella filed, for move 41; #616 joins the speed
track
```

The Moves row, between move 38's and move 40's (rows are in the order to take them, and the ranking puts move 41 above move 40):

```markdown
| - [ ] 41 | #99041 | 55: upper-case species codes in `lnk_presence()` (1 issue) | open | M | — | sonnet |
```

On the tracks line, after "#487 (its sampler shipped in 0.83.0; the fix waits on a captured plan),":

```markdown
 #616 (KOTL's `default` build took about five times as long once kokanee was modelled, cause not measured; a step-timed rebuild of KOTL and the next provincial run's per-group minutes say which step),
```

The Order row, after row 54:

```markdown
| 55 | #99041 | upper-case species codes in `lnk_presence()`: #615 | 1 | — | likely | one function and its test; every reader in the package passes lower case, so no output moves |
```

The batch section, before `## Singles`:

```markdown
### 55. Upper-case species codes in `lnk_presence()`

- [ ] Carried by move 41, #99041

**Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `R/lnk_pipeline_mapping_code.R`, `tests/testthat/test-lnk_pipeline_mapping_code.R`

#615 (`lnk_presence()`'s `is_present(sp)` is `sp %in% present`, where `present` holds the presence table's
species column names, lower case in every bundled table, so `is_present("BT")` returns `FALSE` with no warning,
as one evidence script read every species absent during move 29). The issue's two options: fold case inside
`is_present()` (`tolower(sp)`), or refuse a code that is not lower case. A mechanism, so the plan decides it and
names it; the issue calls folding the smaller change, and mapping code's other presence form already folds
(`.lnk_presence_fn()`'s named-logical branch, from #351), which a test holds equal to `lnk_presence()`, so a
refusal edits that reader and its test too. Every reader in the package passes lower-case codes (three calls in
`R/lnk_pipeline_access.R`, and mapping code, which lower-cases its species before it asks), so no persisted output
and no token moves. Done when: `is_present()` given an upper-case code answers or refuses, a test pins it, and
the roxygen `@return` bullet and example say which. No open move touches these files.
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The plan's synchronous Plan review was backgrounded by the harness | Waited for its completion notification before the baseline |
