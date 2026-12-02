## Outcome

`data-raw/vocabulary_version_fill.R` now `source()`s `R/lnk_vocabulary.R` in place of `pkgload::load_all()`, so the release host needs git and R and no installed dependency (#545, move 26, #550). The three functions the script reaches use base R and `utils` only; the file's one `digest::` call sits in another function's body. Tests run the script in a throwaway git repository and check that no namespace outside base R's loads; the static test and the namespace test both fail against main's script. Code-check ran three rounds: round 1 asked that the refusal tests pin each refusal's message (fixed), rounds 2 and 3 were clean, none inside a previous fix.

## Owed

- Tick move 26 in `planning/backlog.md` (`/gh-pr-merge` does it); unblocks moves 17, 23, 28 and 29 from this move's side.
- Move 23's release, if it fills a `next` row, runs after this merge (or on a host meeting every floor).

Closed by: the pull request for branch 550-backlog-move-26-the-vocabulary-fill-with
