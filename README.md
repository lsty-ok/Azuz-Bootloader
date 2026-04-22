<div align="center">

# ✦ AZUZ-OS BOOTLOADER

### Cyberpunk Anime Edition — v2.0.4-STABLE

*A custom GRUB theme + Plymouth splash screen inspired by dark cyberpunk anime aesthetics.*

![License](https://img.shields.io/badge/license-MIT-cyan?style=flat-square)
![GRUB](https://img.shields.io/badge/GRUB-2.06+-00fbfb?style=flat-square)
![Plymouth](https://img.shields.io/badge/Plymouth-0.9+-00fbfb?style=flat-square)
![Ubuntu](https://img.shields.io/badge/Ubuntu-20.04+-orange?style=flat-square)
![Fedora](https://img.shields.io/badge/Fedora-36+-blue?style=flat-square)
![UEFI](https://img.shields.io/badge/Boot-UEFI%20%7C%20Legacy-teal?style=flat-square)

</div>

---

## ✨ Fitur

| Fitur | Keterangan |
|-------|-----------|
| 🎨 **GRUB Theme** | Menu boot dengan HUD cyberpunk — background, ikon, progress bar |
| 🌊 **Plymouth Theme** | Animasi splash screen dengan logo glow-pulse & progress bar |
| 🔧 **Auto-installer** | Deteksi otomatis distro, boot mode, dan resolusi |
| 💾 **Multi-resolusi** | 1920×1080 & 1920×1200 tersedia |
| 🐧 **Multi-distro** | Ubuntu/Debian & Fedora/RHEL |
| 🔌 **UEFI & Legacy** | Mendukung kedua mode boot |
| 🪟 **Dual-boot ready** | Otomatis deteksi Windows Boot Manager |
| ♻️ **Uninstall bersih** | Backup & restore konfigurasi original |

---

## 📸 Preview

> *Screenshot GRUB menu dan Plymouth splash screen*

---

## ⚡ Quick Install

```bash
# Clone repository
git clone https://github.com/azuz/azuz-boot.git
cd azuz-boot

# Jalankan installer (perlu sudo)
sudo bash install.sh
```

Restart laptop → nikmati tema!

### Opsi Tambahan

```bash
# Force resolusi tertentu
sudo bash install.sh --res 1920x1080

# Force Legacy BIOS mode
sudo bash install.sh --legacy

# Uninstall (kembali ke tema default)
sudo bash uninstall.sh
```

---

## 📋 Persyaratan

| Komponen | Minimum |
|----------|---------|
| GRUB | 2.06+ |
| Plymouth | 0.9.3+ |
| Resolusi | 1920×1080 atau 1920×1200 |
| OS | Ubuntu 20.04+ / Fedora 36+ |

---

## 📁 Struktur Repository

```
azuz-boot/
├── install.sh              ← Installer utama
├── uninstall.sh            ← Uninstaller
├── backgrounds/
│   ├── 1920x1080.png       ← Background standar
│   └── 1920x1200.png       ← Background laptop (lebih tinggi)
├── grub/
│   └── azuz-grub/
│       ├── theme.txt       ← Konfigurasi GRUB theme
│       └── icons/          ← Ikon Linux, Windows, Settings
└── plymouth/
    └── azuz-plymouth/
        ├── *.plymouth      ← Konfigurasi tema
        └── *.script        ← Animasi boot
```

---

## 🛠 Troubleshooting

**GRUB tidak menampilkan tema setelah install?**
```bash
# Pastikan GRUB_TERMINAL_OUTPUT="gfxterm" ada di /etc/default/grub
grep GRUB_TERMINAL /etc/default/grub

# Update ulang
sudo update-grub
```

**Plymouth hitam / tidak ada animasi?**
```bash
# Cek tema aktif
sudo update-alternatives --display default.plymouth

# Update initramfs ulang
sudo update-initramfs -u
```

**Preview GRUB tanpa restart:**
```bash
sudo apt install grub2-theme-preview   # Ubuntu
sudo grub2-theme-preview /boot/grub/themes/azuz-grub/
```

**Preview Plymouth tanpa restart:**
```bash
sudo plymouthd --debug --attach-to-session &
sudo plymouth --show-splash
sleep 8
sudo plymouth quit
```

Lihat [INSTALL.md](INSTALL.md) untuk panduan lengkap.

---

## 📜 Lisensi

MIT License — bebas digunakan, dimodifikasi, dan didistribusikan.

---

<div align="center">

Made with ❤️ by **Azuz** · Cyberpunk Anime Aesthetic

</div>
