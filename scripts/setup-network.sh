#!/usr/bin/env bash
# setup-network.sh - enp0s8 interfeysiga statik IP berish (netplan)
# Foydalanish: sudo ./setup-network.sh   (repo ildizidan ishga tushiring)
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "root huquqi kerak: sudo $0"; exit 1; }
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

install -m 644 "$REPO_DIR/config/cloud-init/99-disable-network-config.cfg" /etc/cloud/cloud.cfg.d/
mkdir -p /root/netplan-backup
for f in /etc/netplan/*.yaml; do
  [[ -e "$f" && "$(basename "$f")" != "01-netcfg.yaml" ]] && mv "$f" /root/netplan-backup/
done
install -m 600 "$REPO_DIR/config/netplan/01-netcfg.yaml" /etc/netplan/01-netcfg.yaml
netplan generate
netplan apply
ip -br address
ip route
