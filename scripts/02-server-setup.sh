#!/bin/bash
# Phase 2: turn on SSH and stop the machine from sleeping so Pi-hole stays up.
set -e
sudo apt update && sudo apt upgrade -y
sudo apt install -y openssh-server
sudo systemctl enable --now ssh
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
echo
echo "SSH is on. This machine's address:"
ip -o -4 addr show scope global | awk '{print "  " $2 ": " $4}'
echo "Reserve that address for this PC in your router's DHCP settings."
