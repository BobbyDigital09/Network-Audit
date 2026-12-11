#!/bin/bash
# Installs port-watch.sh into your own crontab (no sudo needed).
set -e
SRC="$(cd "$(dirname "$0")" && pwd)/port-watch.sh"
mkdir -p "$HOME/.portwatch"
cp "$SRC" "$HOME/.portwatch/port-watch.sh"
chmod 700 "$HOME/.portwatch" "$HOME/.portwatch/port-watch.sh"
rm -f "$HOME/.portwatch/baseline.txt"
"$HOME/.portwatch/port-watch.sh"
echo "Saved today's listening ports as the baseline."

LINE="*/15 * * * * $HOME/.portwatch/port-watch.sh"
( crontab -l 2>/dev/null | grep -vF ".portwatch/port-watch.sh"; echo "$LINE" ) | crontab -
echo "Cron job added:"; crontab -l | grep portwatch

echo
echo "To test it, open a port for a minute in a second SSH window:"
echo "  python3 -m http.server 8765"
echo "then run ~/.portwatch/port-watch.sh and check: cat ~/.portwatch/alerts.log"
