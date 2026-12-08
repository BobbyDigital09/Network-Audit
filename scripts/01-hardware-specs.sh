#!/bin/bash
# Phase 1: record the ThinkCentre's hardware from Linux's side.
source "$(dirname "$0")/config.sh"
OUT="$RAW_DIR/hardware"
mkdir -p "$OUT"

lscpu              > "$OUT/lscpu.txt"
free -h            > "$OUT/memory.txt"
lsblk              > "$OUT/drives.txt"
sudo lshw -short   > "$OUT/lshw.txt" 2>/dev/null
sudo dmidecode -t memory 2>/dev/null | grep -E 'Size|Type:|Speed|Locator' > "$OUT/ram-slots.txt"

echo "Hardware specs saved to $OUT"
