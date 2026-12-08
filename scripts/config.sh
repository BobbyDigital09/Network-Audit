#!/bin/bash
# Shared settings for every audit script.
# Values can be overridden in a .audit.env file in the repo root (ignored by git).

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RAW_DIR="$REPO_DIR/results/raw"
PUBLIC_DIR="$REPO_DIR/results/public"

# Network range. Left empty, it is detected from the default route (for example 192.168.1.0/24).
NETWORK=""
# Your Wi-Fi network names, separated by spaces, so sanitize.sh can hide them.
WIFI_NAMES=""

[ -f "$REPO_DIR/.audit.env" ] && source "$REPO_DIR/.audit.env"

detect_network() {
    if [ -n "$NETWORK" ]; then echo "$NETWORK"; return; fi
    local iface cidr
    iface=$(ip route show default | awk '{print $5; exit}')
    cidr=$(ip -o -4 addr show dev "$iface" | awk '{print $4; exit}')
    # 192.168.1.50/24 -> 192.168.1.0/24 (works for /24 home networks)
    echo "${cidr%.*/*}.0/${cidr#*/}"
}

mkdir -p "$RAW_DIR" "$PUBLIC_DIR"
