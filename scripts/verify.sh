#!/usr/bin/env bash
# verify.sh - yakuniy tekshiruv: hisobotdagi oxirgi skrinshot shu skript natijasi
set -uo pipefail
line() { printf '\n==== %s ====\n' "$1"; }
line "Tizim";        hostnamectl | grep -E 'Static hostname|Operating System|Kernel'
line "Vaqt zonasi";  timedatectl | grep 'Time zone'
line "Resurslar";    nproc; free -h | head -2; df -h / | tail -1
line "Interfeyslar"; ip -br address
line "Marshrutlar";  ip route
line "Internet";     ping -c 2 -W 2 8.8.8.8 >/dev/null && echo "8.8.8.8: OK" || echo "8.8.8.8: XATO"
                     getent hosts ubuntu.com >/dev/null && echo "DNS: OK" || echo "DNS: XATO"
line "Foydalanuvchilar"; for u in ali vali guli; do id "$u"; done
line "Parol siyosati (vali)"; sudo chage -l vali | head -4
line "Umumiy katalog"; ls -ld /srv/project
line "SSH";          sudo sshd -T | grep -Ei '^(permitrootlogin|passwordauthentication|maxauthtries|allowgroups)'
line "Firewall";     sudo ufw status | head -6
