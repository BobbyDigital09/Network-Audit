#!/bin/bash
# Phase 3: install the audit tools.
set -e
sudo apt install -y nmap wireshark tcpdump git
sudo usermod -aG wireshark "$USER"
echo "Done. Log out and back in so the wireshark group change takes effect."
