#!/bin/bash
# Make a public-safe copy of everything in results/raw/ into results/public/.
# Hides: MAC addresses (keeps the maker prefix), public IP addresses,
# Wi-Fi names, your Linux username and this computer's hostname.
# Private addresses like 192.168.x.x are kept, as the guide allows.
source "$(dirname "$0")/config.sh"

rm -rf "$PUBLIC_DIR" && mkdir -p "$PUBLIC_DIR"
cp -r "$RAW_DIR"/. "$PUBLIC_DIR"/
find "$PUBLIC_DIR" -name '*.pcap*' -delete

ME="${USER:-$(whoami)}"; HOST="$(hostname)"
find "$PUBLIC_DIR" -type f | while read -r f; do
    # AA:BB:CC:DD:EE:FF -> AA:BB:CC:XX:XX:XX (first half only identifies the maker)
    sed -E -i 's/\b([0-9A-Fa-f]{2}:[0-9A-Fa-f]{2}:[0-9A-Fa-f]{2}):[0-9A-Fa-f]{2}:[0-9A-Fa-f]{2}:[0-9A-Fa-f]{2}\b/\1:XX:XX:XX/g' "$f"
    # Any IPv4 address that is not private/loopback -> x.x.x.x
    perl -pi -e 's/\b(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})\b/
        ($1==10 || $1==127 || ($1==192 && $2==168) || ($1==172 && $2>=16 && $2<=31) || $1==0 || $1==255) ? "$1.$2.$3.$4" : "x.x.x.x"/gex' "$f"
    # IPv6 global addresses -> hidden
    sed -E -i 's/\b(2[0-9a-fA-F]{3}):[0-9a-fA-F:]+/[ipv6 hidden]/g' "$f"
    [ -n "$HOST" ] && sed -i "s/$HOST/thinkcentre/g" "$f"
    [ -n "$ME" ] && [ "$ME" != root ] && sed -i "s/\b$ME\b/auditor/g" "$f"
    for name in $WIFI_NAMES; do sed -i "s/$name/[wifi-name]/g" "$f"; done
done

echo "Scrubbed copy written to $PUBLIC_DIR"
echo "Quick check for leftovers:"
grep -rEn '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}' "$PUBLIC_DIR" | grep -v 'XX:XX:XX' || echo "  no full MAC addresses found"
