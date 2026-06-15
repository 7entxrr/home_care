#!/bin/zsh
set -euo pipefail

# Prints the Mac's LAN IP (Wi-Fi first, then Ethernet).
for iface in en0 en1; do
  ip=$(ipconfig getifaddr "$iface" 2>/dev/null || true)
  if [[ -n "${ip:-}" ]]; then
    echo "$ip"
    exit 0
  fi
done

echo "Could not detect LAN IP. Connect to Wi-Fi and try again." >&2
exit 1
