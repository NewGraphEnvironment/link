#!/usr/bin/env bash
# mutate.sh — show digest.R sees one flipped value, on a copy of a working
# crossings table (zz609_mut_working, from run.sh with MUTATE_KEEP=1) and on a
# copy of one persisted table (zz609_mut from zz609_after). Run after run.sh
# after; drops both copies.
set -uo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
export PGPASSWORD=postgres
psqlq() { psql -w -h localhost -U postgres -d fwapg -v ON_ERROR_STOP=1 -Atc "$1"; }
digest() { Rscript "$DIR/digest.R" "$1" "$2" "$3" 2>/dev/null || exit 1; }
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

psqlq "DROP SCHEMA IF EXISTS zz609_mut CASCADE; CREATE SCHEMA zz609_mut;
       CREATE TABLE zz609_mut.streams AS SELECT * FROM zz609_after.streams" > /dev/null || exit 1

{
  echo "working crossings (zz609_mut_working), one barrier_status flipped:"
  digest working zz609_mut_working "$tmp/w0.csv"
  psqlq "UPDATE zz609_mut_working.crossings SET barrier_status =
           CASE WHEN barrier_status = 'PASSABLE' THEN 'BARRIER' ELSE 'PASSABLE' END
          WHERE aggregated_crossings_id =
            (SELECT min(aggregated_crossings_id) FROM zz609_mut_working.crossings)" > /dev/null || exit 1
  digest working zz609_mut_working "$tmp/w1.csv"
  echo "  before the flip: $(grep '^"crossings",' "$tmp/w0.csv")"
  echo "  after the flip:  $(grep '^"crossings",' "$tmp/w1.csv")"

  echo "persisted streams (zz609_mut), one length_metre moved by 1 mm:"
  digest persist zz609_mut "$tmp/p0.csv"
  psqlq "UPDATE zz609_mut.streams SET length_metre = length_metre + 0.001
          WHERE ctid = (SELECT min(ctid) FROM zz609_mut.streams)" > /dev/null || exit 1
  digest persist zz609_mut "$tmp/p1.csv"
  echo "  before: $(grep '^"streams",' "$tmp/p0.csv")"
  echo "  after:  $(grep '^"streams",' "$tmp/p1.csv")"

  if cmp -s "$tmp/w0.csv" "$tmp/w1.csv" || cmp -s "$tmp/p0.csv" "$tmp/p1.csv"; then
    echo "MUTATION NOT SEEN"; rc=1
  else
    echo "both mutations seen"; rc=0
  fi
  echo "$rc" > "$tmp/rc"
} > "$DIR/mutate.txt"
psqlq "DROP SCHEMA zz609_mut CASCADE; DROP SCHEMA zz609_mut_working CASCADE" > /dev/null || exit 1
cat "$DIR/mutate.txt"
exit "$(cat "$tmp/rc")"
