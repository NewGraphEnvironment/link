#!/usr/bin/env bash
# study_area_verify_negative.sh — prove data-raw/study_area_verify.sql can FAIL
# (link#262 acceptance: "negative-tested — delete a recompute row and confirm
# it fails").
#
# A guard nobody has seen fail is decoration, and a verify script is exactly the
# kind that accumulates checks nobody has ever watched go red. This runs the
# real script against real data in three states and asserts the answer each
# time — including the healthy one, because a guard that only ever returns one
# value is indistinguishable from a broken one.
#
#   1. as-is                          -> expect PASS (exit 0)
#   2. one log_recompute row gone     -> expect FAIL (exit non-zero)
#   3. wrong expected_n               -> expect FAIL (exit non-zero)
#   4a. bcfp pin removed              -> expect FAIL
#   4b.  ... plus -v unpinned_ok=<why> -> expect PASS
#   4c.  ... plus a whitespace reason  -> expect FAIL
#   5.  fresh_sha NULLed              -> expect FAIL
#   6.  one group's observations version gone -> expect FAIL (link#451)
#   6a. one host read another observations version -> expect FAIL (link#451)
#   6u. one group's dams load time gone         -> expect FAIL
#   6v.  ... its dams row gone                   -> expect FAIL
#   6w. one group's assessments load time gone  -> expect FAIL
#   6z.  ... an older build with neither beside it -> expect PASS
#   6x. one stream's access row gone            -> expect FAIL
#   6y. no streams_access table                 -> expect FAIL
#       (6u to 6y, 6z aside, also look for their own check's message)
#   6d. one habitat row un-settled    -> expect FAIL (link#349)
#   6e. newest recompute lifted a settled segment -> expect FAIL (link#349)
#   6f. an open log row a later finished row supersedes -> expect PASS (link#348 path)
#   6g. an open log row nothing supersedes          -> expect FAIL
#   6j. evidence judged (groups at 0.84.0)          -> expect PASS (link#434)
#   6k.  ... one lift's evidence deleted            -> expect FAIL
#   6l.  ... an evidence row beside no lift          -> expect FAIL
#   6p.  ... a second rule's evidence below its threshold -> expect FAIL (link#236)
#   6m. one holder judged (groups at HOLDER_FROM)    -> expect PASS (link#386)
#   6n.  ... a second judged group holds a gradient row -> expect FAIL
#   6o.  ... an override beside no natural barrier of its own -> expect FAIL
#   6q. PSCIS placement judged (groups at PSCIS_FROM) -> expect PASS (link#529)
#   6r.  ... a PSCIS barrier's placement row deleted  -> expect FAIL
#   6s.  ... a placement row's measure moved          -> expect FAIL
#   6t.  ... one assessment placed in a second group  -> expect FAIL
#
# Nothing durable is mutated: every case runs against a SCRATCH SCHEMA holding a
# copy of the run's rows, so the real persist is never touched at all. Not a
# transaction -- each `psql -f` is its own session, so a transaction opened here
# could not span the runs being tested.
#
# Usage:
#   bash data-raw/study_area_verify_negative.sh [run_uid] [source-schema]
#
# With no run_uid the most recent labelled run is used. HOLDER_FROM (default
# 0.93.0) is the link version from which the one-holder check judges a group
# (study_area_verify.sql's -v holder_from); a proof build made before the
# release passes HOLDER_FROM=0.0.0.
# PSCIS_FROM (default 0.96.0) is the same for the PSCIS placement checks
# (-v pscis_from); a proof build made before the release passes
# PSCIS_FROM=0.0.0.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC_SCHEMA="${2:-fresh}"
[[ "$SRC_SCHEMA" =~ ^[a-z_][a-z0-9_]*$ ]] || {
  echo "FATAL: '$SRC_SCHEMA' is not a bare schema name (lower-case letters, digits, underscore)." >&2
  exit 1
}
SCRATCH="zz_lnk_verify_negative"

export PGPASSWORD=postgres
# ON_ERROR_STOP is load-bearing on the SETUP heredoc below, not decoration:
# psql continues past a failed statement in a multi-statement script and still
# exits 0. Without it, a missing ${SRC_SCHEMA}.log_recompute (an older persist,
# pre-#262) would build a PARTIAL scratch schema silently, case 1 would report
# "healthy data FAILED", and the operator would be sent to debug
# study_area_verify.sql when the fault is in this script's own setup. Inert for
# the single-statement -c probes that share the array.
PSQL=(psql -h localhost -p 5432 -U postgres -d fwapg -t -A -v ON_ERROR_STOP=1)

RUN_UID="${1:-}"
if [ -z "$RUN_UID" ]; then
  RUN_UID=$("${PSQL[@]}" -c "SELECT coalesce((SELECT run_uid FROM ${SRC_SCHEMA}.log
              WHERE run_uid IS NOT NULL ORDER BY date_start DESC LIMIT 1), '')")
fi
if [ -z "$RUN_UID" ]; then
  echo "FATAL: no run_uid given and none found in ${SRC_SCHEMA}.log." >&2
  echo "  This script needs a completed labelled run to test against." >&2
  echo "  Run data-raw/study_area_run.sh first, or pass a run_uid." >&2
  exit 1
fi
echo "=== negative test of study_area_verify.sql against run $RUN_UID ==="

# Register the EXIT trap BEFORE anything it cleans up exists. Installing it
# after `CREATE SCHEMA` leaves a window -- the mktemp and the N_WSG query --
# in which `set -euo pipefail` can exit with no trap registered, leaking the
# scratch schema into the database. SCRATCH_MADE exists precisely so the trap
# can be armed early and still know whether there is anything to drop.
SCRATCH_MADE=0
VERIFY_LOG=""
cleanup() {
  [ -z "$VERIFY_LOG" ] || rm -f "$VERIFY_LOG"
  [ "$SCRATCH_MADE" = "1" ] || return 0
  "${PSQL[@]}" -c "DROP SCHEMA IF EXISTS ${SCRATCH} CASCADE" >/dev/null 2>&1 || true
}
trap cleanup EXIT

# A scratch copy: same shape, only this run's rows. The verify script takes
# -v schema=, so it runs against the copy unmodified — testing the shipped
# file, not a variant of it.
#
# SCRATCH_MADE is armed BEFORE the heredoc, not after. Adding ON_ERROR_STOP to
# the array above turned this from continue-and-exit-0 into abort-with-rc-3, so
# under `set -euo pipefail` a mid-heredoc failure exits INSIDE the window
# between CREATE SCHEMA and any later assignment -- and the trap would then
# decline to drop, leaking the schema. That is the exact leak the early trap was
# added to close: two individually-correct fixes, neither measured against the
# other. The flag means "this script may have created it", not "it finished";
# the heredoc's first statement is DROP SCHEMA IF EXISTS, so arming early is
# idempotent and free.
SCRATCH_MADE=1
"${PSQL[@]}" >/dev/null <<SQL
DROP SCHEMA IF EXISTS ${SCRATCH} CASCADE;
CREATE SCHEMA ${SCRATCH};
CREATE TABLE ${SCRATCH}.log            AS SELECT * FROM ${SRC_SCHEMA}.log
  WHERE run_uid = '${RUN_UID}';
CREATE TABLE ${SCRATCH}.log_recompute  AS SELECT * FROM ${SRC_SCHEMA}.log_recompute
  WHERE run_uid = '${RUN_UID}';
