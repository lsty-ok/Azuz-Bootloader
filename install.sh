#!/bin/bash
# =============================================================================
#  AZUZ-OS BOOTLOADER INSTALLER
#  Version : 3.0.0
#  GitHub  : github.com/lsty-ok/Azuz-Bootloader
#
#  Distro  : Ubuntu/Debian · Fedora/RHEL
#  Boot    : UEFI & Legacy BIOS
#  Usage   : sudo bash install.sh [--res 1920x1080] [--no-plymouth] [--legacy]
# =============================================================================

set -euo pipefail

# ── Color codes ───────────────────────────────────────────────────────────────
CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
RED='\033[0;31m';  BOLD='\033[1m';     DIM='\033[2m';  NC='\033[0m'

# ── Logging helpers ───────────────────────────────────────────────────────────
info()  { echo -e "  ${CYAN}▸${NC} $*"; }
ok()    { echo -e "  ${GREEN}✓${NC} $*"; }
warn()  { echo -e "  ${YELLOW}⚠${NC}  $*"; }
fail()  { echo -e "  ${RED}✗${NC} $*"; exit 1; }
step()  { echo -e "\n${BOLD}$*${NC}"; }

# ── Script base dir ───────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Defaults ──────────────────────────────────────────────────────────────────
FORCE_RES=""
FORCE_LEGACY=false
SKIP_PLYMOUTH=false

# ── Parse args ────────────────────────────────────────────────────────────────
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --res)         FORCE_RES="$2"; shift ;;
        --legacy)      FORCE_LEGACY=true ;;
        --no-plymouth) SKIP_PLYMOUTH=true ;;
        --help|-h)
            cat <<EOF
Usage: sudo bash install.sh [OPTIONS]

Options:
  --res <WxH>     Force screen resolution (e.g. --res 1920x1080)
  --legacy        Force Legacy BIOS GRUB path
  --no-plymouth   Skip Plymouth splash screen installation
  --help          Show this help message

Examples:
  sudo bash install.sh
  sudo bash install.sh --res 1920x1080
  sudo bash install.sh --no-plymouth
EOF
            exit 0 ;;
        *) fail "Unknown option: $1 (run with --help for usage)" ;;
    esac
    shift
done

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "${CYAN}${BOLD}"
cat <<'BANNER'
  ╔═══════════════════════════════════════════╗
  ║  █████╗ ███████╗██╗   ██╗███████╗        ║
  ║ ██╔══██╗╚══███╔╝██║   ██║╚════██║        ║
  ║ ███████║  ███╔╝ ██║   ██║    ██╔╝        ║
  ║ ██╔══██║ ███╔╝  ██║   ██║   ██╔╝         ║
  ║ ██║  ██║███████╗╚██████╔╝   ██║          ║
  ║ ╚═╝  ╚═╝╚══════╝ ╚═════╝    ╚═╝          ║
  ║                                           ║
  ║  BOOTLOADER INSTALLER  v3.0.0             ║
  ║  github.com/lsty-ok/Azuz-Bootloader       ║
  ╚═══════════════════════════════════════════╝
BANNER
echo -e "${NC}"

# ── Root check ────────────────────────────────────────────────────────────────
[[ "$EUID" -ne 0 ]] && fail "Script ini harus dijalankan sebagai root.\n  Gunakan: ${BOLD}sudo bash install.sh${NC}"

# ─────────────────────────────────────────────────────────────────────────────
# STEP 0 — Detect System
# ─────────────────────────────────────────────────────────────────────────────
step "[0/4] Mendeteksi sistem..."

# Distro
if   command -v apt  &>/dev/null; then DISTRO="ubuntu"
elif command -v dnf  &>/dev/null; then DISTRO="fedora"
elif command -v pacman &>/dev/null; then DISTRO="arch"
else fail "Distro tidak didukung. Didukung: Ubuntu/Debian, Fedora/RHEL, Arch. Lihat README untuk manual install."
fi
info "Distro     : ${CYAN}$DISTRO${NC}"

# Boot mode
if [[ "$FORCE_LEGACY" == true ]]; then
    BOOT_MODE="legacy"
elif [[ -d /sys/firmware/efi ]]; then
    BOOT_MODE="uefi"
else
    BOOT_MODE="legacy"
fi
info "Boot Mode  : ${CYAN}${BOOT_MODE^^}${NC}"

