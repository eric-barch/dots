#!/usr/bin/env bash
# Installs the latest Rex to /Applications if it isn't installed yet. Once
# installed, Rex updates itself, so this does nothing on later runs.
# Usage: install-rex.bash <path to curl> <path to xmllint>

set -euo pipefail

curl=$1
xmllint=$2
app=/Applications/Rex.app
# The update feed Rex itself checks, listing the newest build first.
appcast=https://blob.superlogical.com/public/rex-app/preview-arm64/appcast.xml
# Superlogical's Apple developer team, which signs Rex.
team_id=AG92C3PT77

if [[ -e "$app" ]]; then
  exit 0
fi

dmg_url=$("$curl" -fsSL "$appcast" | "$xmllint" --xpath 'string(//item[1]/enclosure/@url)' -)
if [[ -z "$dmg_url" ]]; then
  echo "install-rex: no download found in $appcast" >&2
  exit 1
fi

work_dir=$(mktemp -d)
mount_dir="$work_dir/mount"
trap '/usr/bin/hdiutil detach -quiet "$mount_dir" 2>/dev/null || true; rm -rf "$work_dir"' EXIT

echo "Installing Rex from $dmg_url"
"$curl" -fsSL -o "$work_dir/Rex.dmg" "$dmg_url"
/usr/bin/hdiutil attach -quiet -nobrowse -readonly -mountpoint "$mount_dir" "$work_dir/Rex.dmg"

# Refuse to install anything not signed by Superlogical and notarized by Apple.
/usr/bin/codesign --verify --deep --strict \
  -R="anchor apple generic and certificate leaf[subject.OU] = \"$team_id\"" \
  "$mount_dir/Rex.app"
/usr/sbin/spctl --assess --type execute "$mount_dir/Rex.app"

/usr/bin/ditto "$mount_dir/Rex.app" "$app"
