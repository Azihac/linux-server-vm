#!/usr/bin/env bash
# setup-firewall.sh - UFW: kiruvchi ulanishlar yopiq, SSH faqat host-only tarmoqdan
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "root huquqi kerak: sudo $0"; exit 1; }
ufw default deny incoming
ufw default allow outgoing
ufw allow from 192.168.56.0/24 to any port 22 proto tcp comment 'SSH host-only'
ufw --force enable
ufw status verbose
