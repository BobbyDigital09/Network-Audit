#!/bin/bash
# Phase 7: side-by-side comparison of the before and after scans.
source "$(dirname "$0")/config.sh"
B="$RAW_DIR/scans-before/device-table.csv"
A="$RAW_DIR/scans-after/device-table.csv"
OUT="$RAW_DIR/before-after.md"
[ -f "$B" ] && [ -f "$A" ] || { echo "Run 04-inventory.sh before and after first."; exit 1; }

{
  echo "| Device | Open ports before | Open ports after |"
  echo "|---|---|---|"
  join -t, -a1 -a2 -e "(gone)" \
    <(tail -n +2 "$B" | cut -d, -f1,5- | sort) \
    <(tail -n +2 "$A" | cut -d, -f1,5- | sort) -o 0,1.2,2.2 \
  | awk -F, '{print "| " $1 " | " $2 " | " $3 " |"}' | tr -d '"'
  echo
  echo "Devices before: $(($(wc -l < "$B")-1))  Devices after: $(($(wc -l < "$A")-1))"
} > "$OUT"
cat "$OUT"