# GRUB paths per distro
case "$DISTRO" in
    ubuntu)
        GRUB_BASE="/boot/grub"
        GRUB_UPDATE_CMD="update-grub"
        INITRD_CMD="update-initramfs -u"
        GRUB_FONT_CMD="grub-mkfont"
        PLYM_REGISTER_CMD="update-alternatives"
        ;;
    fedora)
        GRUB_BASE="/boot/grub2"
        GRUB_UPDATE_CMD="grub2-mkconfig -o ${GRUB_BASE}/grub.cfg"
        INITRD_CMD="dracut --force"
        GRUB_FONT_CMD="grub2-mkfont"
        PLYM_REGISTER_CMD="plymouth-set-default-theme"
        ;;
    arch)
        GRUB_BASE="/boot/grub"
        GRUB_UPDATE_CMD="grub-mkconfig -o /boot/grub/grub.cfg"
        INITRD_CMD="mkinitcpio -P"
        GRUB_FONT_CMD="grub-mkfont"
        PLYM_REGISTER_CMD="plymouth-set-default-theme"
        ;;
esac

GRUB_THEME_DIR="${GRUB_BASE}/themes/azuz-grub"
GRUB_DEFAULT="/etc/default/grub"
PLYM_THEME_DIR="/usr/share/plymouth/themes/azuz-plymouth"
info "GRUB Dir   : ${CYAN}${GRUB_THEME_DIR}${NC}"

# Screen resolution
if [[ -n "$FORCE_RES" ]]; then
    BG_RES="$FORCE_RES"
elif command -v xdpyinfo &>/dev/null && xdpyinfo &>/dev/null 2>&1; then
    DETECTED=$(xdpyinfo | awk '/dimensions:/{print $2}' | head -1)
    [[ "$DETECTED" == "1920x1200" ]] && BG_RES="1920x1200" || BG_RES="1920x1080"
else
    BG_RES="1920x1080"
fi

BG_FILE="${SCRIPT_DIR}/backgrounds/${BG_RES}.png"
if [[ ! -f "$BG_FILE" ]]; then
    warn "Background ${BG_RES} tidak ditemukan, fallback ke 1920x1080"
    BG_FILE="${SCRIPT_DIR}/backgrounds/1920x1080.png"
fi
[[ ! -f "$BG_FILE" ]] && fail "File background tidak ditemukan di backgrounds/. Pastikan folder backgrounds/ berisi PNG yang benar."
info "Resolusi   : ${CYAN}${BG_RES}${NC}"

# ─────────────────────────────────────────────────────────────────────────────
# STEP 1 — Install GRUB Theme
# ─────────────────────────────────────────────────────────────────────────────
step "[1/4] Memasang tema GRUB..."

mkdir -p "${GRUB_THEME_DIR}/icons"

# Copy theme files
cp "${SCRIPT_DIR}/grub/azuz-grub/theme.txt" "${GRUB_THEME_DIR}/theme.txt"
cp "${BG_FILE}" "${GRUB_THEME_DIR}/background.png"

# Copy icons from assets/icon/
if [[ -d "${SCRIPT_DIR}/assets/icon" ]]; then
    cp "${SCRIPT_DIR}/assets/icon/"*.png "${GRUB_THEME_DIR}/icons/" 2>/dev/null || warn "Tidak ada ikon PNG di assets/icon/"
    ok "Icon disalin ke ${GRUB_THEME_DIR}/icons/"
else
    warn "Folder assets/icon/ tidak ditemukan — tema akan berjalan tanpa ikon."
fi

# Compile fonts
FONT_TTF="${SCRIPT_DIR}/assets/fonts/CrimsonText-SemiBold.ttf"
if command -v "${GRUB_FONT_CMD}" &>/dev/null && [[ -f "$FONT_TTF" ]]; then
    info "Mengompilasi font GRUB..."
    for SIZE in 12 14 16 24; do
        "${GRUB_FONT_CMD}" -s "${SIZE}" -o "${GRUB_THEME_DIR}/crimsontext-${SIZE}.pf2" \
            "${FONT_TTF}" 2>/dev/null \
            && ok "crimsontext-${SIZE}.pf2 ✓" || warn "Kompilasi font size ${SIZE} dilewati"
    done
else
    warn "grub-mkfont tidak tersedia atau font TTF tidak ditemukan. Font bawaan GRUB akan digunakan."
