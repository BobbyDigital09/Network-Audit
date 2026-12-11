#!/bin/bash
# Shared paths for the school-server scripts.
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../scripts/config.sh"
OUT="$RAW_DIR/school"
mkdir -p "$OUT"
section() { echo; echo "===== $1 ====="; }
# Print a CSV as an aligned table (falls back to tabs if 'column' isn't installed).
table() { if command -v column >/dev/null; then column -s, -t; else tr , '\t'; fi; }
