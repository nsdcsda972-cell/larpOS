#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="larpos"
iso_label="LARPOS_1.0"
iso_publisher="Larpos Linux"
iso_application="Larpos Linux Live/Installer"
iso_version="1.0"
install_dir="larpos"
bootmodes=('bios.syslinux.mbr' 'bios.syslinux.eltorito' 'uefi-x64.systemd-boot.esp' 'uefi-x64.systemd-boot.eltorito')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86')
file_permissions=(
    ["/etc/shadow"]="0:0:400"
    ["/root"]="0:0:750"
    ["/root/.automated_script.sh"]="0:0:755"
    ["/usr/local/bin/larpos-live"]="0:0:755"
    ["/usr/local/bin/larpos-install"]="0:0:755"
)
