#!/bin/bash
# Runs every school-server check, then makes the public-safe copy.
cd "$(dirname "$0")"
./01-system-info.sh
./02-listening-ports.sh
./03-account-audit.sh
./04-port-check.sh
../scripts/sanitize.sh
echo
echo "Done. Public-safe results are in results/public/school/"
