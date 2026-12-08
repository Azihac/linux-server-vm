#!/usr/bin/env bash
# setup-ssh.sh - SSH xavfsizlik sozlamalari (kalit bilan kirish sozlangandan keyin ishga tushiring!)
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "root huquqi kerak: sudo $0"; exit 1; }
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
install -m 644 "$REPO_DIR/config/ssh/10-hardening.conf" /etc/ssh/sshd_config.d/10-hardening.conf
sshd -t                       # sintaksis xatosi bo'lsa skript shu yerda to'xtaydi
systemctl restart ssh
sshd -T | grep -Ei '^(permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries|allowgroups)'
