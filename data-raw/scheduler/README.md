# Scheduler templates for `data-raw/snapshot_bcfp.sh`

Per-host install for the weekly bcfp snapshot. Each host (M4, M1, cypher) runs the script Wed 5:00 AM PDT (Wed 12:00 UTC) so users wake Wednesday morning to a fully-fresh local fwapg.

## Cadence chain

```
Tue ~1:25 PM PDT (20:25 UTC)  → smnorris/bcfishpass:ng-prod fires
Tue ~9:15 PM – ~11:31 PM PDT  → ng-prod finishes (worst observed n=2)
Wed 3 AM PDT (10:00 UTC)      → db_newgraph: dump-bcfishpass-csvs (s3 bundle)
Wed 4 AM PDT (11:00 UTC)      → link: sync-bcfishpass-csvs (override CSV PRs)
Wed 5 AM PDT (12:00 UTC)      → THIS: snapshot_bcfp.sh on each host
```

## Per-host install

### macOS (M4, M1) — launchd

1. **Install link package + dependencies** (R + GDAL + bcdata, see `data-raw/snapshot_bcfp.sh` prereqs).

2. **Create the env file** at `~/.config/snapshot-bcfp.env`:

   ```bash
   mkdir -p ~/.config
   cat > ~/.config/snapshot-bcfp.env <<'EOF'
   # Choose one of:
   #   DATABASE_URL=postgresql://user:pass@localhost:5432/dbname
   #     (percent-encode a % / @ or space in the password here; PGPASSWORD below
   #     is used as written)
   # OR the PG* variables:
   PGUSER=postgres
   PGPASSWORD=...
   PGHOST=localhost
   PGPORT=5432
   PGDATABASE=fwapg
   EOF
   chmod 600 ~/.config/snapshot-bcfp.env
   ```

3. **Create the log directory:**

   ```bash
   mkdir -p ~/.local/state/snapshot-bcfp
   ```

4. **Customize and install the plist:**

   ```bash
   sed -e "s|{{REPO_PATH}}|$HOME/Projects/repo/link|g" \
       -e "s|{{HOME}}|$HOME|g" \
       data-raw/scheduler/com.newgraph.snapshot-bcfp.plist \
     > ~/Library/LaunchAgents/com.newgraph.snapshot-bcfp.plist
   launchctl load ~/Library/LaunchAgents/com.newgraph.snapshot-bcfp.plist
   ```

5. **Smoke-test** by triggering once manually:

   ```bash
   launchctl start com.newgraph.snapshot-bcfp
   tail -f ~/.local/state/snapshot-bcfp/launchd.log
   ```

   Verify `data-raw/logs/bcfp_baselines.csv` gained a row for this host.

### Linux (cypher) — cron

1. **Install link package + dependencies** (same as macOS).

2. **Create env file + log directory** (same commands as macOS).

3. **Add the cron line:**

   ```bash
   crontab -e
   # Paste the line from data-raw/scheduler/snapshot-bcfp.cron, with
   # {{REPO_PATH}} and {{HOME}} replaced with absolute paths.
   ```

4. **Smoke-test** by running the script directly:

   ```bash
   bash data-raw/snapshot_bcfp.sh
   tail -f ~/.local/state/snapshot-bcfp/cron.log
   ```

## Skip-if-current behaviour

The script calls `link::lnk_baseline_current()` early. If this host's most-recent ledger row in `data-raw/logs/bcfp_baselines.csv` already stamps the upstream `bcfp_model_version` from `s3://fresh-bc/bcfishpass/log.json`, and every table it would load is there (the model's primitives recorded as loaded, the other PSCIS tables with rows), the script logs "skipping" and exits 0 without re-snapshotting. Avoids redundant data loads when launchd / cron fires twice per cycle (e.g. wake-from-sleep catch-up runs on macOS). Where the ledger is current and a table is missing (an earlier load was interrupted, or something dropped it), it names the table and loads.

## A run that names its own database

A script that reloads the snapshot as one of its steps (`study_area_run.sh --refresh-primitives`, `state_clean.sh`, `cypher_prep.sh`) sets `SNAPSHOT_BCFP_CONN=caller`, and the settings file is then not read: the tables go to the database that script uses. Set it with `PG*` on a run by hand to do the same.

## A host whose database is down, or that has no settings

The script writes `WARNING: nothing loaded: ...` to standard error (`launchd.err` beside `launchd.log` on macOS, `cron.log` on Linux), drops nothing and exits 111. The next run tries again. A server that answers and refuses (a wrong password, no such database) is a failure, not a warning. The exit statuses are listed at the top of `data-raw/snapshot_bcfp.sh`.

## Uninstall

### macOS

```bash
launchctl unload ~/Library/LaunchAgents/com.newgraph.snapshot-bcfp.plist
rm ~/Library/LaunchAgents/com.newgraph.snapshot-bcfp.plist
```

### Linux

```bash
crontab -e
# Delete the snapshot-bcfp line.
```

## Verification after a Wed cycle

```bash
# Each enrolled host should have a row stamped with this Tue's bcfp_model_version.
tail -5 data-raw/logs/bcfp_baselines.csv

# Per-host log content
ls -la ~/.local/state/snapshot-bcfp/
```

If a host missed a cycle (was asleep at fire time on macOS, or cron had a transient failure), running `bash data-raw/snapshot_bcfp.sh` manually picks up where the schedule would have. The skip guard means re-running after a successful cycle is harmless — second invocation exits 0 cleanly.
