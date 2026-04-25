#!/bin/bash
# =============================================================================
#  AZUZ-OS BOOTLOADER INSTALLER — install.sh
#  Version: 2.0.4-STABLE
#  GitHub: github.com/azuz/azuz-boot
#
#  Supported Distros : Ubuntu / Debian | Fedora / RHEL
#  Supported Boot    : UEFI & Legacy BIOS
#  Supported Res.    : 1920x1200 | 1920x1080 (auto-detect)
#
#  Usage: sudo bash install.sh
#         sudo bash install.sh --res 1920x1080   (force resolution)
#         sudo bash install.sh --legacy           (force legacy BIOS mode)
# =============================================================================

set -e

# ── Colors ────────────────────────────────────────────────────────────────────
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FORCE_RES=""
FORCE_LEGACY=false

# ── Parse arguments ───────────────────────────────────────────────────────────
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --res)      FORCE_RES="$2";  shift ;;
        --legacy)   FORCE_LEGACY=true ;;
        --help|-h)
            echo "Usage: sudo bash install.sh [options]"
            echo "  --res 1920x1080    Force a specific background resolution"
            echo "  --legacy           Force Legacy BIOS GRUB path"
            echo "  --help             Show this help"
            exit 0 ;;
        *) echo -e "${RED}[ERR]${NC} Unknown option: $1"; exit 1 ;;
    esac
    shift
done

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║    AZUZ-OS BOOTLOADER INSTALLER v2.0     ║"
echo "  ║    Cyberpunk Anime Edition               ║"
echo "  ║    github.com/azuz/azuz-boot             ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

# ── Root check ────────────────────────────────────────────────────────────────
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[ERR]${NC} Script ini harus dijalankan sebagai root."
    echo -e "      Gunakan: ${BOLD}sudo bash install.sh${NC}"
    exit 1
fi

# ── Detect distro ────────────────────────────────────────────────────────────
echo -e "${BOLD}[SYSTEM DETECT]${NC}"

if command -v apt &>/dev/null; then
    DISTRO="ubuntu"
    GRUB_UPDATE_CMD="update-grub"
    INITRD_CMD="update-initramfs -u"
    PLYMOUTH_SET_CMD="update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth"
    PLYMOUTH_CONFIG_CMD="update-alternatives --set default.plymouth"
    echo -e "  Distro    : ${CYAN}Ubuntu / Debian${NC}"

elif command -v dnf &>/dev/null; then
    DISTRO="fedora"
    INITRD_CMD="dracut --force"
    PLYMOUTH_SET_CMD=""   # handled differently
    echo -e "  Distro    : ${CYAN}Fedora / RHEL${NC}"

else
    echo -e "${RED}[ERR]${NC} Distro tidak dikenali. Script ini mendukung Ubuntu/Debian dan Fedora/RHEL."
    echo "      Untuk distro lain, ikuti panduan manual: INSTALL.md"
    exit 1
fi

# ── Detect boot mode ─────────────────────────────────────────────────────────
if [ "$FORCE_LEGACY" = true ]; then
    BOOT_MODE="legacy"
elif [ -d /sys/firmware/efi ]; then
    BOOT_MODE="uefi"
else
    BOOT_MODE="legacy"
fi
echo -e "  Boot Mode : ${CYAN}${BOOT_MODE^^}${NC}"

# ── Set GRUB paths based on distro & boot mode ───────────────────────────────
if [ "$DISTRO" = "ubuntu" ]; then
    GRUB_BASE="/boot/grub"
    GRUB_CFG="$GRUB_BASE/grub.cfg"
    [ "$BOOT_MODE" = "uefi" ] && GRUB_BASE="/boot/grub"   # Ubuntu UEFI still uses /boot/grub
elif [ "$DISTRO" = "fedora" ]; then
    # Since Fedora 34+, grub.cfg is unified at /boot/grub2/grub.cfg for both UEFI and Legacy
    GRUB_BASE="/boot/grub2"
    GRUB_UPDATE_CMD="grub2-mkconfig -o $GRUB_BASE/grub.cfg"
    GRUB_CFG="$GRUB_BASE/grub.cfg"
fi

