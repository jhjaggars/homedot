#!/bin/bash
# User-level install of the Scarlett guard (no root): scripts into ~/.local/bin,
# the user unit into ~/.config/systemd/user, enabled on the Scarlett's device.
# Root part (uaccess for the rebind/USB-reset fallbacks, plus a udev trigger):
#   sudo ./install-udev.sh
set -euo pipefail
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

install -d "$HOME/.local/bin" "$HOME/.config/systemd/user"
for f in scarlett-check scarlett-reset scarlett-guard; do
    install -m755 "$DIR/bin/$f" "$HOME/.local/bin/$f"
done
install -m644 "$DIR/systemd/scarlett-guard.service" "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable scarlett-guard.service  # WantedBy the Scarlett's ALSA device
echo "installed scarlett-{check,reset,guard} and scarlett-guard.service (enabled)"
[[ -f /etc/udev/rules.d/70-scarlett-guard.rules ]] ||
    echo "also run (root, for the rebind/USB-reset fallbacks): sudo $DIR/install-udev.sh"
