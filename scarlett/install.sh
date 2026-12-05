#!/bin/bash
# User-level install of the Scarlett guard (no root): scripts into ~/.local/bin,
# the user unit into ~/.config/systemd/user. The udev rule needs root:
#   sudo ./install-udev.sh
set -euo pipefail
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

install -d "$HOME/.local/bin" "$HOME/.config/systemd/user"
for f in scarlett-check scarlett-reset scarlett-guard; do
    install -m755 "$DIR/bin/$f" "$HOME/.local/bin/$f"
done
install -m644 "$DIR/systemd/scarlett-guard.service" "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
echo "installed scarlett-{check,reset,guard} and scarlett-guard.service"
[[ -f /etc/udev/rules.d/70-scarlett-guard.rules ]] ||
    echo "now run (root): sudo $DIR/install-udev.sh"
