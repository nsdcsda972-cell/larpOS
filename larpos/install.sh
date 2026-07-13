#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# LARPOS — CachyOS/Arch Linux Bootstrap for Developers
# Version: 1.0.0
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { echo -e "${GREEN}[+]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
err()  { echo -e "${RED}[x]${NC} $1"; }
info() { echo -e "${CYAN}[*]${NC} $1"; }

LARPOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Root check ---
if [[ $EUID -eq 0 ]]; then
    err "Do NOT run this script as root. It will use sudo when needed."
    exit 1
fi

# --- Detect if running on CachyOS or Arch ---
if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    DISTRO="${NAME:-Unknown}"
else
    DISTRO="Unknown"
fi

echo -e "${CYAN}"
echo "  _                     "
echo " | |    __ _ _ __ ___   "
echo " | |   / _\` | '__/ __| "
echo " | |__| (_| | | | (__  "
echo " |_____\__,_|_|  \___| "
echo "                        "
echo "  Arch-based OS for dev & security"
echo -e "${NC}"
echo "Distro detected: $DISTRO"
echo ""

# ============================================================
# PHASE 1 — Install all packages
# ============================================================
log "Starting Larpos package installation..."

# Combine all package lists (strip comments/empty lines)
PKG_LISTS=(
    "$LARPOS_DIR/packagelists/00-core.txt"
    "$LARPOS_DIR/packagelists/01-desktop.txt"
    "$LARPOS_DIR/packagelists/02-terminal.txt"
    "$LARPOS_DIR/packagelists/03-programming.txt"
    "$LARPOS_DIR/packagelists/04-security.txt"
    "$LARPOS_DIR/packagelists/05-opsec.txt"
    "$LARPOS_DIR/packagelists/06-extra.txt"
)

OFFICIAL_PKGS=()
AUR_PKGS=()

for list in "${PKG_LISTS[@]}"; do
    if [[ ! -f "$list" ]]; then
        warn "Package list not found: $list — skipping"
        continue
    fi
    while IFS= read -r pkg; do
        [[ -z "$pkg" || "$pkg" =~ ^# ]] && continue
        OFFICIAL_PKGS+=("$pkg")
    done < "$list"
done

# Known AUR-only packages to move out of the official list
AUR_ONLY=("ghostty" "zed-editor" "metasploit" "burpsuite" "crackmapexec" "impacket" "bloodhound" "theharvester" "sherlock" "holehe" "veracrypt" "signal-desktop" "element-desktop" "speedtest-cli")

FINAL_OFFICIAL=()
for pkg in "${OFFICIAL_PKGS[@]}"; do
    if [[ " ${AUR_ONLY[*]} " =~ " ${pkg} " ]]; then
        AUR_PKGS+=("$pkg")
    else
        FINAL_OFFICIAL+=("$pkg")
    fi
done

# Remove duplicates
mapfile -t FINAL_OFFICIAL < <(printf "%s\n" "${FINAL_OFFICIAL[@]}" | sort -u)
mapfile -t AUR_PKGS < <(printf "%s\n" "${AUR_PKGS[@]}" | sort -u)

log "Installing ${#FINAL_OFFICIAL[@]} official packages..."
sudo pacman -Syu --needed --noconfirm "${FINAL_OFFICIAL[@]}"

# --- Enable essential services ---
sudo systemctl enable NetworkManager --now
sudo systemctl enable docker --now
sudo systemctl enable ufw --now

# --- AUR helper (yay) ---
if ! command -v yay &>/dev/null; then
    log "Installing yay (AUR helper)..."
    sudo pacman -S --needed --noconfirm git base-devel
    TMPDIR=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$TMPDIR/yay"
    (cd "$TMPDIR/yay" && makepkg -si --noconfirm)
    rm -rf "$TMPDIR"
fi

log "Installing ${#AUR_PKGS[@]} AUR packages..."
yay -Syu --needed --noconfirm "${AUR_PKGS[@]}"

# ============================================================
# PHASE 2 — Configuration files
# ============================================================
log "Applying Larpos configurations..."

CONFIG_SRC="$LARPOS_DIR/configs"
CONFIG_DST="$HOME/.config"
mkdir -p "$CONFIG_DST"

# --- i3 ---
if [[ -d "$CONFIG_SRC/i3" ]]; then
    mkdir -p "$CONFIG_DST/i3"
    cp -r "$CONFIG_SRC/i3/"* "$CONFIG_DST/i3/"
    log "i3 config deployed"
fi

# --- i3status ---
if [[ -d "$CONFIG_SRC/i3status" ]]; then
    mkdir -p "$CONFIG_DST/i3status"
    cp -r "$CONFIG_SRC/i3status/"* "$CONFIG_DST/i3status/"
    log "i3status config deployed"
fi

# --- Ghostty ---
if [[ -d "$CONFIG_SRC/ghostty" ]]; then
    mkdir -p "$CONFIG_DST/ghostty"
    cp -r "$CONFIG_SRC/ghostty/"* "$CONFIG_DST/ghostty/"
    log "Ghostty config deployed"
fi

# --- Dunst ---
if [[ -d "$CONFIG_SRC/dunst" ]]; then
    mkdir -p "$CONFIG_DST/dunst"
    cp -r "$CONFIG_SRC/dunst/"* "$CONFIG_DST/dunst/"
    log "Dunst config deployed"
fi

# --- Rofi ---
if [[ -d "$CONFIG_SRC/rofi" ]]; then
    mkdir -p "$CONFIG_DST/rofi"
    cp -r "$CONFIG_SRC/rofi/"* "$CONFIG_DST/rofi/"
    log "Rofi config deployed"
fi

# --- Tmux ---
if [[ -f "$CONFIG_SRC/tmux/tmux.conf" ]]; then
    cp "$CONFIG_SRC/tmux/tmux.conf" "$HOME/.tmux.conf"
    log "Tmux config deployed"
fi

# --- Bash ---
if [[ -f "$CONFIG_SRC/bash/.bashrc" ]]; then
    cp "$CONFIG_SRC/bash/.bashrc" "$HOME/.bashrc"
    log "Bash config deployed"
fi

# --- .xinitrc (for DM-less startx) ---
if [[ -f "$CONFIG_SRC/bash/.xinitrc" ]]; then
    cp "$CONFIG_SRC/bash/.xinitrc" "$HOME/.xinitrc"
    log ".xinitrc deployed"
fi

# --- .Xresources ---
if [[ -f "$CONFIG_SRC/bash/.Xresources" ]]; then
    cp "$CONFIG_SRC/bash/.Xresources" "$HOME/.Xresources"
    log ".Xresources deployed"
fi

# --- .local/bin ---
if [[ -d "$LARPOS_DIR/scripts" ]]; then
    mkdir -p "$HOME/.local/bin"
    cp "$LARPOS_DIR/scripts/"* "$HOME/.local/bin/"
    chmod +x "$HOME/.local/bin/"*
    log "Custom scripts deployed to ~/.local/bin"
fi

# ============================================================
# PHASE 3 — Branding
# ============================================================
log "Applying Larpos branding..."

# --- os-release (needs root) ---
if [[ -f "$LARPOS_DIR/branding/os-release" ]]; then
    sudo cp "$LARPOS_DIR/branding/os-release" /etc/os-release
    log "os-release updated"
fi

# --- /etc/issue ---
if [[ -f "$LARPOS_DIR/branding/issue" ]]; then
    sudo cp "$LARPOS_DIR/branding/issue" /etc/issue
    log "Login issue updated"
fi

# --- MOTD ---
if [[ -f "$LARPOS_DIR/branding/motd" ]]; then
    sudo cp "$LARPOS_DIR/branding/motd" /etc/motd
    log "MOTD deployed"
fi

# --- Logo wallpaper ---
if [[ -f "$LARPOS_DIR/branding/larpos_logo.png" ]]; then
    mkdir -p "$HOME/Pictures"
    cp "$LARPOS_DIR/branding/larpos_logo.png" "$HOME/Pictures/larpos_logo.png"
    log "Logo wallpaper deployed"
fi

# ============================================================
# PHASE 4 — Security hardening (baseline)
# ============================================================
log "Applying baseline security hardening..."

# --- UFW defaults ---
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
log "UFW: default deny incoming, allow outgoing"

# --- Sysctl hardening ---
SYSCTL_FILE="/etc/sysctl.d/99-larpos-hardening.conf"
sudo tee "$SYSCTL_FILE" > /dev/null <<'EOF'
# Larpos sysctl hardening
net.ipv4.tcp_syncookies = 1
net.ipv4.ip_forward = 0
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0
kernel.kptr_restrict = 1
kernel.dmesg_restrict = 1
kernel.printk = 3 3 3 3
kernel.unprivileged_bpf_disabled = 1
net.core.bpf_jit_harden = 2
EOF
sudo sysctl --system
log "Kernel hardening parameters applied"

# ============================================================
# PHASE 5 — Final setup
# ============================================================

# Rust
if command -v rustup &>/dev/null; then
    log "Setting up Rust..."
    rustup default stable 2>/dev/null || true
fi

# Docker
sudo usermod -aG docker "$USER" 2>/dev/null || true
log "User added to docker group (log out & back in for effect)"

# --- Done ---
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Larpos installation complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
info "Reboot your system and select i3 from the login screen (if using a DM)"
info "or run 'startx' to launch i3 directly."
info ""
info "Quick commands:"
info "  Mod+Enter   — open terminal (Ghostty)"
info "  Mod+d       — app launcher (rofi)"
info "  Mod+Shift+q — close window"
info "  Mod+1..9    — switch workspace"
info ""
info "Run 'larpos-fetch' to show the Larpos system info screen."
info "Run 'larpos-update' to update everything."
echo ""
