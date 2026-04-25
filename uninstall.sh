#!/bin/bash
# =============================================================================
#  AZUZ-OS BOOTLOADER UNINSTALLER
#  Version : 3.0.0
#  GitHub  : github.com/lsty-ok/Azuz-Bootloader
#
#  Usage   : sudo bash uninstall.sh
# =============================================================================

set -uo pipefail

# ── Colors ────────────────────────────────────────────────────────────────────
CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
RED='\033[0;31m';  BOLD='\033[1m';     NC='\033[0m'

info() { echo -e "  ${CYAN}▸${NC} $*"; }
ok()   { echo -e "  ${GREEN}✓${NC} $*"; }
warn() { echo -e "  ${YELLOW}⚠${NC}  $*"; }
fail() { echo -e "  ${RED}✗${NC} $*"; exit 1; }
step() { echo -e "\n${BOLD}$*${NC}"; }

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "${CYAN}${BOLD}"
cat <<'BANNER'
  ╔═══════════════════════════════════════════╗
  ║  AZUZ-OS BOOTLOADER UNINSTALLER v3.0.0   ║
  ║  github.com/lsty-ok/Azuz-Bootloader       ║
  ╚═══════════════════════════════════════════╝
BANNER
echo -e "${NC}"

# ── Root check ────────────────────────────────────────────────────────────────
[[ "$EUID" -ne 0 ]] && fail "Jalankan dengan: ${BOLD}sudo bash uninstall.sh${NC}"

# ── Detect distro & boot mode ─────────────────────────────────────────────────
step "[0/4] Mendeteksi sistem..."

if   command -v apt    &>/dev/null; then DISTRO="ubuntu"
elif command -v dnf    &>/dev/null; then DISTRO="fedora"
elif command -v pacman &>/dev/null; then DISTRO="arch"
else DISTRO="unknown"; fi

[[ -d /sys/firmware/efi ]] && BOOT_MODE="uefi" || BOOT_MODE="legacy"
info "Distro    : ${CYAN}$DISTRO${NC}"
info "Boot Mode : ${CYAN}${BOOT_MODE^^}${NC}"

# ── GRUB paths ────────────────────────────────────────────────────────────────
case "$DISTRO" in
    ubuntu)
        GRUB_BASE="/boot/grub"
        GRUB_UPDATE_CMD="update-grub"
        INITRD_CMD="update-initramfs -u"
        ;;
    fedora)
        GRUB_BASE="/boot/grub2"
        GRUB_UPDATE_CMD="grub2-mkconfig -o ${GRUB_BASE}/grub.cfg"
        INITRD_CMD="dracut --force"
        ;;
    arch)
        GRUB_BASE="/boot/grub"
        GRUB_UPDATE_CMD="grub-mkconfig -o /boot/grub/grub.cfg"
        INITRD_CMD="mkinitcpio -P"
        ;;
    *)
        GRUB_BASE="/boot/grub"
        GRUB_UPDATE_CMD="update-grub"
        INITRD_CMD="update-initramfs -u"
        warn "Distro tidak dikenali — menggunakan path default Ubuntu/Debian"
        ;;
esac

GRUB_THEME_DIR="${GRUB_BASE}/themes/azuz-grub"
PLYM_THEME_DIR="/usr/share/plymouth/themes/azuz-plymouth"
GRUB_DEFAULT="/etc/default/grub"

# ── STEP 1: Hapus tema GRUB ───────────────────────────────────────────────────
step "[1/4] Menghapus tema GRUB..."

if [[ -d "$GRUB_THEME_DIR" ]]; then
    rm -rf "$GRUB_THEME_DIR"
    ok "Hapus: ${GRUB_THEME_DIR}"
else
    warn "Folder tema GRUB tidak ditemukan, mungkin sudah dihapus."
fi

# ── STEP 2: Pulihkan /etc/default/grub ───────────────────────────────────────
step "[2/4] Memulihkan konfigurasi GRUB..."

if [[ -f "${GRUB_DEFAULT}.azuz-backup" ]]; then
    cp "${GRUB_DEFAULT}.azuz-backup" "${GRUB_DEFAULT}"
    ok "Konfigurasi GRUB dipulihkan dari backup"
else
    # Fallback: hapus baris yang ditambahkan oleh installer
    sed -i '/^GRUB_THEME=/d'            "${GRUB_DEFAULT}" 2>/dev/null || true
    sed -i '/^GRUB_GFXPAYLOAD_LINUX=/d' "${GRUB_DEFAULT}" 2>/dev/null || true
    warn "Backup tidak ditemukan — baris GRUB_THEME dan GRUB_GFXPAYLOAD_LINUX dihapus manual"
fi

# ── STEP 3: Hapus tema Plymouth ───────────────────────────────────────────────
step "[3/4] Menghapus tema Plymouth..."

PLYM_FILE="${PLYM_THEME_DIR}/azuz-plymouth.plymouth"

if [[ -d "$PLYM_THEME_DIR" ]]; then
    # Batalkan registrasi (Ubuntu/Debian)
    if command -v update-alternatives &>/dev/null; then
        update-alternatives --remove default.plymouth "${PLYM_FILE}" 2>/dev/null || true
    fi
    # Batalkan registrasi (Fedora/Arch)
    if command -v plymouth-set-default-theme &>/dev/null; then
        plymouth-set-default-theme --reset 2>/dev/null || true
    fi
    rm -rf "$PLYM_THEME_DIR"
    ok "Hapus: ${PLYM_THEME_DIR}"
else
    warn "Folder tema Plymouth tidak ditemukan, mungkin sudah dihapus atau tidak pernah dipasang."
fi

# ── STEP 4: Rebuild bootloader ────────────────────────────────────────────────
step "[4/4] Membangun ulang konfigurasi bootloader..."

eval "${GRUB_UPDATE_CMD}" 2>&1 | grep -E "(Found|Generating|done|error)" || true
ok "Konfigurasi GRUB diperbarui"

eval "${INITRD_CMD}" 2>&1 | tail -3
ok "initramfs diperbarui"

# ── Done ──────────────────────────────────────────────────────────────────────
echo -e "\n${GREEN}${BOLD}"
cat <<'DONE'
  ╔═══════════════════════════════════════════╗
  ║  ✅  UNINSTALL BERHASIL!                  ║
  ║                                           ║
  ║  Restart laptop untuk kembali ke tema     ║
  ║  GRUB bawaan sistem Anda.                 ║
  ╚═══════════════════════════════════════════╝
DONE
echo -e "${NC}"
