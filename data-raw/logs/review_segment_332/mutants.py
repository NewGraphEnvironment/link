#!/usr/bin/env python3
"""Remove one refusal of R/lnk_review_build.R at a time, and show a test fails.

The SQL checks are switched off inside the tests themselves (expect_cause());
these are the checks written in R. Each mutant is a copy of the package in which
the statement holding a message no longer stops or reports; the test that covers
it must then fail. Then one column at a time is written with a wrong value, which
the test of the rows must catch. Usage, from the repo root, with R_LIBS as for the tests:

    python3 data-raw/logs/review_segment_332/mutants.py <scratch dir> <out.csv>
"""
import csv, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

SRC = "R/lnk_review_build.R"
# message text in the source, and words of the test that covers it
MUTANTS = [
    ("lists an unusable path", "grades files that are not"),
    ("schema lacks %s", "grades files that are not"),
    ("its columns are not the ones its", "grades files that are not"),
    ("holds %.0f rows, the manifest says %.0f\",\n                          entry$path", "grades files that are not"),
    ("does not match the size and sha256 in the grades'", "grades files that are not"),
    ("is not a version 1 manifest", "grades files that are not"),
    ("does not list one key table", "grades files that are not"),
    ("receipt names other files", "a receipt of other files"),
    ("receipt holds no recipe_id", "a receipt of other files"),
    ("does not hold config '", "a config with no one"),
    ("does not name one build", "a config with no one"),
    ("with no run_uid or config_hash", "a config with no one"),
    ("\"link_config\", p$link_config", "grades of another build"),
    ("\"link_run_uid\", p$link_run_uid", "grades of another build"),
    ("\"link_config_hash\"", "grades of another build"),
    ("\"groups\", p$groups", "grades of another build"),
    ("link_config (in the key table)", "grades of another build"),
    ("link_run_uid (in the key table)", "grades of another build"),
    ("the key table repeats", "a key table that disagrees"),
    ("has no status, rule or drawn", "a key table that disagrees"),
    ("names groups %s, the export", "a key table that disagrees"),
    ("has more than one grade file", "a key table that disagrees"),
    ("has grades and no grade file", "a key table that disagrees"),
    ("a grade file for %s, which no key", "a key table that disagrees"),
    ("has no access column", "parts that are not what"),
    ("does not hold the columns its manifest names", "parts that are not what"),
    ("holds %.0f rows, the manifest says %.0f\",\n                              p$key", "parts that are not what"),
    ("its parts hold %s, its key names", "parts that are not what"),
    ("the atlas gave %d lines", "each line is cut"),
    ("atlas feature is on another stream", "each line is cut"),
    ("over 1 mm off their segment's", "each line is cut"),
    ("the atlas here is not in EPSG:3005", "each line is cut"),
    ("its columns are not the contract's", "a file that is not what was asked"),
    ("it holds %.0f rows, not", "a file that is not what was asked"),
    ("rows carry a grade row", "a file that is not what was asked"),
    ("rows have no line", "a file that is not what was asked"),
    ("its geo metadata does not name", "a file that is not what was asked"),
    ("could not read link's commit", "a tree link cannot read"),
    ("does not hold a review set's receipt", "a set that should not go up"),
    ("no longer matches its receipt", "a set that should not go up"),
    ("uncommitted changes; build", "a set that should not go up"),
    ("does not keep versions", "a set that should not go up"),
    ("with no / at its end", "a set that should not go up"),
    ("is not the file sent", "a set that is readable"),
    ("was not refused with a 403", "a set that is readable"),
]
# one wrong value per column the file is written from, by the column's type
WRONG = {"integer": "%s + 1", "double": "%s + 1", "string": "%s || 'x'", "logical": "NOT (%s)"}
COLS = re.findall(r"- name: (\w+)\n    type: (\w+)", open("inst/extdata/review_segment_v1.yaml").read())
COLS = [(n, t) for n, t in COLS if t in WRONG]
WRITTEN = "  ex <- .lnk_review_exprs(ct)\n"
TOKENS = [("bad <- c(bad,", "off_ <- c(bad,"), (".lnk_review_refuse(", "list("),
          ("stop(", "list("), ("differs(", "(function(...) NULL)(")]
