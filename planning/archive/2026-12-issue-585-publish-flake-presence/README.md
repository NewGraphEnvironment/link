## Outcome

Backlog move 35 (#585), two batches in one PR. **Batch 45 (#575):** `test-lnk_publish.R`'s one-off flake was a defect in PUBLISH, not in the stub. parallel picks a PSOCK pool's master port at random in 11000 to 11999 and does not check it. On a Mac where another program listens on `127.0.0.1` alone in that range (Ollama's 11434), the pool's wildcard bind succeeds, its workers reach the other program, and setup stalls 240 s before failing; a second pool on a port another pool holds fails its bind at once (on Linux, the loopback case fails the bind at once too). `.lnk_free_port()` in `R/lnk_publish.R` now takes the first candidate that binds and refuses a `localhost` connection. Every asserted publish status in the test file carries its output, so a future failure is readable. The same exposure in `data-raw/habitat_variants_build.R` is filed as #591. **Batch 46 (#582):** `research/species_presence.md`'s three dated review sections became one statement, "The decisions in force", with superseded calls revised in place, every citation of a removed heading moved with it, and the eleven salmon and steelhead cells still waiting on a literature review naming #590 (filed on the owner's answer (b) at the plan gate). What was learned: the review's six rounds kept finding sentences the rewrite had compressed past their source (a reversed "before", a dropped "in four groups and", a one-platform behaviour stated generally); only an enumeration of every sentence the branch wrote ended it.

## Measurement

- One run of `test-lnk_publish.R`: 13 child publishes, 28.6 s.
- **Loop A** (unfixed code at `f38dc732`, two loops at once, 45 min, load average 1.7 to 5.7): 159 runs, 2,064 publishes, **4 failing publishes**, every one at pool start-up (the three in-process aws calls, no put): three 240 s stalls ("2 of 2 workers failed to connect") and one bind failure ("port 11434 cannot be opened"). Two are known to be on 11434 beside Ollama, one by `lsof` while it hung and one by its error text; the other two ports were not recorded.
- **Loop F** (fixed code at `aa88740c`, same shape, 45 min, load average 2.8 to 11.9): 172 runs, 2,236 publishes, **0 failures**; at loop A's rate about 4.3 were expected (zero by chance about 1 in 75). A quiet loop on the unfixed code (planned loop B) was not run: the cause was already reproduced and proved.
- Deterministic proof of the fix: the pool test with parallel's default port held by a loopback listener errors in 20.4 s without the fix, passes in 0.49 s with it.
- `research/species_presence.md`: 3,093 words (`FLAG words`) to 2,820 (`OK`).
- The first draft's prior that the stub was the cause was wrong: "4 expectations failed" could only mean the first publish failed before its manifest, which pointed at pool start-up before any loop ran.

## Evidence

`findings.md` here ("Batch 45: the loops, and the cause"; "Batch 46: every claim in the old file"); the loop logs themselves were scratch on m4 and are not kept.

## Owed

- Name in the PR body, for the owner, two `CLAUDE.md` status lines this move does not edit: line 540 says `default` lifts need 5 records (the bundle's `parameters_fresh.csv` says 2), and line 283 says 13 pending rows outside KO and RB remain on #402 (none do now).

Closed by: the pull request for branch 585-backlog-move-35-the-publish-test-s-flake
