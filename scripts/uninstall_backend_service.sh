#!/bin/zsh
set -euo pipefail

LABEL="com.homecare.backend"
PLIST_DST="$HOME/Library/LaunchAgents/$LABEL.plist"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$PLIST_DST"

echo "Backend service removed."
