#!/bin/bash
# Build shift-select in this folder and run it now and at every login.
# Safe to run again: it rebuilds only when the source is newer than the binary,
# because a rebuilt binary has to be granted Accessibility again.
set -euo pipefail

label="local.shift-select"
repo_dir="$(cd "$(dirname "$0")" && pwd)"
source_file="$repo_dir/shift-select.swift"
binary="$repo_dir/shift-select"
agent_plist="$HOME/Library/LaunchAgents/$label.plist"
domain="gui/$(id -u)"

if [ "$(uname)" != "Darwin" ]; then
    echo "shift-select only runs on macOS" >&2
    exit 1
fi
if ! xcode-select -p >/dev/null 2>&1; then
    echo "Swift compiler not found. Run: xcode-select --install" >&2
    exit 1
fi

if [ ! -e "$binary" ] || [ "$source_file" -nt "$binary" ]; then
    echo "Building $binary"
    swiftc -O "$source_file" -o "$binary"
else
    echo "Already built: $binary"
fi

mkdir -p "$(dirname "$agent_plist")"
cp "$repo_dir/local.shift-select.plist" "$agent_plist"
plutil -replace ProgramArguments -json '[]' "$agent_plist"
plutil -insert ProgramArguments.0 -string "$binary" "$agent_plist"

# Replace a copy that is already loaded, and wait until it is gone.
launchctl bootout "$domain/$label" 2>/dev/null || true
for _ in 1 2 3 4 5 6 7 8 9 10; do
    launchctl print "$domain/$label" >/dev/null 2>&1 || break
    sleep 0.5
done
launchctl bootstrap "$domain" "$agent_plist"

cat <<MESSAGE
Installed. If Shift+drag does not select text in Terminal yet, grant Accessibility:
  1. Open System Settings > Privacy & Security > Accessibility.
  2. Press +, then Cmd+Shift+G, and enter: $binary
  3. Make sure its switch is on. It starts working within about 10 seconds.
MESSAGE