fi

ok "Tema GRUB terpasang di ${GRUB_THEME_DIR}"

# ─────────────────────────────────────────────────────────────────────────────
# STEP 2 — Configure /etc/default/grub
# ─────────────────────────────────────────────────────────────────────────────
step "[2/4] Mengonfigurasi GRUB..."

# Backup jika belum ada
if [[ ! -f "${GRUB_DEFAULT}.azuz-backup" ]]; then
    cp "${GRUB_DEFAULT}" "${GRUB_DEFAULT}.azuz-backup"
    ok "Backup dibuat: ${GRUB_DEFAULT}.azuz-backup"
fi

# Fungsi helper set/replace nilai di /etc/default/grub
set_grub_value() {
    local KEY="$1" VAL="$2"
    if grep -qE "^#?${KEY}=" "${GRUB_DEFAULT}"; then
        sed -i "s|^#\?${KEY}=.*|${KEY}=${VAL}|" "${GRUB_DEFAULT}"
    else
        echo "${KEY}=${VAL}" >> "${GRUB_DEFAULT}"
    fi
}

set_grub_value "GRUB_THEME"            "\"${GRUB_THEME_DIR}/theme.txt\""
set_grub_value "GRUB_TERMINAL_OUTPUT"  "\"gfxterm\""
set_grub_value "GRUB_GFXMODE"          "\"${BG_RES},auto\""
set_grub_value "GRUB_GFXPAYLOAD_LINUX" "\"keep\""

ok "/etc/default/grub diperbarui"

# ─────────────────────────────────────────────────────────────────────────────
# STEP 3 — Install Plymouth Theme
# ─────────────────────────────────────────────────────────────────────────────
if [[ "$SKIP_PLYMOUTH" == true ]]; then
    step "[3/4] Melewati instalasi Plymouth (--no-plymouth)"
else
    step "[3/4] Memasang tema Plymouth..."

    PLYM_SRC="${SCRIPT_DIR}/plymouth/azuz-plymouth"
    if [[ ! -d "$PLYM_SRC" ]]; then
        warn "Folder plymouth/azuz-plymouth/ tidak ditemukan. Instalasi Plymouth dilewati."
    else
        mkdir -p "${PLYM_THEME_DIR}"
        cp "${PLYM_SRC}/azuz-plymouth.plymouth" "${PLYM_THEME_DIR}/"
        cp "${PLYM_SRC}/azuz-plymouth.script"   "${PLYM_THEME_DIR}/"

        # Register tema
        if [[ "$DISTRO" == "ubuntu" ]]; then
            update-alternatives --install /usr/share/plymouth/themes/default.plymouth \
                default.plymouth "${PLYM_THEME_DIR}/azuz-plymouth.plymouth" 200 2>/dev/null || true
            update-alternatives --set default.plymouth \
                "${PLYM_THEME_DIR}/azuz-plymouth.plymouth" 2>/dev/null || true
        else
            plymouth-set-default-theme azuz-plymouth 2>/dev/null || true
        fi

        ok "Tema Plymouth terpasang di ${PLYM_THEME_DIR}"
    fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# STEP 4 — Rebuild GRUB & Initramfs
# ─────────────────────────────────────────────────────────────────────────────
step "[4/4] Membangun ulang konfigurasi bootloader..."
info "Proses ini membutuhkan 30–90 detik..."

eval "${GRUB_UPDATE_CMD}" 2>&1 | grep -E "(Found|Generating|done|error|warn)" || true
ok "Konfigurasi GRUB diperbarui"

if [[ "$SKIP_PLYMOUTH" != true ]]; then
    eval "${INITRD_CMD}" 2>&1 | tail -5
    ok "initramfs diperbarui"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo -e "\n${CYAN}${BOLD}"
cat <<'DONE'
  ╔═══════════════════════════════════════════╗
  ║  ✅  INSTALASI BERHASIL!                  ║
  ║                                           ║
  ║  Restart laptop untuk melihat hasilnya.   ║
  ╚═══════════════════════════════════════════╝
DONE
echo -e "${NC}"
echo -e "  Backup config  : ${DIM}${GRUB_DEFAULT}.azuz-backup${NC}"
echo -e "  Untuk uninstall: ${BOLD}sudo bash uninstall.sh${NC}"
echo ""
