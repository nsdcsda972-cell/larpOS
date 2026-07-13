# LARPOS — Minimal Arch-based OS for Dev & Security

Minimal. Functional. No bling.

## Quick Start

### Install on existing CachyOS/Arch

```bash
git clone https://github.com/yourusername/larpos.git
cd larpos
chmod +x install.sh
./install.sh
```

### Build bootable ISO

```bash
# On any Arch-based system with archiso installed
sudo pacman -S archiso
cd larpos/iso
sudo bash build.sh
# ISO will be in iso/out/larpos-*.iso
```

Mount the ISO in a VM (VirtualBox/VMware/KVM) and boot. Run `larpos-install` to install to disk, or `larpos-live` to try the live desktop.

## What You Get

| Layer | Contents |
|-------|----------|
| **WM** | i3wm + i3status (flat, no compositor) |
| **Terminal** | Ghostty + Zed |
| **Dev** | Git, Python, Rust, Go, Node, C/C++, Docker |
| **Security** | Nmap, Metasploit, Burp, John, Hashcat, Hydra, SQLmap, Gobuster, Aircrack-ng, Wireshark |
| **Opsec** | Tor, Proxychains, WireGuard, UFW, VeraCrypt, KeePassXC |

## Keybindings

| Key | Action |
|-----|--------|
| `Mod+Enter` | Terminal |
| `Mod+d` | App launcher |
| `Mod+Shift+q` | Kill window |
| `Mod+1..5` | Switch workspace |
| `Mod+Shift+e` | Exit menu |
| `Mod+Shift+x` | Lock screen |

Mod = Super/Windows key.

## Project Structure

```
larpos/
├── install.sh                 # Manual installer
├── iso/
│   ├── build.sh               # ISO builder (requires archiso)
│   ├── profiledef.sh          # Archiso profile config
│   ├── pacman.conf            # CachyOS + Arch repos
│   ├── packages.x86_64        # All packages pre-loaded on ISO
│   └── airootfs/              # Live environment overlay
│       ├── etc/               # Branding, skel configs
│       ├── root/larpos/       # Full project copied into ISO
│       └── usr/local/bin/     # larpos-install, larpos-live
├── packagelists/              # 7 categorized .txt files
├── configs/                   # Dotfiles (i3, ghostty, dunst, tmux, bash)
├── branding/                  # os-release, issue, motd, logo
└── scripts/                   # larpos-fetch, larpos-update
```

## Post-Install

- `larpos-fetch` — system info
- `larpos-update` — update everything
