## Checklist read
- code-check-python.md: in full (no Python in this diff).
- code-check-r.md: headings read: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "`Rscript -e` supplies `--args` itself...", "A `function(...)` mock hides arguments...", "`tempfile()` lives in the session tempdir...", "`system2(stdout = TRUE)` warns on a non-zero exit...", "Rscript reads a script as it runs"; the rest of the file (about 150 headings) not read, as they name tools this diff does not use.
- code-check-shell.md, code-check-spatial.md: not read beyond the index; the diff uses neither shell nor spatial tools.
- code-check.md: Mechanisms prose read ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "Restore the bug and prove the guard fires", "A wrapper's exit is not the work"); the rest by index only.
- index, diff and changed files read from file.

## Findings
## Clean
No issues found.

Checked: `.lnk_free_port()` is an internal that `load_all()` exposes in the script's global environment (loaded at line 107, before `start_cluster()` runs). `makeCluster(n, outfile = "", port = )` is valid. The AST test finds the single `makeCluster` call and matches `quote(.lnk_free_port())`. The `--out` refusal now precedes `load_all()`, and no other script or test invokes the width-to-MAD script without `--out` (RUNBOOK, CLAUDE.md and research mention it only by path). The refusal test's empty temp dir cannot reach a database or write anything.
