## Outcome

The 2026-12-25 backlog pass placed all 25 open issues in `planning/backlog.md`. It added move 51 (#674): coho in the Nazko (#669, batch 67) and a timeout on the weekly override-CSV sync (#668, batch 68). Move 17, the province-wide builds, now waits on it, so the builds carry the new `acc` token. The bodies of #502, #510 and #540 were corrected to match. The pass proposed no closures. PR #672 merged while the pass was under review and closed #671, so that issue is listed as closed rather than as a single. What was learned: the review's one finding was an instruction that named the presence check's `--evidence` flag and left out `--out`, whose default is the dated record of the first run, so the build would have overwritten it.

Closed by: the pull request for branch 673-backlog-sweep-2026-12-25
