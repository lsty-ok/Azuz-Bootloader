# Panduan Instalasi Manual — Azuz-OS Bootloader

Panduan ini untuk kamu yang ingin menginstall tema secara manual (tanpa `install.sh`),
atau untuk distro selain Ubuntu dan Fedora.

---

## Sebelum Mulai

### Cek GRUB versi & boot mode kamu

```bash
# Cek versi GRUB
grub-install --version

# Cek apakah UEFI atau Legacy
ls /sys/firmware/efi && echo "UEFI" || echo "Legacy BIOS"

# Cek resolusi layar
xdpyinfo | grep dimensions
```

---

## Langkah 1 — Copy file GRUB Theme

```bash
# Ubuntu/Debian — UEFI & Legacy
sudo mkdir -p /boot/grub/themes/azuz-grub
sudo cp -r grub/azuz-grub/* /boot/grub/themes/azuz-grub/

# Salin background sesuai resolusimu (pilih salah satu)
sudo cp backgrounds/1920x1080.png /boot/grub/themes/azuz-grub/background.png
# ATAU
sudo cp backgrounds/1920x1200.png /boot/grub/themes/azuz-grub/background.png

# Fedora — UEFI
sudo mkdir -p /boot/efi/EFI/fedora/themes/azuz-grub
sudo cp -r grub/azuz-grub/* /boot/efi/EFI/fedora/themes/azuz-grub/
sudo cp backgrounds/1920x1080.png /boot/efi/EFI/fedora/themes/azuz-grub/background.png

# Fedora — Legacy
sudo mkdir -p /boot/grub2/themes/azuz-grub
sudo cp -r grub/azuz-grub/* /boot/grub2/themes/azuz-grub/
sudo cp backgrounds/1920x1080.png /boot/grub2/themes/azuz-grub/background.png
```

---

## Langkah 2 — Konversi Font (Opsional tapi direkomendasikan)

```bash
# Install grub-mkfont jika belum ada
sudo apt install grub-common   # Ubuntu
sudo dnf install grub2-tools   # Fedora

# Download font Space Grotesk
wget -O SpaceGrotesk.ttf \
  "https://fonts.gstatic.com/s/spacegrotesk/v16/V8mDoQDjQSkFtoMM3T6r8E7mF71Q-gowFXNvNAs.woff2"

# Konversi ke format GRUB .pf2
sudo grub-mkfont -s 18 -o /boot/grub/themes/azuz-grub/font-main.pf2 SpaceGrotesk.ttf
sudo grub-mkfont -s 12 -o /boot/grub/themes/azuz-grub/font-mono.pf2 SpaceGrotesk.ttf
```

---

## Langkah 3 — Edit /etc/default/grub

```bash
sudo nano /etc/default/grub
```

Pastikan baris-baris ini ada dan benar:

```bash
# Aktifkan tema
GRUB_THEME="/boot/grub/themes/azuz-grub/theme.txt"

# Wajib untuk rendering gambar
GRUB_TERMINAL_OUTPUT="gfxterm"

# Sesuaikan resolusi dengan layarmu
GRUB_GFXMODE="1920x1200,1920x1080,auto"

# (Opsional) Sembunyikan countdown jika hanya 1 OS
# GRUB_TIMEOUT=5
```

---

## Langkah 4 — Install Plymouth Theme

```bash
# Copy ke direktori Plymouth
sudo mkdir -p /usr/share/plymouth/themes/azuz-plymouth
sudo cp -r plymouth/azuz-plymouth/* /usr/share/plymouth/themes/azuz-plymouth/
sudo cp backgrounds/1920x1080.png /usr/share/plymouth/themes/azuz-plymouth/background.png

# Ubuntu — Register & aktifkan tema
sudo update-alternatives --install \
  /usr/share/plymouth/themes/default.plymouth \
  default.plymouth \
  /usr/share/plymouth/themes/azuz-plymouth/azuz-plymouth.plymouth \
  100

sudo update-alternatives --set default.plymouth \
  /usr/share/plymouth/themes/azuz-plymouth/azuz-plymouth.plymouth

# Fedora — Aktifkan tema
sudo plymouth-set-default-theme azuz-plymouth
```

---

## Langkah 5 — Update Bootloader

```bash
# Ubuntu/Debian
sudo update-grub
sudo update-initramfs -u

# Fedora — UEFI
sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg
sudo dracut --force

# Fedora — Legacy
sudo grub2-mkconfig -o /boot/grub2/grub.cfg
sudo dracut --force
```

---

## Langkah 6 — Restart & Verifikasi

```bash
sudo reboot
```

GRUB menu harus tampil dengan tema Azuz. Setelah memilih Linux, Plymouth animasi harus tampil sampai desktop muncul.

---

## Preview Tanpa Restart

```bash
# Preview GRUB theme
sudo apt install grub2-theme-preview   # Ubuntu
sudo grub2-theme-preview /boot/grub/themes/azuz-grub/

# Preview Plymouth
sudo plymouthd --debug --attach-to-session &
sudo plymouth --show-splash
sleep 8
sudo plymouth quit
```

---

## Troubleshooting

### GRUB menampilkan teks hitam putih (tidak ada gambar)

Penyebab: `GRUB_TERMINAL_OUTPUT` tidak di-set ke `gfxterm`

```bash
# Cek
grep GRUB_TERMINAL /etc/default/grub

# Fix
echo 'GRUB_TERMINAL_OUTPUT="gfxterm"' | sudo tee -a /etc/default/grub
sudo update-grub
```

### Background GRUB terdistorsi / salah ukuran

```bash
# Pastikan resolusi GRUB_GFXMODE sesuai dengan background.png
grep GRUB_GFXMODE /etc/default/grub
# Harus cocok dengan resolusi file background yang kamu copy
```

### Plymouth tidak menampilkan animasi (layar hitam)

```bash
# Pastikan plymouth di-load di initramfs
# Ubuntu:
sudo update-initramfs -u -k all

# Cek tema aktif
sudo update-alternatives --display default.plymouth
```

### Distro Arch Linux / Manjaro

```bash
# GRUB theme
sudo mkdir -p /boot/grub/themes/azuz-grub
sudo cp -r grub/azuz-grub/* /boot/grub/themes/azuz-grub/
sudo cp backgrounds/1920x1080.png /boot/grub/themes/azuz-grub/background.png

# Edit /etc/default/grub sama seperti di atas

# Update GRUB
sudo grub-mkconfig -o /boot/grub/grub.cfg

# Plymouth (Arch)
sudo cp -r plymouth/azuz-plymouth/* /usr/share/plymouth/themes/azuz-plymouth/
sudo plymouth-set-default-theme azuz-plymouth
sudo mkinitcpio -P
```

---

## Cara Uninstall Manual

```bash
# Hapus tema
sudo rm -rf /boot/grub/themes/azuz-grub
sudo rm -rf /usr/share/plymouth/themes/azuz-plymouth

# Restore GRUB config dari backup
sudo cp /etc/default/grub.azuz-backup /etc/default/grub

# Update bootloader
sudo update-grub
sudo update-initramfs -u
```
