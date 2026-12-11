#!/bin/bash
# Logs a warning when the server's listening ports change.
# Runs from your own crontab every 15 minutes (see install-port-watch.sh).
DIR="$HOME/.portwatch"
mkdir -p "$DIR"
BASELINE="$DIR/baseline.txt"
LOG="$DIR/alerts.log"
NOW=$(ss -H -tuln | awk '{print $1, $5}' | sort -u)

[ -f "$BASELINE" ] || { echo "$NOW" > "$BASELINE"; exit 0; }

diff <(cat "$BASELINE") <(echo "$NOW") | while read -r sign rest; do
    case "$sign" in
        ">") echo "$(date '+%Y-%m-%d %H:%M') NEW PORT OPENED: $rest" >> "$LOG" ;;
        "<") echo "$(date '+%Y-%m-%d %H:%M') PORT CLOSED: $rest" >> "$LOG" ;;
    esac
done
# Save the current ports so each change is logged only once
echo "$NOW" > "$BASELINE"
