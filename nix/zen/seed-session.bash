#!/usr/bin/env bash
# Creates an empty Zen session file if the profile doesn't have one.
# Usage: seed-session.bash <profile dir> <path to mozlz4a>

profile_dir=$1
mozlz4a=$2
session_file="$profile_dir/zen-sessions.jsonlz4"

if [[ ! -e "$session_file" ]]; then
  mkdir -p "$profile_dir"
  # Zen stores the session file compressed, so compress it on the way in.
  "$mozlz4a" - "$session_file" <<'EOF'
{
  "lastCollected": 0,
  "spaces": [],
  "tabs": [],
  "folders": [],
  "groups": [],
  "splitViewData": []
}
EOF
fi
