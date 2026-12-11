#!/bin/bash
# Checks common ports using bash's built-in /dev/tcp, so nmap isn't needed.
# Only checks targets you're allowed to test.
# Usage: ./04-port-check.sh                 (localhost and scanme.nmap.org)
#        ./04-port-check.sh localhost       (one target)
source "$(dirname "$0")/common.sh"
if [ $# -gt 0 ]; then TARGETS=("$@"); else TARGETS=(localhost scanme.nmap.org); fi
PORTS="21 22 23 25 53 80 110 111 135 139 143 443 445 631 993 995 1433 3306 3389 5432 5900 6379 8080 8443 9929 31337"

for target in "${TARGETS[@]}"; do
    CSV="$OUT/port-check-$target.csv"
    echo "port,service,state" > "$CSV"
    echo "Checking $target..."
    for p in $PORTS; do
        if timeout 2 bash -c "exec 3<>/dev/tcp/$target/$p" 2>/dev/null; then state=open; else state=closed; fi
        svc=$(getent services "$p/tcp" | awk '{print $1}')
        echo "$p,${svc:-unknown},$state" >> "$CSV"
    done
    echo "Open ports on $target:"
    grep ',open$' "$CSV" | table | sed 's/^/  /'; grep -q ',open$' "$CSV" || echo "  none"
done
echo; echo "Saved to $OUT/"
