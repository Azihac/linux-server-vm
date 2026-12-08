#!/usr/bin/env bash
# setup-users.sh - guruhlar, foydalanuvchilar, parol siyosati va umumiy katalog
# Foydalanish: sudo ./setup-users.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "root huquqi kerak: sudo $0"; exit 1; }
TEMP_PASS="${TEMP_PASS:-Vaqtincha#2026}"   # birinchi kirishda almashtirish majburiy

for g in devops webdev; do
  getent group "$g" >/dev/null || groupadd "$g"
done

# login:qo'shimcha_guruhlar:izoh
USERS=(
  "ali:sudo,devops:Ali Valiyev - tizim administratori"
  "vali:devops:Vali Karimov - DevOps muhandisi"
  "guli:webdev:Guli Rahimova - veb-dasturchi"
)
for entry in "${USERS[@]}"; do
  IFS=":" read -r login groups comment <<< "$entry"
  if ! id "$login" &>/dev/null; then
    useradd -m -s /bin/bash -c "$comment" -G "$groups" "$login"
    echo "$login:$TEMP_PASS" | chpasswd
    chage -d 0 "$login"          # birinchi kirishda parolni almashtirish
  fi
  chage -M 90 -m 1 -W 7 "$login" # parol 90 kun amal qiladi, 7 kun oldin ogohlantirish
done

# devops guruhi uchun cheklangan sudo
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -f "$REPO_DIR/config/sudoers.d/devops" ]]; then
  visudo -cf "$REPO_DIR/config/sudoers.d/devops"
  install -m 440 "$REPO_DIR/config/sudoers.d/devops" /etc/sudoers.d/devops
fi

# Loyiha uchun umumiy katalog: faqat devops a'zolari, setgid bilan
install -d -m 2770 -o root -g devops /srv/project

for u in ali vali guli; do id "$u"; done
ls -ld /srv/project
