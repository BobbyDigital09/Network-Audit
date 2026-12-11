#!/bin/bash
# Which ports is this server listening on? Uses ss, which works without sudo
# (it just can't show which program owns each port).
source "$(dirname "$0")/common.sh"
CSV="$OUT/listening-ports.csv"
echo "protocol,address,port,service,reachable_from" > "$CSV"

ss -H -tuln | while read -r proto state recvq sendq local peer; do
    addr="${local%:*}"; port="${local##*:}"
    svc=$(getent services "$port/$proto" | awk '{print $1}')
    case "$addr" in
        127.*|"[::1]"|::1) scope="this server only" ;;
        0.0.0.0|"*"|"[::]"|::) scope="any network" ;;
        *) scope="$addr" ;;
    esac
    echo "$proto,$addr,$port,${svc:-unknown},$scope"
done | sort -t, -k3,3n -k1,1 -u >> "$CSV"

table < "$CSV"
echo; echo "Saved to $CSV"
echo "Ports marked 'any network' can be reached from other computers. Look up any you don't recognize."
