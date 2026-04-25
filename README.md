<div align="center">

<br/>

```
 █████╗ ███████╗██╗   ██╗███████╗
██╔══██╗╚══███╔╝██║   ██║╚════██║
███████║  ███╔╝ ██║   ██║    ██╔╝
██╔══██║ ███╔╝  ██║   ██║   ██╔╝
██║  ██║███████╗╚██████╔╝   ██║
╚═╝  ╚═╝╚══════╝ ╚═════╝    ╚═╝
     B O O T L O A D E R
```

### Cyberpunk Dark Edition — v3.0.0

*Custom GRUB theme + Plymouth splash screen dengan estetika cyberpunk gelap dan minimalis.*

<br/>

[![License](https://img.shields.io/badge/license-MIT-00E5FF?style=flat-square&logo=opensourceinitiative&logoColor=white)](./LICENSE)
[![GRUB](https://img.shields.io/badge/GRUB-2.06+-0A0E1A?style=flat-square&logo=gnu&logoColor=00E5FF)](https://www.gnu.org/software/grub/)
[![Plymouth](https://img.shields.io/badge/Plymouth-0.9.3+-0A0E1A?style=flat-square&logo=linux&logoColor=00E5FF)](https://www.freedesktop.org/wiki/Software/Plymouth/)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-20.04+-E95420?style=flat-square&logo=ubuntu&logoColor=white)](https://ubuntu.com/)
[![Fedora](https://img.shields.io/badge/Fedora-36+-51A2DA?style=flat-square&logo=fedora&logoColor=white)](https://fedoraproject.org/)
[![Arch](https://img.shields.io/badge/Arch_Linux-supported-1793D1?style=flat-square&logo=archlinux&logoColor=white)](https://archlinux.org/)

<br/>

</div>

---

## ✨ Fitur

| Fitur | Keterangan |
|---|---|
| 🎨 **GRUB Theme** | Menu boot dengan HUD cyberpunk — background gelap, highlight cyan, ikon OS |
| 🌊 **Plymouth Splash** | Animasi boot: progress bar cyan + teks fade-in, tanpa dependensi PNG eksternal |
| ⚡ **Auto Installer** | Deteksi otomatis distro, boot mode (UEFI/Legacy), dan resolusi layar |
| 🖥️ **Multi-resolusi** | 1920×1080 & 1920×1200 — fallback otomatis |
| 🐧 **Multi-distro** | Ubuntu/Debian · Fedora/RHEL · Arch Linux |
| 🔌 **UEFI & Legacy** | Mendukung kedua mode boot sepenuhnya |
| 🪟 **Dual-boot Ready** | Ikon OS terpisah untuk Linux, Ubuntu, Fedora, Windows |
| 🔤 **Custom Font** | Font Crimson Text SemiBold dikompilasi ke format GRUB `.pf2` |
| ♻️ **Uninstall Bersih** | Backup otomatis + restore 1-perintah ke tema default |

---

## 📸 Preview

> *Screenshot GRUB menu dan Plymouth splash screen saat booting.*

| GRUB Menu | Plymouth Splash |
|---|---|
| *(coming soon)* | *(coming soon)* |

---

## ⚡ Quick Install

```bash
# 1. Clone repository
git clone https://github.com/lsty-ok/Azuz-Bootloader.git
cd Azuz-Bootloader

# 2. Jalankan installer (perlu hak root)
sudo bash install.sh
```

**Restart laptop** → nikmati tema! 🎉

---

## 🛠️ Panduan Instalasi Lengkap

### Persyaratan Sistem

| Komponen | Minimum |
|---|---|
| OS | Ubuntu 20.04+ / Fedora 36+ / Arch Linux |
| GRUB | 2.06+ |
| Plymouth | 0.9.3+ |
| Resolusi | 1920×1080 atau 1920×1200 |
| Hak akses | Root (`sudo`) |

### Langkah-langkah

**Step 1 — Clone repository**
```bash
git clone https://github.com/lsty-ok/Azuz-Bootloader.git
cd Azuz-Bootloader
```

**Step 2 — (Opsional) Lihat opsi yang tersedia**
```bash
bash install.sh --help
```

**Step 3 — Jalankan installer**
```bash
# Deteksi otomatis (direkomendasikan)
sudo bash install.sh

# Atau dengan opsi:
sudo bash install.sh --res 1920x1080    # paksa resolusi tertentu
sudo bash install.sh --no-plymouth       # lewati instalasi Plymouth
sudo bash install.sh --legacy            # paksa mode Legacy BIOS
```

**Step 4 — Restart**
```bash
sudo reboot
```

Saat booting: Plymouth splash akan muncul → setelah POST → GRUB menu dengan tema custom.

---

## 🗑️ Panduan Uninstall

Ingin kembali ke tema default? Cukup satu perintah:

```bash
sudo bash uninstall.sh
```

Script ini akan:
1. Menghapus tema GRUB dari `/boot/grub/themes/`
2. Menghapus tema Plymouth dari `/usr/share/plymouth/themes/`
3. **Memulihkan** `/etc/default/grub` dari backup otomatis yang dibuat saat install
4. Membangun ulang konfigurasi GRUB dan initramfs

Setelah restart, sistem kembali ke tampilan default tanpa jejak apapun.

---

## 📁 Struktur Repository

```
Azuz-Bootloader/
│
├── 📂 grub/
│   └── azuz-grub/
│       └── theme.txt           ← Konfigurasi GRUB theme
│
├── 📂 plymouth/
│   └── azuz-plymouth/
│       ├── azuz-plymouth.plymouth   ← Descriptor tema Plymouth
│       └── azuz-plymouth.script     ← Script animasi boot
│
├── 📂 backgrounds/
│   ├── 1920x1080.png           ← Background resolusi standar
│   └── 1920x1200.png           ← Background resolusi tinggi
│
├── 📂 assets/
│   ├── fonts/
│   │   ├── CrimsonText-Bold.ttf
│   │   └── CrimsonText-SemiBold.ttf
│   ├── icon/
│   │   ├── Icon_ubuntu.png
│   │   ├── Icon_windows.png
│   │   ├── Icont_fedora.png
│   │   └── Icon_settings.png
│   └── source-art/
│
├── install.sh                  ← Installer utama
├── uninstall.sh                ← Uninstaller
├── LICENSE
└── README.md
```

---

## 🔧 Troubleshooting

<details>
<summary><strong>GRUB tidak menampilkan tema setelah install?</strong></summary>

```bash
# Pastikan GRUB_TERMINAL_OUTPUT="gfxterm" ada
grep GRUB_TERMINAL /etc/default/grub

# Update ulang GRUB
sudo update-grub          # Ubuntu/Debian
sudo grub2-mkconfig -o /boot/grub2/grub.cfg  # Fedora
```

</details>

<details>
<summary><strong>Plymouth hitam / tidak ada animasi saat booting?</strong></summary>

```bash
# Cek tema aktif
sudo update-alternatives --display default.plymouth  # Ubuntu
sudo plymouth-set-default-theme --list               # Fedora/Arch

# Build ulang initramfs
sudo update-initramfs -u    # Ubuntu/Debian
sudo dracut --force         # Fedora
sudo mkinitcpio -P          # Arch
```

</details>

<details>
<summary><strong>Test Plymouth tanpa restart?</strong></summary>

```bash
sudo plymouthd --debug --attach-to-session &
sudo plymouth --show-splash
sleep 6
sudo plymouth quit
```

</details>

<details>
<summary><strong>Preview GRUB tanpa restart?</strong></summary>

```bash
# Install grub2-theme-preview
sudo apt install grub2-theme-preview   # Ubuntu

# Preview tema
sudo grub2-theme-preview /boot/grub/themes/azuz-grub/
```

</details>

<details>
<summary><strong>Ingin uninstall tapi file backup tidak ada?</strong></summary>

Script `uninstall.sh` sudah menangani kasus ini secara otomatis — ia akan menghapus baris tema yang relevan dari `/etc/default/grub` secara manual, tanpa memerlukan file backup.

</details>

---

## 🤝 Kontribusi

Kontribusi sangat disambut! Jika Anda ingin menambahkan:
- Dukungan distro baru
- Resolusi background baru
- Variasi warna tema
- Perbaikan bug

Silakan buka **Issue** atau kirim **Pull Request**.

---

## 📜 Lisensi

[MIT License](./LICENSE) — Bebas digunakan, dimodifikasi, dan didistribusikan.

---

<div align="center">

Made with ❤️ by **Azuz** · Cyberpunk Dark Aesthetic

*"Boot in style."*

</div>
