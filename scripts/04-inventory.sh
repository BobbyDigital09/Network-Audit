#!/bin/bash
# Phase 4 (and the Phase 7 rescan): find every device and scan its open ports.
# Usage: ./04-inventory.sh before     (first run)
#        ./04-inventory.sh after      (after hardening the router)
source "$(dirname "$0")/config.sh"
LABEL="${1:-before}"
NET=$(detect_network)
OUT="$RAW_DIR/scans-$LABEL"
mkdir -p "$OUT"

echo "Scanning $NET ($LABEL)..."
sudo nmap -sn "$NET" -oN "$OUT/devices.txt" >/dev/null

# Pull IP, MAC and maker for each host into a CSV table.
CSV="$OUT/device-table.csv"
echo "ip,mac,maker,guess,open_ports" > "$CSV"
awk '
  /Nmap scan report for/ { ip=$NF; gsub(/[()]/,"",ip) }
  /MAC Address:/ { mac=$3; $1=$2=$3=""; maker=$0; gsub(/^ +|[()]/,"",maker); print ip "," mac "," maker }
' "$OUT/devices.txt" > "$OUT/hosts.tmp"

# This machine has no MAC line in its own scan, so add it.
SELF_IP=$(ip route get 1.1.1.1 | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}')
SELF_MAC=$(ip link show "$(ip route show default | awk '{print $5; exit}')" | awk '/link\/ether/{print toupper($2)}')
echo "$SELF_IP,$SELF_MAC,Lenovo (this ThinkCentre)" >> "$OUT/hosts.tmp"

while IFS=, read -r ip mac maker; do
    echo "  port scan: $ip"
    last=${ip##*.}
    sudo nmap -sV "$ip" -oN "$OUT/device-$last.txt" >/dev/null
    ports=$(awk '/^[0-9]+\/(tcp|udp) +open/{printf "%s%s", sep, $1 " " $3; sep="; "}' "$OUT/device-$last.txt")
    echo "$ip,$mac,\"$maker\",,\"${ports:-none}\"" >> "$CSV"
done < "$OUT/hosts.tmp"
rm -f "$OUT/hosts.tmp"

echo
echo "Saved to $OUT. Fill in the 'guess' column in device-table.csv (phone, smart TV, ...)."
echo "Then run ./scripts/sanitize.sh before committing."