-- The loaded-input rows sections 1, 1b and 2c read (link#451), for the run's
-- groups and the four snapshot primitives only.
CREATE TABLE ${SCRATCH}.log_input      AS SELECT i.* FROM ${SRC_SCHEMA}.log_input i
  JOIN ${SRC_SCHEMA}.log l USING (run_id)
  WHERE l.run_uid = '${RUN_UID}'
    AND i.table_name IN ('bcfishobs.observations', 'fresh.modelled_stream_crossings',
                         'cabd.dams', 'whse_fish.pscis_assessment_svw');
CREATE TABLE ${SCRATCH}.streams        AS
  SELECT id_segment, watershed_group_code FROM ${SRC_SCHEMA}.streams
   WHERE watershed_group_code IN
     (SELECT watershed_group_code FROM ${SRC_SCHEMA}.log WHERE run_uid = '${RUN_UID}'
      UNION
      SELECT watershed_group_code FROM ${SRC_SCHEMA}.log_recompute WHERE run_uid = '${RUN_UID}');
SQL

N_WSG=$("${PSQL[@]}" -c "SELECT count(DISTINCT watershed_group_code) FROM ${SCRATCH}.log")
echo "  scratch schema $SCRATCH built: $N_WSG WSG(s)"

# Habitat for the link#349 invariant: one species and one group of the run
# with at least one access_<sp> = 0 row, copied SETTLED (accessible FALSE
# wherever access_<sp> = 0), so case 1 holds and case 6d has a row to undo.
# One group and one species keep the copy small; the assertion loops over
# whatever habitat tables the schema holds.
GATE_SP=""; GATE_WSG=""
for t in $("${PSQL[@]}" -c "SELECT table_name FROM information_schema.tables
             WHERE table_schema = '${SRC_SCHEMA}' AND table_type = 'BASE TABLE'
               AND table_name ~ '^streams_habitat_[a-z]+$' ORDER BY 1"); do
  sp="${t#streams_habitat_}"
  w=$("${PSQL[@]}" -c "SELECT a.watershed_group_code FROM ${SRC_SCHEMA}.streams_access a
        WHERE a.access_${sp} = 0 AND a.watershed_group_code IN
              (SELECT watershed_group_code FROM ${SCRATCH}.log)
        ORDER BY a.watershed_group_code LIMIT 1" 2>/dev/null || true)
  if [ -n "$w" ]; then GATE_SP="$sp"; GATE_WSG="$w"; break; fi
done
# The access row of every stream copied above, whether or not a gate species was
# found: the verify asks for one per stream. With a gate species, its column too.
"${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.streams_access AS
  SELECT id_segment, watershed_group_code${GATE_SP:+, access_${GATE_SP}}
    FROM ${SRC_SCHEMA}.streams_access
   WHERE watershed_group_code IN (SELECT watershed_group_code FROM ${SCRATCH}.streams);
ANALYZE ${SCRATCH}.streams;
ANALYZE ${SCRATCH}.streams_access;
SQL
if [ -n "$GATE_SP" ]; then
  "${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.streams_habitat_${GATE_SP} AS
  SELECT h.id_segment, h.watershed_group_code,
         (h.accessible AND a.access_${GATE_SP} IS DISTINCT FROM 0) AS accessible
    FROM ${SRC_SCHEMA}.streams_habitat_${GATE_SP} h
    JOIN ${SRC_SCHEMA}.streams_access a USING (id_segment, watershed_group_code)
   WHERE h.watershed_group_code = '${GATE_WSG}';
SQL
  echo "  habitat copied settled: ${GATE_SP} in ${GATE_WSG}"
fi

# Output goes to a file rather than /dev/null, and is REPLAYED whenever a case
# answers the wrong way. Discarding it entirely would leave "case 1 failed but
# should have passed" with nothing to act on — and that is the case an operator
# most needs to read, because it invalidates every case after it.
# One trap, armed above. A second `trap ... EXIT` would REPLACE the first
# rather than add to it, so both cleanups live in one handler.
VERIFY_LOG="$(mktemp "${TMPDIR:-/tmp}/lnk_verify_neg.XXXXXX")" || exit 1
[ -n "$VERIFY_LOG" ] || exit 1

run_verify() {   # $@ = extra psql -v flags; returns the exit code
  psql -h localhost -p 5432 -U postgres -d fwapg -q \
       -v ON_ERROR_STOP=1 -v run_uid="$RUN_UID" -v schema="$SCRATCH" "$@" \
       -f "$REPO_ROOT/data-raw/study_area_verify.sql" > "$VERIFY_LOG" 2>&1
}
show_verify() { sed 's/^/       | /' "$VERIFY_LOG" | tail -12; }

fails=0

# A case that must fail on ONE check: the exit status alone would also accept
# any other check firing, so the error has to be that check's own.
expect_own_fail() {   # <case and what was done> <text of the check's message>
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ $1 -> PASSED, but should have FAILED."
    show_verify
    fails=$((fails + 1))
  elif grep "ERROR:" "$VERIFY_LOG" | grep -qF -- "$2"; then
    echo "  ✓ $1 -> FAIL, on its own message (as expected)"
  else
    echo "  ✗ $1 -> FAILED, but not on the check it tests ($2)."
    show_verify
    fails=$((fails + 1))
  fi
}

# --- 1. healthy: must PASS ---------------------------------------------------
# Runs FIRST and is not optional. If this fails, the two cases below prove
# nothing — a script that always exits non-zero "detects" every defect.
if run_verify -v expected_n="$N_WSG"; then
  echo "  ✓ 1. healthy data              -> PASS (as expected)"
else
  echo "  ✗ 1. healthy data              -> FAILED, but should have passed."
  echo "       Every case below is meaningless until this one is green."
  show_verify
  fails=$((fails + 1))
fi

# --- 2. a missing recompute row: must FAIL -----------------------------------
# The acceptance criterion, literally. The DELETE hits the scratch copy only,
# and the EXIT trap drops that schema whatever happens.
# A run group: a group outside the run that the run recomputed (link#274)
# has no log row, so deleting its recompute row is no 'modelled but not
# recomputed' case.
VICTIM=$("${PSQL[@]}" -c "SELECT watershed_group_code FROM ${SCRATCH}.log_recompute
                           WHERE watershed_group_code IN (SELECT watershed_group_code FROM ${SCRATCH}.log)
                           ORDER BY watershed_group_code LIMIT 1")
if [ -z "$VICTIM" ]; then
  echo "  ⊘ 2. SKIPPED: run $RUN_UID has no log_recompute rows to delete."
  echo "       Absence reported as absence -- this is NOT a pass. The check"
  echo "       under test is 'modelled but not recomputed', so a run with zero"
  echo "       recompute rows cannot exercise it."
  fails=$((fails + 1))
else
  "${PSQL[@]}" -c "DELETE FROM ${SCRATCH}.log_recompute
                    WHERE watershed_group_code = '${VICTIM}'" >/dev/null
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ 2. $VICTIM recompute deleted -> PASSED, but should have FAILED."
    echo "       The modelled-vs-recomputed assertion is not firing."
    show_verify
    fails=$((fails + 1))
  else
    echo "  ✓ 2. $VICTIM recompute deleted -> FAIL (as expected)"
  fi
  # Restore by re-copying, not by rolling back: each run_verify opens its own
  # psql session, so a transaction here could not span it.
  "${PSQL[@]}" >/dev/null -c "INSERT INTO ${SCRATCH}.log_recompute
     SELECT * FROM ${SRC_SCHEMA}.log_recompute
      WHERE run_uid = '${RUN_UID}' AND watershed_group_code = '${VICTIM}'"
fi

# --- 3. a wrong expected_n: must FAIL ----------------------------------------
# Guards the externality itself. Without this, expected_n could be ignored
# entirely and cases 1 and 2 would not notice.
if run_verify -v expected_n=$((N_WSG + 1)); then
  echo "  ✗ 3. expected_n=$((N_WSG + 1)) (wrong)  -> PASSED, but should have FAILED."
  echo "       The scope assertion is not firing; a WSG that never logged"
  echo "       would be invisible to every check."
  show_verify
  fails=$((fails + 1))
else
  echo "  ✓ 3. expected_n=$((N_WSG + 1)) (wrong)  -> FAIL (as expected)"
fi

# --- 4. the unpinned escape: must FAIL without a reason, PASS with one --------
# `unpinned_ok` SUPPRESSES a raise, so a mis-wiring fails silently -- verify
# simply stops failing on unpinned runs and nobody finds out. That is the one
# direction this file exists to catch, and it was the only control in it with
# no case of its own.
# Premise first. If the run under test is ALREADY unpinned -- precisely the
# situation unpinned_ok exists for, and one preflight_local() sanctions -- the
# UPDATE below is a no-op and 4a/4b/4c would exercise nothing while printing
# three ticks. Case 2 three blocks up sets the standard: absence reported as
# absence, counted as a failure, never as a pass.
N_PINNED=$("${PSQL[@]}" -c "SELECT count(*) FROM ${SCRATCH}.log
                             WHERE bcfp_model_version IS NOT NULL")
if [ "${N_PINNED:-0}" = "0" ]; then
  echo "  ⊘ 4. SKIPPED: run $RUN_UID is already unpinned on every row, so"
  echo "       removing the pin changes nothing and 4a-4c would test nothing."
  echo "       Absence reported as absence -- this is NOT a pass."
  fails=$((fails + 1))
else
"${PSQL[@]}" -c "UPDATE ${SCRATCH}.log SET bcfp_model_version = NULL" >/dev/null
if run_verify -v expected_n="$N_WSG"; then
  echo "  ✗ 4a. unpinned, no reason      -> PASSED, but should have FAILED."
  echo "       The bcfp pin assertion is not firing."
  show_verify
  fails=$((fails + 1))
else
  echo "  ✓ 4a. unpinned, no reason      -> FAIL (as expected)"
fi
if run_verify -v expected_n="$N_WSG" -v unpinned_ok='negative test'; then
  echo "  ✓ 4b. unpinned + written reason-> PASS (as expected)"
else
  echo "  ✗ 4b. unpinned + written reason-> FAILED, but the escape should allow it."
  echo "       An escape that never works is the same as no escape."
  show_verify
  fails=$((fails + 1))
fi
# Whitespace is not a written justification.
if run_verify -v expected_n="$N_WSG" -v unpinned_ok='   '; then
  echo "  ✗ 4c. unpinned + blank reason  -> PASSED; whitespace accepted as a reason."
  fails=$((fails + 1))
else
  echo "  ✓ 4c. unpinned + blank reason  -> FAIL (as expected)"
fi
# Restore CORRELATED, per row. `SET col = (SELECT ... LIMIT 1)` would write one
# arbitrary source row's value to every row -- flattening, not restoring. That
# is harmless only while nothing runs after this point, and it is harmless for a
# reason another check enforces (section 2 asserts the hosts agree on the pin).
# A case 5 appended below would inherit a table whose pin column is uniform by
# construction, making a per-host pin defect structurally untestable: the
# fixture-cannot-reach-the-failure shape, arriving through a cleanup step.
# Case 2's restore is already correlated; this matches it.
"${PSQL[@]}" -c "UPDATE ${SCRATCH}.log t SET bcfp_model_version = s.bcfp_model_version
   FROM ${SRC_SCHEMA}.log s
  WHERE s.run_uid = '${RUN_UID}'
    AND s.host = t.host
    AND s.watershed_group_code = t.watershed_group_code" >/dev/null
fi

# --- 5. the code-identity columns: must FAIL when NULL (link#264) ------------
# fresh_sha was excused on the dispatcher for a reason that turned out to be
# false; it now has an unconditional assertion, and an assertion nobody has
# watched go red is decoration -- this is the case that watches. bcfishobs_sha
# left the loop when link#451 retired it; cases 6 and 6a cover what replaced it.
#
# Driven by a loop rather than written once, so a column added later
# joins by adding one word and cannot quietly be given a case that is never
# run. Each iteration restores CORRELATED per row, matching cases 2 and 4:
# a `SET col = (SELECT ... LIMIT 1)` would flatten the column across hosts and
# leave the NEXT iteration a fixture that cannot reach its own failure.
n=5
for col in fresh_sha; do
  n_present=$("${PSQL[@]}" -c "SELECT count(*) FROM ${SCRATCH}.log
                                WHERE ${col} IS NOT NULL")
  if [ "${n_present:-0}" = "0" ]; then
    echo "  ⊘ $n. SKIPPED: $col is already NULL on every row of $RUN_UID, so"
    echo "       nulling it changes nothing and this case would test nothing."
    echo "       Absence reported as absence -- this is NOT a pass. Expected"
    echo "       for any run logged before link v0.50.0."
    fails=$((fails + 1))
  else
    "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log SET ${col} = NULL" >/dev/null
    if run_verify -v expected_n="$N_WSG"; then
      echo "  ✗ $n. $col NULLed -> PASSED, but should have FAILED."
      echo "       The $col assertion is not firing."
      show_verify
      fails=$((fails + 1))
    else
      echo "  ✓ $n. $col NULLed -> FAIL (as expected)"
    fi
    "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log t SET ${col} = s.${col}
       FROM ${SRC_SCHEMA}.log s
      WHERE s.run_uid = '${RUN_UID}'
        AND s.host = t.host
        AND s.watershed_group_code = t.watershed_group_code" >/dev/null
  fi
  n=$((n + 1))
done

# --- 6. one group's observations version gone: must FAIL (link#451) ---------
# The observations a group read are named by the loaded object's version in
# its log_input row. One row without it is a group whose observations cannot be
# named, which bcfishobs_sha's NULL check used to stand in for.
OBS_RUN=$("${PSQL[@]}" -c "SELECT i.run_id FROM ${SCRATCH}.log_input i
            JOIN ${SCRATCH}.log l USING (run_id)
           WHERE l.date_end IS NOT NULL AND i.table_name = 'bcfishobs.observations'
             AND i.artifact_version_id IS NOT NULL ORDER BY i.run_id LIMIT 1")
if [ -z "$OBS_RUN" ]; then
  echo "  ⊘ 6. SKIPPED: no finished group of $RUN_UID has a recorded observations"
  echo "       version, so removing one tests nothing. Absence reported as"
  echo "       absence -- this is NOT a pass."
  fails=$((fails + 1))
else
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_input SET artifact_version_id = NULL
     WHERE run_id = '${OBS_RUN}' AND table_name = 'bcfishobs.observations'" >/dev/null
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ 6. observations version gone -> PASSED, but should have FAILED."
    show_verify
    fails=$((fails + 1))
  else
    echo "  ✓ 6. observations version gone -> FAIL (as expected)"
  fi
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_input t SET artifact_version_id = s.artifact_version_id
     FROM ${SRC_SCHEMA}.log_input s
    WHERE s.run_id = t.run_id AND s.table_name = t.table_name
      AND t.run_id = '${OBS_RUN}' AND t.table_name = 'bcfishobs.observations'" >/dev/null
fi

# --- 6a. one host read another observations version: must FAIL --------------
# Every row still carries a version, so only the cross-host agreement check
# (section 2c and its assertion) can catch it.
OBS_HOST=$("${PSQL[@]}" -c "SELECT host FROM ${SCRATCH}.log ORDER BY host LIMIT 1")
N_OBS_HOSTS=$("${PSQL[@]}" -c "SELECT count(DISTINCT host) FROM ${SCRATCH}.log")
if [ -z "$OBS_RUN" ] || [ "${N_OBS_HOSTS:-1}" -lt 2 ]; then
  echo "  ⊘ 6a. SKIPPED: run $RUN_UID has one host or no recorded observations"
  echo "       version, so hosts cannot disagree. NOT a pass."
  fails=$((fails + 1))
else
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_input i SET artifact_version_id = 'zz_other_version'
     FROM ${SCRATCH}.log l
    WHERE l.run_id = i.run_id AND l.host = '${OBS_HOST}'
      AND i.table_name = 'bcfishobs.observations'" >/dev/null
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ 6a. one host on another observations version -> PASSED, but should have FAILED."
    show_verify
    fails=$((fails + 1))
  else
    echo "  ✓ 6a. one host on another observations version -> FAIL (as expected)"
  fi
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_input t SET artifact_version_id = s.artifact_version_id
     FROM ${SRC_SCHEMA}.log_input s
    WHERE s.run_id = t.run_id AND s.table_name = t.table_name
      AND t.table_name = 'bcfishobs.observations'" >/dev/null
fi

# --- 6u/6v/6w. the dams' and the assessments' load time: must FAIL ----------
# One group's newest finished build, whose rows hold both now, so each case
# takes away one thing. An
# empty field and a missing row are two states the writer leaves, so both are
# tested, on the dams; the assessments go through the same statement.
INPUT_RUN=$("${PSQL[@]}" -c "SELECT l.run_id
            FROM (SELECT DISTINCT ON (watershed_group_code) run_id FROM ${SCRATCH}.log
                   WHERE date_end IS NOT NULL
                   ORDER BY watershed_group_code, date_start DESC) l
            JOIN ${SCRATCH}.log_input i USING (run_id)
           WHERE i.artifact_loaded_at IS NOT NULL
             AND i.table_name IN ('cabd.dams', 'whse_fish.pscis_assessment_svw')
           GROUP BY l.run_id HAVING count(*) = 2 ORDER BY l.run_id LIMIT 1")
if [ -z "$INPUT_RUN" ]; then
  echo "  ⊘ 6u-6w. SKIPPED: no finished group of $RUN_UID has a load time for both"
  echo "       the dams and the assessments, so there is none to remove. Absence"
  echo "       reported as absence -- this is NOT a pass."
  fails=$((fails + 1))
else
  input_restore() {   # <table>: the group's row as the run wrote it
    "${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.log_input WHERE run_id = '${INPUT_RUN}' AND table_name = '$1';
       INSERT INTO ${SCRATCH}.log_input SELECT * FROM ${SRC_SCHEMA}.log_input
        WHERE run_id = '${INPUT_RUN}' AND table_name = '$1'"
  }
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_input SET artifact_loaded_at = NULL
     WHERE run_id = '${INPUT_RUN}' AND table_name = 'cabd.dams'" >/dev/null
  expect_own_fail "6u. dams load time gone" "no recorded load time for cabd.dams"
  "${PSQL[@]}" -c "DELETE FROM ${SCRATCH}.log_input
     WHERE run_id = '${INPUT_RUN}' AND table_name = 'cabd.dams'" >/dev/null
  expect_own_fail "6v. dams row gone" "no recorded load time for cabd.dams"
  input_restore cabd.dams
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_input SET artifact_loaded_at = NULL
     WHERE run_id = '${INPUT_RUN}' AND table_name = 'whse_fish.pscis_assessment_svw'" >/dev/null
  expect_own_fail "6w. assessments load time gone" "no recorded load time for whse_fish.pscis_assessment_svw"
  input_restore whse_fish.pscis_assessment_svw
  # The remedy the message gives: a later finished build of the group, with its
  # load times, beside the first, which has none. The one that started last is
  # what counts, even where the first ended after it.
  # (The observations check judges every finished row, so the first keeps its own.)
  "${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.neg6z AS SELECT * FROM ${SCRATCH}.log WHERE run_id = '${INPUT_RUN}';
UPDATE ${SCRATCH}.neg6z SET run_id = run_id || '-neg6z', date_start = date_start - interval '1 second',
       date_end = date_end + interval '1 second';
INSERT INTO ${SCRATCH}.log SELECT * FROM ${SCRATCH}.neg6z;
DROP TABLE ${SCRATCH}.neg6z;
CREATE TABLE ${SCRATCH}.neg6z AS SELECT * FROM ${SCRATCH}.log_input WHERE run_id = '${INPUT_RUN}';
UPDATE ${SCRATCH}.neg6z SET run_id = run_id || '-neg6z',
       artifact_loaded_at = CASE WHEN table_name = 'bcfishobs.observations' THEN artifact_loaded_at END;
INSERT INTO ${SCRATCH}.log_input SELECT * FROM ${SCRATCH}.neg6z;
DROP TABLE ${SCRATCH}.neg6z;
SQL
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✓ 6z. re-modelled with load times -> PASS (as expected)"
  else
    echo "  ✗ 6z. re-modelled with load times -> FAILED, but should have passed."
    show_verify
    fails=$((fails + 1))
  fi
  "${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.log WHERE run_id LIKE '%-neg6z';
     DELETE FROM ${SCRATCH}.log_input WHERE run_id LIKE '%-neg6z'"
fi

# --- 6x/6y. a stream with no access row: must FAIL ---------------------------
# 6x holds one row aside and puts it back; 6y renames the table away and back.
"${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.access_held AS
  SELECT * FROM ${SCRATCH}.streams_access ORDER BY watershed_group_code, id_segment LIMIT 1;
DELETE FROM ${SCRATCH}.streams_access a USING ${SCRATCH}.access_held h
 WHERE a.id_segment = h.id_segment AND a.watershed_group_code = h.watershed_group_code;
SQL
expect_own_fail "6x. one access row gone" "1 stream(s) have no access row"
"${PSQL[@]}" >/dev/null <<SQL
INSERT INTO ${SCRATCH}.streams_access SELECT * FROM ${SCRATCH}.access_held;
DROP TABLE ${SCRATCH}.access_held;
ALTER TABLE ${SCRATCH}.streams_access RENAME TO streams_access_away;
SQL
expect_own_fail "6y. no streams_access" "streams_access does not exist"
"${PSQL[@]}" >/dev/null -c "ALTER TABLE ${SCRATCH}.streams_access_away RENAME TO streams_access"

# --- 6b. fresh_dirty TRUE: must FAIL -----------------------------------------
# A different mutation from the NULL cases above, and the one the first draft
# of link#264 shipped with no arm at all: fresh_sha present but describing a
# modified tree. The columns being non-NULL is what made the run PASS, which
# is exactly why a NULL-only sweep cannot find it.
"${PSQL[@]}" -c "UPDATE ${SCRATCH}.log SET fresh_dirty = TRUE" >/dev/null
if run_verify -v expected_n="$N_WSG"; then
  echo "  ✗ 6b. fresh_dirty=TRUE         -> PASSED, but should have FAILED."
  echo "       A dirty fresh makes log.fresh_sha a lie and nothing caught it."
  show_verify
  fails=$((fails + 1))
else
  echo "  ✓ 6b. fresh_dirty=TRUE         -> FAIL (as expected)"
fi
"${PSQL[@]}" -c "UPDATE ${SCRATCH}.log t SET fresh_dirty = s.fresh_dirty
   FROM ${SRC_SCHEMA}.log s
  WHERE s.run_uid = '${RUN_UID}'
    AND s.host = t.host
    AND s.watershed_group_code = t.watershed_group_code" >/dev/null

# --- 6c. hosts disagreeing on an input: must FAIL ----------------------------
# Section 2b prints this verdict, so it needs an assertion behind it or the
# script prints the word FAIL and exits 0. Only runs where there IS a second
# host to disagree with -- on a single-host run the state is unreachable, and
# an unreachable case reported as a pass is the thing this file exists against.
N_HOSTS=$("${PSQL[@]}" -c "SELECT count(DISTINCT host) FROM ${SCRATCH}.log")
if [ "${N_HOSTS:-1}" -lt 2 ]; then
  echo "  ⊘ 6c. SKIPPED: run $RUN_UID used one host, so hosts cannot disagree."
  echo "       Absence reported as absence -- this is NOT a pass. Counted as a"
  echo "       failure, like cases 2, 4 and 5/6: without it the banner would"
  echo "       read 'the verify script fails when it should' about a brand-new"
  echo "       assertion this run never exercised."
  fails=$((fails + 1))
else
  ODD=$("${PSQL[@]}" -c "SELECT host FROM ${SCRATCH}.log ORDER BY host DESC LIMIT 1")
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log SET fresh_sha = 'deadbeefdeadbeefdeadbeefdeadbeefdeadbeef'
                    WHERE host = '${ODD}'" >/dev/null
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ 6c. $ODD on a different fresh -> PASSED, but should have FAILED."
    show_verify
    fails=$((fails + 1))
  else
    echo "  ✓ 6c. $ODD on a different fresh -> FAIL (as expected)"
  fi
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log t SET fresh_sha = s.fresh_sha
     FROM ${SRC_SCHEMA}.log s
    WHERE s.run_uid = '${RUN_UID}'
      AND s.host = t.host
      AND s.watershed_group_code = t.watershed_group_code" >/dev/null
fi

# --- 6d. a habitat row accessible where access_<sp> = 0: must FAIL (#349) ---
if [ -z "$GATE_SP" ]; then
  echo "  ⊘ 6d. SKIPPED: no group of $RUN_UID has an access_<sp> = 0 row, so"
  echo "       there is no habitat row to un-settle. Absence reported as"
  echo "       absence -- this is NOT a pass."
  fails=$((fails + 1))
else
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.streams_habitat_${GATE_SP} h SET accessible = TRUE
     WHERE (h.id_segment, h.watershed_group_code) IN (
       SELECT a.id_segment, a.watershed_group_code FROM ${SCRATCH}.streams_access a
        WHERE a.access_${GATE_SP} = 0 AND a.watershed_group_code = '${GATE_WSG}'
        ORDER BY a.id_segment LIMIT 1)" >/dev/null
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ 6d. ${GATE_SP} row un-settled -> PASSED, but should have FAILED."
    echo "       The habitat-settled assertion is not firing."
    show_verify
    fails=$((fails + 1))
  else
    echo "  ✓ 6d. ${GATE_SP} row un-settled -> FAIL (as expected)"
  fi
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.streams_habitat_${GATE_SP} h SET accessible = FALSE
     FROM ${SCRATCH}.streams_access a
    WHERE a.id_segment = h.id_segment AND a.watershed_group_code = h.watershed_group_code
      AND a.access_${GATE_SP} = 0" >/dev/null
fi

# --- 6e. the newest recompute reports lifted-but-settled segments: FAIL -----
# A log_recompute from before #349 has no habitat_gate_lifted column; the
# scratch copy gets it here (NULL, which passes), so the case can always run.
"${PSQL[@]}" -c "ALTER TABLE ${SCRATCH}.log_recompute
                   ADD COLUMN IF NOT EXISTS habitat_gate_lifted integer" >/dev/null
LIFT_WSG=$("${PSQL[@]}" -c "SELECT watershed_group_code FROM ${SCRATCH}.log_recompute
                             WHERE date_end IS NOT NULL
                               AND watershed_group_code IN (SELECT watershed_group_code FROM ${SCRATCH}.log)
                             ORDER BY watershed_group_code LIMIT 1")
if [ -z "$LIFT_WSG" ]; then
  echo "  ⊘ 6e. SKIPPED: run $RUN_UID has no finished recompute row."
  echo "       Absence reported as absence -- this is NOT a pass."
  fails=$((fails + 1))
else
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_recompute SET habitat_gate_lifted = 3
     WHERE recompute_id = (SELECT recompute_id FROM ${SCRATCH}.log_recompute
                            WHERE watershed_group_code = '${LIFT_WSG}' AND date_end IS NOT NULL
                            ORDER BY date_start DESC LIMIT 1)" >/dev/null
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ 6e. ${LIFT_WSG} lifted 3      -> PASSED, but should have FAILED."
    echo "       The lifted-after-settle assertion is not firing."
    show_verify
    fails=$((fails + 1))
  else
    echo "  ✓ 6e. ${LIFT_WSG} lifted 3      -> FAIL (as expected)"
  fi
  "${PSQL[@]}" -c "UPDATE ${SCRATCH}.log_recompute SET habitat_gate_lifted = NULL
                    WHERE watershed_group_code = '${LIFT_WSG}'" >/dev/null
fi

# --- 6f/6g. an open modelling row (date_end NULL), superseded or not ----------
# A failed attempt keeps its row open (.lnk_log_run_fail()). The link#348 path
# re-models the group under the same run_uid, so the run carries the open row
# beside the finished one: that must PASS (6f). An open row that no later row
# finished is a group the run never built: that must FAIL (6g). 2026-10-23's
# OKAN is the case that found the first one being read as the second.
OPEN_WSG=$("${PSQL[@]}" -c "SELECT watershed_group_code FROM ${SCRATCH}.log
                             WHERE date_end IS NOT NULL
                             ORDER BY watershed_group_code DESC LIMIT 1")
if [ -z "$OPEN_WSG" ]; then
  echo "  ⊘ 6f/6g. SKIPPED: no finished log row to shadow."
  fails=$((fails + 1))
else
  # One session: the temp copy is edited, then inserted, so no row of the
  # scratch log is ever targeted by position.
  "${PSQL[@]}" >/dev/null <<SQL
CREATE TEMP TABLE neg6f AS
  SELECT * FROM ${SCRATCH}.log WHERE watershed_group_code = '${OPEN_WSG}'
     AND date_end IS NOT NULL ORDER BY date_start DESC LIMIT 1;
UPDATE neg6f SET run_id = run_id || '-neg6f', date_start = date_start - interval '1 hour',
       date_end = NULL, notes = 'run failed or interrupted (negative test)';
INSERT INTO ${SCRATCH}.log SELECT * FROM neg6f;
SQL
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✓ 6f. $OPEN_WSG open row, superseded -> PASS (as expected)"
  else
    echo "  ✗ 6f. $OPEN_WSG open row, superseded -> FAILED, but should have passed."
    echo "       A failed attempt re-modelled under the run_uid (link#348) is read as unfinished."
    show_verify
    fails=$((fails + 1))
  fi
  "${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.log WHERE run_id LIKE '%-neg6f'"
  "${PSQL[@]}" >/dev/null -c "UPDATE ${SCRATCH}.log SET date_end = NULL
      WHERE watershed_group_code = '${OPEN_WSG}'"
  if run_verify -v expected_n="$N_WSG"; then
    echo "  ✗ 6g. $OPEN_WSG open row, not superseded -> PASSED, but should have FAILED."
    echo "       The never-finished assertion is not firing."
    show_verify
    fails=$((fails + 1))
  else
    echo "  ✓ 6g. $OPEN_WSG open row, not superseded -> FAIL (as expected)"
  fi
  "${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.log WHERE watershed_group_code = '${OPEN_WSG}';
     INSERT INTO ${SCRATCH}.log SELECT * FROM ${SRC_SCHEMA}.log
      WHERE run_uid = '${RUN_UID}' AND watershed_group_code = '${OPEN_WSG}'"
fi

# --- 6h. a group outside the run, recomputed because it reads it (link#274) --
# Its recompute row has no log row of the run: that must PASS (6h), and its
# lifted-but-settled segments are reported, not raised (6i). ZZZZ is no
# watershed group, so the copy cannot collide with a real one.
"${PSQL[@]}" >/dev/null <<SQL
CREATE TEMP TABLE neg6h AS
  SELECT * FROM ${SCRATCH}.log_recompute WHERE date_end IS NOT NULL
   ORDER BY watershed_group_code, date_start DESC LIMIT 1;
UPDATE neg6h SET recompute_id = recompute_id || '-neg6h', watershed_group_code = 'ZZZZ',
       habitat_gate_lifted = NULL;
INSERT INTO ${SCRATCH}.log_recompute SELECT * FROM neg6h;
SQL
if run_verify -v expected_n="$N_WSG"; then
  echo "  ✓ 6h. outside reader recomputed -> PASS (as expected)"
else
  echo "  ✗ 6h. outside reader recomputed -> FAILED, but should have passed."
  echo "       A group the run recomputed because it reads the run is read as one of the run's."
  show_verify
  fails=$((fails + 1))
fi
"${PSQL[@]}" >/dev/null -c "UPDATE ${SCRATCH}.log_recompute SET habitat_gate_lifted = 3
    WHERE recompute_id LIKE '%-neg6h'"
if run_verify -v expected_n="$N_WSG" && grep -q "groups outside the run, recomputed because they read it" "$VERIFY_LOG"; then
  echo "  ✓ 6i. outside reader lifted 3   -> PASS, reported (as expected)"
else
  echo "  ✗ 6i. outside reader lifted 3   -> should PASS and report it."
  show_verify
  fails=$((fails + 1))
fi
"${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.log_recompute WHERE recompute_id LIKE '%-neg6h'"

# --- 6j/6k/6l. what each lift rests on (link#434) ---------------------------
# The run's barrier_overrides and barrier_override_evidence are copied for its
# groups. The check judges only groups built at link 0.84.0 or later, and so
# do these cases: a run built before that wrote no evidence, so it is skipped
# (reported, not counted: the run cannot exercise the check). On a newer run,
# 6j must PASS (a build's evidence agrees with its lifts), 6k must FAIL (a lift
# with no evidence) and 6l must FAIL (evidence for no lift).
HAS_EV=$("${PSQL[@]}" -c "SELECT to_regclass('${SRC_SCHEMA}.barrier_override_evidence') IS NOT NULL")
# The groups the check judges, chosen as the check chooses them: each group's
# newest finished build of the run, at 0.84.0 or later.
JUDGED="SELECT watershed_group_code FROM (
           SELECT DISTINCT ON (watershed_group_code) watershed_group_code, link_version
             FROM ${SCRATCH}.log WHERE date_end IS NOT NULL
            ORDER BY watershed_group_code, date_end DESC) l
          WHERE (string_to_array(link_version, '.'))[1:3]::int[] >= ARRAY[0, 84, 0]"
N_NEW=$("${PSQL[@]}" -c "SELECT count(*) FROM (${JUDGED}) j")
if [ "$N_NEW" = "0" ]; then
  echo "  ⊘ 6j-6l. SKIPPED: run $RUN_UID was built before link 0.84.0, which"
  echo "       wrote no evidence; the check leaves it unjudged (not counted)."
elif [ "$HAS_EV" != "t" ]; then
  echo "  ⊘ 6j-6l. SKIPPED: ${SRC_SCHEMA} has no barrier_override_evidence."
  fails=$((fails + 1))
else
  "${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.barrier_overrides AS
  SELECT * FROM ${SRC_SCHEMA}.barrier_overrides
   WHERE watershed_group_code IN (SELECT watershed_group_code FROM ${SCRATCH}.log);
CREATE TABLE ${SCRATCH}.barrier_override_evidence AS
  SELECT * FROM ${SRC_SCHEMA}.barrier_override_evidence
   WHERE watershed_group_code IN (SELECT watershed_group_code FROM ${SCRATCH}.log);
SQL
  EV_ROW=$("${PSQL[@]}" -c "SELECT watershed_group_code || '|' || species_code || '|' ||
                                   blue_line_key || '|' || downstream_route_measure
                              FROM ${SCRATCH}.barrier_overrides
                             WHERE watershed_group_code IN (${JUDGED})
                             ORDER BY 1 LIMIT 1")
  if [ -z "$EV_ROW" ]; then
    echo "  ⊘ 6j-6l. SKIPPED: run $RUN_UID lifted no barrier."
    fails=$((fails + 1))
  else
    IFS='|' read -r EV_W EV_SP EV_BLK EV_DRM <<< "$EV_ROW"
    if run_verify -v expected_n="$N_WSG"; then
      echo "  ✓ 6j. evidence judged          -> PASS (as expected)"
    else
      echo "  ✗ 6j. evidence judged          -> FAILED, but should have passed."
      show_verify
      fails=$((fails + 1))
    fi
    # 6p (link#236): a second rule's evidence for one lift, below that rule's
    # threshold. Only where the table names rules (0.93.0 on).
    HAS_RULE=$("${PSQL[@]}" -c "SELECT count(*) FROM information_schema.columns
                 WHERE table_schema = '${SCRATCH}'
                   AND table_name = 'barrier_override_evidence'
                   AND column_name = 'lift_rule'")
    P_KEY=$("${PSQL[@]}" -c "SELECT evidence_key FROM ${SCRATCH}.barrier_override_evidence
               WHERE evidence = 'observation' AND watershed_group_code IN (${JUDGED})
               ORDER BY 1 LIMIT 1")
    if [ "$HAS_RULE" = "0" ] || [ -z "$P_KEY" ]; then
      echo "  ⊘ 6p. SKIPPED: no lift_rule column, or no observation evidence (not counted)."
    else
      "${PSQL[@]}" >/dev/null -c "INSERT INTO ${SCRATCH}.barrier_override_evidence
          (blue_line_key, downstream_route_measure, species_code, evidence,
           evidence_key, watershed_group_code, observation_threshold, lift_rule)
          SELECT blue_line_key, downstream_route_measure, species_code, evidence,
                 evidence_key, watershed_group_code, 99, 'neg6p'
            FROM ${SCRATCH}.barrier_override_evidence
           WHERE evidence_key = '${P_KEY}' AND evidence = 'observation' LIMIT 1"
      if run_verify -v expected_n="$N_WSG"; then
        echo "  ✗ 6p. a rule's evidence below its threshold -> PASSED, but should have FAILED."
        show_verify
        fails=$((fails + 1))
      elif grep -q "fewer records than their threshold" "$VERIFY_LOG"; then
        echo "  ✓ 6p. a rule's evidence below its threshold -> FAIL (as expected)"
      else
        echo "  ✗ 6p. a rule's evidence below its threshold -> FAILED, but on another check."
        show_verify
        fails=$((fails + 1))
      fi
      "${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.barrier_override_evidence WHERE lift_rule = 'neg6p'"
    fi
    "${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.ev_held AS
  SELECT * FROM ${SCRATCH}.barrier_override_evidence
   WHERE watershed_group_code = '${EV_W}' AND species_code = '${EV_SP}'
     AND blue_line_key = ${EV_BLK} AND downstream_route_measure = ${EV_DRM};
DELETE FROM ${SCRATCH}.barrier_override_evidence
 WHERE watershed_group_code = '${EV_W}' AND species_code = '${EV_SP}'
   AND blue_line_key = ${EV_BLK} AND downstream_route_measure = ${EV_DRM};
SQL
    if run_verify -v expected_n="$N_WSG"; then
      echo "  ✗ 6k. $EV_W $EV_SP lift with no evidence -> PASSED, but should have FAILED."
      show_verify
      fails=$((fails + 1))
    else
      echo "  ✓ 6k. $EV_W $EV_SP lift with no evidence -> FAIL (as expected)"
    fi
    "${PSQL[@]}" >/dev/null <<SQL
INSERT INTO ${SCRATCH}.barrier_override_evidence SELECT * FROM ${SCRATCH}.ev_held;
DELETE FROM ${SCRATCH}.barrier_overrides
 WHERE watershed_group_code = '${EV_W}' AND species_code = '${EV_SP}'
   AND blue_line_key = ${EV_BLK} AND downstream_route_measure = ${EV_DRM};
SQL
    if run_verify -v expected_n="$N_WSG"; then
      echo "  ✗ 6l. $EV_W $EV_SP evidence for no lift -> PASSED, but should have FAILED."
      show_verify
      fails=$((fails + 1))
    else
      echo "  ✓ 6l. $EV_W $EV_SP evidence for no lift -> FAIL (as expected)"
    fi
  fi
  "${PSQL[@]}" >/dev/null <<SQL
DROP TABLE IF EXISTS ${SCRATCH}.ev_held;
DROP TABLE ${SCRATCH}.barrier_overrides;
DROP TABLE ${SCRATCH}.barrier_override_evidence;
SQL
fi

# --- 6m/6n/6o. one holder per position (link#386) ---------------------------
# The run's barriers, overrides and evidence are copied for the groups the
# check judges: each group's newest finished build of the run at HOLDER_FROM or
# later. A run with no such group is skipped (reported, not counted). 6m must
# PASS and must say it judged at least one group; 6n (a gradient row a second
# judged group also holds) and 6o (an override and its evidence beside no
# natural barrier of the group's own) must FAIL.
HOLDER_FROM="${HOLDER_FROM:-0.93.0}"
case "$HOLDER_FROM" in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "FATAL: HOLDER_FROM must be a version a.b.c (got '$HOLDER_FROM')" >&2; exit 1 ;;
esac
HJUDGED="SELECT watershed_group_code FROM (
           SELECT DISTINCT ON (watershed_group_code) watershed_group_code, link_version
             FROM ${SCRATCH}.log WHERE date_end IS NOT NULL
            ORDER BY watershed_group_code, date_end DESC) l
          WHERE (string_to_array(link_version, '.'))[1:3]::int[]
                >= (string_to_array('${HOLDER_FROM}', '.'))[1:3]::int[]"
N_HOLD=$("${PSQL[@]}" -c "SELECT count(*) FROM (${HJUDGED}) j")
if [ "$N_HOLD" = "0" ]; then
  echo "  ⊘ 6m-6o. SKIPPED: no group of run $RUN_UID was built at $HOLDER_FROM or"
  echo "       later; the check leaves it unjudged (not counted)."
else
  "${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.barriers AS
  SELECT * FROM ${SRC_SCHEMA}.barriers
   WHERE watershed_group_code IN (${HJUDGED});
CREATE TABLE ${SCRATCH}.barrier_overrides AS
  SELECT * FROM ${SRC_SCHEMA}.barrier_overrides
   WHERE watershed_group_code IN (${HJUDGED});
CREATE TABLE ${SCRATCH}.barrier_override_evidence AS
  SELECT * FROM ${SRC_SCHEMA}.barrier_override_evidence
   WHERE watershed_group_code IN (${HJUDGED});
SQL
  if run_verify -v expected_n="$N_WSG" -v holder_from="$HOLDER_FROM" &&
     grep -Eq "judged [1-9][0-9]* group" "$VERIFY_LOG"; then
    echo "  ✓ 6m. one holder judged ($N_HOLD group(s)) -> PASS (as expected)"
  else
    echo "  ✗ 6m. one holder judged       -> FAILED or judged nothing, but should have passed."
    show_verify
    fails=$((fails + 1))
  fi
  H_ROW=$("${PSQL[@]}" -c "SELECT b.id_barrier || '|' || b.watershed_group_code || '|' || o.watershed_group_code
                             FROM ${SCRATCH}.barriers b
                             JOIN (${HJUDGED}) o ON o.watershed_group_code <> b.watershed_group_code
                            WHERE b.barrier_source = 'GRADIENT'
                            ORDER BY 1 LIMIT 1")
  if [ -z "$H_ROW" ]; then
    echo "  ⊘ 6n. SKIPPED: fewer than two judged groups, or no gradient row."
    fails=$((fails + 1))
  else
    IFS='|' read -r H_ID H_FROM H_TO <<< "$H_ROW"
    "${PSQL[@]}" >/dev/null -c "INSERT INTO ${SCRATCH}.barriers
        SELECT id_barrier || '-neg6n', '${H_TO}', barrier_source, barrier_subtype,
               passability, blocks_species, linear_feature_id, blue_line_key,
               watershed_key, downstream_route_measure, wscode_ltree,
               localcode_ltree, geom
          FROM ${SCRATCH}.barriers
         WHERE id_barrier = '${H_ID}' AND watershed_group_code = '${H_FROM}'"
    if run_verify -v expected_n="$N_WSG" -v holder_from="$HOLDER_FROM"; then
      echo "  ✗ 6n. $H_TO also holds $H_FROM's gradient row -> PASSED, but should have FAILED."
      show_verify
      fails=$((fails + 1))
    else
      echo "  ✓ 6n. $H_TO also holds $H_FROM's gradient row -> FAIL (as expected)"
    fi
    "${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.barriers WHERE id_barrier LIKE '%-neg6n'"
  fi
  # A position 10 km past the end of the line's highest barrier row of the
  # group, so no natural barrier of the group's own sits within 1 m of it.
  O_ROW=$("${PSQL[@]}" -c "SELECT watershed_group_code || '|' || blue_line_key || '|' ||
                                  (max(downstream_route_measure) + 10000)::bigint
                             FROM ${SCRATCH}.barriers
                            WHERE watershed_group_code IN (${HJUDGED})
                            GROUP BY watershed_group_code, blue_line_key
                            ORDER BY 1 LIMIT 1")
  if [ -z "$O_ROW" ]; then
    echo "  ⊘ 6o. SKIPPED: no barrier row in a judged group."
    fails=$((fails + 1))
  else
    IFS='|' read -r O_W O_BLK O_DRM <<< "$O_ROW"
    # The evidence row comes too, so the lift-against-evidence check (6j-6l)
    # agrees and only the one-holder check can fail the run.
    "${PSQL[@]}" >/dev/null <<SQL
INSERT INTO ${SCRATCH}.barrier_overrides (blue_line_key, downstream_route_measure,
                                          species_code, watershed_group_code)
VALUES (${O_BLK}, ${O_DRM}, 'NEG6O', '${O_W}');
INSERT INTO ${SCRATCH}.barrier_override_evidence (blue_line_key,
  downstream_route_measure, species_code, watershed_group_code, evidence, evidence_key)
VALUES (${O_BLK}, ${O_DRM}, 'NEG6O', '${O_W}', 'habitat', 'neg6o');
SQL
    if run_verify -v expected_n="$N_WSG" -v holder_from="$HOLDER_FROM"; then
      echo "  ✗ 6o. $O_W override beside no barrier of its own -> PASSED, but should have FAILED."
      show_verify
      fails=$((fails + 1))
    elif grep -q "no natural barrier of its own" "$VERIFY_LOG"; then
      echo "  ✓ 6o. $O_W override beside no barrier of its own -> FAIL (as expected)"
    else
      echo "  ✗ 6o. $O_W override beside no barrier of its own -> FAILED, but on another check."
      show_verify
      fails=$((fails + 1))
    fi
    "${PSQL[@]}" >/dev/null <<SQL
DELETE FROM ${SCRATCH}.barrier_overrides WHERE species_code = 'NEG6O';
DELETE FROM ${SCRATCH}.barrier_override_evidence WHERE species_code = 'NEG6O';
SQL
  fi
  "${PSQL[@]}" >/dev/null <<SQL
DROP TABLE ${SCRATCH}.barriers;
DROP TABLE ${SCRATCH}.barrier_overrides;
DROP TABLE ${SCRATCH}.barrier_override_evidence;
SQL
fi

# --- 6q/6r/6s/6t. where link placed each PSCIS assessment (link#529) -------
# The run's pscis rows and its PSCIS barriers are copied for the groups the
# check judges: each group's newest finished build of the run at PSCIS_FROM or
# later. A source schema with no pscis table, or a run with no such group, is
# skipped (reported, not counted). 6q must PASS and must say it judged at least
# one group; 6r (a PSCIS barrier's placement row deleted), 6s (a placement's
# measure moved off its barrier's) and 6t (one assessment placed in a second
# judged group) must each FAIL on their own check.
PSCIS_FROM="${PSCIS_FROM:-0.96.0}"
case "$PSCIS_FROM" in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "FATAL: PSCIS_FROM must be a version a.b.c (got '$PSCIS_FROM')" >&2; exit 1 ;;
esac
PJUDGED="SELECT watershed_group_code FROM (
           SELECT DISTINCT ON (watershed_group_code) watershed_group_code, link_version
             FROM ${SCRATCH}.log WHERE date_end IS NOT NULL
            ORDER BY watershed_group_code, date_end DESC) l
          WHERE (string_to_array(link_version, '.'))[1:3]::int[]
                >= (string_to_array('${PSCIS_FROM}', '.'))[1:3]::int[]"
HAS_PSCIS=$("${PSQL[@]}" -c "SELECT to_regclass('${SRC_SCHEMA}.pscis') IS NOT NULL")
N_PJ=$("${PSQL[@]}" -c "SELECT count(*) FROM (${PJUDGED}) j")
if [ "$HAS_PSCIS" != "t" ]; then
  echo "  ⊘ 6q-6t. SKIPPED: ${SRC_SCHEMA} has no pscis table (built before link#529)."
elif [ "$N_PJ" = "0" ]; then
  echo "  ⊘ 6q-6t. SKIPPED: no group of run $RUN_UID was built at $PSCIS_FROM or"
  echo "       later; the check leaves it unjudged (not counted)."
else
  # Only PSCIS barriers: the one-holder check then reads no gradient row and
  # no override, so only the placement checks can fail the run.
  "${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.barriers AS
  SELECT * FROM ${SRC_SCHEMA}.barriers
   WHERE barrier_source = 'PSCIS' AND watershed_group_code IN (${PJUDGED});
CREATE TABLE ${SCRATCH}.pscis AS
  SELECT * FROM ${SRC_SCHEMA}.pscis
   WHERE watershed_group_code IN (${PJUDGED});
SQL
  if run_verify -v expected_n="$N_WSG" -v pscis_from="$PSCIS_FROM" &&
     grep -Eq "PSCIS placement \(link#529\): judged [1-9][0-9]* group" "$VERIFY_LOG"; then
    echo "  ✓ 6q. PSCIS placement judged ($N_PJ group(s)) -> PASS (as expected)"
  else
    echo "  ✗ 6q. PSCIS placement judged  -> FAILED or judged nothing, but should have passed."
    show_verify
    fails=$((fails + 1))
  fi
  P_ROW=$("${PSQL[@]}" -c "SELECT p.stream_crossing_id || '|' || p.watershed_group_code
                             FROM ${SCRATCH}.pscis p
                             JOIN ${SCRATCH}.barriers b
                               ON b.watershed_group_code = p.watershed_group_code
                              AND b.id_barrier = p.stream_crossing_id::text
                            ORDER BY 1 LIMIT 1")
  if [ -z "$P_ROW" ]; then
    echo "  ⊘ 6r-6s. SKIPPED: no PSCIS barrier in a judged group."
    fails=$((fails + 1))
  else
    IFS='|' read -r P_ID P_W <<< "$P_ROW"
    "${PSQL[@]}" >/dev/null <<SQL
CREATE TABLE ${SCRATCH}.pscis_held AS
  SELECT * FROM ${SCRATCH}.pscis
   WHERE stream_crossing_id = ${P_ID} AND watershed_group_code = '${P_W}';
DELETE FROM ${SCRATCH}.pscis
 WHERE stream_crossing_id = ${P_ID} AND watershed_group_code = '${P_W}';
SQL
    if run_verify -v expected_n="$N_WSG" -v pscis_from="$PSCIS_FROM"; then
      echo "  ✗ 6r. $P_W PSCIS $P_ID placement deleted -> PASSED, but should have FAILED."
      show_verify
      fails=$((fails + 1))
    elif grep -q "with no placement row" "$VERIFY_LOG"; then
      echo "  ✓ 6r. $P_W PSCIS $P_ID placement deleted -> FAIL (as expected)"
    else
      echo "  ✗ 6r. $P_W PSCIS $P_ID placement deleted -> FAILED, but on another check."
      show_verify
      fails=$((fails + 1))
    fi
    "${PSQL[@]}" >/dev/null <<SQL
INSERT INTO ${SCRATCH}.pscis SELECT * FROM ${SCRATCH}.pscis_held;
UPDATE ${SCRATCH}.pscis SET downstream_route_measure = downstream_route_measure + 5
 WHERE stream_crossing_id = ${P_ID} AND watershed_group_code = '${P_W}';
SQL
    if run_verify -v expected_n="$N_WSG" -v pscis_from="$PSCIS_FROM"; then
      echo "  ✗ 6s. $P_W PSCIS $P_ID measure moved -> PASSED, but should have FAILED."
      show_verify
      fails=$((fails + 1))
    elif grep -q "names another line or measure" "$VERIFY_LOG"; then
      echo "  ✓ 6s. $P_W PSCIS $P_ID measure moved -> FAIL (as expected)"
    else
      echo "  ✗ 6s. $P_W PSCIS $P_ID measure moved -> FAILED, but on another check."
      show_verify
      fails=$((fails + 1))
    fi
    "${PSQL[@]}" >/dev/null <<SQL
DELETE FROM ${SCRATCH}.pscis
 WHERE stream_crossing_id = ${P_ID} AND watershed_group_code = '${P_W}';
INSERT INTO ${SCRATCH}.pscis SELECT * FROM ${SCRATCH}.pscis_held;
DROP TABLE ${SCRATCH}.pscis_held;
SQL
  fi
  T_ROW=$("${PSQL[@]}" -c "SELECT p.stream_crossing_id || '|' || p.watershed_group_code || '|' || o.watershed_group_code
                             FROM ${SCRATCH}.pscis p
                             JOIN (${PJUDGED}) o ON o.watershed_group_code <> p.watershed_group_code
                            ORDER BY 1 LIMIT 1")
  if [ -z "$T_ROW" ]; then
    echo "  ⊘ 6t. SKIPPED: fewer than two judged groups, or no placement row."
    fails=$((fails + 1))
  else
    IFS='|' read -r T_ID T_FROM T_TO <<< "$T_ROW"
    "${PSQL[@]}" >/dev/null -c "INSERT INTO ${SCRATCH}.pscis
        SELECT stream_crossing_id, '${T_TO}', linear_feature_id, blue_line_key,
               downstream_route_measure, distance_to_stream, modelled_crossing_id,
               name_score, width_order_score, match_source
          FROM ${SCRATCH}.pscis
         WHERE stream_crossing_id = ${T_ID} AND watershed_group_code = '${T_FROM}'"
    if run_verify -v expected_n="$N_WSG" -v pscis_from="$PSCIS_FROM"; then
      echo "  ✗ 6t. $T_TO also places $T_FROM's PSCIS $T_ID -> PASSED, but should have FAILED."
      show_verify
      fails=$((fails + 1))
    elif grep -q "placed in more than one judged group" "$VERIFY_LOG"; then
      echo "  ✓ 6t. $T_TO also places $T_FROM's PSCIS $T_ID -> FAIL (as expected)"
    else
      echo "  ✗ 6t. $T_TO also places $T_FROM's PSCIS $T_ID -> FAILED, but on another check."
      show_verify
      fails=$((fails + 1))
    fi
    "${PSQL[@]}" >/dev/null -c "DELETE FROM ${SCRATCH}.pscis
        WHERE stream_crossing_id = ${T_ID} AND watershed_group_code = '${T_TO}'"
  fi
  "${PSQL[@]}" >/dev/null <<SQL
DROP TABLE ${SCRATCH}.barriers;
DROP TABLE ${SCRATCH}.pscis;
SQL
fi

# The healthy case again, LAST. Cases 2/4/5/6 each mutate the scratch schema
# and restore it, and a restore that silently did not restore would leave every
# later case running against damaged data while still printing ticks. Re-running
# case 1 at the end is what makes the restores load-bearing rather than assumed.
if run_verify -v expected_n="$N_WSG"; then
  echo "  ✓ 7. healthy data, post-restore-> PASS (as expected)"
else
  echo "  ✗ 7. healthy data, post-restore-> FAILED; a restore above did not restore."
  show_verify
  fails=$((fails + 1))
fi

echo ""
if [ "$fails" = "0" ]; then
  echo "=== negative test PASSED: the verify script fails when it should, and"
  echo "    passes when it should ==="
  exit 0
fi
echo "=== negative test FAILED ($fails case(s) wrong) ==="
exit 1