GRUB_THEME_DIR="$GRUB_BASE/themes/azuz-grub"
PLYMOUTH_THEME_DIR="/usr/share/plymouth/themes/azuz-plymouth"
GRUB_DEFAULT="/etc/default/grub"

echo -e "  GRUB Dir  : ${CYAN}$GRUB_BASE${NC}"
echo ""

# ── Auto-detect screen resolution ────────────────────────────────────────────
if [ -n "$FORCE_RES" ]; then
    BG_RES="$FORCE_RES"
else
    # Try to detect resolution (works when running from a GUI session)
    if command -v xdpyinfo &>/dev/null && xdpyinfo &>/dev/null 2>&1; then
        DETECTED=$(xdpyinfo | awk '/dimensions:/{print $2}' | head -1)
    else
        DETECTED="1920x1080"
    fi
    # Only use resolutions we have backgrounds for
    case "$DETECTED" in
        "1920x1200") BG_RES="1920x1200" ;;
        *)           BG_RES="1920x1080" ;;
    esac
fi

BG_FILE="$SCRIPT_DIR/backgrounds/${BG_RES}.png"
if [ ! -f "$BG_FILE" ]; then
    echo -e "${YELLOW}[WARN]${NC} Background $BG_FILE not found, falling back to 1920x1080"
    BG_FILE="$SCRIPT_DIR/backgrounds/1920x1080.png"
fi
echo -e "  Resolution: ${CYAN}$BG_RES${NC} → $(basename $BG_FILE)"
echo ""

# ── STEP 1: Install GRUB Theme ───────────────────────────────────────────────
echo -e "${BOLD}[1/4] Installing GRUB theme...${NC}"

mkdir -p "$GRUB_THEME_DIR/icons"
cp -r "$SCRIPT_DIR/grub/azuz-grub/"* "$GRUB_THEME_DIR/"
cp "$BG_FILE" "$GRUB_THEME_DIR/background.png"

# Convert fonts if grub-mkfont is available
if command -v grub-mkfont &>/dev/null; then
    FONT_TOOL="grub-mkfont"
elif command -v grub2-mkfont &>/dev/null; then
    FONT_TOOL="grub2-mkfont"
else
    FONT_TOOL=""
fi

if [ -n "$FONT_TOOL" ] && [ -f "$SCRIPT_DIR/assets/fonts/CrimsonText-SemiBold.ttf" ]; then
    echo "  Converting fonts..."
    $FONT_TOOL -s 24 -o "$GRUB_THEME_DIR/font-main-24.pf2" \
        "$SCRIPT_DIR/assets/fonts/CrimsonText-SemiBold.ttf" 2>/dev/null && \
        echo "  font-main-24.pf2 ✓" || echo -e "  ${YELLOW}font conversion skipped${NC}"
    $FONT_TOOL -s 16 -o "$GRUB_THEME_DIR/font-mono-16.pf2" \
        "$SCRIPT_DIR/assets/fonts/CrimsonText-SemiBold.ttf" 2>/dev/null && \
        echo "  font-mono-16.pf2 ✓" || true
    $FONT_TOOL -s 14 -o "$GRUB_THEME_DIR/font-mono-14.pf2" \
        "$SCRIPT_DIR/assets/fonts/CrimsonText-SemiBold.ttf" 2>/dev/null && \
        echo "  font-mono-14.pf2 ✓" || true
    $FONT_TOOL -s 12 -o "$GRUB_THEME_DIR/font-mono-12.pf2" \
        "$SCRIPT_DIR/assets/fonts/CrimsonText-SemiBold.ttf" 2>/dev/null && \
        echo "  font-mono-12.pf2 ✓" || true
fi

echo -e "${GREEN}  [✓] GRUB theme installed to $GRUB_THEME_DIR${NC}"

# ── STEP 2: Configure /etc/default/grub ──────────────────────────────────────
echo -e "\n${BOLD}[2/4] Configuring GRUB...${NC}"

# Backup original
if [ ! -f "${GRUB_DEFAULT}.azuz-backup" ]; then
    cp "$GRUB_DEFAULT" "${GRUB_DEFAULT}.azuz-backup"
    echo "  Backup created: ${GRUB_DEFAULT}.azuz-backup"
fi

