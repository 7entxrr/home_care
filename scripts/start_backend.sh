#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BACKEND_DIR="${HOME}/Library/Application Support/home_care/backend"
DART="/opt/homebrew/bin/dart"

if [[ ! -x "$DART" ]]; then
  echo "Homebrew dart not found. Run: brew install dart-sdk" >&2
  exit 1
fi

# Sync latest backend code before starting manually.
mkdir -p "$BACKEND_DIR"
rsync -a --delete \
  --exclude '.dart_tool' \
  "$ROOT/backend/" "$BACKEND_DIR/"

cd "$BACKEND_DIR"
exec "$DART" run bin/server.dart
