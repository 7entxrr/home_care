#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LABEL="com.homecare.backend"
PLIST_SRC="$ROOT/scripts/com.homecare.backend.plist"
PLIST_DST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG_DIR="$HOME/Library/Logs/home_care"
DEPLOY_DIR="$HOME/Library/Application Support/home_care/backend"
DART="/opt/homebrew/bin/dart"

if [[ ! -x "$DART" ]]; then
  echo "Homebrew dart not found. Run: brew install dart-sdk" >&2
  exit 1
fi

mkdir -p "$LOG_DIR"
mkdir -p "$DEPLOY_DIR"

echo "Syncing backend to $DEPLOY_DIR ..."
rsync -a --delete \
  --exclude '.dart_tool' \
  --exclude 'pubspec.lock' \
  "$ROOT/backend/" "$DEPLOY_DIR/"

cd "$DEPLOY_DIR"
"$DART" pub get

# Substitute paths into the plist template.
sed \
  -e "s|__DART_BIN__|$DART|g" \
  -e "s|__BACKEND_DIR__|$DEPLOY_DIR|g" \
  -e "s|__LOG_DIR__|$LOG_DIR|g" \
  "$PLIST_SRC" > "$PLIST_DST"

chmod +x "$ROOT/scripts/start_backend.sh"
chmod +x "$ROOT/scripts/detect_lan_ip.sh"
chmod +x "$ROOT/scripts/install_backend_service.sh"
chmod +x "$ROOT/scripts/uninstall_backend_service.sh"

# Stop old process on port 8080 if running.
if lsof -ti :8080 >/dev/null 2>&1; then
  echo "Stopping existing process on port 8080..."
  lsof -ti :8080 | xargs kill 2>/dev/null || true
  sleep 1
fi

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST_DST"
launchctl enable "gui/$(id -u)/$LABEL"
launchctl kickstart -k "gui/$(id -u)/$LABEL"

LAN_IP="$("$ROOT/scripts/detect_lan_ip.sh")"
echo ""
echo "Backend service installed and started."
echo "  Local:   http://localhost:8080/health"
echo "  Phone:   http://$LAN_IP:8080/health"
echo "  Logs:    $LOG_DIR/backend.log"
echo ""
echo "After changing backend code, re-run: ./scripts/install_backend_service.sh"
