#!/usr/bin/env bash
# Larpos live environment auto-start
if [[ -f /etc/motd ]]; then
    cat /etc/motd
fi
echo ""
echo "Type 'larpos-install' to install to disk."
echo "Type 'larpos-live' to launch the live desktop."
echo ""