# Set GRUB_THEME
if grep -q "^GRUB_THEME=" "$GRUB_DEFAULT"; then
    sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\"|" "$GRUB_DEFAULT"
elif grep -q "^#GRUB_THEME=" "$GRUB_DEFAULT"; then
    sed -i "s|^#GRUB_THEME=.*|GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\"|" "$GRUB_DEFAULT"
else
    echo "GRUB_THEME=\"$GRUB_THEME_DIR/theme.txt\"" >> "$GRUB_DEFAULT"
fi

# Ensure gfxterm output (required for theme rendering)
if grep -q "^GRUB_TERMINAL_OUTPUT=" "$GRUB_DEFAULT"; then
    sed -i 's|^GRUB_TERMINAL_OUTPUT=.*|GRUB_TERMINAL_OUTPUT="gfxterm"|' "$GRUB_DEFAULT"
elif grep -q "^#GRUB_TERMINAL_OUTPUT=" "$GRUB_DEFAULT"; then
    sed -i 's|^#GRUB_TERMINAL_OUTPUT=.*|GRUB_TERMINAL_OUTPUT="gfxterm"|' "$GRUB_DEFAULT"
else
    echo 'GRUB_TERMINAL_OUTPUT="gfxterm"' >> "$GRUB_DEFAULT"
fi

# Set GRUB resolution
if grep -q "^GRUB_GFXMODE=" "$GRUB_DEFAULT"; then
    sed -i "s|^GRUB_GFXMODE=.*|GRUB_GFXMODE=\"${BG_RES},auto\"|" "$GRUB_DEFAULT"
else
    echo "GRUB_GFXMODE=\"${BG_RES},auto\"" >> "$GRUB_DEFAULT"
fi

echo -e "${GREEN}  [✓] /etc/default/grub updated${NC}"

# ── STEP 3: Install Plymouth Theme ───────────────────────────────────────────
echo -e "\n${BOLD}[3/4] Installing Plymouth theme...${NC}"

mkdir -p "$PLYMOUTH_THEME_DIR"
cp -r "$SCRIPT_DIR/plymouth/azuz-plymouth/"* "$PLYMOUTH_THEME_DIR/"
cp "$BG_FILE" "$PLYMOUTH_THEME_DIR/background.png"

if [ -f "$SCRIPT_DIR/assets/plymouth/logo.png" ]; then
    cp "$SCRIPT_DIR/assets/plymouth/logo.png" "$PLYMOUTH_THEME_DIR/logo.png"
fi

# Register & set theme
if command -v update-alternatives &>/dev/null; then
    # Ubuntu/Debian
    update-alternatives --install /usr/share/plymouth/themes/default.plymouth \
        default.plymouth "$PLYMOUTH_THEME_DIR/azuz-plymouth.plymouth" 100 2>/dev/null
    update-alternatives --set default.plymouth \
        "$PLYMOUTH_THEME_DIR/azuz-plymouth.plymouth" 2>/dev/null
elif command -v plymouth-set-default-theme &>/dev/null; then
    # Fedora
    plymouth-set-default-theme azuz-plymouth 2>/dev/null
fi

echo -e "${GREEN}  [✓] Plymouth theme installed${NC}"

# ── STEP 4: Rebuild bootloader config & initramfs ────────────────────────────
echo -e "\n${BOLD}[4/4] Rebuilding bootloader & initramfs...${NC}"
echo "  (This may take 30-60 seconds)"

eval "$GRUB_UPDATE_CMD" 2>&1 | grep -E "(Found|done|error|warn)" || true
echo -e "${GREEN}  [✓] GRUB config updated${NC}"

eval "$INITRD_CMD" 2>&1 | tail -3
echo -e "${GREEN}  [✓] initramfs updated${NC}"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║  ✅  INSTALASI BERHASIL!                 ║"
echo "  ║                                          ║"
echo "  ║  Restart laptop untuk melihat tema.      ║"
echo "  ║  Untuk preview GRUB tanpa reboot:        ║"
echo "  ║    sudo grub2-theme-preview \\            ║"
echo "  ║    $GRUB_THEME_DIR              ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  Backup GRUB config: ${GRUB_DEFAULT}.azuz-backup"
echo -e "  Untuk uninstall   : ${BOLD}sudo bash uninstall.sh${NC}"
echo ""
