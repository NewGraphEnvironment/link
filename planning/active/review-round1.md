# Review round 1 (#550, vocabulary fill via source())

## Checklist read
code-check.md: "A guard that fails toward pass", "Restore the bug and prove the guard fires", "A fixture that cannot reach the failure mode"; code-check-r.md: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree" (read for scope), "`vapply`/`%||%`" n/a.

## Verified clean
- R/lnk_vocabulary.R has only function definitions and two constant `c()` vectors at top level; .lnk_vocabulary_fill, _read_path, _version_ok use base + `utils::` only. source(local=TRUE) needs nothing else.
- Detection test truly detects: in a detached worktree I added `loadNamespace("digest")` before the source() line; the end-to-end test failed with actual "digest". (reg.finalizer onexit on globalenv fires under Rscript; R_PROFILE_USER is honoured.) Unmutated suite passes.
- `%||%`: base only from R 4.4, but DESCRIPTION Depends R >= 4.1; the tests get it from the package namespace/testthat env (used the same way in test-driver_config.R, test-host_speeds_calibrate.R). R/lnk_vocabulary.R itself does not use it. Not an issue.
- Refusal cases hit distinct checks: notbumped (DESCRIPTION 9.9.8 vs 9.9.9), news (DESCRIPTION ok, NEWS 9.9.8), tagged (committed + tag v9.9.9). Removing the tag or version check would make the file fill and the test fail (status 0 / md5 change).

## Finding (minor)
1. tests/testthat/test-lnk_vocabulary.R, last test ("still refuses what it refused"): asserts only status > 0 and unchanged md5, not the refusal message. A failure for any other reason (git/Rscript misbehaving in the throwaway repo, profile hook error) would pass all three cases while the targeted check is dead. Add `expect_match(paste(r$out, collapse="\n"), c(notbumped="bump the version", news="first heading", tagged="already tagged")[[nm]])`.
   Rule: code-check.md, "A fixture that cannot reach the failure mode" / "A guard that fails toward pass".

No other issues.
