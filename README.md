# Virtual mashinada Linux serverini o‘rnatish va sozlash

**Fan:** Bulutli texnologiyalar · **Mustaqil ta’lim:** MT8 (M4, A3–A5) · **Shakli:** amaliy topshiriq

VirtualBox (Type 2 gipervizor) ichida **Ubuntu Server 24.04 LTS** o‘rnatiladi. Keyin tarmoq (NAT + Host-only, statik IP), foydalanuvchilar va guruhlar, SSH kalit bilan kirish hamda UFW firewall sozlanadi. Barcha sozlamalar skript va konfiguratsiya fayllari ko‘rinishida saqlangan, ya’ni server istalgan vaqtda qayta tiklanishi mumkin.

## Server parametrlari

| Parametr | Qiymat |
|---|---|
| VM nomi / hostname | `ubuntu-srv-01` / `srv01` |
| Resurslar | 2 vCPU, 2048 MB RAM, 25 GB VDI (dinamik) |
| 1-adapter `enp0s3` | NAT, DHCP (`10.0.2.15`), Internetga chiqish |
| 2-adapter `enp0s8` | Host-only, statik `192.168.56.10/24` |
| Host kompyuter | `192.168.56.1` |

## Repozitoriya tuzilishi

```
linux-server-vm/
├── README.md
├── config/
│   ├── netplan/01-netcfg.yaml                 # statik IP (enp0s8)
│   ├── cloud-init/99-disable-network-config.cfg
│   ├── ssh/10-hardening.conf                  # sshd xavfsizlik sozlamalari
│   └── sudoers.d/devops                       # devops guruhi uchun cheklangan sudo
├── scripts/
│   ├── create-vm.ps1      # VM yaratish (Windows, VBoxManage)
│   ├── setup-network.sh   # netplan sozlash
│   ├── setup-users.sh     # guruhlar, foydalanuvchilar, parol siyosati
│   ├── setup-ssh.sh       # sshd sozlamalarini qo‘llash
│   ├── setup-firewall.sh  # UFW qoidalari
│   └── verify.sh          # yakuniy tekshiruv
└── docs/
    ├── network-diagram.png
    └── screenshots/       # hisobotdagi skrinshotlar
```

## Bajarish tartibi

```powershell
# Windows (host): VM yaratish
.\scripts\create-vm.ps1 -Iso "C:\ISO\ubuntu-24.04-live-server-amd64.iso"
```

Ubuntu Server o‘rnatilgandan keyin serverda:

```bash
git clone https://github.com/<foydalanuvchi>/linux-server-vm.git && cd linux-server-vm
sudo ./scripts/setup-network.sh
sudo ./scripts/setup-users.sh
# host kompyuterdan SSH kalitni nusxalab, kalit bilan kira olishni tekshiring, keyin:
sudo ./scripts/setup-ssh.sh
sudo ./scripts/setup-firewall.sh
./scripts/verify.sh
```

> ⚠️ `setup-ssh.sh` parol bilan kirishni o‘chiradi. Uni faqat SSH kalit bilan kirish ishlayotganini tekshirgandan keyin ishga tushiring.

## Foydalanuvchilar

| Login | Guruhlar | Huquqlar |
|---|---|---|
| `talaba` | sudo | O‘rnatishda yaratilgan administrator |
| `ali` | sudo, devops | To‘liq administrator |
| `vali` | devops | Faqat `systemctl status/restart` va `journalctl` (sudo orqali) |
| `guli` | webdev | Sudo huquqisiz, `/srv/project` ga kira olmaydi |

Barcha yangi foydalanuvchilar birinchi kirishda parolni almashtirishi shart. Parol 90 kun amal qiladi.