R = r"""
suppressMessages(pkgload::load_all(".", quiet = TRUE))
tests <- readLines("tests/testthat/test-lnk_review_build.R")
desc <- grep(commandArgs(TRUE)[1], sub('^test_that\\("(.*)", \\{$', "\\1",
             grep('^test_that\\("', tests, value = TRUE)), value = TRUE, fixed = TRUE)
stopifnot(length(desc) == 1L)
r <- as.data.frame(testthat::test_file("tests/testthat/test-lnk_review_build.R",
                                       desc = desc, reporter = "silent",
                                       stop_on_failure = FALSE))
cat("RESULT", sum(r$failed), sum(r$error), sum(r$skipped), sum(r$passed), "\n")
"""


def run(job):
    i, marker, words, scratch, text = job
    d = os.path.join(scratch, "m%02d" % i)
    shutil.rmtree(d, ignore_errors=True)
    os.makedirs(d)
    for p in ("R", "inst", "tests"):
        shutil.copytree(p, os.path.join(d, p))
    for p in ("DESCRIPTION", "NAMESPACE"):
        shutil.copy(p, d)
    if marker and marker.startswith("column "):
        name = marker.split()[1]
        assert text.count(WRITTEN) == 1
        wrong = WRONG[dict(COLS)[name]] % "%s"
        text = text.replace(WRITTEN, WRITTEN + '  ex[["%s"]] <- sprintf("%s", ex[["%s"]])\n' % (name, wrong, name))
        open(os.path.join(d, SRC), "w").write(text)
    elif marker:
        assert text.count(marker) == 1, (marker, text.count(marker))
        at = text.index(marker)
        hits = [(text.rfind(a, 0, at), a, b) for a, b in TOKENS]
        pos, a, b = max(hits)
        assert pos >= 0
        text = text[:pos] + b + text[pos + len(a):]
        open(os.path.join(d, SRC), "w").write(text)
    # a file, not -e, which unescapes the backslashes
    open(os.path.join(d, "one.R"), "w").write(R)
    p = subprocess.run(["Rscript", "one.R", words], cwd=d, text=True, capture_output=True,
                       env=dict(os.environ, NOT_CRAN="true"))
    m = re.search(r"RESULT (\d+) (\d+) (\d+) (\d+)", p.stdout)
    shutil.rmtree(d)
    if not m:
        return [marker or "(none)", words, "", "", "", "did not run: " + p.stderr[-200:]]
    f, e, s, ok = map(int, m.groups())
    verdict = "caught" if f + e else "NOT CAUGHT"
    if not marker:
        verdict = "passes" if f + e + s == 0 and ok else "BASELINE FAILS"
    return [marker or "(none)", words, f, e, ok, verdict]


scratch, out = sys.argv[1:3]
text = open(SRC).read()
jobs = [(0, m, w, scratch, text) for m, w in MUTANTS]
jobs += [(0, "column " + n, "one row per segment and key", scratch, text) for n, _ in COLS]
# the unchanged source passes every test the mutants fail
jobs += [(0, None, w, scratch, text) for w in sorted({w for _, w in MUTANTS} | {"one row per segment and key"})]
jobs = [(i,) + j[1:] for i, j in enumerate(jobs)]
with ThreadPoolExecutor(8) as ex:
    rows = list(ex.map(run, jobs))
with open(out, "w", newline="") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["removed", "test", "failed", "errored", "passed", "verdict"])
    w.writerows([[" ".join(str(x).split()) if isinstance(x, str) else x for x in r] for r in rows])
bad = [r for r in rows if r[5] not in ("caught", "passes")]
print(len(rows) - len(bad), "of", len(rows), "as expected")
for r in bad:
    print(r)
sys.exit(1 if bad else 0)
