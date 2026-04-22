#!/bin/bash
# =============================================================================
#  AZUZ-OS BOOTLOADER UNINSTALLER — uninstall.sh
#  Usage: sudo bash uninstall.sh
# =============================================================================

set -e

CYAN='\033[0;36m'; GREEN='\033[0;32m'; RED='\033[0;31m'; BOLD='\033[1m'; NC='\033[0m'
GRUB_DEFAULT="/etc/default/grub"

echo -e "${CYAN}${BOLD}"
echo "  ╔══════════════════════════════════════════╗"
echo "  ║    AZUZ-OS BOOTLOADER UNINSTALLER        ║"
echo "  ╚══════════════════════════════════════════╝"
echo -e "${NC}"

[ "$EUID" -ne 0 ] && { echo -e "${RED}[ERR]${NC} Jalankan: sudo bash uninstall.sh"; exit 1; }

# ── Detect ────────────────────────────────────────────────────────────────────
if command -v apt &>/dev/null;      then DISTRO="ubuntu"
elif command -v dnf &>/dev/null;    then DISTRO="fedora"
else DISTRO="unknown"; fi

if [ -d /sys/firmware/efi ]; then BOOT_MODE="uefi"; else BOOT_MODE="legacy"; fi

# ── GRUB paths ────────────────────────────────────────────────────────────────
if [ "$DISTRO" = "ubuntu" ]; then
    GRUB_BASE="/boot/grub"
    GRUB_UPDATE="update-grub"
    INITRD="update-initramfs -u"
elif [ "$DISTRO" = "fedora" ]; then
    GRUB_BASE=$( [ "$BOOT_MODE" = "uefi" ] && echo "/boot/efi/EFI/fedora" || echo "/boot/grub2" )
    GRUB_UPDATE="grub2-mkconfig -o $GRUB_BASE/grub.cfg"
    INITRD="dracut --force"
fi
GRUB_THEME_DIR="$GRUB_BASE/themes/azuz-grub"
PLYMOUTH_THEME_DIR="/usr/share/plymouth/themes/azuz-plymouth"

echo -e "${BOLD}[1/4] Removing GRUB theme...${NC}"
[ -d "$GRUB_THEME_DIR" ] && rm -rf "$GRUB_THEME_DIR" && echo -e "${GREEN}  [✓] Removed $GRUB_THEME_DIR${NC}"

echo -e "\n${BOLD}[2/4] Restoring GRUB config...${NC}"
if [ -f "${GRUB_DEFAULT}.azuz-backup" ]; then
    cp "${GRUB_DEFAULT}.azuz-backup" "$GRUB_DEFAULT"
    echo -e "${GREEN}  [✓] Restored from backup${NC}"
else
    # Manual removal
    sed -i '/^GRUB_THEME=/d' "$GRUB_DEFAULT"
    echo -e "  ${CYAN}Removed GRUB_THEME= line${NC}"
fi

echo -e "\n${BOLD}[3/4] Removing Plymouth theme...${NC}"
[ -d "$PLYMOUTH_THEME_DIR" ] && rm -rf "$PLYMOUTH_THEME_DIR" && \
    echo -e "${GREEN}  [✓] Removed $PLYMOUTH_THEME_DIR${NC}"
command -v update-alternatives &>/dev/null && \
    update-alternatives --remove default.plymouth \
    "$PLYMOUTH_THEME_DIR/azuz-plymouth.plymouth" 2>/dev/null || true

echo -e "\n${BOLD}[4/4] Rebuilding bootloader...${NC}"
eval "$GRUB_UPDATE" 2>/dev/null | grep -E "(Found|done)" || true
eval "$INITRD"  2>/dev/null | tail -2

echo -e "\n${GREEN}${BOLD}  ✅ Uninstall selesai! Restart untuk kembali ke tema default.${NC}\n"
