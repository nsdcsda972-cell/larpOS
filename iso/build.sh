#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Larpos ISO Builder
# Requires: archiso (pacman -S archiso)
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

log()  { echo -e "${GREEN}[+]${NC} $1"; }
err()  { echo -e "${RED}[x]${NC} $1"; }
info() { echo -e "${CYAN}[*]${NC} $1"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_DIR="$SCRIPT_DIR"
OUT_DIR="$SCRIPT_DIR/out"

# Check archiso
if ! command -v mkarchiso &>/dev/null; then
    err "mkarchiso not found. Install archiso: sudo pacman -S archiso"
    exit 1
fi

# Check root
if [[ $EUID -ne 0 ]]; then
    err "Must run as root to build ISO."
    exit 1
fi

# Copy Larpos project files into airootfs
log "Syncing Larpos project files into ISO profile..."
LARPOS_SRC="$(dirname "$SCRIPT_DIR")"

# Copy packagelists
mkdir -p "$PROFILE_DIR/airootfs/root/larpos/packagelists"
cp -r "$LARPOS_SRC/packagelists/"* "$PROFILE_DIR/airootfs/root/larpos/packagelists/"

# Copy configs
cp -r "$LARPOS_SRC/configs" "$PROFILE_DIR/airootfs/root/larpos/configs"

# Copy branding
cp -r "$LARPOS_SRC/branding" "$PROFILE_DIR/airootfs/root/larpos/branding"

# Copy scripts
cp -r "$LARPOS_SRC/scripts" "$PROFILE_DIR/airootfs/root/larpos/scripts"

# Copy install script
cp "$LARPOS_SRC/install.sh" "$PROFILE_DIR/airootfs/root/larpos/install.sh"
chmod +x "$PROFILE_DIR/airootfs/root/larpos/install.sh"

# Clean previous build
rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

# Build
log "Building Larpos ISO..."
mkarchiso -v -w "$SCRIPT_DIR/work" -o "$OUT_DIR" "$PROFILE_DIR"

# Clean work dir
rm -rf "$SCRIPT_DIR/work"

ISO_FILE=$(ls "$OUT_DIR"/*.iso 2>/dev/null | head -1)
if [[ -n "$ISO_FILE" ]]; then
    log "ISO built: $ISO_FILE"
    log "Size: $(du -h "$ISO_FILE" | cut -f1)"
else
    err "ISO build failed — no .iso found in $OUT_DIR"
    exit 1
fi
