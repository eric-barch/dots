#!/usr/bin/env bash
# Creates Zen's extension sync storage with Dark Reader set to follow the
# system's light or dark mode, if the profile doesn't have that storage yet.
# Usage: seed-dark-reader.bash <profile dir> <path to sqlite3>

profile_dir=$1
sqlite3=$2
storage_file="$profile_dir/storage-sync-v2.sqlite"

if [[ ! -e "$storage_file" ]]; then
  mkdir -p "$profile_dir"
  # Firefox's own schema for this file, version 2, plus one row of Dark Reader
  # settings. Dark Reader fills in its defaults for every other setting.
  "$sqlite3" "$storage_file" <<'EOF'
PRAGMA user_version = 2;
CREATE TABLE storage_sync_data (
    ext_id TEXT NOT NULL PRIMARY KEY,
    data TEXT,
    sync_change_counter INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE storage_sync_mirror (
    guid TEXT NOT NULL PRIMARY KEY,
    ext_id TEXT UNIQUE,
    data TEXT
    CHECK((ext_id IS NULL AND data IS NULL) OR (ext_id IS NOT NULL AND data IS NOT NULL))
);
CREATE TABLE meta (
    key TEXT PRIMARY KEY,
    value NOT NULL
) WITHOUT ROWID;
INSERT INTO storage_sync_data (ext_id, data) VALUES (
  'addon@darkreader.org',
  '{"schemeVersion":2,"automation":{"enabled":true,"mode":"system","behavior":"OnOff"}}'
);
EOF
fi
