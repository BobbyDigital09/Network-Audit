#!/bin/bash
# System information, no sudo needed.
source "$(dirname "$0")/common.sh"
{
  section "Operating system";  grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release
  section "Kernel";            uname -srm
  section "Uptime";            uptime -p
  section "CPU";               lscpu | grep -E '^(Model name|CPU\(s\)|Thread|Core|Socket|Architecture)'
  section "Memory";            free -h
  section "Disk";              df -h -x tmpfs -x devtmpfs -x overlay 2>/dev/null
  section "My disk usage";     du -sh "$HOME" 2>/dev/null
  section "Logged-in user count"; who | wc -l
} > "$OUT/system-info.txt" 2>&1
cat "$OUT/system-info.txt"
echo; echo "Saved to $OUT/system-info.txt"
