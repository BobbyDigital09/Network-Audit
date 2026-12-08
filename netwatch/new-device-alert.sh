#!/bin/bash
# new-device-alert.sh - logs any device that isn't on the known list
# Installed to /opt/netwatch by install-netwatch.sh and run by cron every 15 minutes.

NETWORK="${NETWORK:-192.168.1.0/24}"
DIR="/opt/netwatch"
KNOWN="$DIR/known_devices.txt"
LOG="$DIR/alerts.log"

# Scan the network and pull out each device's MAC address
CURRENT=$(nmap -sn "$NETWORK" | awk '/MAC Address:/{print $3}' | sort -u)

for mac in $CURRENT; do
    # -q quiet, -i ignore upper/lower case
    if ! grep -qi "$mac" "$KNOWN"; then
        echo "$(date '+%Y-%m-%d %H:%M') NEW DEVICE: $mac" >> "$LOG"
    fi
done
