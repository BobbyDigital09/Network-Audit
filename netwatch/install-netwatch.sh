#!/bin/bash
# Phase 8: install the new-device alert, record today's devices as trusted,
# and schedule it in root's crontab every 15 minutes.
set -e
source "$(dirname "$0")/../scripts/config.sh"
NET=$(detect_network)

sudo mkdir -p /opt/netwatch
sed "s|^NETWORK=.*|NETWORK=\"$NET\"|" "$(dirname "$0")/new-device-alert.sh" \
  | sudo tee /opt/netwatch/new-device-alert.sh >/dev/null
sudo chmod +x /opt/netwatch/new-device-alert.sh

sudo nmap -sn "$NET" | awk '/MAC Address:/{print $3}' | sort -u \
  | sudo tee /opt/netwatch/known_devices.txt >/dev/null
echo "Trusted $(wc -l < /opt/netwatch/known_devices.txt) devices on $NET."

LINE="*/15 * * * * /opt/netwatch/new-device-alert.sh"
( sudo crontab -l 2>/dev/null | grep -vF "/opt/netwatch/new-device-alert.sh"; echo "$LINE" ) | sudo crontab -
echo "Cron job added:"; sudo crontab -l | grep netwatch

echo
echo "Test: connect a device that isn't trusted, then run"
echo "  sudo /opt/netwatch/new-device-alert.sh && cat /opt/netwatch/alerts.log"
