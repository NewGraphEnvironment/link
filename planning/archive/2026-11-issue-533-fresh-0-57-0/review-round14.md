# Review round 14: the header cut in 83922a8a

HEAD `83922a8a`. The commit removes one sentence ("A reader's name the token scan already reports adds nothing new; one only in a position it excludes ... still reports the file's placeholders, which errs toward refusal.") from the comment above `yaml_reader_refs()` in `tests/testthat/test-yaml_locale.R`, and adds `review-round13.md`.

## Checklist read

- `index`: all four files' H3 headings and first sentences.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. The closest fit for a comments-only diff: "A guard that fails toward pass" (its paragraph on a comment stating a property being an unexecuted claim, to be run over the population it quantifies over), "A guard's scope, escape hatches, and remedies" (the six ways a restatement names its population), and "One fact derived twice" (line numbers cited by hand).
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: index only. The diff changes no code.

index read from file; diff built from git

## Probes

R 4.5.2. Lines 83-116 of the test file at HEAD (the whole of `yaml_reader_refs()`) were sourced alone into a scratch session. "long" means a second line holding a 1,200-character single-quoted string.

| file | reported | what the comments say | verdict |
|---|---|---|---|
| `v <- yaml::read_yaml('p')` | `:1 read_yaml` | symbol counted by the name the parser gives it | matches |
| `v <- yaml::read_yaml('p')` + long | `:1 read_yaml`, `:2 [placeholder]` | header :77-78: a reader's name in the tree reports every placeholder | matches (round 13's finding was about this case; the claim that contradicted it is gone) |
| `v <- x@read_yaml` + long | `:2 [placeholder]` | above `tree_strings()` (:94-99): as a slot it is not a token hit, and the file's placeholders are reported | matches |
| `v <- x@read_yaml` alone | nothing | header :78-79: slots not caught | matches |
| `v <- f(read_yaml = 1)` + long | `:2 [placeholder]` | :94-99, for a symbol argument name | matches |
| `v <- f(read_yaml = 1)` alone | nothing | header: symbol argument names not caught | matches |
| `v <- function(read_yaml) 1` + long; `function(read_yaml = 1) 1` + long | nothing | header: formal names not caught; :94-99 does not name formals among the side-effect positions | matches |
| `v <- 1` + long (clean) | nothing | | matches |
| `# yaml::read_yaml('p')` + long; `v <- 1 # read_yaml` | nothing | header: comments not caught | matches |
| `eval(str2lang("yaml::read_yaml(p)"))` + long | nothing | header: code held in a string not caught | matches |
| `v <- x$read_yaml` + long; `v <- "read_yaml"(p)` + long | token hit on :1, `:2 [placeholder]` | | matches |
| raw string `r"<600 dashes>(read_yaml)<600 dashes>"` alone (1,220-char line) | `:2 [placeholder]` | header :74-78: a long string's value is read from the tree | matches |
| `get(r"(read_yaml)")`; `` yaml::`read\x5fyaml`('x') ``; `function(p = yaml::read_yaml('x')) p`; `lapply(ps, yaml::read_yaml)`; `get("read_yaml")`; `yaml::"read_yaml"('x')`; `c("read_yaml" = 1)`; `do.call(yaml.load_file, ...)` | each a token hit on its line | header :69-74 | matches |
| `class(parse(text = '"f"(x)')[[1]][[1]])` | `name` | :95-97: the parser turns a string at a call's head into a name | matches |

Dangling references: `git grep` for "adds nothing new", "errs toward refusal" and "already reports adds" outside `planning/archive` finds nothing, and no tracked file outside the round files cites a `test-yaml_locale.R:<line>`. The PR #541 body holds none of the cut wording. The header now runs straight from "every placeholder in the file is reported." into "Not caught, by design:", which reads as one paragraph. The slot and argument-name side effect the cut sentence carried is still stated above `tree_strings()` (:94-99), and `review-enumeration.md`'s SYMBOL_SUB and SLOT rows still state it.

Diff scope: `git diff --name-only cb2a68a1 83922a8a` lists `tests/testthat/test-yaml_locale.R` (comment lines only, -4/+1) and `planning/archive/2026-11-issue-533-fresh-0-57-0/review-round13.md` (new). Nothing else.

## Clean

Not findings:

- The header's "when any string or name in the tree is a reader's name" (:77) does not hold for a formal name (`function(read_yaml) 1` + long reports nothing) if a formal is read as "a name in the tree". Under R's own reading it holds: `all.names()` returns neither formal names nor argument names. The comment above `tree_strings()` gives the exact set that is collected. The same line also lists formal names beside slots and argument names under "Not caught, by design", which is true of the name itself in all three. Only the slot and argument-name side effect on placeholders differs, and that is stated at :94-99. No change needed.
- `review-round13.md` cites lines 78-79 and 86-119, which moved in this commit. It is a record pinned to `cb2a68a1` (named in its own header), so it is history and should not be re-pointed.
